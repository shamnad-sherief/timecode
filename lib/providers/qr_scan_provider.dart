import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../models/totp_account.dart';

part 'generated/qr_scan_provider.g.dart';

@riverpod
class QrScan extends _$QrScan {
  @override
  bool build() => false; // whether already scanned or not

  Future<void> handleBarcode(
    BuildContext context,
    BarcodeCapture barcodes,
  ) async {
    if (state) return; // already scanned
    final barcode = barcodes.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    final rawValue = barcode!.rawValue!;
    log("Scanned QR: $rawValue");

    if (!rawValue.startsWith('otpauth://')) {
      _showMessage(context, 'Invalid TOTP QR code');
      return;
    }

    try {
      final uri = Uri.parse(rawValue);
      final query = uri.queryParameters;

      final secret = query['secret'];
      final issuer = query['issuer'] ?? 'Unknown';
      final algorithm = query['algorithm']?.toUpperCase() ?? 'SHA1';
      final digits = int.tryParse(query['digits'] ?? '6') ?? 6;
      final period = int.tryParse(query['period'] ?? '30') ?? 30;

      if (secret == null || secret.isEmpty) {
        _showMessage(context, 'Missing secret');
        return;
      }

      final account = TOTPAccount(
        id: const Uuid().v4(),
        label: issuer,
        secret: secret,
        algorithm: algorithm,
        interval: period,
        digits: digits,
      );

      final box = Hive.box<TOTPAccount>('totp_accounts');
      await box.put(account.id, account);

      state = true;
      if (!context.mounted) {
        return;
      }
      _showMessage(context, 'Account added: ${account.label}');

      await Future.delayed(const Duration(milliseconds: 500));
      if (context.mounted) Navigator.of(context).pop();
    } catch (e, st) {
      log('Error scanning QR', error: e, stackTrace: st);
      if (!context.mounted) {
        return;
      }
      _showMessage(context, 'Failed to parse QR');
    }
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
