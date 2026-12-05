import 'dart:async';

import 'package:efoy_mobile/core/errors/app_failure.dart';
import 'package:efoy_mobile/features/profile/data/models/patient_profile.dart';
import 'package:efoy_mobile/features/profile/data/models/update_profile_request.dart';
import 'package:efoy_mobile/features/profile/domain/repositories/profile_repository.dart';

/// Hand-written fake [ProfileRepository] for unit and widget tests.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({
    PatientProfile? initialProfile,
    this.getFailure,
    this.updateFailure,
    this.completer,
  }) : _profile =
           initialProfile ??
           const PatientProfile(
             id: 'profile-1',
             fullName: 'Selamawit Bekele',
             displayName: 'Selam',
             language: 'en',
             timezone: 'Africa/Addis_Ababa',
             email: 'selam@example.com',
           );

  PatientProfile _profile;
  AppFailure? getFailure;
  AppFailure? updateFailure;
  Completer<PatientProfile>? completer;

  UpdateProfileRequest? lastUpdateRequest;

  @override
  Future<PatientProfile> getMyProfile() async {
    if (completer != null) {
      return completer!.future;
    }
    if (getFailure != null) {
      throw getFailure!;
    }
    return _profile;
  }

  @override
  Future<PatientProfile> updateMyProfile(UpdateProfileRequest request) async {
    lastUpdateRequest = request;
    if (updateFailure != null) {
      throw updateFailure!;
    }
    _profile = _profile.copyWith(
      fullName: request.hasFullName
          ? (request.fullName ?? _profile.fullName)
          : _profile.fullName,
      displayName: request.hasDisplayName
          ? request.displayName
          : _profile.displayName,
      language: request.hasLanguage
          ? (request.language ?? _profile.language)
          : _profile.language,
      timezone: request.hasTimezone
          ? (request.timezone ?? _profile.timezone)
          : _profile.timezone,
    );
    return _profile;
  }
}
