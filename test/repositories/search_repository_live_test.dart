// ignore_for_file: avoid_print

import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/repositories/search_repository.dart';

// Live network tests: di-skip default via dart_test.yaml (atau
// --exclude-tags live di CI). Jalankan manual:
//   flutter test --tags live

void main() {
  final repo = SearchRepository();

  group('SearchRepository live', () {
    test(
      'search Tulus Hati-Hati enriches results',
      () async {
        final page = await repo
            .search('Tulus Hati-Hati')
            .timeout(const Duration(seconds: 45));
        expect(page.shelves.isNotEmpty || page.items.isNotEmpty, isTrue);
        expect(page.enrichedCount, greaterThan(0));
        print('LIVE search Tulus Hati-Hati: shelves=${page.shelves.length} '
            'items=${page.items.length} enriched=${page.enrichedCount} '
            'candidates=${page.deezerCandidateCount} '
            'top=${page.topResult?.title} more=${page.hasMore}');
        for (final track in page.shelves.expand((s) => s.items).take(3)) {
          final thumb = track.thumbnail;
          print('LIVE track: ${track.title} - ${track.artist} | '
              '${track.album ?? '-'} | '
              'thumb=${thumb == null ? '-' : thumb.substring(0, thumb.length > 60 ? 60 : thumb.length)}');
        }
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 45)),
    );

    test(
      'search Tulus Hati-Hati songs filter',
      () async {
        final page = await repo
            .search('Tulus Hati-Hati', filter: 'songs')
            .timeout(const Duration(seconds: 45));
        expect(page.shelves.isNotEmpty || page.items.isNotEmpty, isTrue);
        print('LIVE songs: enriched=${page.enrichedCount} '
            'candidates=${page.deezerCandidateCount}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 45)),
    );

    test(
      'search Coldplay Yellow songs filter',
      () async {
        final page = await repo
            .search('Coldplay Yellow', filter: 'songs')
            .timeout(const Duration(seconds: 45));
        expect(page.shelves.isNotEmpty || page.items.isNotEmpty, isTrue);
        print('LIVE Coldplay Yellow: enriched=${page.enrichedCount} '
            'candidates=${page.deezerCandidateCount}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 45)),
    );

    test(
      'continuation is not enriched',
      () async {
        final page1 =
            await repo.search('Tulus').timeout(const Duration(seconds: 45));
        expect(page1.shelves.isNotEmpty || page1.items.isNotEmpty, isTrue);
        final continuation = page1.nextContinuation;
        if (continuation == null) {
          print('LIVE continuation: none (skip page 2)');
          return;
        }
        final page2 = await repo
            .search('Tulus', continuation: continuation)
            .timeout(const Duration(seconds: 45));
        expect(page2.shelves.isNotEmpty || page2.items.isNotEmpty, isTrue);
        expect(page2.enrichedCount, 0);
        print('LIVE continuation page2: items=${page2.totalItems} '
            'enriched=${page2.enrichedCount}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 45)),
    );

    test(
      'enrich false returns un-enriched results',
      () async {
        final page = await repo
            .search('Tulus', enrich: false)
            .timeout(const Duration(seconds: 45));
        expect(page.shelves.isNotEmpty || page.items.isNotEmpty, isTrue);
        expect(page.enrichedCount, 0);
        print('LIVE enrich false: items=${page.totalItems} '
            'enriched=${page.enrichedCount}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 45)),
    );
  });
}
