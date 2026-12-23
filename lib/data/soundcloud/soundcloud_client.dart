import 'dart:async';

import 'package:dio/dio.dart';

import 'soundcloud_constants.dart';
import 'soundcloud_exception.dart';

/// Client HTTP untuk API SoundCloud dengan scrape client_id + cache.
class SoundcloudClient {
  SoundcloudClient({Dio? dio})
      : _dio = dio ?? _createDio();

  final Dio _dio;
  String? _cachedClientId;
  DateTime? _clientIdCachedAt;

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: SoundcloudConstants.apiBaseUrl,
        headers: SoundcloudConstants.headers,
        connectTimeout: SoundcloudConstants.connectTimeout,
        receiveTimeout: SoundcloudConstants.receiveTimeout,
        validateStatus: (status) => status != null && status < 500,
      ),
    );
  }

  /// Ambil client_id dari cache atau scrape dari soundcloud.com.
  Future<String> getClientId() async {
    // Cek cache valid (30 menit)
    if (_cachedClientId != null &&
        _clientIdCachedAt != null &&
        DateTime.now().difference(_clientIdCachedAt!) <
            SoundcloudConstants.clientIdCacheTtl) {
      return _cachedClientId!;
    }

    // Scrape client_id baru
    _cachedClientId = await _scrapeClientId();
    _clientIdCachedAt = DateTime.now();
    return _cachedClientId!;
  }

  /// Scrape client_id dari soundcloud.com: ambil halaman HTML -> cari asset JS -> regex client_id.
  Future<String> _scrapeClientId() async {
    // 1. GET soundcloud.com untuk ambil asset JS URLs
    final htmlResponse = await _dio.get(SoundcloudConstants.webBaseUrl,
        options: Options(headers: SoundcloudConstants.headers));

    final html = htmlResponse.data as String;

    // 2. Regex semua asset JS URLs
    final assetJsRegex = RegExp(SoundcloudConstants.assetJsPattern);
    final jsUrls = assetJsRegex.allMatches(html)
        .map((m) => m.group(0)!)
        .toList();

    if (jsUrls.isEmpty) {
      throw const SoundcloudException('No asset JS URLs found on soundcloud.com');
    }

    // 3. Coba tiap JS (maks 5, reverse order - yang terbaru dulu)
    final clientIdRegex = RegExp(SoundcloudConstants.clientIdRegex);
    final candidates = jsUrls.reversed.take(5).toList();

    for (final jsUrl in candidates) {
      try {
        final jsResponse = await _dio.get(jsUrl);
        final jsContent = jsResponse.data as String;
        final match = clientIdRegex.firstMatch(jsContent);
        if (match != null && match.group(1)!.isNotEmpty) {
          return match.group(1)!;
        }
      } catch (_) {
        // Coba JS berikutnya
        continue;
      }
    }

    throw const SoundcloudException('Failed to extract client_id from all candidate JS files');
  }

  /// GET ke API SoundCloud dengan client_id otomatis.
  Future<dynamic> apiGet(String path,
      {Map<String, dynamic>? queryParameters}) async {
    final clientId = await getClientId();
    final query = <String, dynamic>{'client_id': clientId, ...?queryParameters};

    try {
      final response = await _dio.get(path, queryParameters: query);
      if (response.statusCode == 200) {
        return response.data;
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        // Client_id mungkin expired, clear cache dan coba sekali lagi
        _cachedClientId = null;
        _clientIdCachedAt = null;
        final newClientId = await getClientId();
        final retryQuery = <String, dynamic>{'client_id': newClientId, ...?queryParameters};
        final retryResponse = await _dio.get(path, queryParameters: retryQuery);
        if (retryResponse.statusCode == 200) {
          return retryResponse.data;
        }
      }
      throw SoundcloudException(
        'Request failed with status ${response.statusCode}',
        statusCode: response.statusCode,
        responseBody: response.data.toString(),
      );
    } on DioException catch (e) {
      throw SoundcloudException(
        'Request failed: ${e.message}',
        statusCode: e.response?.statusCode,
        responseBody: e.response?.data?.toString(),
      );
    }
  }

  /// GET ke URL absolut (untuk stream HLS m3u8) dengan client_id & track_authorization.
  Future<dynamic> getAbsolute(String url,
      {Map<String, dynamic>? queryParameters, String? trackAuthorization}) async {
    final clientId = await getClientId();
    final query = <String, dynamic>{
      'client_id': clientId,
      if (trackAuthorization != null && trackAuthorization.isNotEmpty)
        'track_authorization': trackAuthorization,
      ...?queryParameters,
    };

    try {
      final uri = Uri.parse(url).replace(queryParameters: query);
      final response = await _dio.getUri(
        uri,
        options: Options(headers: SoundcloudConstants.headers),
      );
      if (response.statusCode == 200) {
        return response.data;
      }
      throw SoundcloudException(
        'Request failed with status ${response.statusCode}',
        statusCode: response.statusCode,
        responseBody: response.data.toString(),
      );
    } on DioException catch (e) {
      throw SoundcloudException(
        'Request failed: ${e.message}',
        statusCode: e.response?.statusCode,
        responseBody: e.response?.data?.toString(),
      );
    }
  }

  /// Clear cache client_id (pakai saat error 401/403).
  void invalidateClientId() {
    _cachedClientId = null;
    _clientIdCachedAt = null;
  }

  void dispose() => _dio.close();
}