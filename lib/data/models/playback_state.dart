/// Snapshot state playback dari native (AudioChannelBridge.buildStateMap).
/// Diterima dari EventChannel `jaylircy/audio_events` dan MethodChannel
/// `getState`.
class PlaybackState {
  final bool isPlaying;
  final bool isBuffering;
  final int positionMs;
  final int durationMs;
  final int currentIndex;
  final int queueLength;
  final int repeatMode; // 0=none, 1=one, 2=all
  final bool shuffleEnabled;
  final String? error;

  const PlaybackState({
    this.isPlaying = false,
    this.isBuffering = false,
    this.positionMs = 0,
    this.durationMs = 0,
    this.currentIndex = 0,
    this.queueLength = 0,
    this.repeatMode = 0,
    this.shuffleEnabled = false,
    this.error,
  });

  factory PlaybackState.fromMap(Map<dynamic, dynamic> map) {
    return PlaybackState(
      isPlaying: (map['isPlaying'] as bool?) ?? false,
      isBuffering: (map['isBuffering'] as bool?) ?? false,
      positionMs: (map['positionMs'] as num?)?.toInt() ?? 0,
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
      currentIndex: (map['currentIndex'] as num?)?.toInt() ?? 0,
      queueLength: (map['queueLength'] as num?)?.toInt() ?? 0,
      repeatMode: (map['repeatMode'] as num?)?.toInt() ?? 0,
      shuffleEnabled: (map['shuffleEnabled'] as bool?) ?? false,
      error: map['error'] as String?,
    );
  }

  PlaybackState copyWith({
    bool? isPlaying,
    bool? isBuffering,
    int? positionMs,
    int? durationMs,
    int? currentIndex,
    int? queueLength,
    int? repeatMode,
    bool? shuffleEnabled,
    String? error,
  }) {
    return PlaybackState(
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      currentIndex: currentIndex ?? this.currentIndex,
      queueLength: queueLength ?? this.queueLength,
      repeatMode: repeatMode ?? this.repeatMode,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      error: error ?? this.error,
    );
  }

  Map<String, dynamic> toMap() => <String, dynamic>{
        'isPlaying': isPlaying,
        'isBuffering': isBuffering,
        'positionMs': positionMs,
        'durationMs': durationMs,
        'currentIndex': currentIndex,
        'queueLength': queueLength,
        'repeatMode': repeatMode,
        'shuffleEnabled': shuffleEnabled,
        'error': error,
      };
}
