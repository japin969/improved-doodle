import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/device_info.dart';
import 'package:jaylircy/data/models/yt_browse_page.dart';
import 'package:jaylircy/data/models/yt_search_page.dart';
import 'package:jaylircy/data/models/yt_section.dart';
import 'package:jaylircy/data/models/yt_track.dart';
import 'package:jaylircy/data/ytmusic/ytmusic_api.dart';
import 'package:jaylircy/features/home/home_screen.dart';
import 'package:jaylircy/features/main_scaffold.dart';
import 'package:jaylircy/features/profile/profile_screen.dart';
import 'package:jaylircy/features/search/search_screen.dart';
import 'package:jaylircy/services/performance_config.dart';

import 'helpers/fake_apis.dart';

class FakeHomeApi extends YtMusicApi {
  FakeHomeApi() : super(client: NoopYtMusicClient());

  static const YtBrowsePage _home = YtBrowsePage(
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
            title: 'This Is A Very Long Song Title That Should Ellipsis',
            subtitle: 'Tulus · Album Demo Lama',
            banner: 'https://example.com/long.jpg',
          ),
        ],
      ),
    ],
  );

  static const YtBrowsePage _charts = YtBrowsePage(
    sections: <YtSection>[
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

  static const YtSearchPage _pop = YtSearchPage(
    query: 'Lagu Populer Indonesia 2025',
    filter: 'songs',
    items: <YtTrack>[
      YtTrack(
        videoId: 'P1',
        title: 'Populer One',
        subtitle: 'Artist Pop',
        banner: 'https://example.com/p1.jpg',
      ),
      YtTrack(
        videoId: 'P2',
        title: 'Populer Two',
        subtitle: 'Artist Pop',
        banner: 'https://example.com/p2.jpg',
      ),
    ],
  );

  static const YtSearchPage _hits = YtSearchPage(
    query: 'Hits Internasional',
    filter: 'songs',
    items: <YtTrack>[
      YtTrack(
        videoId: 'H1',
        title: 'Hits One',
        subtitle: 'Artist Global',
        banner: 'https://example.com/h1.jpg',
      ),
    ],
  );

  static const YtSearchPage _lofi = YtSearchPage(
    query: 'Lo-fi Chill',
    filter: 'songs',
    items: <YtTrack>[
      YtTrack(
        videoId: 'L1',
        title: 'Lo-fi One',
        subtitle: 'Chill Artist',
        banner: 'https://example.com/l1.jpg',
      ),
    ],
  );

  static const YtSearchPage _coffee = YtSearchPage(
    query: 'Coffee House',
    filter: 'songs',
    items: <YtTrack>[
      YtTrack(
        videoId: 'C1',
        title: 'Coffee One',
        subtitle: 'Cafe Artist',
        banner: 'https://example.com/c1.jpg',
      ),
    ],
  );

  static const YtSearchPage _tulus = YtSearchPage(
    query: 'Tulus',
    filter: 'songs',
    items: <YtTrack>[
      YtTrack(
        videoId: 'T1',
        title: 'Tulus One',
        subtitle: 'Tulus',
        banner: 'https://example.com/t1.jpg',
      ),
    ],
  );

  static const YtBrowsePage _empty = YtBrowsePage(sections: <YtSection>[]);

  @override
  Future<YtBrowsePage> getHome() async => _home;

  @override
  Future<YtBrowsePage> getCharts() async => _charts;

  @override
  Future<YtSearchPage> searchPage(
    String query, {
    String filter = 'all',
    String? continuation,
  }) async {
    switch (query) {
      case 'Lagu Populer Indonesia 2025':
        return _pop;
      case 'Hits Internasional':
        return _hits;
      case 'Lo-fi Chill':
        return _lofi;
      case 'Coffee House':
        return _coffee;
      case 'Tulus':
        return _tulus;
      default:
        return YtSearchPage(query: query, filter: filter);
    }
  }

  @override
  Future<YtBrowsePage> browsePage(
    String browseId, {
    String? continuation,
    String? params,
  }) async {
    return continuation == null ? _home : _empty;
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
    expect(find.byIcon(CupertinoIcons.square_stack_3d_up_fill), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.person_crop_circle_fill), findsOneWidget);

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Rekomendasi'), findsOneWidget);
    expect(find.text('Hati-Hati'), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.person_crop_circle_fill));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Perangkat'), findsOneWidget);
    expect(find.text('Test Phone (Test)'), findsOneWidget);
    expect(find.text('Standard'), findsOneWidget);
    expect(find.textContaining('97.7 GB'), findsOneWidget);
    expect(find.textContaining('48.8 GB'), findsOneWidget);
  });

  testWidgets('Profile shows inset groups and correct storage', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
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
        child: const MaterialApp(home: ProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Perangkat'), findsOneWidget);
    expect(find.text('Aplikasi'), findsOneWidget);
    expect(find.text('Test Phone (Test)'), findsOneWidget);
    expect(find.textContaining('97.7 GB'), findsOneWidget);
    expect(find.textContaining('48.8 GB'), findsOneWidget);
    expect(find.text('Standard'), findsOneWidget);
  });

  testWidgets('HomeScreen renders rich feed with ellipsis-safe titles',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          ytmusicApiProvider.overrideWithValue(FakeHomeApi()),
          performanceConfigProvider.overrideWith(
            (ref) => const PerformanceConfig(isLowEnd: false),
          ),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Rekomendasi'), findsOneWidget);
    expect(find.text('Lagu Populer Indonesia 2025'), findsOneWidget);
    expect(find.text('Hati-Hati'), findsOneWidget);
    expect(find.text('This Is A Very Long Song Title That Should Ellipsis'),
        findsOneWidget);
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
