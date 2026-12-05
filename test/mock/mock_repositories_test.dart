import 'package:efoy_mobile/core/errors/app_failure.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_session.dart';
import 'package:efoy_mobile/features/authentication/data/models/login_request.dart';
import 'package:efoy_mobile/features/authentication/data/models/register_request.dart';
import 'package:efoy_mobile/features/profile/data/models/update_profile_request.dart';
import 'package:efoy_mobile/mock/mock_auth_repository.dart';
import 'package:efoy_mobile/mock/mock_profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockAuthRepository', () {
    late MockAuthRepository repo;

    setUp(() {
      repo = MockAuthRepository(delay: Duration.zero);
    });

    test('demo login succeeds', () async {
      final session = await repo.login(
        const LoginRequest(email: 'demo@efoy.test', password: 'Efoy1234'),
      );
      expect(session.user.email, 'demo@efoy.test');
      expect(session.user.fullName, 'Demo Patient');
      expect(session.accessToken, isNotEmpty);
    });

    test('wrong password fails with UnauthorizedFailure', () async {
      await expectLater(
        () => repo.login(
          const LoginRequest(email: 'demo@efoy.test', password: 'Wrong123'),
        ),
        throwsA(isA<UnauthorizedFailure>()),
      );
    });

    test('register then login works, duplicate register fails', () async {
      final regSession = await repo.register(
        const RegisterRequest(
          email: 'newuser@efoy.test',
          password: 'Password1',
          fullName: 'New User',
        ),
      );
      expect(regSession.user.email, 'newuser@efoy.test');

      final loginSession = await repo.login(
        const LoginRequest(email: 'newuser@efoy.test', password: 'Password1'),
      );
      expect(loginSession.user.fullName, 'New User');

      await expectLater(
        () => repo.register(
          const RegisterRequest(
            email: 'newuser@efoy.test',
            password: 'Password1',
            fullName: 'New User',
          ),
        ),
        throwsA(isA<ConflictFailure>()),
      );
    });

    test(
      'offline@efoy.test throws NetworkFailure on login and register',
      () async {
        await expectLater(
          () => repo.login(
            const LoginRequest(
              email: 'offline@efoy.test',
              password: 'Efoy1234',
            ),
          ),
          throwsA(isA<NetworkFailure>()),
        );
        await expectLater(
          () => repo.register(
            const RegisterRequest(
              email: 'offline@efoy.test',
              password: 'Password1',
              fullName: 'Offline User',
            ),
          ),
          throwsA(isA<NetworkFailure>()),
        );
      },
    );
  });

  group('MockProfileRepository', () {
    test('reads, updates, and rejects invalid timezone', () async {
      final authRepo = MockAuthRepository(delay: Duration.zero);
      final AuthSession session = await authRepo.login(
        const LoginRequest(email: 'demo@efoy.test', password: 'Efoy1234'),
      );
      final profileRepo = MockProfileRepository(
        readSession: () async => session,
        delay: Duration.zero,
      );

      final initial = await profileRepo.getMyProfile();
      expect(initial.email, 'demo@efoy.test');
      expect(initial.language, 'en');
      expect(initial.timezone, 'Africa/Addis_Ababa');

      final updated = await profileRepo.updateMyProfile(
        const UpdateProfileRequest(displayName: 'Demo', language: 'am'),
      );
      expect(updated.displayName, 'Demo');
      expect(updated.language, 'am');

      await expectLater(
        () => profileRepo.updateMyProfile(
          const UpdateProfileRequest(timezone: 'Invalid/Zone'),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
