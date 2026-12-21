import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_exception.dart';
import 'package:jaylircy/data/spotify_meta/spotify_oembed.dart';
import 'package:jaylircy/data/spotify_meta/spotify_meta_constants.dart';

import '../fixtures/spotify_meta_fixtures.dart';
import 'fake_dio_adapter.dart';

void main() {
  SpotifyOembed oembed(FakeDioAdapter adapter) => SpotifyOembed(
      dio: dioWithAdapter(adapter,
          baseUrl: SpotifyMetaConstants.spotifyBaseUrl));

  group('SpotifyOembed.getTrackInfo', () {
    test('uses embed over oEmbed when both succeed', () async {
      final calls = <FakeCall>[];
      const id = '4cOdK2wGLETKBW3PvgPWqT';
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://open.spotify.com/oembed':
              FakeReply(200, jsonEncode(oembedFixture)),
          'https://open.spotify.com/embed/track/$id':
              const FakeReply(200, embedHtmlFixture),
        },
        calls,
      );

      final info = await oembed(adapter)
          .getTrackInfo('https://open.spotify.com/track/$id');

      expect(info.id, id);
      expect(info.title, 'Hati-Hati');
      expect(info.artist, 'Tulus');
      expect(info.duration, '4:12');
      expect(info.durationMs, 252000);
      expect(info.thumbnail, 'https://i.scdn.co/image/abc123');
      expect(info.spotifyUrl, 'https://open.spotify.com/track/$id');

      final oembedCall = calls.firstWhere((c) => c.path == '/oembed');
      expect(oembedCall.uri, contains(id));
      final embedCall = calls.firstWhere((c) => c.path == '/embed/track/$id');
      expect(embedCall.responseType, ResponseType.plain);
    });

    test('falls back to oEmbed when embed fails', () async {
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://open.spotify.com/oembed':
              FakeReply(200, jsonEncode(oembedFixture)),
          'https://open.spotify.com/embed/track/4cOdK2wGLETKBW3PvgPWqT':
              const FakeReply(500, '{"error":"bad"}'),
        },
        <FakeCall>[],
      );

      final info = await oembed(adapter).getTrackInfo(
        '4cOdK2wGLETKBW3PvgPWqT',
      );

      expect(info.title, 'Tulus - Hati-Hati');
      expect(info.artist, 'Unknown Artist');
      expect(info.durationMs, 0);
      expect(info.duration, '0:00');
      expect(info.thumbnail, 'https://i.scdn.co/image/abc123');
    });

    test('uses oEmbed when embed HTML has no __NEXT_DATA__', () async {
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://open.spotify.com/oembed':
              FakeReply(200, jsonEncode(oembedFixture)),
          'https://open.spotify.com/embed/track/4cOdK2wGLETKBW3PvgPWqT':
              const FakeReply(200, embedHtmlNoScriptFixture),
        },
        <FakeCall>[],
      );

      final info = await oembed(adapter).getTrackInfo(
        '4cOdK2wGLETKBW3PvgPWqT',
      );

      expect(info.title, 'Tulus - Hati-Hati');
      expect(info.artist, 'Unknown Artist');
      expect(info.durationMs, 0);
      expect(info.thumbnail, 'https://i.scdn.co/image/abc123');
    });

    test('uses embed when oEmbed fails', () async {
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://open.spotify.com/oembed':
              const FakeReply(500, '{"error":"bad"}'),
          'https://open.spotify.com/embed/track/4cOdK2wGLETKBW3PvgPWqT':
              const FakeReply(200, embedHtmlFixture),
        },
        <FakeCall>[],
      );

      final info = await oembed(adapter).getTrackInfo(
        '4cOdK2wGLETKBW3PvgPWqT',
      );

      expect(info.title, 'Hati-Hati');
      expect(info.artist, 'Tulus');
      expect(info.durationMs, 252000);
      expect(info.thumbnail, isNull);
    });

    test('returns minimal info when both fail', () async {
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          'https://open.spotify.com/oembed':
              const FakeReply(500, '{"error":"bad"}'),
          'https://open.spotify.com/embed/track/4cOdK2wGLETKBW3PvgPWqT':
              const FakeReply(500, '{"error":"bad"}'),
        },
        <FakeCall>[],
      );

      final info = await oembed(adapter).getTrackInfo(
        '4cOdK2wGLETKBW3PvgPWqT',
      );

      expect(info.id, '4cOdK2wGLETKBW3PvgPWqT');
      expect(info.title, 'Spotify Audio');
      expect(info.artist, 'Unknown Artist');
      expect(info.duration, '0:00');
      expect(info.durationMs, 0);
      expect(info.thumbnail, isNull);
      expect(
        info.spotifyUrl,
        'https://open.spotify.com/track/4cOdK2wGLETKBW3PvgPWqT',
      );
    });

    test('throws invalidInput for non-Spotify input', () async {
      final adapter = FakeDioAdapter(<String, FakeReply>{}, <FakeCall>[]);

      await expectLater(
        oembed(adapter).getTrackInfo('invalid_input'),
        throwsA(
          isA<SpotifyMetaException>()
              .having((e) => e.type, 'type', 'invalidInput'),
        ),
      );
    });
  });
}
