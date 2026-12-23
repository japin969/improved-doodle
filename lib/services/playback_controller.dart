import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/audio_item.dart';
import '../data/models/playback_state.dart';
import '../data/models/yt_track.dart';
import '../data/models/yt_top_result.dart';
import '../data/models/unified_track.dart';
import '../data/ytmusic/ytmusic_constants.dart';
import '../services/audio_channel.dart';
import '../services/multi_source_playback_resolver.dart';

/// Status pemutaran yang diekspos ke UI.
class PlaybackStateUI {
  final bool isPlaying;
  final bool isBuffering;
  final bool isResolving;
  final int positionMs;
  final int durationMs;
  final String? currentTitle;
  final String? currentArtist;
  final String? currentThumbnail;
  final String? error;
  final String? currentSource; // source dari resolver

  const PlaybackStateUI({
    this.isPlaying = false,
    this.isBuffering = false,
    this.isResolving = false,
    this.positionMs = 0,
    this.durationMs = 0,
    this.currentTitle,
    this.currentArtist,
    this.currentThumbnail,
    this.error,
    this.currentSource,
  });

  PlaybackStateUI copyWith({
    bool? isPlaying,
    bool? isBuffering,
    bool? isResolving,
    int? positionMs,
    int? durationMs,
    String? currentTitle,
    String? currentArtist,
    String? currentThumbnail,
    String? error,
    String? currentSource,
  }) {
    return PlaybackStateUI(
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      isResolving: isResolving ?? this.isResolving,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      currentTitle: currentTitle ?? this.currentTitle,
      currentArtist: currentArtist ?? this.currentArtist,
      currentThumbnail: currentThumbnail ?? this.currentThumbnail,
      error: error ?? this.error,
      currentSource: currentSource ?? this.currentSource,
    );
  }
}

typedef SetQueueCallback = Future<void> Function(List<AudioItem> items,
    {String? userAgent});
typedef PlayCallback = Future<void> Function();
typedef PauseCallback = Future<void> Function();

/// Kontroler pemutaran dengan resolver multi-source (YTMusic/ADMUSIFY/SoundCloud).
///
/// Alur tap kartu:
///   1. videoId (YTMusic) → resolver → playTrack → setQueue → play.
///   2. source == 'admusify' → resolver → stream full track (full==true) → play.
///   3. source == 'soundcloud' → resolver → HLS m3u8 stream → play.
///   4. playlistId/browseId → resolver → resolve playlist/artist → first track → play.
///   5. Fallback chain: YTMusic search → ADMUSIFY search (full) → SoundCloud search (HLS).
///
/// PREVIEW GUARD: previewUrl/preview/audioPreview/preview_url dari Deezer/iTunes/Spotify/ADMUSIFY
/// TIDAK BOLEH PERNAH diputar. Hanya disimpan sebagai metadata.
class PlaybackController extends StateNotifier<PlaybackStateUI> {
  PlaybackController({
    MultiSourcePlaybackResolver? resolver,
    SetQueueCallback? setQueue,
    PlayCallback? play,
    PauseCallback? pause,
    Stream<PlaybackState>? audioStream,
  })  : _resolver = resolver ?? MultiSourcePlaybackResolver(),
        _setQueue = setQueue ?? AudioChannel.setQueue,
        _play = play ?? AudioChannel.play,
        _pause = pause ?? AudioChannel.pause,
        _audioStream = audioStream ?? AudioChannel.stateStream,
        super(const PlaybackStateUI());

  final MultiSourcePlaybackResolver _resolver;
  final SetQueueCallback _setQueue;
  final PlayCallback _play;
  final PauseCallback _pause;
  final Stream<PlaybackState> _audioStream;

  static const int _maxQueueTracks = 6;

  bool _streamSubscribed = false;
  Future<void>? _preloadFuture;

  /// Future preload queue (untuk test/observasi). Null kalau hanya 1 track.
  Future<void>? get preloadFuture => _preloadFuture;

  void _ensureAudioStream() {
    if (_streamSubscribed) return;
    _streamSubscribed = true;
    _audioStream.listen(
      (PlaybackState s) {
        state = state.copyWith(
          isPlaying: s.isPlaying,
          isBuffering: s.isBuffering,
          positionMs: s.positionMs,
          durationMs: s.durationMs,
          error: s.error,
        );
      },
      onError: (Object e) {
        state = state.copyWith(error: e.toString());
      },
    );
  }

  void _startNow(AudioItem item, String source) {
    state = state.copyWith(
      isPlaying: true,
      isBuffering: false,
      isResolving: false,
      currentTitle: item.title,
      currentArtist: item.artist,
      currentThumbnail: item.thumbnail,
      currentSource: source,
      error: null,
    );
  }

  void _fail(String message) {
    state = state.copyWith(
      isBuffering: false,
      isResolving: false,
      error: message,
    );
  }

