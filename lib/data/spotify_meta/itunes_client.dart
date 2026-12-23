import 'package:dio/dio.dart';

import '../models/deezer_track.dart';
import 'spotify_meta_constants.dart';
import 'spotify_meta_exception.dart';

/// Client search iTunes (fallback; metadata only).
class ItunesClient {
  final Dio _dio;

  ItunesClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: SpotifyMetaConstants.itunesBaseUrl,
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
        queryParameters: <String, dynamic>{
          'term': query,
          'entity': 'song',
          'limit': limit,
        },
      );
      final data = res.data;
      if (data == null) return <DeezerTrack>[];
      final items = (data['results'] as List?) ?? <dynamic>[];
      final tracks = <DeezerTrack>[];
      for (final raw in items) {
        if (raw is! Map) continue;
        final item = _asMap(raw);
        if (item == null) continue;
        final title = (item['trackName'] as String?) ?? 'Unknown Title';
        final artist = (item['artistName'] as String?) ?? 'Unknown Artist';
        final durationMillis = (item['trackTimeMillis'] as num?)?.toInt() ?? 0;
        final durationSeconds = durationMillis ~/ 1000;
        final artwork100 = item['artworkUrl100'] as String? ?? '';
        final releaseDate = item['releaseDate'] is String
            ? (item['releaseDate'] as String).split('T').first
            : null;
        tracks.add(DeezerTrack(
          id: 'sp_${item['trackId']}',
          title: title,
          artist: artist,
          album: item['collectionName'] as String?,
          duration: SpotifyMetaConstants.formatDuration(durationSeconds),
          durationSeconds: durationSeconds,
          thumbnail: artwork100.isNotEmpty
              ? artwork100.replaceAll('100x100bb', '600x600bb')
              : null,
          previewUrl: item['previewUrl'] as String?,
          spotifyUrl: _spotifySearchUrl(title, artist),
          source: 'itunes',
          releaseDate: releaseDate,
        ));
      }
      return tracks;
    } on DioException catch (e) {
      throw metaExceptionFromDio(e);
    } catch (e) {
      throw SpotifyMetaException(e.toString(), type: 'network');
    }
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
