import '../admusify/admusify_search_result.dart';
import '../models/deezer_track.dart';
import '../soundcloud/soundcloud_track.dart';
import '../models/yt_search_page.dart';
import '../models/yt_track.dart';
import '../models/unified_search_page.dart';
import '../models/unified_search_shelf.dart';
import '../models/unified_track.dart';
import '../spotify_meta/spotify_meta_api.dart';
import '../ytmusic/ytmusic_api.dart';
import '../admusify/admusify_api.dart';
import '../soundcloud/soundcloud_api.dart';
import 'fuzzy_match.dart';

/// Repository search terpadu: YTMusic primary + Deezer enrichment + ADMUSIFY + SoundCloud, dedup by videoId/sourceId. Continuation hanya YTMusic (tanpa enrichment).
class SearchRepository {
  final YtMusicApi _ytMusic;
  final SpotifyMetaApi _spotifyMeta;
  final AdmusifyApi _admusifyApi;
  final SoundcloudApi _soundcloudApi;

  SearchRepository({
    YtMusicApi? ytMusic,
    SpotifyMetaApi? spotifyMeta,
    AdmusifyApi? admusifyApi,
    SoundcloudApi? soundcloudApi,
  })  : _ytMusic = ytMusic ?? YtMusicApi(),
        _spotifyMeta = spotifyMeta ?? SpotifyMetaApi(),
        _admusifyApi = admusifyApi ?? AdmusifyApi(),
        _soundcloudApi = soundcloudApi ?? SoundcloudApi();

  /// Search terpadu.
  /// - continuation != null: hanya YTMusic (Deezer/ADMUSIFY/SoundCloud tidak dipanggil, hasil tidak di-enrich).
  /// - enrich == false: skip enrichment (page 1 juga tanpa enrichment).
  /// - Graceful: kalau sumber enrichment gagal, hasil YTMusic tetap keluar.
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

    // Parallel fetch with graceful error handling
    YtSearchPage ytPage;
    try {
      ytPage = await _ytMusic.searchPage(query, filter: filter);
    } catch (e) {
      rethrow; // YTMusic gagal → propagate
    }

    // Enrichment sources (graceful - return empty on error)
    List<DeezerTrack> deezerTracks;
    try {
      deezerTracks = await _spotifyMeta.searchSpotify(query, limit: 20);
    } catch (_) {
      deezerTracks = <DeezerTrack>[];
    }

    List<AdmusifySong> admusifySongs;
    try {
      final searchResult = await _admusifyApi.search(query);
      admusifySongs = searchResult.songs;
    } catch (_) {
      admusifySongs = <AdmusifySong>[];
    }

    List<SoundcloudTrack> soundcloudTracks;
    try {
      final scResult = await _soundcloudApi.searchTracks(query, limit: 20);
      soundcloudTracks = scResult.tracks;
    } catch (_) {
      soundcloudTracks = <SoundcloudTrack>[];
    }

