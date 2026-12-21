import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/audio_item.dart';

void main() {
  group('AudioItem.toMap', () {
    test('includes all keys with correct values', () {
      final item = const AudioItem(
        url: 'https://cdn.example.com/stream.mp3',
        videoId: 'abc123',
        title: 'Hati-Hati',
        artist: 'Tulus',
        thumbnail: 'https://cdn.example.com/art.jpg',
        durationMs: 252000,
      );

      final map = item.toMap();

      expect(map['url'], 'https://cdn.example.com/stream.mp3');
      expect(map['videoId'], 'abc123');
      expect(map['title'], 'Hati-Hati');
      expect(map['artist'], 'Tulus');
      expect(map['thumbnail'], 'https://cdn.example.com/art.jpg');
      expect(map['durationMs'], 252000);
      expect(
          map.keys,
          containsAll(<String>[
            'url',
            'videoId',
            'title',
            'artist',
            'thumbnail',
            'durationMs',
          ]));
    });

    test('includes optional keys with null when not provided', () {
      final item = const AudioItem(
        url: 'https://cdn.example.com/stream.mp3',
        videoId: 'abc123',
        title: 'T',
        artist: 'A',
      );

      final map = item.toMap();

      expect(map.containsKey('thumbnail'), isTrue);
      expect(map['thumbnail'], isNull);
      expect(map['durationMs'], 0);
    });
  });
}
