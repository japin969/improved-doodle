// ignore_for_file: avoid_print

import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';

// Live network tests: di-skip default via dart_test.yaml (atau
// --exclude-tags live di CI). Jalankan manual:
//   flutter test --tags live

void main() {
  final api = YtMusicApi();

  group('YtMusicApi album/artist/lyrics live', () {
    test(
      'getArtist Tulus returns header and sections',
      () async {
        final result = await api
            .getArtist('UCrXRY_7SVVmc6TykwhRGUNQ')
            .timeout(const Duration(seconds: 30));
        expect(result.name, isNotNull);
        expect(result.name!.isEmpty, isFalse);
        expect(result.sections, isNotEmpty);
        print('LIVE artist: name=${result.name} '
            'subscribers=${result.subscribers} '
            'sections=${result.sections.length} '
            'section0Items=${result.sections.first.items.length}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'getPlaylistOrAlbum returns tracks and follows continuation',
      () async {
        const playlistId = 'RDCLAK5uy_n9Fbdw7e6ap-98_A-8JYBmPv64v-Uaq1g';
        final page1 = await api
            .getPlaylistOrAlbum(playlistId)
            .timeout(const Duration(seconds: 30));
        expect(page1.title, isNotNull);
        expect(page1.tracks, isNotEmpty);
        print('LIVE playlist: title=${page1.title} '
            'tracks=${page1.tracks.length} hasMore=${page1.hasMore}');
        if (page1.nextContinuation != null) {
          final page2 = await api
              .getPlaylistOrAlbum(
                playlistId,
                continuation: page1.nextContinuation,
              )
              .timeout(const Duration(seconds: 30));
          expect(page2.tracks, isNotEmpty);
          print('LIVE playlist page2: tracks=${page2.tracks.length}');
        }
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'getLyrics fJ9rUzIMcZQ returns lyrics result',
      () async {
        final result = await api
            .getLyrics('fJ9rUzIMcZQ')
            .timeout(const Duration(seconds: 30));
        expect(result.videoId, 'fJ9rUzIMcZQ');
        print('LIVE lyrics fJ9rUzIMcZQ: hasLyrics=${result.hasLyrics} '
            'synced=${result.lyrics?.synced} '
            'textLength=${result.lyrics?.text.length ?? 0} '
            'lines=${result.lyrics?.lines.length ?? 0}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );
  });
}
