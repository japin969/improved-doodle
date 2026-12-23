import 'soundcloud_client.dart';
import 'soundcloud_exception.dart';
import 'soundcloud_track.dart';
import 'soundcloud_stream_result.dart';

/// API high-level untuk SoundCloud: search, resolve, stream HLS, charts.
class SoundcloudApi {
  SoundcloudApi({SoundcloudClient? client}) : _client = client ?? SoundcloudClient();

  final SoundcloudClient _client;

  /// Search tracks: GET /search/tracks?q=<keyword>&limit=20&client_id=...
  Future<SoundcloudSearchResult> searchTracks(String query,
      {int limit = 20}) async {
    final data = await _client.apiGet('/search/tracks',
        queryParameters: {'q': query, 'limit': limit});
    return SoundcloudSearchResult.fromJson(data as Map<String, dynamic>);
  }

  /// Resolve URL: GET /resolve?url=<permalink_url>&client_id=...
  Future<dynamic> resolveUrl(String url) async {
    return _client.apiGet('/resolve', queryParameters: {'url': url});
  }

  /// Stream HLS full track:
  /// 1. Resolve track dari permalink_url atau ID
  /// 2. Ambil media.transcodings, filter protocol == 'hls'
  /// 3. Pilih preset == 'aac_160k' jika ada, else first usable
  /// 4. GET transcoding.url dengan client_id + track_authorization -> m3u8
  Future<SoundcloudStreamResult> streamTrack(String permalinkOrId) async {
    // Resolve track jika bukan full URL
    String trackUrl;
    if (permalinkOrId.startsWith('http')) {
      trackUrl = permalinkOrId;
    } else {
      trackUrl = 'https://soundcloud.com/$permalinkOrId';
    }

    final resolved = await resolveUrl(trackUrl);
    final resolvedMap = resolved as Map<String, dynamic>? ?? {};

    // Pastikan ini track (bukan user/playlist)
    if (resolvedMap['kind'] != 'track') {
      throw const SoundcloudException('URL does not resolve to a track');
    }

    final track = SoundcloudTrack.fromJson(resolvedMap);
    final media = resolvedMap['media'] as Map<String, dynamic>? ?? {};
    final transcodings = (media['transcodings'] as List<dynamic>? ?? <dynamic>[])
        .map((e) => SoundcloudTranscoding.fromJson(e as Map<String, dynamic>))
        .toList();

    // Filter HLS
    final hlsTranscodings = transcodings
        .where((t) => t.protocol.toLowerCase() == 'hls')
        .toList();

    if (hlsTranscodings.isEmpty) {
      throw const SoundcloudException('No HLS transcoding available for this track');
    }

    // Pilih aac_160k jika ada, else first
    final chosen = hlsTranscodings.firstWhere(
      (t) => t.preset == 'aac_160k',
      orElse: () => hlsTranscodings.first,
    );

    // GET m3u8 URL dengan track_authorization
    final trackAuthorization = resolvedMap['track_authorization'] as String? ?? '';
    final m3u8Response = await _client.getAbsolute(
      chosen.url,
      trackAuthorization: trackAuthorization,
    );

    final m3u8Data = m3u8Response as Map<String, dynamic>? ?? {};
    final streamUrl = m3u8Data['url'] as String? ?? '';

    if (streamUrl.isEmpty) {
      throw const SoundcloudException('HLS stream URL is empty');
    }

    return SoundcloudStreamResult.fromJson(
      m3u8Data,
      title: track.title,
      artist: track.username,
      durationSeconds: track.durationSeconds,
      trackUrl: track.permalinkUrl,
    );
  }

  /// Charts trending: GET /charts?kind=trending&genre=soundcloud:genres:all-music&limit=10&client_id=...
  Future<List<SoundcloudTrack>> chartsTrending({int limit = 10}) async {
    try {
      final data = await _client.apiGet('/charts', queryParameters: {
        'kind': 'trending',
        'genre': 'soundcloud:genres:all-music',
        'limit': limit,
      });

      final collection = (data as Map<String, dynamic>)['collection']
          as List<dynamic>? ??
          <dynamic>[];

      return collection
          .map((e) {
            final item = e as Map<String, dynamic>;
            final track = item['track'] as Map<String, dynamic>? ?? {};
            return SoundcloudTrack.fromJson(track);
          })
          .toList();
    } catch (e) {
      // Charts opsional - return empty list instead of throwing
      return <SoundcloudTrack>[];
    }
  }

  void dispose() => _client.dispose();
}