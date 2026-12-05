import '../../data/models/auth_user.dart';

/// Authentication state for the Efoy mobile app.
sealed class AuthState {
  const AuthState();
}

/// Session restoration is still in progress at startup.
final class AuthUnknown extends AuthState {
  const AuthUnknown();
}

/// No valid session is present; user must log in or register.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// User has an active authenticated session.
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final AuthUser user;
}
