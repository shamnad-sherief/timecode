import 'dart:async';
import 'package:otp/otp.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/totp_provider.g.dart';

@riverpod
class TOTP extends _$TOTP {
  late Timer _timer;

  @override
  String build(String secret) {
    _startTimer(secret);

    ref.onDispose(() {
      _timer.cancel();
    });

    return _generateCode(secret);
  }

  void _startTimer(String secret) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = _generateCode(secret);
    });
  }

  String _generateCode(String secret) {
    return OTP.generateTOTPCodeString(
      secret,
      DateTime.now().millisecondsSinceEpoch,
      interval: 30,
      length: 6,
      algorithm: Algorithm.SHA1,
      isGoogle: true,
    );
  }
}
