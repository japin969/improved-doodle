import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_client.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_constants.dart';

class _MockResponse {
  _MockResponse(this.statusCode, this.body);

  final int statusCode;
  final String body;
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.responses);

  final List<_MockResponse> responses;
  final List<RequestOptions> requests = <RequestOptions>[];
  int _index = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final index = _index.clamp(0, responses.length - 1);
    _index++;
    final response = responses[index];
    return ResponseBody.fromString(
      response.body,
      response.statusCode,
      headers: <String, List<String>>{
        'content-type': <String>['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

String? _header(RequestOptions options, String name) {
  for (final entry in options.headers.entries) {
    if (entry.key.toLowerCase() == name.toLowerCase()) {
      return entry.value?.toString();
    }
  }
  return null;
}

void main() {
  group('YtMusicClient.post', () {
    test('sends POST with URL, headers and JSON body', () async {
      final adapter =
          _FakeAdapter(<_MockResponse>[_MockResponse(200, '{"ok":true}')]);
      final dio = Dio()..httpClientAdapter = adapter;
      final client = YtMusicClient(dio: dio, retryDelay: Duration.zero);

      final body = <String, dynamic>{
        'context': <String, dynamic>{
          'client': <String, dynamic>{'clientName': 'WEB_REMIX'},
        },
        'browseId': 'TESTBROWSE',
      };
      final result = await client.post('browse', body);

      expect(result, <String, dynamic>{'ok': true});
      expect(adapter.requests, hasLength(1));

      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(
        request.uri.toString(),
        'https://music.youtube.com/youtubei/v1/browse?prettyPrint=false',
      );
      expect(_header(request, 'content-type'), contains('application/json'));
      expect(_header(request, 'user-agent'), YtMusicConstants.defaultUserAgent);
      expect(_header(request, 'origin'), 'https://music.youtube.com');
      expect(_header(request, 'referer'), 'https://music.youtube.com/');
      expect(jsonDecode(request.data as String), body);
    });

    test('retries on 500 then succeeds', () async {
      final adapter = _FakeAdapter(<_MockResponse>[
        _MockResponse(500, '{"error":"temporary"}'),
        _MockResponse(200, '{"ok":true}'),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      final client = YtMusicClient(dio: dio, retryDelay: Duration.zero);

      final result = await client.post('browse', <String, dynamic>{'a': 1});

      expect(result, <String, dynamic>{'ok': true});
      expect(adapter.requests, hasLength(2));
    });

    test('retries on 429 then succeeds', () async {
      final adapter = _FakeAdapter(<_MockResponse>[
        _MockResponse(429, '{"error":"rate limited"}'),
        _MockResponse(200, '{"ok":true}'),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      final client = YtMusicClient(dio: dio, retryDelay: Duration.zero);

      final result = await client.post('browse', <String, dynamic>{'a': 1});

      expect(result, <String, dynamic>{'ok': true});
      expect(adapter.requests, hasLength(2));
    });

    test('throws http 500 after three attempts', () async {
      final adapter = _FakeAdapter(<_MockResponse>[
        _MockResponse(500, 'err'),
        _MockResponse(500, 'err'),
        _MockResponse(500, 'err'),
      ]);
      final dio = Dio()..httpClientAdapter = adapter;
      final client = YtMusicClient(dio: dio, retryDelay: Duration.zero);

      await expectLater(
        client.post('browse', <String, dynamic>{'a': 1}),
        throwsA(
          isA<YtMusicException>()
              .having((YtMusicException e) => e.type, 'type', 'http')
              .having((YtMusicException e) => e.statusCode, 'statusCode', 500),
        ),
      );
      expect(adapter.requests, hasLength(3));
    });

    test('throws parse when body is not a JSON object', () async {
      final adapter =
          _FakeAdapter(<_MockResponse>[_MockResponse(200, '"not a map"')]);
      final dio = Dio()..httpClientAdapter = adapter;
      final client = YtMusicClient(dio: dio, retryDelay: Duration.zero);

      await expectLater(
        client.post('browse', <String, dynamic>{'a': 1}),
        throwsA(
          isA<YtMusicException>()
              .having((YtMusicException e) => e.type, 'type', 'parse'),
        ),
      );
      expect(adapter.requests, hasLength(1));
    });
  });
}
