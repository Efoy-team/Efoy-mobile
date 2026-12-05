// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AuthUser _$AuthUserFromJson(Map<String, dynamic> json) => _AuthUser(
  id: json['id'] as String,
  email: json['email'] as String,
  role: $enumDecode(
    _$UserRoleEnumMap,
    json['role'],
    unknownValue: UserRole.unknown,
  ),
  status: json['status'] as String,
  fullName: json['fullName'] as String?,
);

Map<String, dynamic> _$AuthUserToJson(_AuthUser instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'role': _$UserRoleEnumMap[instance.role]!,
  'status': instance.status,
  'fullName': instance.fullName,
};

const _$UserRoleEnumMap = {
  UserRole.patient: 'PATIENT',
  UserRole.therapist: 'THERAPIST',
  UserRole.admin: 'ADMIN',
  UserRole.unknown: 'UNKNOWN',
};
