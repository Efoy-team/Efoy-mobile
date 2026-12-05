// MOCK: delete this whole folder when the real API is connected.

import '../core/errors/app_failure.dart';
import '../features/authentication/data/models/auth_response.dart';
import '../features/authentication/data/models/auth_session.dart';
import '../features/authentication/data/models/auth_user.dart';
import '../features/authentication/data/models/login_request.dart';
import '../features/authentication/data/models/register_request.dart';
import '../features/authentication/domain/repositories/auth_repository.dart';

/// In-memory mock implementation of [AuthRepository] for offline UI development.
///
/// Test accounts:
/// - `demo@efoy.test` / `Efoy1234` -> PATIENT ("Demo Patient"), succeeds.
/// - `offline@efoy.test` (any password) -> throws [NetworkFailure] to test offline UI.
/// - Any newly registered email -> persists in memory and works on subsequent logins.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({Duration delay = const Duration(milliseconds: 650)})
    : this._withDelay(delay);

  MockAuthRepository._withDelay(this._delay);

  final Duration _delay;

  static const String _offlineEmail = 'offline@efoy.test';

  final Map<String, ({String password, AuthUser user})> _users = {
    'demo@efoy.test': (
      password: 'Efoy1234',
      user: const AuthUser(
        id: 'mock-patient-1',
        email: 'demo@efoy.test',
        role: UserRole.patient,
        status: 'ACTIVE',
        fullName: 'Demo Patient',
      ),
    ),
  };

  AuthUser? _currentUser;

  @override
  Future<AuthSession> login(LoginRequest request) async {
    await Future<void>.delayed(_delay);
    final email = request.email.trim().toLowerCase();

    if (email == _offlineEmail) {
      throw const NetworkFailure();
    }

    final entry = _users[email];
    if (entry == null || entry.password != request.password) {
      throw const UnauthorizedFailure('Invalid email or password.');
    }

    _currentUser = entry.user;
    return AuthSession.fromAuthResponse(
      AuthResponse(
        accessToken: 'mock-token-${entry.user.id}',
        tokenType: 'Bearer',
        expiresIn: 3600,
        user: entry.user,
      ),
    );
  }

  @override
  Future<AuthSession> register(RegisterRequest request) async {
    await Future<void>.delayed(_delay);
    final email = request.email.trim().toLowerCase();

    if (email == _offlineEmail) {
      throw const NetworkFailure();
    }

    if (_users.containsKey(email)) {
      throw const ConflictFailure();
    }

    final user = AuthUser(
      id: 'mock-patient-${_users.length + 1}',
      email: email,
      role: UserRole.patient,
      status: 'ACTIVE',
      fullName: request.fullName.trim(),
    );

    _users[email] = (password: request.password, user: user);
    _currentUser = user;

    return AuthSession.fromAuthResponse(
      AuthResponse(
        accessToken: 'mock-token-${user.id}',
        tokenType: 'Bearer',
        expiresIn: 3600,
        user: user,
      ),
    );
  }

  @override
  Future<AuthUser> fetchCurrentUser() async {
    await Future<void>.delayed(_delay);
    return _currentUser ?? _users['demo@efoy.test']!.user;
  }
}
