import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive_ce/hive.dart';

part 'generated/totp_account.freezed.g.dart';
part 'generated/totp_account.g.dart';

@HiveType(typeId: 0)
@freezed
sealed class TOTPAccount with _$TOTPAccount {
  const factory TOTPAccount({
    @HiveField(0) required String id,
    @HiveField(1) required String label,
    @HiveField(2) required String secret,
    @HiveField(3) @Default('SHA1') String algorithm,
    @HiveField(4) @Default(30) int interval,
    @HiveField(5) @Default(6) int digits,
  }) = _TOTPAccount;

  factory TOTPAccount.fromJson(Map<String, dynamic> json) =>
      _$TOTPAccountFromJson(json);
}
