import 'package:freezed_annotation/freezed_annotation.dart';

import 'auth_response.dart';
import 'auth_user.dart';

part 'auth_session.freezed.dart';
part 'auth_session.g.dart';

/// Persisted authentication session with computed expiration timestamp.
@freezed
abstract class AuthSession with _$AuthSession {
  const AuthSession._();

  const factory AuthSession({
    required String accessToken,
    required DateTime expiresAt,
    required AuthUser user,
  }) = _AuthSession;

  factory AuthSession.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionFromJson(json);

  factory AuthSession.fromAuthResponse(AuthResponse response, {DateTime? now}) {
    final baseTime = now ?? DateTime.now().toUtc();
    return AuthSession(
      accessToken: response.accessToken,
      expiresAt: baseTime.add(Duration(seconds: response.expiresIn)),
      user: response.user,
    );
  }

  bool isExpired({DateTime? now}) {
    final current = now ?? DateTime.now().toUtc();
    return !expiresAt.isAfter(current);
  }
}
