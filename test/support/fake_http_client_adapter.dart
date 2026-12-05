import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Hand-written [HttpClientAdapter] fake for testing Dio interceptors offline.
class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this._onFetch);

  final Future<ResponseBody> Function(RequestOptions options) _onFetch;
  final List<RequestOptions> recordedRequests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    recordedRequests.add(options);
    return _onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}
