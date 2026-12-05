import 'package:dio/dio.dart';

import 'api_endpoints.dart';

/// Attaches Bearer tokens to protected requests and handles 401 session expiry.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._readAccessToken,
    required this._clearSession,
    required this._onUnauthorized,
  });

  final Future<String?> Function() _readAccessToken;
  final Future<void> Function() _clearSession;
  final void Function() _onUnauthorized;

  bool _isPublicEndpoint(String path) {
    for (final endpoint in ApiEndpoints.publicAuthEndpoints) {
      if (path == endpoint || path.endsWith(endpoint)) {
        return true;
      }
    }
    return false;
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicEndpoint(options.path)) {
      final token = await _readAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    if (statusCode == 401 && !_isPublicEndpoint(err.requestOptions.path)) {
      await _clearSession();
      _onUnauthorized();
    }
    handler.next(err);
  }
}