    return _enrichPage(ytPage, deezerTracks, admusifySongs, soundcloudTracks);
  }

  UnifiedSearchPage _convertWithoutEnrichment(YtSearchPage page) {
    final items = _dedupByKey(
      page.items.map(UnifiedTrack.fromYtTrack).toList(),
    );
    final shelves = page.shelves
        .map(
          (shelf) => UnifiedSearchShelf(
            category: shelf.category,
            items: _dedupByKey(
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
    List<AdmusifySong> admusifySongs,
    List<SoundcloudTrack> soundcloudTracks,
  ) {
    final items = _dedupByKey(
      page.items.map((yt) => _enrichTrack(yt, deezerTracks, admusifySongs, soundcloudTracks)).toList(),
    );
    final shelves = page.shelves
        .map(
          (shelf) => UnifiedSearchShelf(
            category: shelf.category,
            items: _dedupByKey(
              shelf.items.map((yt) => _enrichTrack(yt, deezerTracks, admusifySongs, soundcloudTracks)).toList(),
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

  UnifiedTrack _enrichTrack(YtTrack yt, List<DeezerTrack> deezerCandidates, List<AdmusifySong> admusifySongs, List<SoundcloudTrack> soundcloudTracks) {
    // 1. Try Deezer fuzzy match first
    final deezerMatch = FuzzyMatch.findBestDeezerMatch(yt, deezerCandidates);
    if (deezerMatch != null) {
      return UnifiedTrack.fromYtTrack(yt).enrichedWith(deezerMatch);
    }

    // 2. Try ADMUSIFY match by title/artist
    final admusifyMatch = _findAdmusifyMatch(yt, admusifySongs);
    if (admusifyMatch != null) {
      return UnifiedTrack(
        videoId: yt.videoId,
        browseId: yt.browseId,
        playlistId: yt.playlistId,
        title: admusifyMatch.title,
        artist: admusifyMatch.artist,
        album: admusifyMatch.album,
        duration: admusifyMatch.duration != null && admusifyMatch.duration! > 0
            ? '${admusifyMatch.duration! ~/ 60}:${(admusifyMatch.duration! % 60).toString().padLeft(2, '0')}'
            : yt.extra,
        durationSeconds: admusifyMatch.duration,
        thumbnail: admusifyMatch.cover ?? yt.banner ?? (yt.thumbnails.isNotEmpty ? yt.thumbnails.last.url : null),
        ytThumbnails: yt.thumbnails,
        enriched: true,
        deezerId: null,
        spotifyUrl: null,
        color: yt.color,
        source: 'admusify',
        sourceId: admusifyMatch.id,
        sourceUrl: null,
        previewUrl: admusifyMatch.preview,
        genre: null,
      );
    }

    // 3. Try SoundCloud match by title/artist
    final scMatch = _findSoundcloudMatch(yt, soundcloudTracks);
    if (scMatch != null) {
      return UnifiedTrack(
        videoId: yt.videoId,
        browseId: yt.browseId,
        playlistId: yt.playlistId,
        title: scMatch.title,
        artist: scMatch.username,
        album: null,
        duration: scMatch.durationSeconds > 0
            ? '${scMatch.durationSeconds ~/ 60}:${(scMatch.durationSeconds % 60).toString().padLeft(2, '0')}'
            : yt.extra,
        durationSeconds: scMatch.durationSeconds,
        thumbnail: scMatch.hdArtworkUrl ?? yt.banner ?? (yt.thumbnails.isNotEmpty ? yt.thumbnails.last.url : null),
        ytThumbnails: yt.thumbnails,
        enriched: true,
        deezerId: null,
        spotifyUrl: null,
        color: yt.color,
        source: 'soundcloud',
        sourceId: scMatch.id.toString(),
        sourceUrl: scMatch.permalinkUrl,
        previewUrl: null,
        genre: scMatch.genre,
      );
    }

    return UnifiedTrack.fromYtTrack(yt);
  }

  AdmusifySong? _findAdmusifyMatch(YtTrack yt, List<AdmusifySong> songs) {
    if (songs.isEmpty) return null;
    final queryTitle = yt.title.toLowerCase().trim();
    final queryArtist = yt.subtitle.toLowerCase().trim();
    for (final song in songs) {
      final songTitle = song.title.toLowerCase().trim();
      final songArtist = song.artist.toLowerCase().trim();
      if (songTitle == queryTitle && songArtist == queryArtist) {
        return song;
      }
    }
    return null;
  }

  SoundcloudTrack? _findSoundcloudMatch(YtTrack yt, List<SoundcloudTrack> tracks) {
    if (tracks.isEmpty) return null;
    final queryTitle = yt.title.toLowerCase().trim();
    final queryArtist = yt.subtitle.toLowerCase().trim();
    for (final track in tracks) {
      final trackTitle = track.title.toLowerCase().trim();
      final trackArtist = track.username.toLowerCase().trim();
      if (trackTitle == queryTitle && trackArtist == queryArtist) {
        return track;
      }
    }
    return null;
  }

  List<UnifiedTrack> _dedupByKey(List<UnifiedTrack> tracks) {
    final seen = <String>{};
    final result = <UnifiedTrack>[];
    for (final track in tracks) {
      final key = track.videoId ??
          (track.sourceId != null && track.source != null ? '${track.source}:${track.sourceId}' : null) ??
          '${track.title}|${track.artist}';
      if (key.isEmpty || seen.contains(key)) continue;
      seen.add(key);
      result.add(track);
    }
    return result;
  }
}