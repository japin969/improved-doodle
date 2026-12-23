import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';

class FakeReply {
  const FakeReply(this.statusCode, this.body);

  final int statusCode;
  final String body;
}

class FakeCall {
  FakeCall({
    required this.method,
    required this.baseUrl,
    required this.path,
    required this.uri,
    required this.queryParameters,
    required this.responseType,
    this.body,
  });

  final String method;
  final String baseUrl;
  final String path;
  final String uri;
  final Map<String, dynamic>? queryParameters;
  final ResponseType? responseType;
  final String? body;

  String get key => '$baseUrl$path';
}

class FakeDioAdapter implements HttpClientAdapter {
  FakeDioAdapter(this.replies, this.calls);

  final Map<String, FakeReply> replies;
  final List<FakeCall> calls;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    String? body;
    if (requestStream != null) {
      body = await requestStream.map((b) => String.fromCharCodes(b)).join();
    }
    final call = FakeCall(
      method: options.method,
      baseUrl: options.baseUrl,
      path: options.path,
      uri: options.uri.toString(),
      queryParameters: options.queryParameters,
      responseType: options.responseType,
      body: body,
    );
    calls.add(call);
    final reply =
        replies[call.key] ?? const FakeReply(404, '{"error":"not found"}');
    return ResponseBody.fromString(
      reply.body,
      reply.statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/json'],
      },
    );
  }
}

Dio dioWithAdapter(FakeDioAdapter adapter, {String baseUrl = ''}) =>
    Dio(BaseOptions(baseUrl: baseUrl))..httpClientAdapter = adapter;
