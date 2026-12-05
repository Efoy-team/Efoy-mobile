import 'package:dio/dio.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_response.dart';
import '../models/auth_session.dart';
import '../models/auth_user.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';

/// Real REST API implementation of [AuthRepository].
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._dio);

  final Dio _dio;

  @override
  Future<AuthSession> login(LoginRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.authLogin,
        data: request.toJson(),
      );
      final authResponse = AuthResponse.fromJson(response.data!);
      return AuthSession.fromAuthResponse(authResponse);
    } on DioException catch (error) {
      throw AppFailure.fromDioException(error, isLoginRequest: true);
    }
  }

  @override
  Future<AuthSession> register(RegisterRequest request) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.authRegister,
        data: request.toJson(),
      );
      final authResponse = AuthResponse.fromJson(response.data!);
      return AuthSession.fromAuthResponse(authResponse);
    } on DioException catch (error) {
      throw AppFailure.fromDioException(error);
    }
  }

  @override
  Future<AuthUser> fetchCurrentUser() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.usersMe,
      );
      return AuthUser.fromJson(response.data!);
    } on DioException catch (error) {
      throw AppFailure.fromDioException(error);
    }
  }
}
