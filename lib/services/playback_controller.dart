import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/audio_item.dart';
import '../data/models/playback_state.dart';
import '../data/ytmusic/ytmusic_api.dart';
import '../data/ytmusic/ytmusic_constants.dart';
import '../services/audio_channel.dart';

/// Status pemutaran yang diekspos ke UI (minimal, tanpa MiniPlayer/FullPlayer).
class PlaybackStateUI {
  final bool isPlaying;
  final bool isBuffering;
  final int positionMs;
  final int durationMs;
  final String? currentTitle;
  final String? currentArtist;
  final String? currentThumbnail;
  final String? error;

  const PlaybackStateUI({
    this.isPlaying = false,
    this.isBuffering = false,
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
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      currentTitle: currentTitle ?? this.currentTitle,
      currentArtist: currentArtist ?? this.currentArtist,
      currentThumbnail: currentThumbnail ?? this.currentThumbnail,
      error: error ?? this.error,
    );
  }
}

/// Kontroler pemutaran minimal (Fase 9).
///
/// Alur tap lagu:
///   1. YtMusicApi().playTrack(videoId) → streamUrl + metadata.
///   2. AudioChannel.setQueue([AudioItem...]).
///   3. AudioChannel.play().
///   4. Subscribe AudioChannel.stateStream untuk isPlaying/error (bar tipis).
///
/// MiniPlayer/FullPlayer penuh tetap Fase 10; di sini hanya indikator toast/bar
/// tipis yang cukup.
class PlaybackController extends StateNotifier<PlaybackStateUI> {
  bool _streamSubscribed = false;

  PlaybackController() : super(const PlaybackStateUI());

  void _ensureAudioStream() {
    if (_streamSubscribed) return;
    _streamSubscribed = true;
    // Subscribe sekali ke stream state native; dispose saat controller dibuang.
    AudioChannel.stateStream.listen((PlaybackState s) {
      state = state.copyWith(
        isPlaying: s.isPlaying,
        isBuffering: s.isBuffering,
        positionMs: s.positionMs,
        durationMs: s.durationMs,
        error: s.error,
      );
    }, onError: (Object e) {
      state = state.copyWith(error: e.toString());
    });
  }

  /// Putar lagu: fetch stream via playTrack → setQueue → play.
  /// Return true jika berhasil memutar, false jika gagal (streamUrl null).
  Future<bool> playTrack({
    required String videoId,
    String? title,
    String? artist,
    String? thumbnail,
  }) async {
    state = state.copyWith(error: null, isBuffering: true);
    _ensureAudioStream();

    try {
      final api = YtMusicApi();
      final result = await api.playTrack(videoId);

      if (!result.hasStream || result.streamUrl == null) {
        state = state.copyWith(
          isBuffering: false,
          error: 'Gagal memutar lagu (stream tidak tersedia)',
        );
        return false;
      }

      final item = AudioItem(
        url: result.streamUrl!,
        videoId: result.videoId,
        title: result.title ?? title ?? 'Unknown',
        artist: result.artist ?? artist ?? 'Unknown',
        thumbnail: result.banner ?? thumbnail,
        durationMs: _parseDurationMs(result.duration),
      );

      await AudioChannel.setQueue(<AudioItem>[item],
          userAgent: YtMusicConstants.defaultUserAgent);
      await AudioChannel.play();

      state = state.copyWith(
        isPlaying: true,
        isBuffering: false,
        currentTitle: item.title,
        currentArtist: item.artist,
        currentThumbnail: item.thumbnail,
        error: null,
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        isBuffering: false,
        error: 'Gagal memutar lagu: $e',
      );
      return false;
    }
  }

  /// Hentikan pemutaran (kosongkan queue + state).
  Future<void> stop() async {
    try {
      await AudioChannel.pause();
    } catch (_) {}
    state = const PlaybackStateUI();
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
}

/// Provider playback controller (single instance seumur aplikasi).
final playbackControllerProvider =
    StateNotifierProvider<PlaybackController, PlaybackStateUI>((ref) {
  return PlaybackController();
});

/// Provider convenience: state pemutaran saat ini.
///
/// Catatan Riverpod 2.5: StateNotifierProvider mengembalikan state sebagai
/// value; `.notifier` untuk method. Karena itu watch langsung mengembalikan
/// PlaybackStateUI (bukan StateNotifier).
final playbackStateProvider = Provider<PlaybackStateUI>((ref) {
  return ref.watch(playbackControllerProvider);
});
