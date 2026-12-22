import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/yt_audio_format.dart';
import 'package:jaylircy/data/models/yt_section.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_constants.dart';
import 'package:jaylircy/data/ytmusic/youtube_explode_scraper.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

import '../fixtures/ytmusic_play_fixtures.dart';
import '../helpers/fake_ytmusic_client.dart';

String _clientName(Map<String, dynamic> body) =>
    ((body['context'] as Map<String, dynamic>)['client']
        as Map<String, dynamic>)['clientName'] as String;

StreamManifest _manifest(List<AudioOnlyStreamInfo> streams) =>
    StreamManifest(streams);

AudioOnlyStreamInfo _aStream({
  required int itag,
  required String url,
  required bool isMp4,
  required int bitrate,
}) =>
    AudioOnlyStreamInfo(
      tag: itag,
      url: Uri.parse(url),
      container: isMp4 ? StreamContainer.mp4 : StreamContainer.webM,
      bitrate: Bitrate(bitrate),
      size: FileSize(100000),
      audioCodec: isMp4 ? 'mp4a.40.2' : 'opus',
      qualityLabel: '${bitrate ~/ 1000}k',
    );

void main() {
  group('YtMusicApi.playTrack', () {
    test('youtube_explode sukses -> streamUrl dari scraper, Innertube tidak dipanggil',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{'next': nextFixtureSingleTab},
      );
      final scraper = YoutubeExplodeScraper.withFetch(
        (String id) async => _manifest(<AudioOnlyStreamInfo>[
          _aStream(
              itag: 141,
              url: 'https://example.com/yt-url',
              isMp4: true,
              bitrate: 256000),
        ]),
      );

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

      expect(result.streamUrl, 'https://example.com/yt-url');
      expect(result.successfulSource, 'youtube_explode');
      expect(result.audioFormats, hasLength(1));
      // Innertube /player TIDAK boleh dipanggil.
      expect(fake.endpoints.where((e) => e == 'player'), isEmpty);
    });

    test('youtube_explode gagal -> fallback ANDROID berhasil -> innertube_android',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{'next': nextFixtureSingleTab},
        playerResponses: <Map<String, dynamic>>[playerFixture],
      );
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

      expect(result.streamUrl, 'https://example.com/m4a-high');
      expect(result.successfulSource, 'innertube_android');
      expect(result.audioFormats, hasLength(4));
      expect(fake.endpoints.where((e) => e == 'player'), hasLength(1));
    });

    test('youtube_explode + ANDROID gagal -> fallback ANDROID_VR -> innertube_vr',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{'next': nextFixtureSingleTab},
        playerResponses: <Map<String, dynamic>>[
          playerFixtureEmpty,
          playerFixture,
        ],
      );
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

      expect(result.streamUrl, 'https://example.com/m4a-high');
      expect(result.successfulSource, 'innertube_vr');
      expect(fake.endpoints.where((e) => e == 'player'), hasLength(2));
    });

    test('semua gagal -> streamUrl null, successfulSource null, hasStream false',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{'next': nextFixtureSingleTab},
        playerResponses: <Map<String, dynamic>>[
          playerFixtureEmpty,
          playerFixtureEmpty,
          playerFixtureEmpty,
          playerFixtureEmpty,
        ],
      );
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

      expect(result.streamUrl, isNull);
      expect(result.hasStream, isFalse);
      expect(result.successfulSource, isNull);
      expect(result.audioFormats, isEmpty);
    });

    test('player request kirim extraHeaders client (X-YouTube-Client-Name/Version + X-Goog-Visitor-Id)',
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
      expect(headers['X-YouTube-Client-Name'], '3');
      expect(headers['X-YouTube-Client-Version'], '21.03.36');
    });

    test('visitorData dari next dikirim ke /player (body + header)',
        () async {
      final nextWithVisitor = Map<String, dynamic>.from(nextFixtureSingleTab);
      nextWithVisitor['responseContext'] = <String, dynamic>{
        'visitorData': 'VISITOR_DATA_123',
      };
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextWithVisitor,
          'player': playerFixture,
        },
      );
      await YtMusicApi(client: fake).playTrack('x');

      final playerIndex = fake.endpoints.indexOf('player');
      final body = fake.bodies[playerIndex];
      final clientCtx = (body['context'] as Map)['client'] as Map;
      expect(clientCtx['visitorData'], 'VISITOR_DATA_123');
      final headers = fake.extraHeadersList[playerIndex]!;
      expect(headers['X-Goog-Visitor-Id'], 'VISITOR_DATA_123');
    });

    test('full fixture parses stream/queue/related/lyrics via ANDROID fallback',
        () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': nextFixture,
          'player': playerFixture,
          'browse:MPLYt_lyrics_tok': lyricsBrowseTimedFixture,
          'browse:MPLYt_related_tok': relatedBrowseFixture,
        },
      );
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));
      final api = YtMusicApi(client: fake);

      final result = await api.playTrack('testVideoId', scraper: scraper);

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

      expect(_clientName(fake.bodyFor('player')), 'ANDROID');
      expect(fake.bodyFor('player')['videoId'], 'testVideoId');
      expect(_clientName(fake.bodyFor('next')), 'WEB_REMIX');
      expect(fake.bodyFor('next')['isAudioOnly'], isTrue);
      expect(fake.userAgents[fake.endpoints.indexOf('player')],
          YtMusicConstants.androidUserAgent);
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
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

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
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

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
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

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
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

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
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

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
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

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
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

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
      final scraper = YoutubeExplodeScraper.withFetch((String id) async => throw Exception('yt fail'));

      final result = await YtMusicApi(client: fake).playTrack('x', scraper: scraper);

      expect(result.lyrics, isNull);
      expect(result.related, isEmpty);
      expect(result.queue, hasLength(1));
      expect(result.streamUrl, 'https://example.com/m4a-high');
    });
  });
}
