import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/audio_item.dart';
import '../data/models/playback_state.dart';
import '../data/models/yt_track.dart';
import '../data/models/yt_top_result.dart';
import '../data/models/unified_track.dart';
import '../data/ytmusic/ytmusic_api.dart';
import '../data/ytmusic/ytmusic_constants.dart';
import '../services/audio_channel.dart';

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
    );
  }
}

typedef SetQueueCallback = Future<void> Function(List<AudioItem> items,
    {String? userAgent});
typedef PlayCallback = Future<void> Function();
typedef PauseCallback = Future<void> Function();

/// Kontroler pemutaran dengan resolver playability untuk Mix/Playlist/Album/Artist.
///
/// Alur tap kartu:
///   1. videoId → playTrack(videoId) → setQueue([item]) → play.
///   2. tanpa videoId, ada playlistId/browseId → resolve playlist/album/artist →
///      ambil track pertama (dan ekstra untuk queue) → playTrack(first) →
///      setQueue([first, ...preload]) → play (bunyi pertama segera).
///   3. gagal resolve → error jelas + return false (tanpa crash).
///
/// Dependencies bisa di-inject untuk test (fake API/audio/stream).
class PlaybackController extends StateNotifier<PlaybackStateUI> {
  PlaybackController({
    YtMusicApi? api,
    SetQueueCallback? setQueue,
    PlayCallback? play,
    PauseCallback? pause,
    Stream<PlaybackState>? audioStream,
  })  : _api = api ?? YtMusicApi(),
        _setQueue = setQueue ?? AudioChannel.setQueue,
        _play = play ?? AudioChannel.play,
        _pause = pause ?? AudioChannel.pause,
        _audioStream = audioStream ?? AudioChannel.stateStream,
        super(const PlaybackStateUI());

  final YtMusicApi _api;
  final SetQueueCallback _setQueue;
  final PlayCallback _play;
  final PauseCallback _pause;
  final Stream<PlaybackState> _audioStream;

  /// Maksimal item di queue (track pertama + ekstra preload).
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

