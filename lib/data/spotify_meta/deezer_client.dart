import 'package:dio/dio.dart';

import '../models/deezer_track.dart';
import 'spotify_meta_constants.dart';
import 'spotify_meta_exception.dart';

/// Client search Deezer (metadata only; previewUrl tidak dipakai untuk play).
class DeezerClient {
  final Dio _dio;

  DeezerClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: SpotifyMetaConstants.deezerBaseUrl,
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
                sendTimeout: const Duration(seconds: 8),
                headers: <String, dynamic>{
                  'User-Agent': SpotifyMetaConstants.defaultUserAgent,
                },
              ),
            );

  void dispose() => _dio.close();

  Future<List<DeezerTrack>> search(String query, {int limit = 10}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/search',
        queryParameters: <String, dynamic>{'q': query, 'limit': limit},
      );
      final data = res.data;
      if (data == null) return <DeezerTrack>[];
      final items = (data['data'] as List?) ?? <dynamic>[];
      final tracks = <DeezerTrack>[];
      for (final raw in items) {
        if (raw is! Map) continue;
        final item = _asMap(raw);
        if (item == null) continue;
        final title = (item['title'] as String?) ?? 'Unknown Title';
        final artistMap = _asMap(item['artist']) ?? const <String, dynamic>{};
        final albumMap = _asMap(item['album']) ?? const <String, dynamic>{};
        final artist = (artistMap['name'] as String?) ?? 'Unknown Artist';
        final durationSeconds = (item['duration'] as num?)?.toInt() ?? 0;
        tracks.add(DeezerTrack(
          id: 'sp_${item['id']}',
          title: title,
          artist: artist,
          album: albumMap['title'] as String?,
          duration: SpotifyMetaConstants.formatDuration(durationSeconds),
          durationSeconds: durationSeconds,
          thumbnail: _thumbnail(albumMap, artistMap),
          previewUrl: item['preview'] as String?,
          spotifyUrl: _spotifySearchUrl(title, artist),
          source: 'deezer',
        ));
      }
      return tracks;
    } on DioException catch (e) {
      throw metaExceptionFromDio(e);
    } catch (e) {
      throw SpotifyMetaException(e.toString(), type: 'network');
    }
  }

  static String? _thumbnail(
    Map<String, dynamic> albumMap,
    Map<String, dynamic> artistMap,
  ) {
    for (final key in const <String>['cover_big', 'cover_medium', 'cover']) {
      final value = albumMap[key];
      if (value is String && value.isNotEmpty) return value;
    }
    final picture = artistMap['picture_medium'];
    return picture is String && picture.isNotEmpty ? picture : null;
  }

  static String _spotifySearchUrl(String title, String artist) =>
      'https://open.spotify.com/search/'
      '${Uri.encodeComponent('$title $artist')}';

  static Map<String, dynamic>? _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      final result = <String, dynamic>{};
      value.forEach((key, mapValue) => result[key.toString()] = mapValue);
      return result;
    }
    return null;
  }
}