  Future<void> _preloadAndExtend(
    List<YtTrack> tracks, {
    required AudioItem firstItem,
    required String source,
  }) async {
    try {
      final extras = tracks.skip(1).take(_maxQueueTracks - 1).toList();
      if (extras.isEmpty) return;

      final futures = extras.map(
        (track) async {
          try {
            return await _resolver.resolveFromTrack(track)
                .then((r) => r.items.first)
                .timeout(const Duration(seconds: 2));
          } catch (_) {
            return null;
          }
        },
      ).toList();
      final results = await Future.wait<AudioItem?>(futures).timeout(
        const Duration(seconds: 3),
        onTimeout: () => <AudioItem?>[],
      );

      final resolved = <AudioItem>[firstItem];
      for (final item in results) {
        if (item == null) continue;
        if (resolved.any((e) => e.videoId == item.videoId)) continue;
        resolved.add(item);
      }
      if (resolved.length <= 1) return;

      await _setQueue(
        resolved,
        userAgent: YtMusicConstants.defaultUserAgent,
      );
      await _play();
    } catch (_) {
      // Queue track pertama tetap aktif; ekstensi best-effort.
    }
  }

  /// Putar berdasarkan YtTrack (Home/Search item) via MultiSourceResolver.
  Future<bool> playFromTrack(YtTrack track) async {
    state = state.copyWith(error: null, isBuffering: true, isResolving: true);
    _ensureAudioStream();

    try {
      final resolved = await _resolver.resolveFromTrack(track);

      // Play track pertama segera
      final firstItem = resolved.items.first;
      await _setQueue(
        <AudioItem>[firstItem],
        userAgent: YtMusicConstants.defaultUserAgent,
      );
      await _play();
      _startNow(firstItem, resolved.source);

      // Preload ekstra (maks 5) lalu perpanjang queue best-effort
      _preloadFuture = _preloadAndExtend(
        [YtTrack(
          videoId: firstItem.videoId,
          title: firstItem.title,
          subtitle: firstItem.artist,
          banner: firstItem.thumbnail,
        ), ...tracksFromResolved(resolved)],
        firstItem: firstItem,
        source: resolved.source,
      );
      try {
        await _preloadFuture!.timeout(const Duration(seconds: 3));
      } catch (_) {
        // Bunyi pertama sudah jalan; queue ekstra boleh lebih lambat.
      }
      return true;
    } on PlaybackException catch (e) {
      _fail(e.message);
      return false;
    } catch (e) {
      _fail('Gagal memutar lagu: $e');
      return false;
    }
  }

  /// Helper: extract tracks from resolved untuk preload (simplified).
  List<YtTrack> tracksFromResolved(ResolvedPlayback resolved) {
    // Return empty for now - preload uses resolver again per track
    return <YtTrack>[];
  }

  /// Wrapper untuk YtTrack (Home shelf).
  Future<bool> playYtTrack(YtTrack track) {
    return playFromTrack(track);
  }

  /// Wrapper untuk UnifiedTrack (Search).
  /// Preservasi source/sourceId/sourceUrl/previewUrl/genre agar resolver
  /// memakai stream native (admusify_full/soundcloud_hls) bila ada, bukan
  /// cuma videoId YTMusic. Preview URL hanya metadata, tidak diputar.
  Future<bool> playUnifiedTrack(UnifiedTrack track) {
    return playFromTrack(YtTrack(
      videoId: track.videoId,
      browseId: track.browseId,
      playlistId: track.playlistId,
      title: track.title,
      subtitle: track.artist,
      banner: track.thumbnail,
      extra: track.duration,
      color: track.color,
      source: track.source,
      sourceId: track.sourceId,
      sourceUrl: track.sourceUrl,
      albumName: track.album,
      year: null,
      previewUrl: track.previewUrl,
      genre: track.genre,
    ));
  }

  /// Wrapper untuk YtTopResult (Search top result). YtTopResult is YTMusic-only
  /// (videoId/browseId), jadi source='ytmusic' + sourceId=videoId.
  Future<bool> playTopResult(YtTopResult result) {
    return playFromTrack(YtTrack(
      videoId: result.videoId,
      browseId: result.browseId,
      title: result.title,
      subtitle: result.subtitle,
      banner: result.banner,
      source: 'ytmusic',
      sourceId: result.videoId,
    ));
  }

  /// Putar lagu tunggal via videoId (kompatibel Fase 9).
  Future<bool> playTrack({
    required String videoId,
    String? title,
    String? artist,
    String? thumbnail,
  }) {
    return playFromTrack(YtTrack(
      videoId: videoId,
      title: title ?? '',
      subtitle: artist ?? '',
      banner: thumbnail,
      source: 'ytmusic',
      sourceId: videoId,
    ));
  }

  /// Play/pause toggle untuk mini bar.
  Future<void> togglePlayback() async {
    try {
      if (state.isPlaying) {
        await _pause();
        state = state.copyWith(isPlaying: false, isBuffering: false);
      } else {
        await _play();
        state = state.copyWith(isPlaying: true, isBuffering: false);
      }
    } catch (e) {
      state = state.copyWith(error: 'Gagal mengatur putar: $e');
    }
  }

  /// Hentikan pemutaran (kosongkan queue + state).
  Future<void> stop() async {
    try {
      await _pause();
    } catch (_) {}
    state = const PlaybackStateUI();
  }
}

/// Provider playback controller (single instance seumur aplikasi).
final playbackControllerProvider =
    StateNotifierProvider<PlaybackController, PlaybackStateUI>((ref) {
  return PlaybackController();
});

/// Provider convenience: state pemutaran saat ini.
final playbackStateProvider = Provider<PlaybackStateUI>((ref) {
  return ref.watch(playbackControllerProvider);
});