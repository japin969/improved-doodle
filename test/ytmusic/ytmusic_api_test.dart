import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_client.dart';

import '../fixtures/ytmusic_browse_fixtures.dart';

class FakeYtMusicClient extends YtMusicClient {
  FakeYtMusicClient(this.responses);

  final Map<String, Map<String, dynamic>> responses;
  final List<Map<String, dynamic>> bodies = <Map<String, dynamic>>[];

  @override
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    String? userAgent,
    Map<String, String>? extraHeaders,
    Map<String, String>? queryParams,
  }) async {
    bodies.add(body);
    return responses[endpoint]!;
  }
}

void main() {
  group('YtMusicApi.browsePage', () {
    test('first page sends browseId and parses sections/continuation/banner',
        () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'browse': homePage1,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.browsePage('FEmusic_home');

      expect(page.sections, hasLength(2));
      expect(page.nextContinuation, 'CONT_TOKEN_1');
      expect(page.banner, isNotNull);
      expect(fake.bodies.single['browseId'], 'FEmusic_home');
      expect(fake.bodies.single.containsKey('continuation'), isFalse);
    });

    test('continuation sends continuation without browseId and parses page 2',
        () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'browse': homePage2,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.browsePage(
        'FEmusic_home',
        continuation: 'CONT_TOKEN_1',
      );

      expect(page.sections, hasLength(1));
      expect(page.nextContinuation, 'CONT_TOKEN_2');
      expect(fake.bodies.single['continuation'], 'CONT_TOKEN_1');
      expect(fake.bodies.single.containsKey('browseId'), isFalse);
    });

    test('page without continuations has no next continuation', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'browse': noContinuation,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.browsePage('FEmusic_home');

      expect(page.nextContinuation, isNull);
      expect(page.hasMore, isFalse);
    });

    test('empty response returns empty page', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'browse': emptyBrowse,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.browsePage('FEmusic_home');

      expect(page.sections, isEmpty);
      expect(page.nextContinuation, isNull);
    });

    test('params are sent with browseId', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'browse': homePage1,
      });
      final api = YtMusicApi(client: fake);

      await api.browsePage('X', params: 'ABC');

      expect(fake.bodies.single['params'], 'ABC');
      expect(fake.bodies.single['browseId'], 'X');
      expect(fake.bodies.single.containsKey('continuation'), isFalse);
    });

    test('convenience methods send the correct browseId', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'browse': homePage1,
      });
      final api = YtMusicApi(client: fake);

      await api.getHome();
      await api.getExplore();
      await api.getCharts();
      await api.getMoods();

      final browseIds = fake.bodies
          .map((Map<String, dynamic> body) => body['browseId'] as String?)
          .toList();
      expect(
        browseIds,
        <String?>[
          'FEmusic_home',
          'FEmusic_explore',
          'FEmusic_charts',
          'FEmusic_moods_and_genres',
        ],
      );
    });
  });
}
