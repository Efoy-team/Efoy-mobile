import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/authentication/presentation/providers/auth_provider.dart';
import '../config/app_config.dart';
import '../services/secure_storage/token_storage.dart';
import 'auth_interceptor.dart';

/// Configured [Dio] client for Efoy REST API calls. No logging interceptor.
final dioProvider = Provider<Dio>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      sendTimeout: AppConfig.sendTimeout,
      headers: const <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      readAccessToken: () async =>
          (await tokenStorage.readSession())?.accessToken,
      clearSession: tokenStorage.clear,
      onUnauthorized: () {
        // Read lazily at error time to avoid circular provider initialization.
        ref.read(authProvider.notifier).handleSessionExpired();
      },
    ),
  );

  return dio;
});
