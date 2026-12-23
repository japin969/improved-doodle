import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'ytmusic_constants.dart';

class YtMusicException implements Exception {
  YtMusicException({
    required this.message,
    required this.type,
    this.statusCode,
  });

  final String message;
  final String type;
  final int? statusCode;

  @override
  String toString() => 'YtMusicException($type): $message'
      '${statusCode != null ? ' (HTTP $statusCode)' : ''}';
}

/// HTTP client untuk YouTube Music Internal API.
class YtMusicClient {
  YtMusicClient({Dio? dio, Duration? retryDelay})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 10),
              ),
            ),
        _retryDelay = retryDelay ?? const Duration(milliseconds: 500);

  final Dio _dio;
  final Duration _retryDelay;

  void dispose() => _dio.close();

  static const int _maxAttempts = 3;

  /// POST ke endpoint YouTube Music dengan retry dan error tiped.
  ///
  /// [extraHeaders] dan [queryParams] opsional; bila null perilaku default
  /// (prettyPrint=false + header Origin/Referer standar) tetap identik.
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? userAgent,
    Map<String, String>? extraHeaders,
    Map<String, String>? queryParams,
  }) async {
    final query = <String, String>{'prettyPrint': 'false', ...?queryParams};
    final queryString =
        query.entries.map((e) => '${e.key}=${e.value}').join('&');
    final uri = 'https://music.youtube.com/youtubei/v1/$endpoint?$queryString';
    final options = Options(
      method: 'POST',
      headers: <String, dynamic>{
        'Content-Type': 'application/json',
        'User-Agent': userAgent ?? YtMusicConstants.defaultUserAgent,
        'Origin': 'https://music.youtube.com',
        'Referer': 'https://music.youtube.com/',
        ...?extraHeaders,
      },
      responseType: ResponseType.plain,
      validateStatus: (_) => true,
    );

    final payload = jsonEncode(body);
    Object? lastError;
    int? lastStatusCode;

    for (var attempt = 1; attempt <= _maxAttempts; attempt++) {
      try {
        final response =
            await _dio.post<dynamic>(uri, data: payload, options: options);
        final statusCode = response.statusCode ?? 0;
        if (statusCode >= 200 && statusCode < 300) {
          return _decodeObject(response.data);
        }
        lastStatusCode = statusCode;
        lastError = 'HTTP $statusCode';
        if (attempt < _maxAttempts && _isRetryableStatus(statusCode)) {
          await _backoff(attempt);
          continue;
        }
        throw YtMusicException(
          message: 'YTMusic request failed with HTTP $statusCode',
          type: 'http',
          statusCode: statusCode,
        );
      } on YtMusicException {
        rethrow;
      } on DioException catch (e) {
        if (attempt < _maxAttempts && _isRetryableDioException(e)) {
          await _backoff(attempt);
          continue;
        }
        throw _exceptionFromDio(e);
      } catch (e) {
        lastError = e;
        if (attempt < _maxAttempts) {
          await _backoff(attempt);
          continue;
        }
        throw YtMusicException(message: e.toString(), type: 'unknown');
      }
    }

    throw YtMusicException(
      message: lastError?.toString() ?? 'YTMusic request failed',
      type: 'http',
      statusCode: lastStatusCode,
    );
  }

  Map<String, dynamic> _decodeObject(dynamic data) {
    dynamic decoded;
    if (data is Map<String, dynamic>) return data;
    if (data is String) {
      try {
        decoded = jsonDecode(data);
      } catch (e) {
        throw YtMusicException(
          message: 'Invalid JSON response: $e',
          type: 'parse',
        );
      }
    } else if (data is Uint8List) {
      try {
        decoded = jsonDecode(utf8.decode(data));
      } catch (e) {
        throw YtMusicException(
          message: 'Invalid JSON response: $e',
          type: 'parse',
        );
      }
    } else {
      throw YtMusicException(
        message: 'Unexpected response body type: ${data.runtimeType}',
        type: 'parse',
      );
    }
    if (decoded is Map<String, dynamic>) return decoded;
    throw YtMusicException(
      message: 'Response body is not a JSON object',
      type: 'parse',
    );
  }

  YtMusicException _exceptionFromDio(DioException e) {
    final String type;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      type = 'timeout';
    } else if (e.type == DioExceptionType.connectionError) {
      type = 'network';
    } else if (e.type == DioExceptionType.badResponse) {
      type = 'http';
    } else {
      type = 'unknown';
    }
    return YtMusicException(
      message: e.message ?? e.type.name,
      type: type,
      statusCode: e.response?.statusCode,
    );
  }

  bool _isRetryableStatus(int statusCode) =>
      statusCode == 429 || statusCode >= 500;

  bool _isRetryableDioException(DioException e) =>
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout ||
      e.type == DioExceptionType.connectionError;

  Future<void> _backoff(int attempt) async {
    final delay = attempt == 1 ? _retryDelay : _retryDelay * 3;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
  }
}
