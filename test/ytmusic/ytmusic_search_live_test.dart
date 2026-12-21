// ignore_for_file: avoid_print

import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';

// Live network tests: di-skip default via dart_test.yaml (atau
// --exclude-tags live di CI). Jalankan manual:
//   flutter test --tags live

void main() {
  final api = YtMusicApi();

  group('YtMusicApi search live', () {
    test(
      'searchMusic Tulus returns shelves/items',
      () async {
        final page =
            await api.searchMusic('Tulus').timeout(const Duration(seconds: 30));
        expect(page.shelves.isNotEmpty || page.items.isNotEmpty, isTrue);
        print('LIVE search Tulus: shelves=${page.shelves.length} '
            'items=${page.items.length} totalItems=${page.totalItems} '
            'totalResults=${page.totalResults}');
        print('LIVE search Tulus topResult: '
            '${page.topResult?.title ?? '-'}');
        for (final shelf in page.shelves.take(5)) {
          print('LIVE shelf "${shelf.category}": ${shelf.items.length}');
        }
        print('LIVE search Tulus nextContinuation: '
            '${page.nextContinuation ?? '-'}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'searchMusic Tulus songs filter returns results',
      () async {
        final page = await api
            .searchMusic('Tulus', filter: 'songs')
            .timeout(const Duration(seconds: 30));
        expect(page.totalItems, greaterThan(0));
        print('LIVE search Tulus songs: shelves=${page.shelves.length} '
            'items=${page.items.length} totalItems=${page.totalItems}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'searchMusic Tulus albums filter returns results',
      () async {
        final page = await api
            .searchMusic('Tulus', filter: 'albums')
            .timeout(const Duration(seconds: 30));
        expect(page.totalItems, greaterThan(0));
        print('LIVE search Tulus albums: shelves=${page.shelves.length} '
            'items=${page.items.length} totalItems=${page.totalItems}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'searchMusic Tulus continuation returns next page',
      () async {
        final page1 =
            await api.searchMusic('Tulus').timeout(const Duration(seconds: 30));
        final continuation = page1.nextContinuation;
        if (continuation == null) {
          print('LIVE search Tulus: no continuation (skip page 2)');
          return;
        }
        final page2 = await api
            .searchPage('Tulus', continuation: continuation)
            .timeout(const Duration(seconds: 30));
        expect(page2.shelves.isNotEmpty || page2.items.isNotEmpty, isTrue);
        print('LIVE search Tulus page2: shelves=${page2.shelves.length} '
            'items=${page2.items.length} '
            'totalItems=${page2.totalItems}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'getSearchSuggestions Tulus returns suggestions',
      () async {
        final result = await api
            .getSearchSuggestions('tulus')
            .timeout(const Duration(seconds: 30));
        expect(result.suggestions, isNotEmpty);
        print(
            'LIVE suggestions tulus: ${result.suggestions.take(3).join(' | ')}');
        print('LIVE entities: ${result.entities.length}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'searchMusic nonsense query does not throw',
      () async {
        final page = await api
            .searchMusic('zzzzzzzzzzzzzzz')
            .timeout(const Duration(seconds: 30));
        print('LIVE search nonsense: totalItems=${page.totalItems} '
            'shelves=${page.shelves.length} items=${page.items.length}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );
  });
}
