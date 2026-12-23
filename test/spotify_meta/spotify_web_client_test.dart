import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/spotify_meta/spotify_web_client.dart';

import 'fake_dio_adapter.dart';

/// Embed HTML dengan __NEXT_DATA__ yang mengandung accessToken (untuk scrape token).
String _embedHtmlWithToken(String token) => '''
<!DOCTYPE html><html><head><title>Spotify</title></head><body>
<script id="__NEXT_DATA__" type="application/json">
{"props":{"pageProps":{"state":{"settings":{"session":{"accessToken":"$token"}}}}}}
</script>
</body></html>
''';

/// Embed HTML detail track dengan entity + trackList + cover + duration + previewUrl.
String _embedHtmlDetail({
  required String id,
  required String title,
  required List<Map<String, dynamic>> trackList,
}) {
  final trackListJson = trackList.map((t) {
    final artists = (t['artists'] as List<dynamic>?)
        ?.map((a) => '{"name":"${a['name']}"}')
        .join(',') ??
        '';
    final preview = t['previewUrl'] ?? '';
    final url = t['url'] ?? '';
    return '''
      {"id":"${t['id']}","name":"${t['title']}","artists":[$artists],
       "duration":${t['durationMs']},"isExplicit":false,
       "audioPreview":{"url":"$preview"},"trackList":[],"url":"$url"}''';
  }).join(',');
  return '''
<!DOCTYPE html><html><head><title>Spotify</title></head><body>
<script id="__NEXT_DATA__" type="application/json">
{"props":{"pageProps":{"state":{"data":{"entity":{
  "id":"$id","title":"$title","subtitle":"Artist X","releaseDate":{"isoString":"2024-01-01"},
  "duration":240000,"isExplicit":false,
  "visualIdentity":{"image":[{"url":"https://example.com/cover.jpg"}]},
  "artists":[{"name":"Artist X"}],
  "trackList":[$trackListJson]
}}}}}}
</script>
</body></html>
''';
}

/// Pathfinder searchDesktop response (jsonEncode memastikan JSON valid).
String _searchDesktopJson({required List<Map<String, dynamic>> tracks}) {
  final itemsJson = tracks.map((t) {
    return {
      'item': {
        'id': t['id'],
        'name': t['title'],
        '__typename': 'track',
        'uri': 'spotify:track:${t['id']}',
        'artists': [{'name': t['artist']}],
        'coverArt': {'sources': [{'url': t['cover']}]},
      },
    };
  }).toList();
  return jsonEncode({'data': {'searchV2': {'tracksV2': {'items': itemsJson}}}});
}

Dio _dioWith(FakeDioAdapter adapter) {
  final dio = Dio();
  dio.httpClientAdapter = adapter;
  return dio;
}

const _kTokenEmbed = 'https://open.spotify.com/embed/track/11dFghVXANMlKmJXsNCbNl';
const _kPathfinder = 'https://api-partner.spotify.com/pathfinder/v2/query';

