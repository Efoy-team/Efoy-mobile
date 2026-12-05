// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patient_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PatientProfile _$PatientProfileFromJson(Map<String, dynamic> json) =>
    _PatientProfile(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      displayName: json['displayName'] as String?,
      language: json['language'] as String,
      timezone: json['timezone'] as String,
      email: json['email'] as String,
    );

Map<String, dynamic> _$PatientProfileToJson(_PatientProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fullName': instance.fullName,
      'displayName': instance.displayName,
      'language': instance.language,
      'timezone': instance.timezone,
      'email': instance.email,
    };
