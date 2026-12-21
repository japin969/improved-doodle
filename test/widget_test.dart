import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jaylircy/app.dart';

void main() {
  testWidgets('Jaylircy app renders bottom navigation without errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: JaylircyApp()));

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
