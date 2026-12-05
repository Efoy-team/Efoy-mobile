import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_user.freezed.dart';
part 'auth_user.g.dart';

/// User roles returned by the Efoy backend, with [unknown] fallback.
@JsonEnum(valueField: 'value')
enum UserRole {
  patient('PATIENT'),
  therapist('THERAPIST'),
  admin('ADMIN'),
  unknown('UNKNOWN');

  const UserRole(this.value);
  final String value;
}

/// Authenticated user payload inside [AuthResponse].
@freezed
abstract class AuthUser with _$AuthUser {
  const factory AuthUser({
    required String id,
    required String email,
    @JsonKey(unknownEnumValue: UserRole.unknown) required UserRole role,
    required String status,
    String? fullName,
  }) = _AuthUser;

  factory AuthUser.fromJson(Map<String, dynamic> json) =>
      _$AuthUserFromJson(json);
}