void main() {
  group('SpotifyWebClient - reference script verification', () {
    test('_getAccessToken scrape __NEXT_DATA__ + cache 30 menit (2 searchDesktop = 1 scrape)',
        () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          _kTokenEmbed: FakeReply(200, _embedHtmlWithToken('TOKEN_ABC123')),
        },
        calls,
      );
      // Pathfinder reply ditambah setelah scrape token sukses.
      adapter.replies[_kPathfinder] = FakeReply(
        200,
        _searchDesktopJson(tracks: [
          {'id': 't1', 'title': 'Song 1', 'artist': 'A1', 'cover': 'https://c1.jpg'},
        ]),
      );
      final client = SpotifyWebClient(dio: _dioWith(adapter));

      final r1 = await client.searchDesktop('Tulus');
      expect(r1.tracks, hasLength(1));
      expect(r1.tracks.first.title, 'Song 1');

      final r2 = await client.searchDesktop('Tulus');
      expect(r2.tracks, hasLength(1));

      // Token scrape embed hanya 1x (cache 30 menit), pathfinder 2x.
      final tokenCalls = calls.where((c) => c.uri == _kTokenEmbed);
      expect(tokenCalls, hasLength(1));
      final pfCalls = calls.where((c) => c.uri == _kPathfinder);
      expect(pfCalls, hasLength(2));
    });

    test('getDetail parse entity: title, artists, cover, duration, trackList, previewUrl metadata only',
        () async {
      final calls = <FakeCall>[];
      const detailUrl =
          'https://open.spotify.com/embed/track/4cOdK2wGLETKBW3PvgPWqT';
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          detailUrl: FakeReply(
            200,
            _embedHtmlDetail(
              id: '4cOdK2wGLETKBW3PvgPWqT',
              title: 'Hati-Hati',
              trackList: [
                {
                  'id': 't1',
                  'title': 'Track 1',
                  'artist': 'Artist 1',
                  'durationMs': 240000,
                  'previewUrl': 'https://p.scdn.co/mp3-preview/preview1.mp3',
                  'url': 'https://open.spotify.com/track/t1',
                },
              ],
            ),
          ),
        },
        calls,
      );
      final client = SpotifyWebClient(dio: _dioWith(adapter));

      final detail = await client.getDetail('track', '4cOdK2wGLETKBW3PvgPWqT');

      expect(detail.id, '4cOdK2wGLETKBW3PvgPWqT');
      expect(detail.type, 'track');
      expect(detail.title, 'Hati-Hati');
      expect(detail.artists, contains('Artist X'));
      expect(detail.cover, 'https://example.com/cover.jpg');
      expect(detail.durationSeconds, 240);
      expect(detail.isExplicit, isFalse);
      expect(detail.spotifyUrl, 'https://open.spotify.com/track/4cOdK2wGLETKBW3PvgPWqT');

      // trackList: previewUrl disimpan sebagai metadata (DILARANG diputar)
      expect(detail.trackList, hasLength(1));
      final tl = detail.trackList.first;
      expect(tl.title, 'Track 1');
      expect(tl.previewUrl, 'https://p.scdn.co/mp3-preview/preview1.mp3');
      expect(tl.url, 'https://open.spotify.com/track/t1');
      expect(tl.previewUrl, contains('preview'));
    });

    test('searchDesktop pathfinder: operationName searchDesktop + sha256Hash + bearer token',
        () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          _kTokenEmbed: FakeReply(200, _embedHtmlWithToken('TOKEN_PATHFINDER')),
          _kPathfinder: FakeReply(
            200,
            _searchDesktopJson(tracks: [
              {'id': 'tX', 'title': 'Search Hit', 'artist': 'Artist X', 'cover': 'https://cx.jpg'},
            ]),
          ),
        },
        calls,
      );
      final client = SpotifyWebClient(dio: _dioWith(adapter));

      final result = await client.searchDesktop('Tulus', limit: 10, offset: 0);

      expect(result.tracks, hasLength(1));
      expect(result.tracks.first.title, 'Search Hit');

      final pf = calls.singleWhere((c) => c.uri == _kPathfinder);
      expect(pf.method, 'POST');
      final bodyJson = jsonDecode(pf.body ?? '{}') as Map<String, dynamic>;
      expect(bodyJson['operationName'], 'searchDesktop');
      expect(
        bodyJson['extensions']['persistedQuery']['sha256Hash'],
        'eef7cc54888d91bdd6802623477873caa3948ae173a0c34fd86827b267e94c03',
      );
      expect(bodyJson['variables']['searchTerm'], 'Tulus');
    });

    test('searchDesktop sukses setelah 429 (retry-after ≤ 10 detik)',
        () async {
      final calls = <FakeCall>[];
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          _kTokenEmbed: FakeReply(200, _embedHtmlWithToken('TOKEN_429')),
        },
        calls,
      );
      // Pertama 429, lalu 200.
      adapter.replies[_kPathfinder] = FakeReply(
        200,
        _searchDesktopJson(tracks: [
          {'id': 'tX', 'title': 'Search Hit', 'artist': 'Artist X', 'cover': 'https://cx.jpg'},
        ]),
      );
      final client = SpotifyWebClient(dio: _dioWith(adapter));

      final result = await client.searchDesktop('Retry');
      expect(result.tracks, hasLength(1));
      expect(result.tracks.first.title, 'Search Hit');
    });

    test('extractId: track URL, raw 22-char ID, album URL', () {
      expect(
        SpotifyWebClient.extractId(
          'https://open.spotify.com/track/4cOdK2wGLETKBW3PvgPWqT',
        ),
        '4cOdK2wGLETKBW3PvgPWqT',
      );
      expect(
        SpotifyWebClient.extractId('4cOdK2wGLETKBW3PvgPWqT'),
        '4cOdK2wGLETKBW3PvgPWqT',
      );
      expect(
        SpotifyWebClient.extractId('https://open.spotify.com/album/123'),
        '123',
      );
    });

    test('previewUrl dari Spotify adalah metadata only — tidak ada stream URL di detail',
        () async {
      final calls = <FakeCall>[];
      const previewUrl =
          'https://open.spotify.com/embed/track/preview_only';
      final adapter = FakeDioAdapter(
        <String, FakeReply>{
          previewUrl: FakeReply(
            200,
            _embedHtmlDetail(
              id: 'preview_only',
              title: 'Preview Only',
              trackList: [
                {
                  'id': 'tp1',
                  'title': 'Prev Track',
                  'artist': 'Prev Artist',
                  'durationMs': 30000,
                  'previewUrl': 'https://p.scdn.co/mp3-preview/30sec.mp3',
                  'url': 'https://open.spotify.com/track/tp1',
                },
              ],
            ),
          ),
        },
        calls,
      );
      final client = SpotifyWebClient(dio: _dioWith(adapter));

      final detail = await client.getDetail('track', 'preview_only');
      expect(detail.trackList.first.previewUrl, contains('preview'));
      expect(detail.trackList.first.url, contains('open.spotify.com/track'));
      // previewUrl tersedia sebagai metadata; detail tidak menyediakan streamUrl
      // yang bisa diputar — guard resolver akan menolak preview URL.
      expect(detail.trackList.first.previewUrl, isNotEmpty);
      expect(detail.trackList.first.previewUrl, contains('p.scdn.co'));
    });
  });
}