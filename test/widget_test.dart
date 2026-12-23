import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/data/models/device_info.dart';
import 'package:jaylircy/data/models/playback_state.dart';
import 'package:jaylircy/features/main_scaffold.dart';
import 'package:jaylircy/features/profile/profile_screen.dart';
import 'package:jaylircy/features/search/search_screen.dart';
import 'package:jaylircy/services/performance_config.dart';
import 'package:jaylircy/services/playback_controller.dart';

void main() {
  testWidgets('MainScaffold renders 4 tabs and clean Profile', (tester) async {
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
          playbackControllerProvider.overrideWith(
            (ref) => PlaybackController(
              audioStream: const Stream<PlaybackState>.empty(),
            ),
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
    expect(find.byIcon(CupertinoIcons.person_fill), findsOneWidget);

    expect(find.text('Beranda'), findsAtLeastNWidgets(1));

    await tester.tap(find.byIcon(CupertinoIcons.person_fill));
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

  testWidgets('SearchScreen shows filters and empty state when query empty',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          playbackControllerProvider.overrideWith(
            (ref) => PlaybackController(
              audioStream: const Stream<PlaybackState>.empty(),
            ),
          ),
        ],
        child: const MaterialApp(home: SearchScreen()),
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