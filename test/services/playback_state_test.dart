import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/playback_state.dart';

void main() {
  group('PlaybackState.fromMap', () {
    test('maps a complete map to all fields', () {
      final state = PlaybackState.fromMap(<String, dynamic>{
        'isPlaying': true,
        'isBuffering': false,
        'positionMs': 12500,
        'durationMs': 252000,
        'currentIndex': 0,
        'queueLength': 1,
        'repeatMode': 0,
        'shuffleEnabled': false,
        'error': null,
      });

      expect(state.isPlaying, isTrue);
      expect(state.isBuffering, isFalse);
      expect(state.positionMs, 12500);
      expect(state.durationMs, 252000);
      expect(state.currentIndex, 0);
      expect(state.queueLength, 1);
      expect(state.repeatMode, 0);
      expect(state.shuffleEnabled, isFalse);
      expect(state.error, isNull);
    });

    test('returns defaults for an empty map', () {
      final state = PlaybackState.fromMap(<String, dynamic>{});

      expect(state.isPlaying, isFalse);
      expect(state.isBuffering, isFalse);
      expect(state.positionMs, 0);
      expect(state.durationMs, 0);
      expect(state.currentIndex, 0);
      expect(state.queueLength, 0);
      expect(state.repeatMode, 0);
      expect(state.shuffleEnabled, isFalse);
      expect(state.error, isNull);
    });

    test('handles num (double) values via toInt', () {
      final state = PlaybackState.fromMap(<String, dynamic>{
        'positionMs': 12500.9,
        'durationMs': 252000.0,
        'currentIndex': 1.0,
        'queueLength': 2.0,
        'repeatMode': 2.0,
      });

      expect(state.positionMs, 12500);
      expect(state.durationMs, 252000);
      expect(state.currentIndex, 1);
      expect(state.queueLength, 2);
      expect(state.repeatMode, 2);
    });

    test('maps a non-null error', () {
      final state = PlaybackState.fromMap(<String, dynamic>{
        'isPlaying': false,
        'error': 'Source error',
      });

      expect(state.error, 'Source error');
      expect(state.isPlaying, isFalse);
      expect(state.positionMs, 0);
    });

    test('all accessors run without throw', () {
      final state = const PlaybackState(
        isPlaying: true,
        isBuffering: true,
        positionMs: 1000,
        durationMs: 2000,
        currentIndex: 3,
        queueLength: 4,
        repeatMode: 1,
        shuffleEnabled: true,
        error: 'boom',
      );

      expect(state.isPlaying, isTrue);
      expect(state.isBuffering, isTrue);
      expect(state.positionMs, 1000);
      expect(state.durationMs, 2000);
      expect(state.currentIndex, 3);
      expect(state.queueLength, 4);
      expect(state.repeatMode, 1);
      expect(state.shuffleEnabled, isTrue);
      expect(state.error, 'boom');
    });
  });

  group('PlaybackState.copyWith', () {
    test('overrides only provided fields', () {
      const original = PlaybackState(positionMs: 1000, repeatMode: 0);
      final updated = original.copyWith(positionMs: 2000, isPlaying: true);

      expect(updated.positionMs, 2000);
      expect(updated.isPlaying, isTrue);
      expect(updated.repeatMode, 0); // unchanged
      expect(updated.durationMs, 0); // unchanged
    });
  });

  group('PlaybackState.toMap', () {
    test('round-trips through fromMap', () {
      const original = PlaybackState(
        isPlaying: true,
        positionMs: 5000,
        durationMs: 300000,
        currentIndex: 2,
        queueLength: 5,
        repeatMode: 2,
        shuffleEnabled: true,
      );

      final restored = PlaybackState.fromMap(original.toMap());

      expect(restored.isPlaying, original.isPlaying);
      expect(restored.positionMs, original.positionMs);
      expect(restored.durationMs, original.durationMs);
      expect(restored.currentIndex, original.currentIndex);
      expect(restored.queueLength, original.queueLength);
      expect(restored.repeatMode, original.repeatMode);
      expect(restored.shuffleEnabled, original.shuffleEnabled);
    });
  });
}
