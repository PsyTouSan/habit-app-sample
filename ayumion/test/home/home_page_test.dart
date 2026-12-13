import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/day_donut.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('home shows the current state and upcoming action', (
    tester,
  ) async {
    await pumpAyumion(tester, withTarget: true);

    expect(find.text('10/16 (Fri)'), findsOneWidget);
    expect(find.text('Good evening'), findsOneWidget);
    expect(find.text("Tonight's action"), findsOneWidget);
    expect(find.text('Scheduled: 09:00 (in 9 hr)'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Main targets in progress'), findsOneWidget);
    expect(find.text('1 goal'), findsOneWidget);
    expect(find.text('毎日読む'), findsOneWidget);
    expect(find.text('1ページ読む'), findsOneWidget);
    expect(find.text('Progress: 0 / 7'), findsOneWidget);
    expect(find.text('Streak: 0 in a row'), findsOneWidget);
    expect(find.text('Step 1 / 1'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('Next: Today 09:00 "1ページ読む"'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('home-add-goal')), findsOneWidget);
  });

  testWidgets('the add button opens setup', (tester) async {
    await pumpAyumion(tester, withTarget: true);

    await tester.tap(find.byKey(const ValueKey<String>('home-add-goal')));
    await tester.pumpAndSettle();

    expect(find.text('What do you want to become?'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a target card opens the calendar and current status tabs', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(tester, withTarget: true);

    await tester.tap(find.byKey(const ValueKey<String>('home-target-1')));
    await tester.pumpAndSettle();

    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Current status'), findsOneWidget);
    expect(find.byType(DayDonut), findsWidgets);
    expect(find.text('1ページ読む'), findsWidgets);
    expect(find.text('Not completed'), findsNWidgets(2));
    expect(find.text('Record as completed'), findsOneWidget);
    expect(find.text("About this day's record"), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.text('Current status'));
    await tester.pumpAndSettle();
    expect(find.text('This goal has no sub targets.'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('detail-main-target-1')),
      findsOneWidget,
    );
    expect(find.text('Main target'), findsOneWidget);
    expect(find.textContaining('In progress'), findsOneWidget);
  });

  testWidgets('open shows that card while the target card opens detail', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final MainTarget reading = sampleMainTarget();
    final MainTarget walking = MainTarget(
      id: 2,
      userId: 1,
      vision: '歩く',
      subTargets: const <SubTarget>[],
      sections: <Section>[
        sampleFinalSection(
          id: 11,
          actionId: 11,
          definition: timedDefinition(
            start: clock(6),
            end: clock(6, 15),
          ).copyWith(content: '散歩'),
        ),
      ],
      status: TargetStatus.inProgress,
    );
    await pumpAyumion(
      tester,
      targets: <MainTarget>[reading, walking],
      now: () => DateTime.utc(2026, 10, 16, 9, 10),
    );

    expect(_focusName(tester), '1ページ読む');

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('home-target-1')));
    await tester.pumpAndSettle();
    expect(find.text('Progress'), findsOneWidget);
    expect(find.text('Current status'), findsOneWidget);

    await tester.tap(find.byType(BackButtonIcon));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(_focusName(tester), '散歩');
    expect(find.text('Progress'), findsNothing);
    expect(find.byKey(const ValueKey<String>('action-start')), findsOneWidget);

    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    expect(_focusName(tester), '1ページ読む');
  });

  testWidgets('the target menu does not open the detail page', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(tester, withTarget: true);

    await tester.tap(find.byKey(const ValueKey<String>('home-target-menu-1')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('home-target-edit')),
      findsOneWidget,
    );
    expect(find.text('Progress'), findsNothing);
    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
  });

  testWidgets('editing a target opens the filled setup page and saves', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(tester, withTarget: true);

    await tester.tap(find.byKey(const ValueKey<String>('home-target-menu-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('home-target-edit')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('create-main-target-page')),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsNothing);
    expect(_fieldText(tester, 'vision-0'), '毎日読む');
    expect(_fieldText(tester, 'action-content-0'), '1ページ読む');
    expect(find.text('2026-10-15'), findsWidgets);
    expect(find.text('09:00'), findsWidgets);
    expect(find.text('09:30'), findsWidgets);
    expect(find.text('机'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('vision-0')),
      '   ',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('setup-primary')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('setup-primary')));
    await tester.pumpAndSettle();
    expect(find.text('Enter at least one goal.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('vision-0')),
      '毎朝読む',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('action-start-date-0')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('action-start-date-0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('setup-primary')),
    );
    await tester.tap(find.byKey(const ValueKey<String>('setup-primary')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
    expect(find.text('毎朝読む'), findsOneWidget);
    expect(find.text('Next: 2026-10-20 09:00 "1ページ読む"'), findsOneWidget);
    expect(find.text('Progress'), findsNothing);
  });

  testWidgets('deleting a target removes its card', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(tester, withTarget: true);

    await tester.tap(find.byKey(const ValueKey<String>('home-target-menu-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('home-target-delete')));
    await tester.pumpAndSettle();
    expect(find.text('Progress'), findsNothing);

    await tester.tap(find.byKey(const ValueKey<String>('home-delete-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('home-target-1')), findsNothing);
    expect(find.text('Your main targets will appear here.'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('home-add-goal')), findsOneWidget);
  });
}

String _fieldText(WidgetTester tester, String key) {
  return tester
      .widget<TextFormField>(find.byKey(ValueKey<String>(key)))
      .controller!
      .text;
}

String _focusName(WidgetTester tester) {
  return tester
      .widget<Text>(find.byKey(const ValueKey<String>('action-focus-name')))
      .data!;
}
