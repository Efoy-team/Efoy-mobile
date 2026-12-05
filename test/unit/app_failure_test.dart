import 'package:dio/dio.dart';
import 'package:efoy_mobile/core/errors/app_failure.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _responseError(
  int statusCode,
  dynamic data, {
  String path = '/x',
}) {
  final options = RequestOptions(path: path);
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: statusCode,
      data: data,
    ),
  );
}

void main() {
  group('AppFailure.fromDioException', () {
    test('maps timeout and connectionError to NetworkFailure', () {
      final timeout = DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        type: DioExceptionType.connectionTimeout,
      );
      final connErr = DioException(
        requestOptions: RequestOptions(path: '/auth/login'),
        type: DioExceptionType.connectionError,
      );

      expect(AppFailure.fromDioException(timeout), isA<NetworkFailure>());
      expect(AppFailure.fromDioException(connErr), isA<NetworkFailure>());
      expect(
        AppFailure.fromDioException(connErr).message,
        'No internet connection. Please check your connection and try again.',
      );
    });

    test('maps 401 for login vs protected requests', () {
      final err = _responseError(401, {'message': 'Unauthorized'});
      final loginFail = AppFailure.fromDioException(err, isLoginRequest: true);
      final sessionFail = AppFailure.fromDioException(err);

      expect(loginFail, isA<UnauthorizedFailure>());
      expect(loginFail.message, 'Invalid email or password.');
      expect(sessionFail, isA<UnauthorizedFailure>());
      expect(
        sessionFail.message,
        'Your session has expired. Please log in again.',
      );
    });

    test('maps 403, 404, 409, and 5xx', () {
      expect(
        AppFailure.fromDioException(_responseError(403, {})).message,
        'This account is not active.',
      );
      expect(
        AppFailure.fromDioException(
          _responseError(404, {'message': 'Patient profile not found'}),
        ),
        isA<NotFoundFailure>(),
      );
      expect(
        AppFailure.fromDioException(_responseError(409, {})).message,
        'An account with this email already exists.',
      );
      expect(
        AppFailure.fromDioException(_responseError(502, {})).message,
        'Something went wrong on our side. Please try again.',
      );
    });

    test('maps 400 with message as String and as List', () {
      final single = AppFailure.fromDioException(
        _responseError(400, {'message': 'timezone must be valid'}),
      );
      expect(single, isA<ValidationFailure>());
      expect(single.message, 'timezone must be valid.');

      final multi = AppFailure.fromDioException(
        _responseError(400, {
          'message': ['email must be an email', 'password is too short'],
        }),
      );
      expect(multi, isA<ValidationFailure>());
      expect(multi.message, 'email must be an email. password is too short.');
    });
  });
}
