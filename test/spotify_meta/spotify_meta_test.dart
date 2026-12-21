import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/spotify_meta/deezer_client.dart';
import 'package:jaylircy/data/spotify_meta/itunes_client.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_api.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_exception.dart';
import 'package:jaylircy/data/spotify_meta/spotify_oembed.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_constants.dart';

import '../fixtures/spotify_meta_fixtures.dart';
import 'fake_dio_adapter.dart';

DeezerClient _deezer(FakeDioAdapter adapter) => DeezerClient(
      dio: dioWithAdapter(
        adapter,
        baseUrl: SpotifyMetaConstants.deezerBaseUrl,
      ),
    );

ItunesClient _itunes(FakeDioAdapter adapter) => ItunesClient(
      dio: dioWithAdapter(
        adapter,
        baseUrl: SpotifyMetaConstants.itunesBaseUrl,
      ),
    );

void main() {
  group('SpotifyOembed ID extraction', () {
    test('extractTrackId handles URL, raw ID, query string and invalid', () {
      const id = '4cOdK2wGLETKBW3PvgPWqT';
      expect(
        SpotifyOembed.extractTrackId(
          'https://open.spotify.com/track/$id',
        ),
        id,
      );
      expect(SpotifyOembed.extractTrackId(id), id);
      expect(
        SpotifyOembed.extractTrackId(
            'https://open.spotify.com/track/$id?si=abc'),
        id,
      );
      expect(
        SpotifyOembed.extractTrackId('https://open.spotify.com/album/123'),
        isNull,
      );
      expect(SpotifyOembed.extractTrackId('not a url'), isNull);
      expect(SpotifyOembed.extractTrackId('short'), isNull);
    });

    test('isSpotifyUrl recognizes track URLs and raw IDs only', () {
      const id = '4cOdK2wGLETKBW3PvgPWqT';
      expect(
        SpotifyOembed.isSpotifyUrl('https://open.spotify.com/track/$id'),
        isTrue,
      );
      expect(SpotifyOembed.isSpotifyUrl(id), isTrue);
      expect(
        SpotifyOembed.isSpotifyUrl('https://open.spotify.com/album/123'),
        isFalse,
      );
      expect(SpotifyOembed.isSpotifyUrl('hello'), isFalse);
    });
  });

  group('DeezerClient.search', () {
    test('parses Deezer results and query params', () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://api.deezer.com/search': FakeReply(
            200,
            jsonEncode(deezerSearchFixture),
          ),
        },
        calls,
      );
      final client = _deezer(adapter);

      final tracks = await client.search('Tulus', limit: 5);

      expect(tracks, hasLength(2));
      expect(tracks[0].id, 'sp_12345');
      expect(tracks[0].title, 'Hati-Hati');
      expect(tracks[0].artist, 'Tulus');
      expect(tracks[0].album, 'Monokrom');
      expect(tracks[0].duration, '4:12');
      expect(tracks[0].durationSeconds, 252);
      expect(tracks[0].thumbnail, 'https://example.com/cover_big.jpg');
      expect(tracks[0].source, 'deezer');
      expect(tracks[0].spotifyUrl, contains('open.spotify.com/search/'));
      expect(tracks[1].id, 'sp_67890');
      expect(tracks[1].title, 'Komang');
      expect(tracks[1].thumbnail, 'https://example.com/c2.jpg');

      expect(calls, hasLength(1));
      expect(calls.single.uri, contains('q=Tulus'));
      expect(calls.single.uri, contains('limit=5'));
    });

    test('empty Deezer result returns empty list', () async {
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://api.deezer.com/search':
              FakeReply(200, jsonEncode(deezerEmptyFixture)),
        },
        <FakeCall>[],
      );

      final tracks = await _deezer(adapter).search('zzz');

      expect(tracks, isEmpty);
    });

    test('HTTP error maps to SpotifyMetaException http', () async {
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://api.deezer.com/search':
              const FakeReply(500, '{"error":"bad"}'),
        },
        <FakeCall>[],
      );

      await expectLater(
        _deezer(adapter).search('x'),
        throwsA(
          isA<SpotifyMetaException>()
              .having((e) => e.type, 'type', 'http')
              .having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });
  });

  group('ItunesClient.search', () {
    test('parses iTunes results, converts artwork and query params', () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://itunes.apple.com/search': FakeReply(
            200,
            jsonEncode(itunesSearchFixture),
          ),
        },
        calls,
      );
      final client = _itunes(adapter);

      final tracks = await client.search('Coldplay', limit: 5);

      expect(tracks, hasLength(1));
      final track = tracks[0];
      expect(track.id, 'sp_999');
      expect(track.title, 'Yellow');
      expect(track.artist, 'Coldplay');
      expect(track.album, 'Parachutes');
      expect(track.duration, '4:26');
      expect(track.durationSeconds, 266);
      expect(track.thumbnail, 'https://example.com/art/600x600bb.jpg');
      expect(track.source, 'itunes');
      expect(track.releaseDate, '2000-07-10');

      expect(calls, hasLength(1));
      expect(calls.single.uri, contains('term=Coldplay'));
      expect(calls.single.uri, contains('entity=song'));
      expect(calls.single.uri, contains('limit=5'));
    });
  });

  group('SpotifyMetaApi.searchSpotify', () {
    test('uses Deezer when it succeeds and skips iTunes', () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://api.deezer.com/search': FakeReply(
            200,
            jsonEncode(deezerSearchFixture),
          ),
        },
        calls,
      );

      final results = await SpotifyMetaApi(deezer: _deezer(adapter))
          .searchSpotify('Tulus', limit: 5);

      expect(results, hasLength(2));
      expect(results.every((t) => t.source == 'deezer'), isTrue);
      expect(
        calls.where((c) => c.baseUrl == 'https://api.deezer.com'),
        hasLength(1),
      );
      expect(
        calls.where((c) => c.baseUrl == 'https://itunes.apple.com'),
        isEmpty,
      );
    });

    test('falls back to iTunes when Deezer fails', () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://api.deezer.com/search':
              const FakeReply(500, '{"error":"bad"}'),
          'https://itunes.apple.com/search':
              FakeReply(200, jsonEncode(itunesSearchFixture)),
        },
        calls,
      );

      final results = await SpotifyMetaApi(
        deezer: _deezer(adapter),
        itunes: _itunes(adapter),
      ).searchSpotify('Tulus', limit: 5);

      expect(results, hasLength(1));
      expect(results.single.source, 'itunes');
      expect(
        calls.where((c) => c.baseUrl == 'https://api.deezer.com'),
        hasLength(1),
      );
      expect(
        calls.where((c) => c.baseUrl == 'https://itunes.apple.com'),
        hasLength(1),
      );
    });

    test('returns empty when both Deezer and iTunes fail', () async {
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://api.deezer.com/search':
              const FakeReply(500, '{"error":"bad"}'),
          'https://itunes.apple.com/search':
              const FakeReply(500, '{"error":"bad"}'),
        },
        <FakeCall>[],
      );

      final results = await SpotifyMetaApi(
        deezer: _deezer(adapter),
        itunes: _itunes(adapter),
      ).searchSpotify('Tulus', limit: 5);

      expect(results, isEmpty);
    });

    test('empty/whitespace query returns empty without network', () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(<String, FakeReply>{}, calls);

      expect(
        await SpotifyMetaApi(deezer: _deezer(adapter)).searchSpotify(''),
        isEmpty,
      );
      expect(
        await SpotifyMetaApi(deezer: _deezer(adapter)).searchSpotify('   '),
        isEmpty,
      );
      expect(calls, isEmpty);
    });

    test('clamps limit to 30', () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://api.deezer.com/search': FakeReply(
            200,
            jsonEncode(deezerSearchFixture),
          ),
        },
        calls,
      );

      final results = await SpotifyMetaApi(
        deezer: _deezer(adapter),
      ).searchSpotify('Tulus', limit: 100);

      expect(results, hasLength(2));
      expect(calls.single.uri, contains('limit=30'));
    });
  });
}
