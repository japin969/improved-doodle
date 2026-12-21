// ignore_for_file: avoid_print

import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/yt_audio_format.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';

// Live network tests: di-skip default via dart_test.yaml (atau
// --exclude-tags live di CI). Jalankan manual:
//   flutter test --tags live

void main() {
  final api = YtMusicApi();

  group('YtMusicApi play live', () {
    test(
      'playTrack fJ9rUzIMcZQ returns stream and metadata',
      () async {
        final result = await api
            .playTrack('fJ9rUzIMcZQ')
            .timeout(const Duration(seconds: 45));
        expect(result.videoId, 'fJ9rUzIMcZQ');
        expect(result.title, isNotNull);
        expect(result.title!.isEmpty, isFalse);
        expect(result.hasStream, isTrue);
        expect(result.streamUrl!.startsWith('http'), isTrue);
        expect(result.audioFormats, isNotEmpty);

        final m4a = result.audioFormats
            .where(
              (YtAudioFormat format) => format.isM4a,
            )
            .toList()
          ..sort((a, b) => (b.bitrate ?? 0).compareTo(a.bitrate ?? 0));
        if (m4a.isNotEmpty) {
          expect(result.streamUrl, m4a.first.url);
        }

        final stream = result.streamUrl!;
        print('LIVE play fJ9rUzIMcZQ: title=${result.title} '
            'artist=${result.artist} duration=${result.duration}');
        print(
            'LIVE stream=${stream.substring(0, stream.length > 100 ? 100 : stream.length)}...');
        print('LIVE formats=${result.audioFormats.length} '
            '(m4a=${result.audioFormats.where((f) => f.isM4a).length}, '
            'webm=${result.audioFormats.where((f) => f.isWebm).length}) '
            'queue=${result.queue.length} '
            'lyrics=${result.lyrics != null} '
            'related=${result.related.length}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 45)),
    );

    test(
      'playTrack fJ9rUzIMcZQ queue has at least 5 tracks',
      () async {
        final result = await api
            .playTrack('fJ9rUzIMcZQ')
            .timeout(const Duration(seconds: 45));
        expect(result.queue.length, greaterThanOrEqualTo(5));
        for (final track in result.queue.take(3)) {
          print('LIVE queue: ${track.title} - ${track.subtitle}');
        }
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 45)),
    );

    test(
      'playTrack dQw4w9WgXcQ has stream',
      () async {
        final result = await api
            .playTrack('dQw4w9WgXcQ')
            .timeout(const Duration(seconds: 45));
        expect(result.hasStream, isTrue);
        print('LIVE play dQw4w9WgXcQ: title=${result.title} '
            'lyricsSynced=${result.lyrics?.synced} '
            'related=${result.related.length}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 45)),
    );
  });
}
