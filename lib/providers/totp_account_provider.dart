import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:timecode/models/totp_account.dart';

part 'generated/totp_account_provider.g.dart';

@riverpod
Stream<List<TOTPAccount>> totpAccounts(Ref ref) async* {
  final box = Hive.box<TOTPAccount>('totp_accounts');
  yield box.values.toList(); // Emit initial list
  yield* box.watch().map((_) => box.values.toList());
}
