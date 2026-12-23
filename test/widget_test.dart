import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/device_info.dart';
import 'package:jaylircy/data/models/yt_browse_page.dart';
import 'package:jaylircy/data/models/yt_section.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/features/home/home_screen.dart';
import 'package:jaylircy/features/main_scaffold.dart';
import 'package:jaylircy/features/search/search_screen.dart';
import 'package:jaylircy/services/performance_config.dart';

import 'helpers/fake_apis.dart';

class FakeHomeApi extends YtMusicApi {
  FakeHomeApi() : super(client: NoopYtMusicClient());

  static const YtBrowsePage _page = YtBrowsePage(
    sections: <YtSection>[
      YtSection(
        title: 'Rekomendasi',
        items: <YtTrack>[
          YtTrack(
            videoId: 'VID1',
            title: 'Hati-Hati',
            subtitle: 'Tulus',
            banner: 'https://example.com/hati.jpg',
          ),
          YtTrack(
            videoId: 'VID2',
            title: 'Lathi',
            subtitle: 'Tulus',
            banner: 'https://example.com/lathi.jpg',
          ),
        ],
      ),
      YtSection(
        title: 'Lainnya',
        items: <YtTrack>[
          YtTrack(
            browseId: 'MPREb_demo',
            title: 'Album Demo',
            subtitle: 'Demo Artist',
          ),
        ],
      ),
    ],
  );

  static const YtBrowsePage _empty = YtBrowsePage(sections: <YtSection>[]);

  @override
  Future<YtBrowsePage> browsePage(
    String browseId, {
    String? continuation,
    String? params,
  }) async {
    return continuation == null ? _page : _empty;
  }
}

void main() {
  testWidgets('MainScaffold renders 4 tabs and clean Profile', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          ytmusicApiProvider.overrideWithValue(FakeHomeApi()),
          deviceInfoProvider.overrideWith(
            (ref) => const DeviceInfo(
              model: 'Test Phone',
              manufacturer: 'Test',
              androidVersion: '14',
              sdkInt: 34,
              ramMb: 4096,
              storageTotalMb: 100000,
              storageFreeMb: 50000,
            ),
          ),
          performanceConfigProvider.overrideWith(
            (ref) => const PerformanceConfig(isLowEnd: false),
          ),
        ],
        child: const MaterialApp(home: MainScaffold()),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byIcon(CupertinoIcons.house_fill), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.search), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.book_fill), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.person_crop_circle_fill), findsOneWidget);

    expect(find.text('Rekomendasi'), findsOneWidget);
    expect(find.text('Hati-Hati'), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.person_crop_circle_fill));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Perangkat'), findsOneWidget);
    expect(find.text('Test Phone (Test)'), findsOneWidget);
    expect(find.text('Standard'), findsOneWidget);
  });

  testWidgets('HomeScreen shows shelf and items from fake API', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          ytmusicApiProvider.overrideWithValue(FakeHomeApi()),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Rekomendasi'), findsOneWidget);
    expect(find.text('Hati-Hati'), findsOneWidget);
    expect(find.text('Lainnya'), findsOneWidget);
    expect(find.text('Album Demo'), findsOneWidget);
  });

  testWidgets('SearchScreen shows filters and empty state when query empty',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SearchScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Songs'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('Artists'), findsOneWidget);
    expect(find.text('Playlists'), findsOneWidget);
    expect(find.text('Suggestions'), findsOneWidget);
    expect(find.text('Cari lagu atau tempel link Spotify'), findsOneWidget);
  });
}
