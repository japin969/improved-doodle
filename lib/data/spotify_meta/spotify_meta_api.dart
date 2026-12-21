import '../models/deezer_track.dart';
import '../models/spotify_track_info.dart';
import 'deezer_client.dart';
import 'itunes_client.dart';
import 'spotify_meta_constants.dart';
import 'spotify_oembed.dart';

/// Facade metadata Spotify: search Deezer → iTunes, dan info track via oEmbed.
class SpotifyMetaApi {
  final DeezerClient _deezer;
  final ItunesClient _itunes;
  final SpotifyOembed _oembed;

  SpotifyMetaApi({
    DeezerClient? deezer,
    ItunesClient? itunes,
    SpotifyOembed? oembed,
  })  : _deezer = deezer ?? DeezerClient(),
        _itunes = itunes ?? ItunesClient(),
        _oembed = oembed ?? SpotifyOembed();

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
}
