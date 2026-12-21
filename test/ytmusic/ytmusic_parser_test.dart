import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/yt_thumbnail.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_parser.dart';

import '../fixtures/ytmusic_parser_fixtures.dart';

void main() {
  group('getText', () {
    test('null returns empty string', () {
      expect(YtMusicParser.getText(null), '');
    });

    test('string returns itself', () {
      expect(YtMusicParser.getText('hello'), 'hello');
    });

    test('simpleText is returned', () {
      expect(YtMusicParser.getText(<String, dynamic>{'simpleText': 'simple'}),
          'simple');
    });

    test('runs are concatenated', () {
      expect(
        YtMusicParser.getText(<String, dynamic>{
          'runs': <dynamic>[
            <String, dynamic>{'text': 'a'},
            <String, dynamic>{'text': 'b'},
            <String, dynamic>{'text': 'c'},
          ],
        }),
        'abc',
      );
    });

    test('other object returns empty string', () {
      expect(YtMusicParser.getText(<String, dynamic>{'foo': 'bar'}), '');
    });

    test('non-map/non-string returns empty string', () {
      expect(YtMusicParser.getText(<String>['x']), '');
    });
  });

  group('getThumbnails', () {
    test('null or empty list returns empty', () {
      expect(YtMusicParser.getThumbnails(null), isEmpty);
      expect(
        YtMusicParser.getThumbnails(
            <String, dynamic>{'thumbnails': <dynamic>[]}),
        isEmpty,
      );
    });

    test('parses musicThumbnailRenderer wrapper', () {
      final thumbs = YtMusicParser.getThumbnails(<String, dynamic>{
        'musicThumbnailRenderer': <String, dynamic>{
          'thumbnail': <String, dynamic>{
            'thumbnails': <dynamic>[
              <String, dynamic>{
                'url': 'https://x/1.jpg',
                'width': 48,
                'height': 48
              },
              <String, dynamic>{
                'url': 'https://x/2.jpg',
                'width': 168,
                'height': 168
              },
            ],
          },
        },
      });
      expect(thumbs, hasLength(2));
      expect(thumbs.first.url, 'https://x/1.jpg');
      expect(thumbs.first.width, 48);
      expect(thumbs.last.url, 'https://x/2.jpg');
    });

    test('parses thumbnail > musicThumbnailRenderer wrapper', () {
      final thumbs = YtMusicParser.getThumbnails(<String, dynamic>{
        'thumbnail': <String, dynamic>{
          'musicThumbnailRenderer': <String, dynamic>{
            'thumbnail': <String, dynamic>{
              'thumbnails': <dynamic>[
                <String, dynamic>{
                  'url': 'https://x/wrapper.jpg',
                  'width': 1,
                  'height': 2
                },
              ],
            },
          },
        },
      });
      expect(thumbs, hasLength(1));
      expect(thumbs.single.url, 'https://x/wrapper.jpg');
    });

    test('parses croppedSquareThumbnailRenderer wrapper', () {
      final thumbs = YtMusicParser.getThumbnails(<String, dynamic>{
        'croppedSquareThumbnailRenderer': <String, dynamic>{
          'thumbnail': <String, dynamic>{
            'thumbnails': <dynamic>[
              <String, dynamic>{
                'url': 'https://x/cropped.jpg',
                'width': 3,
                'height': 4
              },
            ],
          },
        },
      });
      expect(thumbs.single.url, 'https://x/cropped.jpg');
    });

    test('parses direct thumbnail thumbnails', () {
      final thumbs = YtMusicParser.getThumbnails(<String, dynamic>{
        'thumbnail': <String, dynamic>{
          'thumbnails': <dynamic>[
            <String, dynamic>{
              'url': 'https://x/direct.jpg',
              'width': 5,
              'height': 6
            },
          ],
        },
      });
      expect(thumbs.single.url, 'https://x/direct.jpg');
    });

    test('parses top-level thumbnails', () {
      final thumbs = YtMusicParser.getThumbnails(<String, dynamic>{
        'thumbnails': <dynamic>[
          <String, dynamic>{
            'url': 'https://x/top.jpg',
            'width': 7,
            'height': 8
          },
        ],
      });
      expect(thumbs.single.url, 'https://x/top.jpg');
    });
  });

  group('pickBestBanner', () {
    test('empty list returns null', () {
      expect(YtMusicParser.pickBestBanner(<YtThumbnail>[]), isNull);
    });

    test('single item returns its url', () {
      expect(
        YtMusicParser.pickBestBanner(
            const <YtThumbnail>[YtThumbnail(url: 'https://x/1.jpg')]),
        'https://x/1.jpg',
      );
    });

    test('multiple items returns last url', () {
      expect(
        YtMusicParser.pickBestBanner(const <YtThumbnail>[
          YtThumbnail(url: 'https://x/1.jpg'),
          YtThumbnail(url: 'https://x/2.jpg'),
          YtThumbnail(url: 'https://x/3.jpg'),
        ]),
        'https://x/3.jpg',
      );
    });
  });

  group('parseMusicItem', () {
    test('responsive item extracts videoId, artists, album and thumbnails', () {
      final track = YtMusicParser.parseMusicItem(fixtureResponsiveSong);
      expect(track, isNotNull);
      expect(track!.title, 'Song Title');
      expect(track.videoId, 'VIDEO123');
      expect(track.browseId, isNull);
      expect(track.hasVideoId, isTrue);
      expect(track.durationText, '3:45');
      expect(track.subtitle, contains('Artist One'));
      expect(track.subtitle, contains('Album Name'));
      expect(track.artists, hasLength(2));
      expect(track.artists.map((artist) => artist.name).toList(),
          contains('Artist One'));
      expect(track.artists.map((artist) => artist.name).toList(),
          contains('Artist Two'));
      expect(track.artists.first.browseId, 'UCARTIST1');
      expect(track.album, isNotNull);
      expect(track.album!.name, 'Album Name');
      expect(track.album!.browseId, 'MPREB_ALBUM1');
      expect(track.thumbnails, hasLength(2));
      expect(track.banner, 'https://i.ytimg.com/2.jpg');
    });

    test('two-row item extracts browseId/playlistId', () {
      final track = YtMusicParser.parseMusicItem(fixtureTwoRowAlbum);
      expect(track, isNotNull);
      expect(track!.browseId, 'MPREB_PLAYLIST1');
      expect(track.playlistId, 'MPREB_PLAYLIST1');
      expect(track.videoId, isNull);
      expect(track.title, 'Playlist Title');
      expect(track.subtitle, 'Artist • 10 songs');
      expect(track.thumbnails, hasLength(1));
      expect(track.banner, 'https://i.ytimg.com/two.jpg');
    });

    test('navigation button extracts title/browseId/params/color', () {
      final track = YtMusicParser.parseMusicItem(fixtureNavigationButton);
      expect(track, isNotNull);
      expect(track!.title, 'Chill');
      expect(track.browseId, 'MUSICPAGE_CHILL');
      expect(track.extra, 'PARAMS123');
      expect(track.color, '#7C3AED');
      expect(track.hasVideoId, isFalse);
    });

    test('invalid or null items return null', () {
      expect(YtMusicParser.parseMusicItem(null), isNull);
      expect(YtMusicParser.parseMusicItem(<String, dynamic>{}), isNull);
      expect(YtMusicParser.parseMusicItem(<String, dynamic>{'foo': 'bar'}),
          isNull);
      expect(YtMusicParser.parseMusicItem('not-a-map'), isNull);
    });
  });

  group('parseShelvesFromContents', () {
    test('parses carousel with title/seeAll/items/banner and skips empty shelf',
        () {
      final sections = YtMusicParser.parseShelvesFromContents(<dynamic>[
        fixtureCarouselShelf,
        fixtureEmptyShelf,
      ]);
      expect(sections, hasLength(1));
      final section = sections.single;
      expect(section.title, 'Recommended');
      expect(section.seeAllBrowseId, 'FEED1');
      expect(section.items, hasLength(3));
      expect(section.count, 3);
      expect(section.banner, 'https://i.ytimg.com/banner.jpg');
      expect(section.bannerThumbnails, hasLength(1));
    });

    test('parses grid shelf header and items', () {
      final sections =
          YtMusicParser.parseShelvesFromContents(<dynamic>[fixtureGridShelf]);
      expect(sections, hasLength(1));
      expect(sections.single.title, 'Grid Title');
      expect(sections.single.items, hasLength(1));
      expect(sections.single.seeAllBrowseId, isNull);
    });

    test('skips shelves without items', () {
      final sections = YtMusicParser.parseShelvesFromContents(<dynamic>[
        fixtureEmptyShelf,
        fixtureCarouselShelf,
      ]);
      expect(sections, hasLength(1));
      expect(sections.single.title, 'Recommended');
    });
  });
}
