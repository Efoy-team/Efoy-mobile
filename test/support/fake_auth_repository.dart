import 'package:efoy_mobile/core/errors/app_failure.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_session.dart';
import 'package:efoy_mobile/features/authentication/data/models/auth_user.dart';
import 'package:efoy_mobile/features/authentication/data/models/login_request.dart';
import 'package:efoy_mobile/features/authentication/data/models/register_request.dart';
import 'package:efoy_mobile/features/authentication/domain/repositories/auth_repository.dart';

/// Hand-written fake [AuthRepository] for unit and widget tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({
    this.loginFailure,
    this.registerFailure,
    AuthUser? defaultUser,
  }) : defaultUser =
           defaultUser ??
           const AuthUser(
             id: 'user-1',
             email: 'selam@example.com',
             role: UserRole.patient,
             status: 'ACTIVE',
             fullName: 'Selamawit Bekele',
           );

  AppFailure? loginFailure;
  AppFailure? registerFailure;
  final AuthUser defaultUser;

  LoginRequest? lastLoginRequest;
  RegisterRequest? lastRegisterRequest;

  @override
  Future<AuthSession> login(LoginRequest request) async {
    lastLoginRequest = request;
    if (loginFailure != null) {
      throw loginFailure!;
    }
    return AuthSession(
      accessToken: 'fake-access-token',
      expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
      user: defaultUser.copyWith(email: request.email),
    );
  }

  @override
  Future<AuthSession> register(RegisterRequest request) async {
    lastRegisterRequest = request;
    if (registerFailure != null) {
      throw registerFailure!;
    }
    return AuthSession(
      accessToken: 'fake-access-token',
      expiresAt: DateTime.now().toUtc().add(const Duration(hours: 1)),
      user: defaultUser.copyWith(
        email: request.email,
        fullName: request.fullName,
      ),
    );
  }

  @override
  Future<AuthUser> fetchCurrentUser() async => defaultUser;
}
