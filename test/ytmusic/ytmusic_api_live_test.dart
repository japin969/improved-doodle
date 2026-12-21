// ignore_for_file: avoid_print

import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';

// Live network tests: di-skip default via dart_test.yaml (dan/atau
// --exclude-tags live di CI). Jalankan manual:
//   flutter test --tags live

void main() {
  final api = YtMusicApi();

  group('YtMusicApi live', () {
    test(
      'getHome returns sections and items',
      () async {
        final page = await api.getHome().timeout(const Duration(seconds: 30));
        expect(page.sections, isNotEmpty);
        expect(page.totalItems, greaterThan(0));
        print('LIVE getHome: sections=${page.sections.length} '
            'items=${page.totalItems}');
        print('LIVE getHome titles: '
            '${page.sections.take(5).map((section) => section.title).join(' | ')}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'getHome continuation returns next page',
      () async {
        final page1 = await api.getHome().timeout(const Duration(seconds: 30));
        final continuation = page1.nextContinuation;
        if (continuation == null) {
          print('LIVE getHome: no continuation (skip page 2)');
          return;
        }
        final page2 = await api
            .browsePage('FEmusic_home', continuation: continuation)
            .timeout(const Duration(seconds: 30));
        expect(page2.sections, isNotEmpty);
        print('LIVE getHome page2: sections=${page2.sections.length} '
            'items=${page2.totalItems}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'getExplore returns sections',
      () async {
        final page =
            await api.getExplore().timeout(const Duration(seconds: 30));
        expect(page.sections, isNotEmpty);
        print('LIVE getExplore: sections=${page.sections.length} '
            'items=${page.totalItems}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'getCharts returns sections',
      () async {
        final page = await api.getCharts().timeout(const Duration(seconds: 30));
        expect(page.sections, isNotEmpty);
        print('LIVE getCharts: sections=${page.sections.length} '
            'items=${page.totalItems}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );

    test(
      'getMoods returns sections',
      () async {
        final page = await api.getMoods().timeout(const Duration(seconds: 30));
        expect(page.sections, isNotEmpty);
        print('LIVE getMoods: sections=${page.sections.length} '
            'items=${page.totalItems}');
      },
      tags: const <String>['live'],
      timeout: const Timeout(Duration(seconds: 30)),
    );
  });
}
