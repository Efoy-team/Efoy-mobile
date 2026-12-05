import 'package:efoy_mobile/app/router/app_router.dart';
import 'package:efoy_mobile/app/router/route_names.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_user.dart';
import 'package:efoy_mobile/features/authentication/presentation/providers/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const user = AuthUser(
    id: 'u-1',
    email: 'selam@example.com',
    role: UserRole.patient,
    status: 'ACTIVE',
    fullName: 'Selam',
  );

  group('authRedirectGuard', () {
    test('AuthUnknown redirects to /splash unless already on /splash', () {
      expect(
        authRedirectGuard(
          authState: const AuthUnknown(),
          location: RoutePaths.welcome,
        ),
        RoutePaths.splash,
      );
      expect(
        authRedirectGuard(
          authState: const AuthUnknown(),
          location: RoutePaths.splash,
        ),
        isNull,
      );
    });

    test('AuthUnauthenticated allows public routes and guards protected', () {
      expect(
        authRedirectGuard(
          authState: const AuthUnauthenticated(),
          location: RoutePaths.welcome,
        ),
        isNull,
      );
      expect(
        authRedirectGuard(
          authState: const AuthUnauthenticated(),
          location: RoutePaths.login,
        ),
        isNull,
      );
      expect(
        authRedirectGuard(
          authState: const AuthUnauthenticated(),
          location: RoutePaths.register,
        ),
        isNull,
      );
      expect(
        authRedirectGuard(
          authState: const AuthUnauthenticated(),
          location: RoutePaths.profile,
        ),
        RoutePaths.welcome,
      );
      expect(
        authRedirectGuard(
          authState: const AuthUnauthenticated(),
          location: RoutePaths.splash,
        ),
        RoutePaths.welcome,
      );
    });

    test(
      'AuthAuthenticated redirects auth/splash routes to /home and allows protected',
      () {
        const authed = AuthAuthenticated(user);
        expect(
          authRedirectGuard(authState: authed, location: RoutePaths.splash),
          RoutePaths.home,
        );
        expect(
          authRedirectGuard(authState: authed, location: RoutePaths.welcome),
          RoutePaths.home,
        );
        expect(
          authRedirectGuard(authState: authed, location: RoutePaths.login),
          RoutePaths.home,
        );
        expect(
          authRedirectGuard(authState: authed, location: RoutePaths.register),
          RoutePaths.home,
        );
        expect(
          authRedirectGuard(authState: authed, location: RoutePaths.profile),
          isNull,
        );
        expect(
          authRedirectGuard(
            authState: authed,
            location: RoutePaths.editProfile,
          ),
          isNull,
        );
      },
    );
  });
}
