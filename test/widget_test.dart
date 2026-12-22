import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../lib/app.dart';
import '../../lib/core/theme/app_theme.dart';
import '../../lib/features/home/home_screen.dart';
import '../../lib/features/main_scaffold.dart';
import '../../lib/features/profile/profile_screen.dart';
import '../../lib/features/search/search_screen.dart';

void main() {
  testWidgets('MainScaffold renders 4 tabs and Profile tab shows Perangkat',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MainScaffold()));

    // 4 bottom nav items.
    expect(find.byIcon(CupertinoIcons.house_fill), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.search), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.books_vertical_fill), findsOneWidget);
    expect(find.byIcon(CupertinoIcons.person_crop_circle_fill), findsOneWidget);

    // Buka tab Profile.
    await tester.tap(find.byIcon(CupertinoIcons.person_crop_circle_fill));
    await tester.pumpAndSettle();

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Perangkat'), findsOneWidget);
  });

  testWidgets('SearchScreen menampilkan empty state saat query kosong',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SearchScreen()));

    await tester.pumpAndSettle();

    expect(find.text('Cari lagu atau tempel link Spotify'), findsOneWidget);
  });
}
