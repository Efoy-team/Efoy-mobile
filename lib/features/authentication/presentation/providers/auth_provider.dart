import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/services/secure_storage/token_storage.dart';
// MOCK-ONLY: remove when real API is connected
import '../../../../mock/mock_auth_repository.dart';
import '../../data/models/login_request.dart';
import '../../data/models/register_request.dart';
import '../../data/repositories/api_auth_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Repository provider for authentication.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // MOCK-ONLY: remove when real API is connected
  if (AppConfig.useMockApi) {
    return MockAuthRepository();
  }
  return ApiAuthRepository(ref.watch(dioProvider));
});

/// Holds a one-time session-expired message to display on the Login screen.
class SessionExpiredMessageNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setMessage(String message) {
    state = message;
  }

  String? consume() {
    final current = state;
    state = null;
    return current;
  }
}

final sessionExpiredMessageProvider =
    NotifierProvider<SessionExpiredMessageNotifier, String?>(
      SessionExpiredMessageNotifier.new,
    );

/// Manages authentication state, session restoration, login, register, and logout.
class AuthNotifier extends Notifier<AuthState> {
  bool _restoreScheduled = false;

  @override
  AuthState build() {
    if (!_restoreScheduled) {
      _restoreScheduled = true;
      Future.microtask(_restoreSession);
    }
    return const AuthUnknown();
  }

  Future<void> _restoreSession() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final session = await tokenStorage.readSession();
    if (!ref.mounted) return;
    if (session == null) {
      state = const AuthUnauthenticated();
      return;
    }
    state = AuthAuthenticated(session.user);
  }

  Future<void> login(String email, String password) async {
    final repo = ref.read(authRepositoryProvider);
    final tokenStorage = ref.read(tokenStorageProvider);

    final session = await repo.login(
      LoginRequest(email: email.trim().toLowerCase(), password: password),
    );
    await tokenStorage.saveSession(session);
    ref.read(sessionExpiredMessageProvider.notifier).consume();
    state = AuthAuthenticated(session.user);
  }

  Future<void> register(String fullName, String email, String password) async {
    final repo = ref.read(authRepositoryProvider);
    final tokenStorage = ref.read(tokenStorageProvider);

    final session = await repo.register(
      RegisterRequest(
        email: email.trim().toLowerCase(),
        password: password,
        fullName: fullName.trim(),
      ),
    );
    await tokenStorage.saveSession(session);
    ref.read(sessionExpiredMessageProvider.notifier).consume();
    state = AuthAuthenticated(session.user);
  }

  Future<void> logout() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.clear();
    ref.read(sessionExpiredMessageProvider.notifier).consume();
    state = const AuthUnauthenticated();
  }

  Future<void> handleSessionExpired() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    await tokenStorage.clear();
    ref
        .read(sessionExpiredMessageProvider.notifier)
        .setMessage('Your session has expired. Please log in again.');
    state = const AuthUnauthenticated();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
