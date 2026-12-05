import 'package:efoy_mobile/core/errors/app_failure.dart';
import 'package:efoy_mobile/core/services/secure_storage/token_storage.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_session.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_user.dart';
import 'package:efoy_mobile/features/authentication/presentation/providers/auth_provider.dart';
import 'package:efoy_mobile/features/authentication/presentation/providers/auth_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_auth_repository.dart';
import '../support/in_memory_token_storage.dart';

void main() {
  ProviderContainer makeContainer({
    FakeAuthRepository? authRepo,
    InMemoryTokenStorage? tokenStorage,
  }) {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(
          authRepo ?? FakeAuthRepository(),
        ),
        tokenStorageProvider.overrideWithValue(
          tokenStorage ?? InMemoryTokenStorage(),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('AuthNotifier', () {
    test('restore with no session becomes AuthUnauthenticated', () async {
      final container = makeContainer();
      expect(container.read(authProvider), isA<AuthUnknown>());

      await Future<void>.delayed(Duration.zero);
      expect(container.read(authProvider), isA<AuthUnauthenticated>());
    });

    test('restore with valid session becomes AuthAuthenticated', () async {
      final storage = InMemoryTokenStorage(
        initialSession: AuthSession(
          accessToken: 'valid-token',
          expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
          user: const AuthUser(
            id: 'u-1',
            email: 'selam@example.com',
            role: UserRole.patient,
            status: 'ACTIVE',
            fullName: 'Selam',
          ),
        ),
      );

      final container = makeContainer(tokenStorage: storage);
      expect(container.read(authProvider), isA<AuthUnknown>());

      await Future<void>.delayed(Duration.zero);
      final state = container.read(authProvider);
      expect(state, isA<AuthAuthenticated>());
      expect((state as AuthAuthenticated).user.email, 'selam@example.com');
    });

    test('login success saves session and authenticates', () async {
      final storage = InMemoryTokenStorage();
      final container = makeContainer(tokenStorage: storage);
      await Future<void>.delayed(Duration.zero);

      await container
          .read(authProvider.notifier)
          .login('selam@example.com', 'pass');

      expect(container.read(authProvider), isA<AuthAuthenticated>());
      expect(await storage.readSession(), isNotNull);
    });

    test('login failure rethrows and stays AuthUnauthenticated', () async {
      final repo = FakeAuthRepository(
        loginFailure: const UnauthorizedFailure('Invalid email or password.'),
      );
      final container = makeContainer(authRepo: repo);
      container.read(authProvider);
      await Future<void>.delayed(Duration.zero);

      await expectLater(
        () => container
            .read(authProvider.notifier)
            .login('selam@example.com', 'wrong'),
        throwsA(isA<UnauthorizedFailure>()),
      );
      expect(container.read(authProvider), isA<AuthUnauthenticated>());
    });

    test('logout clears storage and sets AuthUnauthenticated', () async {
      final storage = InMemoryTokenStorage();
      final container = makeContainer(tokenStorage: storage);
      await Future<void>.delayed(Duration.zero);

      await container
          .read(authProvider.notifier)
          .login('selam@example.com', 'pass');
      await container.read(authProvider.notifier).logout();

      expect(container.read(authProvider), isA<AuthUnauthenticated>());
      expect(await storage.readSession(), isNull);
    });

    test('handleSessionExpired clears storage and sets message', () async {
      final storage = InMemoryTokenStorage();
      final container = makeContainer(tokenStorage: storage);
      await Future<void>.delayed(Duration.zero);

      await container
          .read(authProvider.notifier)
          .login('selam@example.com', 'pass');
      await container.read(authProvider.notifier).handleSessionExpired();

      expect(container.read(authProvider), isA<AuthUnauthenticated>());
      expect(await storage.readSession(), isNull);
      expect(
        container.read(sessionExpiredMessageProvider),
        'Your session has expired. Please log in again.',
      );
    });
  });
}
