import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../features/authentication/data/models/auth_session.dart';

/// Contract for persisting and reading the active [AuthSession].
abstract interface class TokenStorage {
  Future<void> saveSession(AuthSession session);
  Future<AuthSession?> readSession();
  Future<void> clear();
}

/// Secure-storage-backed [TokenStorage] with an in-memory cache to avoid
/// hitting platform secure storage on every HTTP request.
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const String _sessionKey = 'efoy_auth_session';

  final FlutterSecureStorage _storage;
  AuthSession? _cachedSession;
  bool _hasLoadedFromDisk = false;

  @override
  Future<void> saveSession(AuthSession session) async {
    _cachedSession = session;
    _hasLoadedFromDisk = true;
    final encoded = jsonEncode(session.toJson());
    await _storage.write(key: _sessionKey, value: encoded);
  }

  @override
  Future<AuthSession?> readSession() async {
    if (_hasLoadedFromDisk) {
      if (_cachedSession != null && _cachedSession!.isExpired()) {
        await clear();
        return null;
      }
      return _cachedSession;
    }

    try {
      final raw = await _storage.read(key: _sessionKey);
      if (raw == null || raw.isEmpty) {
        _hasLoadedFromDisk = true;
        _cachedSession = null;
        return null;
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        await clear();
        return null;
      }

      final session = AuthSession.fromJson(decoded);
      if (session.isExpired()) {
        await clear();
        return null;
      }

      _cachedSession = session;
      _hasLoadedFromDisk = true;
      return session;
    } catch (_) {
      await clear();
      return null;
    }
  }

  @override
  Future<void> clear() async {
    _cachedSession = null;
    _hasLoadedFromDisk = true;
    try {
      await _storage.delete(key: _sessionKey);
    } catch (_) {
      // Ignore secure storage deletion errors during cleanup.
    }
  }
}

/// Riverpod DI provider for [TokenStorage]. Overridden in tests.
final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => SecureTokenStorage(),
);
