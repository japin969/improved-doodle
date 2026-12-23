import 'package:flutter/foundation.dart';

import 'package:jaylircy/data/admusify/admusify_api.dart';
import 'package:jaylircy/data/models/audio_item.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/data/ytmusic/youtube_explode_scraper.dart';
import 'package:jaylircy/data/soundcloud/soundcloud_api.dart';

/// Hasil resolusi playback multi-source.
class ResolvedPlayback {
  final List<AudioItem> items;
  final String source; // 'ytmusic' | 'admusify_full' | 'soundcloud_hls' | 'search_ytmusic' | 'search_admusify_full' | 'search_soundcloud_hls'
  final String currentTitle;
  final String currentArtist;
  final String? thumbnail;

  const ResolvedPlayback({
    required this.items,
    required this.source,
    required this.currentTitle,
    required this.currentArtist,
    this.thumbnail,
  });
}

/// Exception untuk error playback.
class PlaybackException implements Exception {
  final String message;
  const PlaybackException(this.message);
  @override
  String toString() => 'PlaybackException: $message';
}

/// Resolver multi-source untuk playback full track.
/// Guard keras: preview 30 detik (Deezer/iTunes/Spotify/ADMUSIFY preview) TIDAK BOLEH diputar.
class MultiSourcePlaybackResolver {
  MultiSourcePlaybackResolver({
    YtMusicApi? ytMusicApi,
    AdmusifyApi? admusifyApi,
    SoundcloudApi? soundcloudApi,
    YoutubeExplodeScraper? scraper,
  })  : _ytMusicApi = ytMusicApi ?? YtMusicApi(),
        _admusifyApi = admusifyApi ?? AdmusifyApi(),
        _soundcloudApi = soundcloudApi ?? SoundcloudApi(),
        _scraper = scraper ?? YoutubeExplodeScraper();

  final YtMusicApi _ytMusicApi;
  final AdmusifyApi _admusifyApi;
  final SoundcloudApi _soundcloudApi;
  final YoutubeExplodeScraper _scraper;

  /// Resolve playback dari YtTrack (Home/Search item).
  Future<ResolvedPlayback> resolveFromTrack(YtTrack track) async {
    if (kDebugMode) {
      debugPrint('[resolver] resolveFromTrack source=${track.source} '
          'videoId=${track.videoId} sourceId=${track.sourceId} '
          'title="${track.title}"');
    }
    // 1. YTMusic videoId
    if (track.hasVideoId) {
      final result = await _tryYtMusicPlay(track.videoId!, track.title, track.subtitle, track.banner);
      if (result != null) {
        if (kDebugMode) debugPrint('[resolver] OK via ytmusic videoId=$result.source');
        return result;
      }
    }

    // 2. ADMUSIFY source
    if (track.source == 'admusify' && track.sourceId != null) {
      final result = await _tryAdmusifyStream(track);
      if (result != null) {
        if (kDebugMode) debugPrint('[resolver] OK via admusify_full');
        return result;
      }
      if (kDebugMode) debugPrint('[resolver] ADMUSIFY stream not playable (full!=true/empty) -> skip, no preview');
    }

    // 3. SoundCloud source
    if (track.source == 'soundcloud') {
      final result = await _trySoundcloudStream(track);
      if (result != null) {
        if (kDebugMode) debugPrint('[resolver] OK via soundcloud_hls');
        return result;
      }
      if (kDebugMode) debugPrint('[resolver] soundcloud HLS failed -> skip');
    }

    // 4. Playlist/Browse ID (Mix/Album/Artist) - resolve to first track
    if (track.playlistId != null || track.browseId != null) {
      final result = await _resolvePlaylistOrBrowse(track);
      if (result != null) {
        if (kDebugMode) debugPrint('[resolver] OK via playlist/browse -> ${result.source}');
        return result;
      }
    }

    // 5. Fallback chain: playByQuery
    if (kDebugMode) debugPrint('[resolver] all direct sources failed -> playByQuery "${track.title}"');
    return _playByQuery(track.title, track.subtitle);
  }

