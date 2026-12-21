import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/yt_audio_format.dart';
import 'package:jaylircy/data/models/yt_section.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_constants.dart';

import '../fixtures/ytmusic_play_fixtures.dart';
import '../helpers/fake_ytmusic_client.dart';

String _clientName(Map<String, dynamic> body) =>
    ((body['context'] as Map<String, dynamic>)['client']
        as Map<String, dynamic>)['clientName'] as String;

void main() {
  group('YtMusicApi.playTrack', () {
    test('full fixture parses stream/queue/related/lyrics', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'player': playerFixture,
          'browse:MPLYt_lyrics_tok': lyricsBrowseTimedFixture,
          'browse:MPLYt_related_tok': relatedBrowseFixture,
        },
      );
      final api = YtMusicApi(client: fake);

      final result = await api.playTrack('testVideoId');

      expect(result.videoId, 'testVideoId');
      expect(result.title, 'Hati-Hati');
      expect(result.artist, 'Tulus');
      expect(result.duration, '04:12');
      expect(result.streamUrl, 'https://example.com/m4a-high');
      expect(result.audioFormats, hasLength(4));
      expect(
        result.audioFormats.map((YtAudioFormat format) => format.url).toList(),
        <String>[
          'https://example.com/m4a-high',
          'https://example.com/m4a-mid',
          'https://example.com/m4a-low',
          'https://example.com/webm-opus',
        ],
      );
      expect(result.queue, hasLength(3));
      expect(result.queue[0].videoId, 'testVideoId');
      expect(result.lyrics, isNotNull);
      expect(result.lyrics!.synced, isTrue);
      expect(result.lyrics!.lines, hasLength(3));
      expect(result.related, hasLength(2));
      expect(
        result.related.fold(
          0,
          (int sum, YtSection section) => sum + section.items.length,
        ),
        5,
      );

      expect(_clientName(fake.bodyFor('player')), 'ANDROID_MUSIC');
      expect(fake.bodyFor('player')['videoId'], 'testVideoId');
      expect(_clientName(fake.bodyFor('next')), 'WEB_REMIX');
      expect(fake.bodyFor('next')['isAudioOnly'], isTrue);
      expect(fake.bodyFor('next')['videoId'], 'testVideoId');
      final playerIndex = fake.endpoints.indexOf('player');
      expect(
          fake.userAgents[playerIndex], YtMusicConstants.androidMusicUserAgent);
    });

    test('player without m4a falls back to webm', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'player': playerFixtureNoM4a,
          'browse:MPLYt_lyrics_tok': lyricsBrowseTimedFixture,
          'browse:MPLYt_related_tok': relatedBrowseFixture,
        },
      );

      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.streamUrl, 'https://example.com/webm-opus');
      expect(result.audioFormats, hasLength(1));
    });

    test('player empty keeps metadata/queue/lyrics/related without stream',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'player': playerFixtureEmpty,
          'browse:MPLYt_lyrics_tok': lyricsBrowseTimedFixture,
          'browse:MPLYt_related_tok': relatedBrowseFixture,
        },
      );

      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.streamUrl, isNull);
      expect(result.hasStream, isFalse);
      expect(result.audioFormats, isEmpty);
      expect(result.title, 'Hati-Hati');
      expect(result.artist, 'Tulus');
      expect(result.queue, hasLength(3));
      expect(result.lyrics, isNotNull);
      expect(result.related, hasLength(2));
    });

    test('player failure degrades gracefully', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'browse:MPLYt_lyrics_tok': lyricsBrowseTimedFixture,
          'browse:MPLYt_related_tok': relatedBrowseFixture,
        },
        failingKeys: <String>{'player'},
      );

      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.streamUrl, isNull);
      expect(result.hasStream, isFalse);
      expect(result.audioFormats, isEmpty);
      expect(result.title, 'Hati-Hati');
      expect(result.artist, 'Tulus');
      expect(result.queue, hasLength(3));
      expect(result.lyrics, isNotNull);
      expect(result.related, hasLength(2));
    });

    test('lyrics failure keeps stream/queue/related', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'player': playerFixture,
          'browse:MPLYt_related_tok': relatedBrowseFixture,
        },
        failingKeys: <String>{'browse:MPLYt_lyrics_tok'},
      );

      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.lyrics, isNull);
      expect(result.streamUrl, 'https://example.com/m4a-high');
      expect(result.queue, hasLength(3));
      expect(result.related, hasLength(2));
    });

    test('related failure keeps stream/queue/lyrics', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'player': playerFixture,
          'browse:MPLYt_lyrics_tok': lyricsBrowseTimedFixture,
        },
        failingKeys: <String>{'browse:MPLYt_related_tok'},
      );

      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.related, isEmpty);
      expect(result.streamUrl, 'https://example.com/m4a-high');
      expect(result.lyrics, isNotNull);
      expect(result.queue, hasLength(3));
    });

    test('description lyrics parsed as unsynced', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'player': playerFixture,
          'browse:MPLYt_lyrics_tok': lyricsBrowseDescriptionFixture,
          'browse:MPLYt_related_tok': relatedBrowseFixture,
        },
      );

      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.lyrics, isNotNull);
      expect(result.lyrics!.synced, isFalse);
      expect(result.lyrics!.text, 'Lirik desc');
      expect(result.lyrics!.lines, isEmpty);
    });

    test('empty lyrics browse returns null lyrics', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'player': playerFixture,
          'browse:MPLYt_lyrics_tok': lyricsBrowseEmptyFixture,
          'browse:MPLYt_related_tok': relatedBrowseFixture,
        },
      );

      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.lyrics, isNull);
      expect(result.streamUrl, 'https://example.com/m4a-high');
      expect(result.queue, hasLength(3));
      expect(result.related, hasLength(2));
    });

    test('single tab returns no lyrics/related but keeps stream/queue',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixtureSingleTab,
          'player': playerFixture,
        },
      );

      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.lyrics, isNull);
      expect(result.related, isEmpty);
      expect(result.queue, hasLength(1));
      expect(result.streamUrl, 'https://example.com/m4a-high');
    });

    test('player client 1 empty -> fallback ANDROID_VR returns m4a stream',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{'next': nextFixtureSingleTab},
        playerResponses: <Map<String, dynamic>>[
          playerFixtureEmpty,
          playerFixture,
        ],
      );
      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.streamUrl, 'https://example.com/m4a-high');
      expect(result.successfulClient, 'ANDROID_VR');
      expect(result.audioFormats, hasLength(4));

      final playerIndices = <int>[
        for (var i = 0; i < fake.endpoints.length; i++)
          if (fake.endpoints[i] == 'player') i,
      ];
      expect(playerIndices, hasLength(2));
      expect(fake.extraHeadersList[playerIndices[0]]!['X-YouTube-Client-Name'],
          '21');
      expect(fake.extraHeadersList[playerIndices[1]]!['X-YouTube-Client-Name'],
          '28');
    });

    test(
        'all clients cipered tanpa url -> streamUrl null, audioFormats kosong, no throw',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixtureSingleTab,
          'player': playerFixtureCiphered,
        },
      );
      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.streamUrl, isNull);
      expect(result.hasStream, isFalse);
      expect(result.audioFormats, isEmpty);
      expect(result.cipheredCount, greaterThan(0));
      expect(result.successfulClient, isNull);
      expect(result.debugErrors, isEmpty); // semua respond, bukan error
    });

    test(
        'adaptiveFormats kosong tapi formats ada audio m4a url -> streamUrl dari formats',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixtureSingleTab,
          'player': playerFixtureFormatsOnly,
        },
      );
      final result = await YtMusicApi(client: fake).playTrack('x');

      expect(result.streamUrl, 'https://example.com/m4a-from-formats');
      expect(result.audioFormats, hasLength(1));
      expect(result.successfulClient, 'ANDROID_MUSIC');
    });

    test(
        'player request kirim extraHeaders client (X-YouTube-Client-Name/Version)',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixtureSingleTab,
          'player': playerFixture,
        },
      );
      await YtMusicApi(client: fake).playTrack('x');

      final playerIndex = fake.endpoints.indexOf('player');
      final headers = fake.extraHeadersList[playerIndex]!;
      expect(headers['X-YouTube-Client-Name'], '21');
      expect(headers['X-YouTube-Client-Version'], '9.50.51');
      expect(headers['Origin'], 'https://music.youtube.com');
      expect(headers['Referer'], 'https://music.youtube.com/');
    });
  });
}
