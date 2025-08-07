import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce_flutter/adapters.dart';
import 'package:timecode/models/totp_account.dart';
import 'package:timecode/views/home_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TOTPAccountAdapter());
  //  Encrypt with key stored in secure storage
  const secureStorage = FlutterSecureStorage();
  var encryptionKey = await secureStorage.read(key: 'encryptionKey');

  if (encryptionKey == null) {
    final key = Hive.generateSecureKey();
    await secureStorage.write(
      key: 'encryptionKey',
      value: base64UrlEncode(key),
    );
    encryptionKey = base64UrlEncode(key);
  }

  final decodedKey = base64Url.decode(encryptionKey);
  await Hive.openBox<TOTPAccount>(
    'totp_accounts',
    encryptionCipher: HiveAesCipher(decodedKey),
  );

  runApp(const ProviderScope(child: TimeCodeApp()));
}

class TimeCodeApp extends StatelessWidget {
  const TimeCodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TimeCode',
      // theme: ThemeData.dark(),
      home: const HomeView(),
    );
  }
}
