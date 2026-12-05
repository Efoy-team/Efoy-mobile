import 'package:freezed_annotation/freezed_annotation.dart';

part 'patient_profile.freezed.dart';
part 'patient_profile.g.dart';

/// Patient profile returned by `GET /patients/me` and `PATCH /patients/me`.
@freezed
abstract class PatientProfile with _$PatientProfile {
  const factory PatientProfile({
    required String id,
    required String fullName,
    String? displayName,
    required String language,
    required String timezone,
    required String email,
  }) = _PatientProfile;

  factory PatientProfile.fromJson(Map<String, dynamic> json) =>
      _$PatientProfileFromJson(json);
}
