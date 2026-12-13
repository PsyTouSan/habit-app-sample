import 'package:ayumion/features/main_target/presentation/widgets/detail/day_donut.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/pump_app.dart';

void main() {
  testWidgets('bottom navigation switches between the three tabs', (
    tester,
  ) async {
    await pumpAyumion(tester, withTarget: true);

    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);

    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('action-page')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action-start')), findsOneWidget);
    expect(find.text('1ページ読む'), findsWidgets);

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('calendar-page')), findsOneWidget);
    expect(find.byType(DayDonut), findsWidgets);
    expect(find.text('History calendar'), findsOneWidget);
    expect(find.text('Your history will appear here.'), findsNothing);
  });

  testWidgets('dark theme uses the dark color scheme', (tester) async {
    await pumpAyumion(tester, withTarget: true, themeMode: ThemeMode.dark);

    final context = tester.element(find.byType(NavigationBar));
    final scheme = Theme.of(context).colorScheme;
    expect(scheme.brightness, Brightness.dark);
    expect(scheme.surface, isNot(const Color(0xFF000000)));
  });

  testWidgets('Arabic is right to left', (tester) async {
    await pumpAyumion(tester, withTarget: true, locale: const Locale('ar'));
    final context = tester.element(
      find.byKey(const ValueKey<String>('home-page')),
    );
    expect(Directionality.of(context), TextDirection.rtl);
  });
}
