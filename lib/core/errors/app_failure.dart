import 'package:dio/dio.dart';

/// User-facing failure hierarchy thrown by repositories and handled by notifiers.
sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';

  /// Maps a [DioException] (including NestJS error bodies) to an [AppFailure].
  static AppFailure fromDioException(
    DioException error, {
    bool isLoginRequest = false,
  }) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.cancel:
        return const UnknownFailure('The request was cancelled.');
      case DioExceptionType.badCertificate:
        return const NetworkFailure();
      case DioExceptionType.unknown:
        if (error.response == null) {
          return const NetworkFailure();
        }
        return _fromResponse(error.response!, isLoginRequest: isLoginRequest);
      case DioExceptionType.badResponse:
        final response = error.response;
        if (response == null) {
          return const UnknownFailure();
        }
        return _fromResponse(response, isLoginRequest: isLoginRequest);
    }
  }

  static AppFailure _fromResponse(
    Response<dynamic> response, {
    required bool isLoginRequest,
  }) {
    final statusCode = response.statusCode ?? 0;
    final messages = _extractMessages(response.data);

    if (statusCode == 400) {
      return ValidationFailure(
        messages.isEmpty
            ? const ['Please check your input and try again.']
            : messages,
      );
    }
    if (statusCode == 401) {
      return isLoginRequest
          ? const UnauthorizedFailure('Invalid email or password.')
          : const UnauthorizedFailure(
              'Your session has expired. Please log in again.',
            );
    }
    if (statusCode == 403) {
      return const ForbiddenFailure('This account is not active.');
    }
    if (statusCode == 404) {
      return NotFoundFailure(
        messages.isNotEmpty
            ? _joinMessages(messages)
            : 'The requested item was not found.',
      );
    }
    if (statusCode == 409) {
      return const ConflictFailure(
        'An account with this email already exists.',
      );
    }
    if (statusCode >= 500 && statusCode < 600) {
      return const ServerFailure();
    }
    return UnknownFailure(
      messages.isNotEmpty
          ? _joinMessages(messages)
          : 'Something went wrong. Please try again.',
    );
  }

  static List<String> _extractMessages(dynamic data) {
    if (data is Map<String, dynamic>) {
      final raw = data['message'];
      if (raw is String && raw.trim().isNotEmpty) {
        return [raw.trim()];
      }
      if (raw is List) {
        return raw
            .map((item) => item?.toString().trim() ?? '')
            .where((text) => text.isNotEmpty)
            .toList();
      }
    }
    return const [];
  }

  static String _joinMessages(List<String> messages) {
    if (messages.isEmpty) return '';
    return messages.map((m) => m.endsWith('.') ? m : '$m.').join(' ');
  }
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.message =
        'No internet connection. Please check your connection and try again.',
  ]);
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure([
    super.message = 'Your session has expired. Please log in again.',
  ]);
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure([super.message = 'This account is not active.']);
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure([super.message = 'The requested item was not found.']);
}

final class ConflictFailure extends AppFailure {
  const ConflictFailure([
    super.message = 'An account with this email already exists.',
  ]);
}

final class ValidationFailure extends AppFailure {
  ValidationFailure(this.messages)
    : super(
        messages.isEmpty
            ? 'Please check your input and try again.'
            : AppFailure._joinMessages(messages),
      );

  final List<String> messages;
}

final class ServerFailure extends AppFailure {
  const ServerFailure([
    super.message = 'Something went wrong on our side. Please try again.',
  ]);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
