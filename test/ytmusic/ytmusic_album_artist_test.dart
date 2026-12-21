import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';

import '../fixtures/ytmusic_album_artist_fixtures.dart';
import '../fixtures/ytmusic_play_fixtures.dart'
    show lyricsBrowseDescriptionFixture, lyricsBrowseTimedFixture;
import '../helpers/fake_ytmusic_client.dart';

void main() {
  group('YtMusicApi.getPlaylistOrAlbum', () {
    test('normalizes PL id and parses page 1', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:VLPLtest123': playlistPage1,
        },
      );

      final result =
          await YtMusicApi(client: fake).getPlaylistOrAlbum('PLtest123');

      expect(fake.bodies.single['browseId'], 'VLPLtest123');
      expect(result.title, 'Chill Mix');
      expect(result.tracks, hasLength(10));
      expect(result.nextContinuation, 'PL_CONT_1');
      expect(result.hasMore, isTrue);
      expect(result.banner, isNotNull);
      expect(result.tracks.first.videoId, 'P0');
    });

    test('does not double-prefix VL id', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:VLPLtest123': playlistPage1,
        },
      );

      final result =
          await YtMusicApi(client: fake).getPlaylistOrAlbum('VLPLtest123');

      expect(fake.bodies.single['browseId'], 'VLPLtest123');
      expect(result.title, 'Chill Mix');
      expect(result.tracks, hasLength(10));
    });

    test('normalizes RD id with VL prefix', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:VLRDCLAK5uy_xxx': playlistPage1,
        },
      );

      final result =
          await YtMusicApi(client: fake).getPlaylistOrAlbum('RDCLAK5uy_xxx');

      expect(fake.bodies.single['browseId'], 'VLRDCLAK5uy_xxx');
      expect(result.title, 'Chill Mix');
    });

    test('keeps MPREb album id unchanged', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:MPREb_album123': albumPage1,
        },
      );

      final result =
          await YtMusicApi(client: fake).getPlaylistOrAlbum('MPREb_album123');

      expect(fake.bodies.single['browseId'], 'MPREb_album123');
      expect(result.title, 'Album One');
    });

    test('continuation sends only continuation and parses page 2', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:continuation:PL_CONT_1': playlistPage2,
        },
      );

      final result = await YtMusicApi(client: fake).getPlaylistOrAlbum(
        'PLtest123',
        continuation: 'PL_CONT_1',
      );

      expect(fake.bodies.single['continuation'], 'PL_CONT_1');
      expect(fake.bodies.single.containsKey('browseId'), isFalse);
      expect(result.tracks, hasLength(5));
      expect(result.nextContinuation, 'PL_CONT_2');
      expect(result.title, isNull);
      expect(result.hasMore, isTrue);
    });

    test('last continuation page has no next continuation', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:continuation:PL_CONT_2': playlistPage3,
        },
      );

      final result = await YtMusicApi(client: fake).getPlaylistOrAlbum(
        'PLtest123',
        continuation: 'PL_CONT_2',
      );

      expect(result.tracks, hasLength(3));
      expect(result.nextContinuation, isNull);
      expect(result.hasMore, isFalse);
    });

    test('album page 1 returns 8 tracks without continuation', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:MPREb_album123': albumPage1,
        },
      );

      final result =
          await YtMusicApi(client: fake).getPlaylistOrAlbum('MPREb_album123');

      expect(result.tracks, hasLength(8));
      expect(result.nextContinuation, isNull);
      expect(result.hasMore, isFalse);
    });
  });

  group('YtMusicApi.getArtist', () {
    test('parses header and sections', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:UCxxx': artistPage1,
        },
      );

      final result = await YtMusicApi(client: fake).getArtist('UCxxx');

      expect(result.name, 'Tulus');
      expect(result.subscribers, isNotNull);
      expect(result.shuffleId, 'RDEM_xxx');
      expect(result.radioId, 'RDAMVM_xxx');
      expect(result.banner, isNotNull);
      expect(result.avatar, isNotNull);
      expect(result.sections, hasLength(2));
      expect(result.sections[0].items, hasLength(5));
      expect(result.sections[1].items, hasLength(4));
    });

    test('empty artist returns null name and no sections', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'browse:UCxxx': artistEmpty,
        },
      );

      final result = await YtMusicApi(client: fake).getArtist('UCxxx');

      expect(result.name, isNull);
      expect(result.sections, isEmpty);
    });
  });

  group('YtMusicApi.getLyrics', () {
    test('timed lyrics from next tab and browse', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': lyricsNextFixture,
          'browse:MPLYt_lyrics_test': lyricsBrowseTimedFixture,
        },
      );

      final result = await YtMusicApi(client: fake).getLyrics('testVid');

      expect(fake.bodyFor('next')['videoId'], 'testVid');
      expect(fake.bodyFor('next')['isAudioOnly'], isTrue);
      expect(fake.bodyFor('browse')['browseId'], 'MPLYt_lyrics_test');
      expect(result.hasLyrics, isTrue);
      expect(result.lyrics!.synced, isTrue);
      expect(result.lyrics!.lines, hasLength(3));
      expect(result.title, 'Hati-Hati');
      expect(result.artist, 'Tulus');
    });

    test('description lyrics parsed as unsynced', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': lyricsNextFixture,
          'browse:MPLYt_lyrics_test': lyricsBrowseDescriptionFixture,
        },
      );

      final result = await YtMusicApi(client: fake).getLyrics('testVid');

      expect(result.hasLyrics, isTrue);
      expect(result.lyrics!.synced, isFalse);
      expect(result.lyrics!.lines, isEmpty);
    });

    test('no lyrics tab returns hasLyrics false without browse', () async {
      final fake = FakeYtMusicClientMultiple(
        <String, Map<String, dynamic>>{
          'next': lyricsNextNoLyricsTab,
        },
      );

      final result = await YtMusicApi(client: fake).getLyrics('testVid');

      expect(result.hasLyrics, isFalse);
      expect(result.lyrics, isNull);
      expect(fake.endpoints.contains('browse'), isFalse);
      expect(fake.endpoints, <String>['next']);
    });
  });
}
