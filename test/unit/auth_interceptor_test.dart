import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:efoy_mobile/core/network/api_endpoints.dart';
import 'package:efoy_mobile/core/network/auth_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_http_client_adapter.dart';

void main() {
  group('AuthInterceptor', () {
    test('attaches Bearer header on protected requests only', () async {
      final adapter = FakeHttpClientAdapter((options) async {
        return ResponseBody.fromString(
          jsonEncode({'ok': true}),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api/v1'));
      dio.httpClientAdapter = adapter;
      dio.interceptors.add(
        AuthInterceptor(
          readAccessToken: () async => 'secret-token',
          clearSession: () async {},
          onUnauthorized: () {},
        ),
      );

      await dio.get(ApiEndpoints.patientsMe);
      await dio.post(ApiEndpoints.authLogin, data: {});
      await dio.post(ApiEndpoints.authRegister, data: {});

      expect(
        adapter.recordedRequests[0].headers['Authorization'],
        'Bearer secret-token',
      );
      expect(
        adapter.recordedRequests[1].headers.containsKey('Authorization'),
        isFalse,
      );
      expect(
        adapter.recordedRequests[2].headers.containsKey('Authorization'),
        isFalse,
      );
    });

    test(
      '401 on protected endpoint clears session and calls callback',
      () async {
        var cleared = false;
        var unauthorizedCalls = 0;

        final adapter = FakeHttpClientAdapter((options) async {
          return ResponseBody.fromString(
            jsonEncode({'statusCode': 401, 'message': 'Unauthorized'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api/v1'));
        dio.httpClientAdapter = adapter;
        dio.interceptors.add(
          AuthInterceptor(
            readAccessToken: () async => 'expired-token',
            clearSession: () async => cleared = true,
            onUnauthorized: () => unauthorizedCalls++,
          ),
        );

        await expectLater(
          () => dio.get(ApiEndpoints.patientsMe),
          throwsA(isA<DioException>()),
        );
        expect(cleared, isTrue);
        expect(unauthorizedCalls, 1);

        // 401 on /auth/login must NOT clear session or trigger callback.
        cleared = false;
        unauthorizedCalls = 0;
        await expectLater(
          () => dio.post(ApiEndpoints.authLogin, data: {}),
          throwsA(isA<DioException>()),
        );
        expect(cleared, isFalse);
        expect(unauthorizedCalls, 0);
      },
    );
  });
}
