import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:timecode/providers/qr_scan_provider.dart';

class ScanQrCode extends HookConsumerWidget {
  const ScanQrCode({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barcodeState = useState<Barcode?>(null);

    return Scaffold(
      appBar: AppBar(title: const Text('Scan TOTP QR')),
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              barcodeState.value = capture.barcodes.firstOrNull;
              ref.read(qrScanProvider.notifier).handleBarcode(context, capture);
            },
            // allowDuplicates: false,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 100,
              color: Colors.black54,
              child: Center(
                child: Text(
                  barcodeState.value?.displayValue ?? 'Scan a QR Code',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
