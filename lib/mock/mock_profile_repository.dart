// MOCK: delete this whole folder when the real API is connected.

import '../core/constants/timezones.dart';
import '../core/errors/app_failure.dart';
import '../features/authentication/data/models/auth_session.dart';
import '../features/profile/data/models/patient_profile.dart';
import '../features/profile/data/models/update_profile_request.dart';
import '../features/profile/domain/repositories/profile_repository.dart';

/// In-memory mock implementation of [ProfileRepository] derived from the
/// currently logged-in mock session.
class MockProfileRepository implements ProfileRepository {
  MockProfileRepository({
    required Future<AuthSession?> Function() readSession,
    Duration delay = const Duration(milliseconds: 500),
  }) : this._withDelay(readSession, delay);

  MockProfileRepository._withDelay(this._readSession, this._delay);

  final Future<AuthSession?> Function() _readSession;
  final Duration _delay;

  final Map<String, PatientProfile> _profilesByUserId = {};

  @override
  Future<PatientProfile> getMyProfile() async {
    await Future<void>.delayed(_delay);
    final session = await _readSession();
    if (session == null) {
      throw const UnauthorizedFailure();
    }

    return _profilesByUserId.putIfAbsent(
      session.user.id,
      () => PatientProfile(
        id: 'profile-${session.user.id}',
        fullName: session.user.fullName ?? 'Demo Patient',
        displayName: null,
        language: 'en',
        timezone: AppTimezones.defaultTimezone,
        email: session.user.email,
      ),
    );
  }

  @override
  Future<PatientProfile> updateMyProfile(UpdateProfileRequest request) async {
    await Future<void>.delayed(_delay);
    final current = await getMyProfile();

    if (request.hasTimezone) {
      final tz = request.timezone ?? '';
      if (!AppTimezones.isSupported(tz)) {
        throw ValidationFailure(['timezone must be a valid IANA time zone']);
      }
    }

    if (request.hasLanguage &&
        request.language != 'en' &&
        request.language != 'am') {
      throw ValidationFailure(['language must be en or am']);
    }

    final updated = current.copyWith(
      fullName: request.hasFullName
          ? (request.fullName ?? current.fullName)
          : current.fullName,
      displayName: request.hasDisplayName
          ? request.displayName
          : current.displayName,
      language: request.hasLanguage
          ? (request.language ?? current.language)
          : current.language,
      timezone: request.hasTimezone
          ? (request.timezone ?? current.timezone)
          : current.timezone,
    );

    _profilesByUserId[current.id.replaceFirst('profile-', '')] = updated;
    return updated;
  }
}
