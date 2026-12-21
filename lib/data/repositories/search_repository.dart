import '../models/deezer_track.dart';
import '../models/yt_search_page.dart';
import '../models/yt_track.dart';
import '../models/unified_search_page.dart';
import '../models/unified_search_shelf.dart';
import '../models/unified_track.dart';
import '../spotify_meta/spotify_meta_api.dart';
import '../ytmusic/ytmusic_api.dart';
import 'fuzzy_match.dart';

/// Repository search terpadu: YTMusic primary + Deezer enrichment, dedup by
/// videoId. Continuation hanya YTMusic (tanpa enrichment).
class SearchRepository {
  final YtMusicApi _ytMusic;
  final SpotifyMetaApi _spotifyMeta;

  SearchRepository({
    YtMusicApi? ytMusic,
    SpotifyMetaApi? spotifyMeta,
  })  : _ytMusic = ytMusic ?? YtMusicApi(),
        _spotifyMeta = spotifyMeta ?? SpotifyMetaApi();

  /// Search terpadu.
  /// - continuation != null: hanya YTMusic (Deezer tidak dipanggil, hasil
  ///   tidak di-enrich).
  /// - enrich == false: skip Deezer (page 1 juga tanpa enrichment).
  /// - Graceful: kalau Deezer gagal, hasil YTMusic tetap keluar (un-enriched).
  /// - YTMusic gagal → exception propagate ke caller.
  Future<UnifiedSearchPage> search(
    String query, {
    String filter = 'all',
    String? continuation,
    bool enrich = true,
  }) async {
    if (continuation != null) {
      final ytPage = await _ytMusic.searchPage(
        query,
        filter: filter,
        continuation: continuation,
      );
      return _convertWithoutEnrichment(ytPage);
    }

    if (!enrich) {
      final ytPage = await _ytMusic.searchPage(query, filter: filter);
      return _convertWithoutEnrichment(ytPage);
    }

    final results = await Future.wait<Object?>([
      _ytMusic.searchPage(query, filter: filter),
      _spotifyMeta.searchSpotify(query, limit: 20).catchError(
            (Object error) => <DeezerTrack>[],
          ),
    ]);
    final ytPage = results[0] as YtSearchPage;
    final deezerTracks = (results[1] as List<DeezerTrack>?) ?? <DeezerTrack>[];
    return _enrichPage(ytPage, deezerTracks);
  }

  UnifiedSearchPage _convertWithoutEnrichment(YtSearchPage page) {
    final items = _dedupByVideoId(
      page.items.map(UnifiedTrack.fromYtTrack).toList(),
    );
    final shelves = page.shelves
        .map(
          (shelf) => UnifiedSearchShelf(
            category: shelf.category,
            items: _dedupByVideoId(
              shelf.items.map(UnifiedTrack.fromYtTrack).toList(),
            ),
          ),
        )
        .toList();
    return UnifiedSearchPage(
      query: page.query,
      filter: page.filter,
      topResult: page.topResult,
      shelves: shelves,
      items: items,
      nextContinuation: page.nextContinuation,
      totalResults: page.totalResults,
    );
  }

  UnifiedSearchPage _enrichPage(
    YtSearchPage page,
    List<DeezerTrack> deezerTracks,
  ) {
    final items = _dedupByVideoId(
      page.items.map((yt) => _enrichTrack(yt, deezerTracks)).toList(),
    );
    final shelves = page.shelves
        .map(
          (shelf) => UnifiedSearchShelf(
            category: shelf.category,
            items: _dedupByVideoId(
              shelf.items.map((yt) => _enrichTrack(yt, deezerTracks)).toList(),
            ),
          ),
        )
        .toList();

    var enrichedCount = 0;
    for (final track in items) {
      if (track.enriched) enrichedCount++;
    }
    for (final shelf in shelves) {
      for (final track in shelf.items) {
        if (track.enriched) enrichedCount++;
      }
    }

    return UnifiedSearchPage(
      query: page.query,
      filter: page.filter,
      topResult: page.topResult,
      shelves: shelves,
      items: items,
      nextContinuation: page.nextContinuation,
      totalResults: page.totalResults,
      enrichedCount: enrichedCount,
      deezerCandidateCount: deezerTracks.length,
    );
  }

  UnifiedTrack _enrichTrack(YtTrack yt, List<DeezerTrack> candidates) {
    final match = FuzzyMatch.findBestDeezerMatch(yt, candidates);
    if (match == null) return UnifiedTrack.fromYtTrack(yt);
    return UnifiedTrack.fromYtTrack(yt).enrichedWith(match);
  }

  List<UnifiedTrack> _dedupByVideoId(List<UnifiedTrack> tracks) {
    final seen = <String>{};
    final result = <UnifiedTrack>[];
    for (final track in tracks) {
      final id = track.videoId;
      if (id == null || id.isEmpty) {
        result.add(track); // track tanpa videoId tetap masuk
        continue;
      }
      if (seen.add(id)) result.add(track);
    }
    return result;
  }
}
