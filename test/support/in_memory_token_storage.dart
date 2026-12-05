import 'package:efoy_mobile/core/services/secure_storage/token_storage.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_session.dart';

/// Hand-written in-memory [TokenStorage] fake for tests.
class InMemoryTokenStorage implements TokenStorage {
  InMemoryTokenStorage({AuthSession? initialSession, this._now})
    : _session = initialSession;

  AuthSession? _session;
  final DateTime? Function()? _now;

  int clearCallCount = 0;

  @override
  Future<void> saveSession(AuthSession session) async {
    _session = session;
  }

  @override
  Future<AuthSession?> readSession() async {
    final current = _session;
    if (current == null) return null;
    if (current.isExpired(now: _now?.call())) {
      await clear();
      return null;
    }
    return current;
  }

  @override
  Future<void> clear() async {
    clearCallCount++;
    _session = null;
  }
}
