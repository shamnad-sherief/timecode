import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/totp_count_down_provider.g.dart';

@riverpod
class TotpCountdown extends _$TotpCountdown {
  late Timer _timer;

  @override
  int build() {
    _startCountdown();
    ref.onDispose(() => _timer.cancel());
    return _secondsRemaining();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = _secondsRemaining();
    });
  }

  int _secondsRemaining() {
    final now = DateTime.now();
    return 30 - (now.second % 30);
  }
}
