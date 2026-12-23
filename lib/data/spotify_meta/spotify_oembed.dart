import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/spotify_track_info.dart';
import 'spotify_meta_constants.dart';
import 'spotify_meta_exception.dart';

/// Client oEmbed + embed HTML scrape Spotify.
class SpotifyOembed {
  final Dio _dio;

  SpotifyOembed({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: SpotifyMetaConstants.spotifyBaseUrl,
                connectTimeout: const Duration(seconds: 8),
                receiveTimeout: const Duration(seconds: 8),
                sendTimeout: const Duration(seconds: 8),
                headers: <String, dynamic>{
                  'User-Agent': SpotifyMetaConstants.defaultUserAgent,
                },
              ),
            );

  void dispose() => _dio.close();

  static final RegExp _rawId = RegExp(r'^[a-zA-Z0-9]{22}$');
  static final RegExp _urlId =
      RegExp(r'track/([a-zA-Z0-9]{22})', caseSensitive: false);
  static final RegExp _spotifyTrack =
      RegExp(r'spotify\.com/track/', caseSensitive: false);
  static final RegExp _nextData = RegExp(
    r'<script id="__NEXT_DATA__" type="application/json">(.*?)</script>',
    dotAll: true,
  );

  static String? extractTrackId(String input) {
    final value = input.trim();
    if (_rawId.hasMatch(value)) return value;
    return _urlId.firstMatch(value)?.group(1);
  }

  static bool isSpotifyUrl(String input) =>
      _spotifyTrack.hasMatch(input) || _rawId.hasMatch(input);

  Future<SpotifyTrackInfo> getTrackInfo(String urlOrId) async {
    final trackId = extractTrackId(urlOrId);
    if (trackId == null) {
      throw const SpotifyMetaException(
        'Invalid Spotify URL or ID',
        type: 'invalidInput',
      );
    }
    final trackUrl = 'https://open.spotify.com/track/$trackId';

    String? oembedTitle;
    String? oembedThumb;
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/oembed',
        queryParameters: <String, dynamic>{'url': trackUrl},
      );
      final data = res.data;
      if (data != null) {
        oembedTitle = data['title'] as String?;
        oembedThumb = data['thumbnail_url'] as String?;
      }
    } catch (_) {
      // lanjut ke embed
    }

    String? embedName;
    String? embedArtists;
    int? embedDurationMs;
    try {
      final res = await _dio.get(
        '/embed/track/$trackId',
        options: Options(responseType: ResponseType.plain),
      );
      final html = res.data is String ? res.data as String : '';
      final match = _nextData.firstMatch(html);
      if (match != null) {
        final decoded = jsonDecode(match.group(1)!);
        final entity = _deepMap(decoded, const [
          'props',
          'pageProps',
          'state',
          'data',
          'entity',
        ]);
        if (entity != null) {
          embedName = entity['name'] as String?;
          final artists = entity['artists'];
          if (artists is List) {
            final names = <String>[];
            for (final raw in artists) {
              final name = _asMap(raw)?['name'] as String?;
              if (name != null && name.isNotEmpty) names.add(name);
            }
            embedArtists = names.isEmpty ? null : names.join(', ');
          }
          embedDurationMs = (entity['duration'] as num?)?.toInt();
        }
      }
    } catch (_) {
      // fallback ke oEmbed / minimal
    }

    final title = embedName ?? oembedTitle ?? 'Spotify Audio';
    final artist = embedArtists ?? 'Unknown Artist';
    final durationMs = embedDurationMs ?? 0;
    return SpotifyTrackInfo(
      id: trackId,
      title: title,
      artist: artist,
      duration: SpotifyMetaConstants.formatDurationMs(durationMs),
      durationMs: durationMs,
      thumbnail: oembedThumb,
      spotifyUrl: trackUrl,
    );
  }

  static Map<String, dynamic>? _deepMap(
    dynamic root,
    List<String> path,
  ) {
    dynamic current = root;
    for (final key in path) {
      if (current is Map) {
        current = current[key];
      } else {
        return null;
      }
    }
    return _asMap(current);
  }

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
