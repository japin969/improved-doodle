import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/yt_search_shelf.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_client.dart';

import '../fixtures/ytmusic_search_fixtures.dart';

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
  group('YtMusicApi.searchPage', () {
    test(
        'first page sends query only for all and parses top/shelves/continuation',
        () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'search': searchAllPage1,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.searchPage('Tulus');

      expect(page.topResult, isNotNull);
      expect(page.topResult!.title, 'Tulus');
      expect(page.topResult!.subtitle, 'Artis');
      expect(page.topResult!.browseId, 'UC_TEST_ARTIST');
      expect(page.shelves, hasLength(2));
      expect(
        page.shelves.map((YtSearchShelf shelf) => shelf.category).toList(),
        <String>['Lagu', 'Album'],
      );
      expect(page.totalItems, 5);
      expect(page.totalResults, 5);
      expect(page.nextContinuation, 'SEARCH_CONT_1');
      expect(page.hasMore, isTrue);

      final body = fake.bodies.single;
      expect(body['query'], 'Tulus');
      expect(body.containsKey('params'), isFalse);
      expect(body.containsKey('continuation'), isFalse);
      expect(body['context'], isNotNull);
    });

    test('filter songs sends the songs params', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'search': searchAllPage1,
      });
      final api = YtMusicApi(client: fake);

      await api.searchPage('Tulus', filter: 'songs');

      expect(fake.bodies.single['params'], 'EgWKAQIIAWoMEAMQBBAJEAoQBRAV');
      expect(fake.bodies.single['query'], 'Tulus');
      expect(fake.bodies.single.containsKey('continuation'), isFalse);
    });

    test('invalid filter falls back to all (no params)', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'search': searchAllPage1,
      });
      final api = YtMusicApi(client: fake);

      await api.searchPage('Tulus', filter: 'invalid_filter');

      expect(fake.bodies.single.containsKey('params'), isFalse);
      expect(fake.bodies.single['query'], 'Tulus');
    });

    test('continuation sends only continuation and parses shelf page',
        () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'search': searchContinuationShelf,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.searchPage(
        'Tulus',
        filter: 'songs',
        continuation: 'SEARCH_CONT_2',
      );

      expect(page.shelves, hasLength(1));
      expect(page.shelves.single.category, 'Results');
      expect(page.shelves.single.items, hasLength(3));
      expect(page.nextContinuation, 'SEARCH_CONT_3');
      expect(page.topResult, isNull);

      final body = fake.bodies.single;
      expect(body['continuation'], 'SEARCH_CONT_2');
      expect(body.containsKey('query'), isFalse);
      expect(body.containsKey('params'), isFalse);
    });

    test('musicShelfContinuation fallback parses flat items', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'search': searchContinuationMusicShelf,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.searchPage('Tulus', continuation: 'X');

      expect(page.shelves, hasLength(1));
      expect(page.shelves.single.category, 'Results');
      expect(page.shelves.single.items, hasLength(2));
      expect(page.items, hasLength(2));
      expect(page.nextContinuation, 'SEARCH_CONT_4');
      expect(page.totalResults, 0);
    });

    test('empty search returns empty page', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'search': searchEmpty,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.searchPage('zzz');

      expect(page.topResult, isNull);
      expect(page.shelves, isEmpty);
      expect(page.items, isEmpty);
      expect(page.nextContinuation, isNull);
      expect(page.hasMore, isFalse);
    });

    test('searchMusic delegates to searchPage with all', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'search': searchAllPage1,
      });
      final api = YtMusicApi(client: fake);

      final page = await api.searchMusic('Tulus');

      expect(page.topResult?.title, 'Tulus');
      expect(page.totalResults, 5);
      expect(fake.bodies.single['query'], 'Tulus');
      expect(fake.bodies.single.containsKey('params'), isFalse);
    });

    test('searchMusic with albums sends the albums params', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'search': searchAllPage1,
      });
      final api = YtMusicApi(client: fake);

      await api.searchMusic('Tulus', filter: 'albums');

      expect(fake.bodies.single['params'], 'EgWKAQIYAWoMEAMQBBAJEAoQBRAV');
    });
  });

  group('YtMusicApi.getSearchSuggestions', () {
    test('parses text and entity suggestions', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'music/get_search_suggestions': suggestFixture,
      });
      final api = YtMusicApi(client: fake);

      final result = await api.getSearchSuggestions('tulus');

      expect(result.input, 'tulus');
      expect(result.suggestions, hasLength(2));
      expect(result.suggestions.first, 'Tulus');
      expect(result.entities, hasLength(1));
      expect(result.entities.single.title, 'Tulus - Mon Amour');

      final body = fake.bodies.single;
      expect(body['input'], 'tulus');
      expect(body['context'], isNotNull);
    });

    test('empty suggestions return empty lists', () async {
      final fake = FakeYtMusicClient(<String, Map<String, dynamic>>{
        'music/get_search_suggestions': suggestEmpty,
      });
      final api = YtMusicApi(client: fake);

      final result = await api.getSearchSuggestions('zzz');

      expect(result.input, 'zzz');
      expect(result.suggestions, isEmpty);
      expect(result.entities, isEmpty);
    });
  });
}
