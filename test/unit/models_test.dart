import 'package:efoy_mobile/features/authentication/data/models/auth_response.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_user.dart';
import 'package:efoy_mobile/features/authentication/data/models/login_request.dart';
import 'package:efoy_mobile/features/authentication/data/models/register_request.dart';
import 'package:efoy_mobile/features/profile/data/models/patient_profile.dart';
import 'package:efoy_mobile/features/profile/data/models/update_profile_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Auth models', () {
    test('parses AuthResponse JSON and ignores extra unknown fields', () {
      final json = {
        'accessToken': 'jwt-token-123',
        'tokenType': 'Bearer',
        'expiresIn': 3600,
        'extraTopField': 'ignored',
        'user': {
          'id': 'u-1',
          'email': 'selam@example.com',
          'role': 'PATIENT',
          'status': 'ACTIVE',
          'fullName': 'Selamawit Bekele',
          'unexpectedField': 42,
        },
      };

      final response = AuthResponse.fromJson(json);
      expect(response.accessToken, 'jwt-token-123');
      expect(response.tokenType, 'Bearer');
      expect(response.expiresIn, 3600);
      expect(response.user.id, 'u-1');
      expect(response.user.role, UserRole.patient);
      expect(response.user.fullName, 'Selamawit Bekele');
    });

    test('unknown role falls back to UserRole.unknown', () {
      final user = AuthUser.fromJson({
        'id': 'u-2',
        'email': 'future@example.com',
        'role': 'SUPERVISOR',
        'status': 'ACTIVE',
        'fullName': null,
      });
      expect(user.role, UserRole.unknown);
      expect(user.fullName, isNull);
    });

    test('LoginRequest and RegisterRequest toJson match contract', () {
      const login = LoginRequest(email: 'a@b.com', password: 'secret');
      expect(login.toJson(), {'email': 'a@b.com', 'password': 'secret'});

      const register = RegisterRequest(
        email: 'a@b.com',
        password: 'Password1',
        fullName: 'Selam',
      );
      expect(register.toJson(), {
        'email': 'a@b.com',
        'password': 'Password1',
        'fullName': 'Selam',
        'role': 'PATIENT',
      });
    });
  });

  group('Profile models', () {
    test('parses PatientProfile JSON and ignores extra fields', () {
      final profile = PatientProfile.fromJson({
        'id': 'p-1',
        'fullName': 'Selamawit Bekele',
        'displayName': null,
        'language': 'am',
        'timezone': 'Africa/Addis_Ababa',
        'email': 'selam@example.com',
        'createdAt': '2026-01-01T00:00:00Z',
      });
      expect(profile.id, 'p-1');
      expect(profile.displayName, isNull);
      expect(profile.language, 'am');
      expect(profile.timezone, 'Africa/Addis_Ababa');
    });

    test('UpdateProfileRequest.toJson includes only changed fields', () {
      const empty = UpdateProfileRequest();
      expect(empty.isEmpty, isTrue);
      expect(empty.toJson(), isEmpty);

      const onlyLanguage = UpdateProfileRequest(language: 'am');
      expect(onlyLanguage.toJson(), {'language': 'am'});
      expect(onlyLanguage.toJson().containsKey('displayName'), isFalse);
      expect(onlyLanguage.toJson().containsKey('fullName'), isFalse);

      const clearedDisplayName = UpdateProfileRequest(displayName: null);
      expect(clearedDisplayName.hasDisplayName, isTrue);
      expect(clearedDisplayName.toJson(), {'displayName': null});
      expect(clearedDisplayName.toJson().containsKey('displayName'), isTrue);
    });
  });
}
