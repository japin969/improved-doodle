import 'package:dio/dio.dart';

import 'admusify_constants.dart';
import 'admusify_exception.dart';

/// Client HTTP untuk API ADMUSIFY dengan timeout, retry, dan header standar.
class AdmusifyClient {
  AdmusifyClient({Dio? dio})
      : _dio = dio ?? _createDio();

  final Dio _dio;

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: AdmusifyConstants.baseUrl,
        headers: AdmusifyConstants.headers,
        connectTimeout: AdmusifyConstants.connectTimeout,
        receiveTimeout: AdmusifyConstants.receiveTimeout,
        validateStatus: (status) => status != null && status < 500,
      ),
    );
  }

  /// GET dengan retry ringan untuk network/5xx (max 1x).
  Future<dynamic> get(String path,
      {Map<String, dynamic>? queryParameters}) async {
    var attempt = 0;
    while (true) {
      try {
        final response = await _dio.get(path, queryParameters: queryParameters);
        if (response.statusCode == 200) {
          return response.data;
        }
        throw AdmusifyException(
          'Request failed with status ${response.statusCode}',
          statusCode: response.statusCode,
          responseBody: response.data.toString(),
        );
      } on DioException catch (e) {
        attempt++;
        if (attempt > AdmusifyConstants.maxRetries) {
          throw AdmusifyException(
            'Request failed after $attempt attempts: ${e.message}',
            statusCode: e.response?.statusCode,
            responseBody: e.response?.data?.toString(),
          );
        }
        // Tunggu sebentar sebelum retry
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
  }

  void dispose() => _dio.close();
}