  /// Bersihkan judul dari suffix non-musik: (Official Video), (Lyrics), (Audio), [MV], dll.
  static String _cleanTitle(String title) {
    var t = title;
    final suffixes = <RegExp>[
      RegExp(r'\s*\(Official Video\)\s*$', caseSensitive: false),
      RegExp(r'\s*\(Official Audio\)\s*$', caseSensitive: false),
      RegExp(r'\s*\(Lyrics?\)\s*$', caseSensitive: false),
      RegExp(r'\s*\(Audio\)\s*$', caseSensitive: false),
      RegExp(r'\s*\[MV\]\s*$', caseSensitive: false),
      RegExp(r'\s*\[Official Music Video\]\s*$', caseSensitive: false),
    ];
    bool changed = true;
    while (changed) {
      changed = false;
      for (final re in suffixes) {
        final newT = t.replaceFirst(re, '').trim();
        if (newT != t) {
          t = newT;
          changed = true;
        }
      }
    }
    return t;
  }

  /// Fallback chain: YTMusic search → ADMUSIFY search → SoundCloud search.
  Future<ResolvedPlayback> _playByQuery(String title, String? artist) async {
    final cleaned = _cleanTitle(title);
    final query = '$cleaned ${artist ?? ''}'.trim();
    if (kDebugMode) debugPrint('[resolver] playByQuery query="$query"');

    // a. YTMusic search
    try {
      final page = await _ytMusicApi.searchPage(query, filter: 'songs');
      final candidates = <YtTrack>[
        ...page.items,
        ...page.shelves.expand((s) => s.items),
      ].where((t) => t.hasVideoId).toList();

      for (final candidate in candidates) {
        final result = await _tryYtMusicPlay(
          candidate.videoId!,
          candidate.title,
          candidate.subtitle,
          candidate.banner,
        );
        if (result != null) {
          if (kDebugMode) debugPrint('[resolver] OK via search_ytmusic videoId=${candidate.videoId}');
          return ResolvedPlayback(
            items: result.items,
            source: 'search_ytmusic',
            currentTitle: result.currentTitle,
            currentArtist: result.currentArtist,
            thumbnail: result.thumbnail,
          );
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[resolver] YTMusic search failed: $e');
    }

    // b. ADMUSIFY search (hanya play jika full == true && urls tidak kosong)
    try {
      final searchResult = await _admusifyApi.search(query);
      if (searchResult.songs.isNotEmpty) {
        final song = searchResult.songs.first;
        final stream = await _admusifyApi.stream(
          id: song.id,
          title: song.title,
          artist: song.artist,
          duration: song.duration,
          preview: song.preview,
        );
        if (stream.isPlayable && stream.audio != null) {
          if (kDebugMode) debugPrint('[resolver] OK via search_admusify_full songId=${song.id}');
          return ResolvedPlayback(
            items: [AudioItem(
              url: stream.audio!,
              videoId: song.id,
              title: stream.resolvedTitle ?? song.title,
              artist: stream.resolvedArtist ?? song.artist,
              thumbnail: song.cover,
              durationMs: (stream.duration ?? song.duration ?? 0) * 1000,
            )],
            source: 'search_admusify_full',
            currentTitle: stream.resolvedTitle ?? song.title,
            currentArtist: stream.resolvedArtist ?? song.artist,
            thumbnail: song.cover,
          );
        }
        if (kDebugMode) debugPrint('[resolver] ADMUSIFY stream full!=true/empty -> skip preview');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[resolver] ADMUSIFY search/stream failed: $e');
    }

    // c. SoundCloud search (HLS)
    try {
      final scResult = await _soundcloudApi.searchTracks(query, limit: 5);
      if (scResult.tracks.isNotEmpty) {
        final track = scResult.tracks.first;
        final stream = await _soundcloudApi.streamTrack(track.permalinkUrl);
        if (kDebugMode) debugPrint('[resolver] OK via search_soundcloud_hls trackId=${track.id}');
        return ResolvedPlayback(
          items: [AudioItem(
            url: stream.streamUrl,
            videoId: track.id.toString(),
            title: stream.title,
            artist: stream.artist,
            thumbnail: track.hdArtworkUrl,
            durationMs: stream.durationSeconds * 1000,
          )],
          source: 'search_soundcloud_hls',
          currentTitle: stream.title,
          currentArtist: stream.artist,
          thumbnail: track.hdArtworkUrl,
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[resolver] SoundCloud search/stream failed: $e');
    }

    if (kDebugMode) debugPrint('[resolver] ALL SOURCES FAILED for "$cleaned"');
    throw const PlaybackException('Semua sumber gagal memutar lagu ini');
  }

  /// Coba play via YTMusic (youtube_explode + Innertube fallback internal di ytMusicApi.playTrack).
  Future<ResolvedPlayback?> _tryYtMusicPlay(
    String videoId,
    String title,
    String artist,
    String? thumbnail,
  ) async {
    try {
      final result = await _ytMusicApi.playTrack(videoId, scraper: _scraper);
      if (!result.hasStream || result.streamUrl == null) {
        if (kDebugMode) debugPrint('[resolver] yt playTrack no stream for $videoId');
        return null;
      }

      if (kDebugMode) debugPrint('[resolver] yt playTrack OK source=${result.successfulSource} streamUrl=${result.streamUrl!.substring(0, result.streamUrl!.length > 80 ? 80 : result.streamUrl!.length)}');
      return ResolvedPlayback(
        items: [AudioItem(
          url: result.streamUrl!,
          videoId: result.videoId,
          title: result.title ?? title,
          artist: result.artist ?? artist,
          thumbnail: result.banner ?? thumbnail,
          durationMs: _parseDurationMs(result.duration),
        )],
        source: 'ytmusic',
        currentTitle: result.title ?? title,
        currentArtist: result.artist ?? artist,
        thumbnail: result.banner ?? thumbnail,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[resolver] yt playTrack failed for $videoId: $e');
      return null;
    }
  }

  /// Coba stream ADMUSIFY (hanya jika full == true && urls tidak kosong).
  Future<ResolvedPlayback?> _tryAdmusifyStream(YtTrack track) async {
    try {
      final durationSec = _parseDurationSec(track.durationText) ?? _parseDurationSec(track.extra);
      final stream = await _admusifyApi.stream(
        id: track.sourceId!,
        title: track.title,
        artist: track.subtitle,
        duration: durationSec,
        preview: track.previewUrl,
      );

      if (kDebugMode) debugPrint('[resolver] admusify stream full=${stream.full} urls=${stream.urls.length} audio=${stream.audio != null}');

      // GUARD KERAS: hanya play jika full == true && urls tidak kosong
      if (!stream.isPlayable || stream.audio == null) {
        if (kDebugMode) debugPrint('[resolver] admusify NOT playable (full!=true/empty) -> no preview');
        return null; // JANGAN putar preview, lanjut fallback
      }

      if (kDebugMode) debugPrint('[resolver] admusify OK full=true');
      return ResolvedPlayback(
        items: [AudioItem(
          url: stream.audio!,
          videoId: track.sourceId!,
          title: stream.resolvedTitle ?? track.title,
          artist: stream.resolvedArtist ?? track.subtitle,
          thumbnail: track.banner,
          durationMs: (stream.duration ?? durationSec ?? 0) * 1000,
        )],
        source: 'admusify_full',
        currentTitle: stream.resolvedTitle ?? track.title,
        currentArtist: stream.resolvedArtist ?? track.subtitle,
        thumbnail: track.banner,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[resolver] admusify stream failed: $e');
      return null;
    }
  }

  /// Coba stream SoundCloud HLS.
  Future<ResolvedPlayback?> _trySoundcloudStream(YtTrack track) async {
    try {
      final permalink = track.sourceUrl ?? track.sourceId;
      if (permalink == null || permalink.isEmpty) {
        if (kDebugMode) debugPrint('[resolver] soundcloud no permalink/sourceId');
        return null;
      }

      final stream = await _soundcloudApi.streamTrack(permalink);
      if (kDebugMode) debugPrint('[resolver] soundcloud HLS OK m3u8=${stream.streamUrl.substring(0, stream.streamUrl.length > 80 ? 80 : stream.streamUrl.length)}');
      return ResolvedPlayback(
        items: [AudioItem(
          url: stream.streamUrl,
          videoId: track.sourceId!,
          title: stream.title,
          artist: stream.artist,
          thumbnail: track.banner,
          durationMs: stream.durationSeconds * 1000,
        )],
        source: 'soundcloud_hls',
        currentTitle: stream.title,
        currentArtist: stream.artist,
        thumbnail: track.banner,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('[resolver] soundcloud HLS failed: $e');
      return null;
    }
  }

  /// Resolve playlist/browse ID ke track pertama yang playable.
  Future<ResolvedPlayback?> _resolvePlaylistOrBrowse(YtTrack track) async {
    try {
      final ids = <String>[];
      if (track.playlistId != null) ids.add(track.playlistId!);
      if (track.browseId != null && !ids.contains(track.browseId!)) ids.add(track.browseId!);

      for (final id in ids) {
        List<YtTrack> tracks = <YtTrack>[];
        try {
          if (id.startsWith('UC')) {
            // Artist: ambil Top Songs
            final artistResult = await _ytMusicApi.getArtist(id);
            final topSections = artistResult.sections
                .where((s) => _isTopSongsTitle(s.title))
                .toList();
            final chosen = topSections.isEmpty ? artistResult.sections : topSections;
            tracks.addAll(chosen.expand((s) => s.items));
          } else {
            // Playlist/Album/Mix
            final albumResult = await _ytMusicApi.getPlaylistOrAlbum(id);
            tracks.addAll(albumResult.tracks);
          }
        } catch (_) {
          continue;
        }

        // Filter playable (has videoId)
        final playable = tracks.where((t) => t.hasVideoId).toList();
        if (playable.isEmpty) continue;

        // Dedupe
        final seen = <String>{};
        final unique = <YtTrack>[];
        for (final t in playable) {
          if (seen.add(t.videoId!)) unique.add(t);
        }
        if (unique.isEmpty) continue;

        // Play track pertama
        final first = unique.first;
        final result = await _tryYtMusicPlay(first.videoId!, first.title, first.subtitle, first.banner);
        if (result != null) {
          return ResolvedPlayback(
            items: result.items,
            source: 'ytmusic_playlist',
            currentTitle: result.currentTitle,
            currentArtist: result.currentArtist,
            thumbnail: result.thumbnail,
          );
        }
      }
    } catch (_) {
      // Fallback ke search
    }
    return null;
  }

  bool _isTopSongsTitle(String title) {
    final t = title.toLowerCase();
    return t.contains('top songs') || t.contains('lagu teratas') || t.contains('teratas') || t.contains('popular');
  }

  int _parseDurationMs(String? duration) {
    if (duration == null || duration.isEmpty) return 0;
    final parts = duration.split(':');
    if (parts.length == 2) {
      final m = int.tryParse(parts[0]) ?? 0;
      final s = int.tryParse(parts[1]) ?? 0;
      return (m * 60 + s) * 1000;
    }
    if (parts.length == 3) {
      final h = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts[1]) ?? 0;
      final s = int.tryParse(parts[2]) ?? 0;
      return ((h * 3600) + (m * 60) + s) * 1000;
    }
    return 0;
  }

  int? _parseDurationSec(String? duration) {
    final ms = _parseDurationMs(duration);
    return ms > 0 ? (ms / 1000).round() : null;
  }

  void dispose() {
    _admusifyApi.dispose();
    _soundcloudApi.dispose();
    _scraper.dispose();
  }
}