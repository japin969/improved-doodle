import '../models/deezer_track.dart';
import '../models/spotify_track_info.dart';
import 'spotify_detail.dart';
import 'spotify_web_search_item.dart';
import 'deezer_client.dart';
import 'itunes_client.dart';
import 'spotify_meta_constants.dart';
import 'spotify_oembed.dart';
import 'spotify_web_client.dart';

/// Facade metadata Spotify: search Deezer → iTunes, info track via oEmbed,
/// DAN web embed detail + desktop search metadata.
class SpotifyMetaApi {
  final DeezerClient _deezer;
  final ItunesClient _itunes;
  final SpotifyOembed _oembed;
  final SpotifyWebClient _webClient;

  SpotifyMetaApi({
    DeezerClient? deezer,
    ItunesClient? itunes,
    SpotifyOembed? oembed,
    SpotifyWebClient? webClient,
  })  : _deezer = deezer ?? DeezerClient(),
        _itunes = itunes ?? ItunesClient(),
        _oembed = oembed ?? SpotifyOembed(),
        _webClient = webClient ?? SpotifyWebClient();

  /// Search dengan fallback Deezer → iTunes. Jangan throw: kedua gagal
  /// berarti hasil kosong (valid).
  Future<List<DeezerTrack>> searchSpotify(
    String query, {
    int limit = SpotifyMetaConstants.defaultSearchLimit,
  }) async {
    final clean = query.trim();
    if (clean.isEmpty) return <DeezerTrack>[];

    final effectiveLimit = limit < 1
        ? 1
        : (limit > SpotifyMetaConstants.maxSearchLimit
            ? SpotifyMetaConstants.maxSearchLimit
            : limit);

    try {
      final deezerResults = await _deezer.search(clean, limit: effectiveLimit);
      if (deezerResults.isNotEmpty) return deezerResults;
    } catch (_) {
      // fallback ke iTunes
    }

    try {
      return await _itunes.search(clean, limit: effectiveLimit);
    } catch (_) {
      return <DeezerTrack>[];
    }
  }

  Future<SpotifyTrackInfo> getSpotifyTrackInfo(String urlOrId) =>
      _oembed.getTrackInfo(urlOrId);

  /// Detail embed Spotify (track/album/playlist/artist) via web scraping.
  /// Metadata only - previewUrl DILARANG diputar.
  Future<SpotifyDetail> getSpotifyDetail(String type, String urlOrId) async {
    return _webClient.getDetail(type, urlOrId);
  }

  /// Search desktop Spotify metadata (enrichment).
  /// Metadata only - previewUrl DILARANG diputar.
  Future<SpotifyWebSearchResult> searchSpotifyDesktop(String keyword,
      {int limit = 10, int offset = 0}) async {
    return _webClient.searchDesktop(keyword, limit: limit, offset: offset);
  }

  void dispose() {
    _deezer.dispose();
    _itunes.dispose();
    _oembed.dispose();
    _webClient.dispose();
  }
}