  String? _nonEmpty(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String _artistsOf(YtTrack track) {
    if (track.artists.isEmpty) return track.subtitle;
    return track.artists.map((a) => a.name).join(', ');
  }

  int _parseDurationMs(String? duration) {
    if (duration == null || duration.isEmpty) return 0;
    final parts = duration.split(':');
    if (parts.length == 3) {
      final h = int.tryParse(parts[0]) ?? 0;
      final m = int.tryParse(parts[1]) ?? 0;
      final s = int.tryParse(parts[2]) ?? 0;
      return ((h * 3600) + (m * 60) + s) * 1000;
    }
    if (parts.length == 2) {
      final m = int.tryParse(parts[0]) ?? 0;
      final s = int.tryParse(parts[1]) ?? 0;
      return (m * 60 + s) * 1000;
    }
    return 0;
  }

  void _startNow(AudioItem item) {
    state = state.copyWith(
      isPlaying: true,
      isBuffering: false,
      isResolving: false,
      currentTitle: item.title,
      currentArtist: item.artist,
      currentThumbnail: item.thumbnail,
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

  Future<AudioItem?> _resolveAudioItem({
    required String videoId,
    String? title,
    String? artist,
    String? thumbnail,
  }) async {
    try {
      final result = await _api.playTrack(videoId);
      if (!result.hasStream || result.streamUrl == null) return null;
      return AudioItem(
        url: result.streamUrl!,
        videoId: result.videoId,
        title: result.title ?? title ?? 'Unknown',
        artist: result.artist ?? artist ?? 'Unknown',
        thumbnail: result.banner ?? thumbnail,
        durationMs: _parseDurationMs(result.duration),
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<YtTrack>> _resolvePlayableTracks({
    String? playlistId,
    String? browseId,
    String? title,
    String? artist,
  }) async {
    final ids = <String>[];
    final playlist = _nonEmpty(playlistId);
    final browse = _nonEmpty(browseId);
    if (playlist != null) ids.add(playlist);
    if (browse != null && !ids.contains(browse)) ids.add(browse);

    final collected = <YtTrack>[];
    for (final id in ids) {
      try {
        if (id.startsWith('UC')) {
          // Artist: ambil section Top Songs bila ada, fallback semua section.
          final result = await _api.getArtist(id);
          final sections = result.sections;
          if (sections.isEmpty) continue;
          final top = sections.where((s) => _isTopSongsTitle(s.title)).toList();
          final chosen = top.isEmpty ? sections : top;
          collected.addAll(chosen.expand((s) => s.items));
        } else {
          // Playlist/Album/Mix (VL/MPREb_/PL/RD/OL atau playlistId).
          final result = await _api.getPlaylistOrAlbum(id);
          collected.addAll(result.tracks);
        }
      } catch (_) {
        // Lanjut ID berikutnya / fallback search.
      }
    }

    var playable = _dedupTracks(
      collected.where((t) => t.hasVideoId).toList(),
    );
    if (playable.isNotEmpty) return playable;

    // Fallback umum: pencarian lagu berdasarkan judul/artis.
    final queryTitle = _nonEmpty(title);
    if (queryTitle != null) {
      final query = artist != null && artist.trim().isNotEmpty
          ? '$queryTitle ${artist.trim()}'
          : queryTitle;
      try {
        final page = await _api.searchPage(query, filter: 'songs');
        final searchTracks = <YtTrack>[
          ...page.items,
          ...page.shelves.expand((shelf) => shelf.items),
        ];
        playable = _dedupTracks(
          searchTracks.where((t) => t.hasVideoId).toList(),
        );
        if (playable.isNotEmpty) return playable;
      } catch (_) {
        // Fallback gagal → kembalikan list kosong.
      }
    }
    return const <YtTrack>[];
  }

  bool _isTopSongsTitle(String title) {
    final t = title.toLowerCase();
    return t.contains('top songs') ||
        t.contains('lagu teratas') ||
        t.contains('teratas') ||
        t.contains('popular');
  }

  List<YtTrack> _dedupTracks(List<YtTrack> tracks) {
    final seen = <String>{};
    final result = <YtTrack>[];
    for (final track in tracks) {
      final key = track.videoId ??
          track.playlistId ??
          track.browseId ??
          '${track.title}|${track.subtitle}';
      if (key.isEmpty) continue;
      if (!seen.add(key)) continue;
      result.add(track);
    }
    return result;
  }

  Future<void> _preloadAndExtend(
    List<YtTrack> tracks, {
    required AudioItem firstItem,
  }) async {
    try {
      final extras = tracks.skip(1).take(_maxQueueTracks - 1).toList();
      if (extras.isEmpty) return;

      final futures = extras.map(
        (track) async {
          try {
            return await _resolveAudioItem(
              videoId: track.videoId!,
              title: track.title,
              artist: _artistsOf(track),
              thumbnail: track.banner,
            ).timeout(const Duration(seconds: 2));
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

  /// Putar berdasarkan item/ID.
  ///
  /// - [videoId] ada → playTrack langsung.
  /// - jika tidak, [playlistId]/[browseId] (Mix/Playlist/Album/Artist) di-resolve
  ///   ke track pertama; preload beberapa track untuk queue; bunyi pertama
  ///   segera. Gagal → error jelas + false.
  Future<bool> playFromTrackOrItem({
    String? videoId,
    String? playlistId,
    String? browseId,
    String? title,
    String? artist,
    String? thumbnail,
  }) async {
    state = state.copyWith(error: null, isBuffering: true, isResolving: true);
    _ensureAudioStream();

    try {
      final video = _nonEmpty(videoId);
      final playlist = _nonEmpty(playlistId);
      final browse = _nonEmpty(browseId);

      if (video != null) {
        final item = await _resolveAudioItem(
          videoId: video,
          title: title,
          artist: artist,
          thumbnail: thumbnail,
        );
        if (item == null) {
          _fail('Gagal memutar lagu (stream tidak tersedia)');
          return false;
        }
        await _setQueue(
          <AudioItem>[item],
          userAgent: YtMusicConstants.defaultUserAgent,
        );
        await _play();
        _startNow(item);
        _preloadFuture = null;
        return true;
      }

      final tracks = await _resolvePlayableTracks(
        playlistId: playlist,
        browseId: browse,
        title: title,
        artist: artist,
      );
      if (tracks.isEmpty) {
        _fail('Gagal memuat lagu dari mix/playlist ini');
        return false;
      }

      final first = tracks.first;
      final firstVideoId = first.videoId;
      if (firstVideoId == null) {
        _fail('Gagal memuat lagu dari mix/playlist ini');
        return false;
      }
      final firstItem = await _resolveAudioItem(
        videoId: firstVideoId,
        title: first.title,
        artist: _artistsOf(first),
        thumbnail: first.banner,
      );
      if (firstItem == null) {
        _fail('Gagal memuat lagu dari mix/playlist ini');
        return false;
      }

      // Bunyi pertama segera: queue 1 + play.
      await _setQueue(
        <AudioItem>[firstItem],
        userAgent: YtMusicConstants.defaultUserAgent,
      );
      await _play();
      _startNow(firstItem);

      // Preload ekstra (maks 5) lalu perpanjang queue best-effort.
      _preloadFuture = _preloadAndExtend(tracks, firstItem: firstItem);
      try {
        await _preloadFuture!.timeout(const Duration(seconds: 3));
      } catch (_) {
        // Bunyi pertama sudah jalan; queue ekstra boleh lebih lambat.
      }
      return true;
    } catch (e) {
      _fail('Gagal memutar lagu: $e');
      return false;
    }
  }

  /// Wrapper untuk YtTrack (Home shelf).
  Future<bool> playYtTrack(YtTrack track) {
    return playFromTrackOrItem(
      videoId: track.videoId,
      playlistId: track.playlistId,
      browseId: track.browseId,
      title: track.title,
      artist: _artistsOf(track),
      thumbnail: track.banner,
    );
  }

  /// Wrapper untuk UnifiedTrack (Search).
  Future<bool> playUnifiedTrack(UnifiedTrack track) {
    return playFromTrackOrItem(
      videoId: track.videoId,
      playlistId: track.playlistId,
      browseId: track.browseId,
      title: track.title,
      artist: track.artist,
      thumbnail: track.thumbnail,
    );
  }

  /// Wrapper untuk YtTopResult (Search top result).
  Future<bool> playTopResult(YtTopResult result) {
    return playFromTrackOrItem(
      videoId: result.videoId,
      browseId: result.browseId,
      title: result.title,
      artist: result.subtitle,
      thumbnail: result.banner,
    );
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

  /// Putar lagu tunggal (kompatibel Fase 9).
  Future<bool> playTrack({
    required String videoId,
    String? title,
    String? artist,
    String? thumbnail,
  }) {
    return playFromTrackOrItem(
      videoId: videoId,
      title: title,
      artist: artist,
      thumbnail: thumbnail,
    );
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
///
/// Catatan Riverpod 2.5: StateNotifierProvider mengembalikan state sebagai
/// value; `.notifier` untuk method.
final playbackStateProvider = Provider<PlaybackStateUI>((ref) {
  return ref.watch(playbackControllerProvider);
});
