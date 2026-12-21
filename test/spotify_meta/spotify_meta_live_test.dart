// ignore_for_file: avoid_print

import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_api.dart';

// Live network tests: di-skip default via dart_test.yaml (atau
// --exclude-tags live di CI). Jalankan manual:
//   flutter test --tags live

void main() {
  final api = SpotifyMetaApi();

  group('SpotifyMetaApi live', () {
    test(
      'searchSpotify Tulus Hati-Hati returns results',
      () async {
        final results = await api
            .searchSpotify('Tulus Hati-Hati', limit: 5)
            .timeout(const Duration(seconds: 20));
        expect(results, isNotEmpty);
        print('LIVE searchSpotify: total=${results.length}');
        for (final track in results.take(3)) {
          print('LIVE track: ${track.title} - ${track.artist} '
              '[${track.source}] ${track.duration} '
              'thumb=${track.thumbnail != null}');
        }
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 20)),
    );

    test(
      'searchSpotify nonsense query does not throw',
      () async {
        final results = await api
            .searchSpotify('zzzznonexistentqueryxyz123', limit: 5)
            .timeout(const Duration(seconds: 20));
        print('LIVE searchSpotify nonsense: total=${results.length}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 20)),
    );

    test(
      'getSpotifyTrackInfo from URL',
      () async {
        final info = await api
            .getSpotifyTrackInfo(
              'https://open.spotify.com/track/4cOdK2wGLETKBW3PvgPWqT',
            )
            .timeout(const Duration(seconds: 20));
        expect(info.id, '4cOdK2wGLETKBW3PvgPWqT');
        expect(
          info.spotifyUrl.startsWith('https://open.spotify.com/track/'),
          isTrue,
        );
        print('LIVE track info (URL): ${info.title} - ${info.artist} '
            '${info.duration} thumb=${info.thumbnail != null}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 20)),
    );

    test(
      'getSpotifyTrackInfo from raw ID',
      () async {
        final info = await api
            .getSpotifyTrackInfo('4cOdK2wGLETKBW3PvgPWqT')
            .timeout(const Duration(seconds: 20));
        expect(info.id, '4cOdK2wGLETKBW3PvgPWqT');
        print('LIVE track info (raw): ${info.title} - ${info.artist} '
            '${info.duration}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 20)),
    );
  });
}
