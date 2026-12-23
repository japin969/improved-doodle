import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'spotify_detail.dart';
import 'spotify_meta_constants.dart';
import 'spotify_meta_exception.dart';
import 'spotify_web_search_item.dart';

/// Client untuk Spotify Web API (embed detail + desktop search metadata).
class SpotifyWebClient {
  SpotifyWebClient({Dio? dio})
      : _dio = dio ?? _createDio();

  final Dio _dio;
  String? _cachedAccessToken;
  DateTime? _tokenCachedAt;
  static const Duration _tokenTtl = Duration(minutes: 30);

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        headers: SpotifyMetaConstants.webHeaders,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        validateStatus: (status) => status != null && status < 500,
      ),
    );
  }

  /// Scrape access token dari embed page (cache 30 menit).
  Future<String> _getAccessToken() async {
    if (_cachedAccessToken != null &&
        _tokenCachedAt != null &&
        DateTime.now().difference(_tokenCachedAt!) < _tokenTtl) {
      return _cachedAccessToken!;
    }

    // GET embed page untuk ambil token
    const embedUrl = 'https://open.spotify.com/embed/track/11dFghVXANMlKmJXsNCbNl';
    final response = await _dio.get(
      embedUrl,
      options: Options(responseType: ResponseType.plain),
    );
    final html = response.data as String;

    // Parse __NEXT_DATA__ script
    final scriptRegex = RegExp(
        r'<script id="__NEXT_DATA__" type="application/json">([\s\S]*?)</script>');
    final match = scriptRegex.firstMatch(html);
    if (match == null) {
      throw const SpotifyMetaException('Failed to find __NEXT_DATA__ in embed page');
    }

    final jsonStr = match.group(1)!;
    final data = _parseJson(jsonStr) as Map<String, dynamic>;

    final token = _deep(data, const ['props', 'pageProps', 'state', 'settings', 'session', 'accessToken']) as String?;
    if (token == null || token.isEmpty) {
      throw const SpotifyMetaException('Failed to extract accessToken from embed page');
    }

    _cachedAccessToken = token;
    _tokenCachedAt = DateTime.now();
    return token;
  }

  /// Detail embed (track/album/playlist/artist): GET /embed/{type}/{id} -> parse __NEXT_DATA__
  Future<SpotifyDetail> getDetail(String type, String urlOrId) async {
    final id = extractId(urlOrId);
    final url = 'https://open.spotify.com/embed/$type/$id';

    final response = await _dio.get(
      url,
      options: Options(responseType: ResponseType.plain),
    );
    final html = response.data as String;

    final scriptRegex = RegExp(
        r'<script id="__NEXT_DATA__" type="application/json">([\s\S]*?)</script>');
    final match = scriptRegex.firstMatch(html);
    if (match == null) {
      throw const SpotifyMetaException('Failed to find __NEXT_DATA__ in embed page');
    }

    final jsonStr = match.group(1)!;
    final data = _parseJson(jsonStr) as Map<String, dynamic>;
    final entity = _deep(data, const ['props', 'pageProps', 'state', 'data', 'entity']) as Map<String, dynamic>?;

    if (entity == null) {
      throw const SpotifyMetaException('Entity not found in embed response');
    }

    return SpotifyDetail.fromJson(entity, type: type, id: id);
  }

  /// Search desktop metadata: POST /pathfinder/v2/query dengan accessToken.
  Future<SpotifyWebSearchResult> searchDesktop(String keyword,
      {int limit = 10, int offset = 0}) async {
    final token = await _getAccessToken();

    final body = <String, dynamic>{
      'variables': <String, dynamic>{
        'searchTerm': keyword,
        'offset': offset,
        'limit': limit,
        'numberOfTopResults': 5,
        'includeAudiobooks': false,
        'includeArtistHasConcertsField': false,
        'includePreReleases': false,
      },
      'operationName': 'searchDesktop',
      'extensions': <String, dynamic>{
        'persistedQuery': <String, dynamic>{
          'version': 1,
          'sha256Hash': 'eef7cc54888d91bdd6802623477873caa3948ae173a0c34fd86827b267e94c03',
        },
      },
    };

    final response = await _dio.post(
      'https://api-partner.spotify.com/pathfinder/v2/query',
      data: body,
      options: Options(
        headers: <String, String>{
          'authorization': 'Bearer $token',
          'app-platform': 'WebPlayer',
          'content-type': 'application/json',
          ...SpotifyMetaConstants.webHeaders,
        },
        validateStatus: (status) => status != null && (status < 500 || status == 429),
      ),
    );

    // Handle 429 retry
    if (response.statusCode == 429) {
      final retryAfter = response.headers.value('retry-after');
      final delaySec = int.tryParse(retryAfter ?? '5') ?? 5;
      if (delaySec <= 10) {
        await Future<void>.delayed(Duration(seconds: delaySec));
        return searchDesktop(keyword, limit: limit, offset: offset);
      }
    }

    if (response.statusCode != 200) {
      throw SpotifyMetaException('Search failed with status ${response.statusCode}');
    }

    final data = response.data as Map<String, dynamic>;
    final searchV2 = _deep(data, const ['data', 'searchV2']) as Map<String, dynamic>?;

    if (searchV2 == null) {
      return SpotifyWebSearchResult.empty();
    }

    return SpotifyWebSearchResult.fromJson(searchV2);
  }

  void dispose() => _dio.close();

  static String extractId(String urlOrId) {
    // Coba regex untuk tipe+id
    final typeIdRegex = RegExp(r'(track|album|playlist|artist)[/:]([A-Za-z0-9]+)');
    final match = typeIdRegex.firstMatch(urlOrId);
    if (match != null) return match.group(2)!;

    // Coba raw 22-char ID
    if (RegExp(r'^[A-Za-z0-9]{22}$').hasMatch(urlOrId)) return urlOrId;

    return urlOrId;
  }

  static dynamic _parseJson(String jsonStr) {
    return jsonDecode(jsonStr);
  }

  static dynamic _deep(dynamic root, List<String> path) {
    dynamic current = root;
    for (final key in path) {
      if (current is Map) {
        current = current[key];
      } else if (current is List) {
        final index = int.tryParse(key);
        current = index == null || index < 0 || index >= current.length ? null : current[index];
      } else {
        return null;
      }
    }
    return current;
  }
}