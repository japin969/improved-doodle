import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/unified_track.dart';
import 'package:jaylircy/data/models/yt_thumbnail.dart';
import 'package:jaylircy/data/models/yt_track.dart';

import '../fixtures/search_repository_fixtures.dart';

void main() {
  group('UnifiedTrack.fromYtTrack', () {
    test('maps fields and joins artists', () {
      final yt = ytTrackBuilder(
        videoId: 'V1',
        title: 'Hati-Hati',
        subtitle: 'Tulus',
        extra: '04:12',
        artists: const <YtArtistRef>[
          YtArtistRef(name: 'Tulus'),
          YtArtistRef(name: 'Feature Artist'),
        ],
        album: const YtAlbumRef(name: 'Monokrom'),
        thumbnails: const <YtThumbnail>[
          YtThumbnail(url: 'https://img/1.jpg', width: 48, height: 48),
          YtThumbnail(url: 'https://img/2.jpg', width: 168, height: 168),
          YtThumbnail(url: 'https://img/3.jpg', width: 300, height: 300),
        ],
      );

      final track = UnifiedTrack.fromYtTrack(yt);

      expect(track.artist, 'Tulus, Feature Artist');
      expect(track.album, 'Monokrom');
      expect(track.duration, '04:12');
      expect(track.thumbnail, 'https://img/3.jpg');
      expect(track.enriched, isFalse);
      expect(track.hasVideoId, isTrue);
      expect(track.ytThumbnails, hasLength(3));
    });

    test('uses subtitle when no artists', () {
      final yt = ytTrackBuilder(
        videoId: 'V2',
        title: 'Yellow',
        subtitle: 'Coldplay',
      );

      final track = UnifiedTrack.fromYtTrack(yt);

      expect(track.artist, 'Coldplay');
      expect(track.videoId, 'V2');
      expect(track.enriched, isFalse);
    });

    test('uses banner when available', () {
      final yt = const YtTrack(
        videoId: 'V3',
        title: 'Banner',
        subtitle: 'Artist',
        banner: 'https://img/banner.jpg',
        thumbnails: const <YtThumbnail>[
          YtThumbnail(url: 'https://img/1.jpg'),
        ],
      );

      final track = UnifiedTrack.fromYtTrack(yt);

      expect(track.thumbnail, 'https://img/banner.jpg');
    });
  });

  group('UnifiedTrack.enrichedWith', () {
    test('applies Deezer metadata and keeps YTMusic identity', () {
      final yt = ytTrackBuilder(
        videoId: 'V1',
        title: 'Hati-Hati',
        subtitle: 'Tulus',
        extra: '04:12',
        artists: const <YtArtistRef>[YtArtistRef(name: 'Tulus')],
        album: const YtAlbumRef(name: 'Old Album'),
        thumbnails: const <YtThumbnail>[
          YtThumbnail(url: 'https://yt/1.jpg'),
        ],
      );
      final deezer = deezerTrackBuilder(
        id: 'sp_111',
        title: 'Hati-Hati (Official)',
        artist: 'Tulus',
        album: 'Monokrom',
        durationSeconds: 252,
        thumbnail: 'https://cdn/hati.jpg',
      );

      final track = UnifiedTrack.fromYtTrack(yt).enrichedWith(deezer);

      expect(track.enriched, isTrue);
      expect(track.thumbnail, 'https://cdn/hati.jpg');
      expect(track.artist, 'Tulus');
      expect(track.album, 'Monokrom');
      expect(track.duration, '4:12');
      expect(track.durationSeconds, 252);
      expect(track.deezerId, 'sp_111');
      expect(track.spotifyUrl, deezer.spotifyUrl);
      expect(track.title, 'Hati-Hati'); // tetap YTMusic
      expect(track.videoId, 'V1'); // tetap YTMusic
      expect(track.ytThumbnails, hasLength(1));
    });
  });
}
