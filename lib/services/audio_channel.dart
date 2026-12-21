import 'package:flutter/services.dart';

import '../data/models/audio_item.dart';
import '../data/models/playback_state.dart';

/// Bridge native ↔ Dart untuk audio (Media3).
///
/// - MethodChannel `jaylircy/audio_methods`: perintah Dart → Kotlin
///   (initialize/setQueue/play/pause/seekTo/next/previous/setRepeatMode/
///   setShuffle/getState).
/// - EventChannel `jaylircy/audio_events`: event Kotlin → Dart (state snapshot
///   + tick 500ms saat playing). Single-subscription stream.
class AudioChannel {
  static const MethodChannel _method = MethodChannel('jaylircy/audio_methods');
  static const EventChannel _events = EventChannel('jaylircy/audio_events');

  /// Wajib dipanggil sekali sebelum method lain (bind MediaController ke AudioService).
  static Future<void> initialize() async {
    await _method.invokeMethod<void>('initialize');
  }

  static Future<void> setQueue(List<AudioItem> items,
      {String? userAgent}) async {
    await _method.invokeMethod<void>('setQueue', <String, dynamic>{
      'items': items.map((AudioItem e) => e.toMap()).toList(),
      'userAgent': userAgent,
    });
  }

  static Future<void> play() async => _method.invokeMethod<void>('play');

  static Future<void> pause() async => _method.invokeMethod<void>('pause');

  static Future<void> seekTo(int ms) async =>
      _method.invokeMethod<void>('seekTo', <String, dynamic>{'ms': ms});

  static Future<void> next() async => _method.invokeMethod<void>('next');

  static Future<void> previous() async =>
      _method.invokeMethod<void>('previous');

  static Future<void> setRepeatMode(int mode) async => _method
      .invokeMethod<void>('setRepeatMode', <String, dynamic>{'mode': mode});

  static Future<void> setShuffle(bool enabled) async => _method
      .invokeMethod<void>('setShuffle', <String, dynamic>{'enabled': enabled});

  /// Snapshot state saat ini (tanpa subscribe stream).
  static Future<PlaybackState> getState() async {
    final map = await _method.invokeMethod<Map<dynamic, dynamic>>('getState');
    return PlaybackState.fromMap(map ?? <dynamic, dynamic>{});
  }

  /// Stream live state dari native (EventChannel). Single-subscription.
  static Stream<PlaybackState> get stateStream => _events
      .receiveBroadcastStream()
      .map((dynamic e) => PlaybackState.fromMap(e as Map<dynamic, dynamic>));
}
