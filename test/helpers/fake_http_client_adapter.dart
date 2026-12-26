import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Swaps out Dio's transport, leaving interceptors and error mapping intact so
/// `_handleDioException` is exercised for real.
class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.responder);

  final Future<ResponseBody> Function(RequestOptions options) responder;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => responder(options);

  @override
  void close({bool force = false}) {}
}

/// A JSON response, as the adapter would receive it from the network.
ResponseBody jsonBody(Object data, {int statusCode = 200}) {
  return ResponseBody.fromString(
    json.encode(data),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>[Headers.jsonContentType],
    },
  );
}
