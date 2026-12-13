import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/drift_main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/repository/drift_scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/presentation/running_timer_feedback.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('starting and pausing returns to the ready action', (
    tester,
  ) async {
    await pumpAyumion(tester, withTarget: true);
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('action-start')));
    await _pumpUntil(
      tester,
      find.byKey(const ValueKey<String>('action-running')),
    );
    expect(find.text('In progress'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('action-interrupt')));
    await _pumpUntil(
      tester,
      find.byKey(const ValueKey<String>('action-start')),
    );
    expect(find.byKey(const ValueKey<String>('action-running')), findsNothing);
  });

  testWidgets('completing records the streak and returns home', (tester) async {
    await pumpAyumion(tester, withTarget: true);
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('action-start')));
    await _pumpUntil(
      tester,
      find.byKey(const ValueKey<String>('action-running')),
    );

    await tester.tap(find.byKey(const ValueKey<String>('action-complete')));
    await _pumpUntil(tester, find.text('Streak: 1 in a row'));

    expect(find.text('Next: Tomorrow 09:00 "1ページ読む"'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
  });

  testWidgets('pausing the timer freezes the elapsed time', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var clock = DateTime.utc(2026, 10, 16);
    await pumpAyumion(tester, withTarget: true, now: () => clock);
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('action-start')));
    await _pumpUntil(
      tester,
      find.byKey(const ValueKey<String>('action-running')),
    );

    clock = clock.add(const Duration(minutes: 10));
    await _tick(tester);
    expect(find.text('10:00'), findsOneWidget);

    await _tap(tester, 'action-timer-pause');
    clock = clock.add(const Duration(minutes: 20));
    await _tick(tester);

    expect(find.text('10:00'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('action-running')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('action-start')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('action-interrupt')),
      findsOneWidget,
    );

    await _tap(tester, 'action-timer-resume');
    clock = clock.add(const Duration(minutes: 5));
    await _tick(tester);

    expect(find.text('15:00'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('action-running')),
      findsOneWidget,
    );
  });

  testWidgets('the end cue plays once when the planned length is reached', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var clock = DateTime.utc(2026, 10, 16);
    final _CountingFeedback feedback = _CountingFeedback();
    await pumpAyumion(
      tester,
      withTarget: true,
      now: () => clock,
      timerFeedback: feedback,
    );
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('action-start')));
    await _pumpUntil(
      tester,
      find.byKey(const ValueKey<String>('action-running')),
    );

    clock = clock.add(const Duration(minutes: 29));
    await _tick(tester);
    expect(feedback.count, 0);

    await _tap(tester, 'action-timer-pause');
    clock = clock.add(const Duration(minutes: 10));
    await _tick(tester);
    expect(feedback.count, 0);
    expect(find.text('29:00'), findsOneWidget);

    await _tap(tester, 'action-timer-resume');
    clock = clock.add(const Duration(minutes: 1));
    await _tick(tester);
    expect(feedback.count, 1);

    clock = clock.add(const Duration(minutes: 10));
    await _tick(tester);
    expect(feedback.count, 1);
  });

  testWidgets('editing returns to the action with the new name', (
    tester,
  ) async {
    await pumpAyumion(tester, withTarget: true);
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('action-edit')));
    await tester.pumpAndSettle();

    expect(find.text('The action you will take'), findsOneWidget);
    final Finder startDate = find.text('Next scheduled date');
    await tester.ensureVisible(startDate);
    expect(startDate, findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('action-edit-page')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey<String>('setup-primary')), findsNothing);
    final Finder content = find.byKey(const ValueKey<String>('action-content'));
    await tester.ensureVisible(content);
    await tester.enterText(content, 'Read aloud');
    await tester.tap(find.byKey(const ValueKey<String>('action-save')));
    await _pumpUntil(
      tester,
      find.byKey(const ValueKey<String>('action-start')),
    );

    await tester.pumpAndSettle();
    expect(find.text('Read aloud'), findsWidgets);
    expect(find.byKey(const ValueKey<String>('action-start')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('action-edit-page')),
      findsNothing,
    );
    expect(find.text('The action you will take'), findsNothing);
  });

  testWidgets('moving the next date of a running action leaves the others', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final CalendarDate later = CalendarDate(year: 2026, month: 11, day: 1);
    final SubTarget sub = SubTarget(
      id: 10,
      vision: 'Finish a chapter',
      goalConsecutiveCount: 7,
    );
    final database = await pumpAyumion(
      tester,
      targets: <MainTarget>[
        MainTarget(
          id: 1,
          userId: 1,
          vision: 'Read daily',
          subTargets: <SubTarget>[sub],
          sections: <Section>[
            Section.towardSubTarget(
              id: 11,
              stage: Stage(value: 1),
              destinationSubTargetId: sub.id,
              action: sampleAction(id: 11),
              status: TargetStatus.inProgress,
            ),
            Section.towardMainTarget(
              id: 12,
              stage: Stage(value: 2),
              action: sampleAction(id: 12).copyWith(startOn: later),
              status: TargetStatus.incomplete,
            ),
          ],
          status: TargetStatus.inProgress,
        ),
      ],
    );
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('action-edit')));
    await tester.pumpAndSettle();

    final Finder date = find.byKey(const ValueKey<String>('action-start-date'));
    await tester.ensureVisible(date);
    await tester.tap(date);
    await tester.pumpAndSettle();
    await tester.tap(find.text('20').last);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('action-save')));
    await _pumpUntil(
      tester,
      find.byKey(const ValueKey<String>('action-start')),
    );

    final MainTarget stored = (await DriftMainTargetRepository(
      database,
      DriftScheduledSessionRepository(database),
    ).findByUserId(1)).single;
    // 進行中の区間では、日付を変えると再開日になり、開始日はそのまま残る。
    expect(stored.sections.first.action.anchorOn.day, 20);
    expect(stored.sections.first.action.startOn, sampleAction(id: 11).startOn);
    expect(stored.sections.last.action.startOn, later);
  });

  testWidgets('selecting a coming-up row switches the action above', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(tester, withTarget: true);
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();

    final Finder page = find.byKey(const ValueKey<String>('action-page'));
    final Finder selected = find.byKey(
      const ValueKey<String>('action-later-selected'),
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey<String>('action-focus-name')))
          .data,
      '1ページ読む',
    );
    expect(
      find.descendant(of: selected, matching: find.text('1ページ読む')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: selected, matching: find.textContaining('Today')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: page, matching: find.text('in 9 hr')),
      findsOneWidget,
    );
    final Material highlighted = tester.widget<Material>(selected);
    expect(
      highlighted.color,
      Theme.of(tester.element(selected)).colorScheme.primaryContainer,
    );

    final Finder tomorrow = find.descendant(
      of: page,
      matching: find.textContaining('Tomorrow'),
    );
    await tester.ensureVisible(tomorrow);
    await tester.tap(tomorrow);
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey<String>('action-focus-name')))
          .data,
      '1ページ読む',
    );
    expect(
      find.descendant(of: selected, matching: find.textContaining('Tomorrow')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: selected, matching: find.textContaining('Today')),
      findsNothing,
    );
    expect(
      find.descendant(of: page, matching: find.text('in 33 hr')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('action-start')), findsOneWidget);
    expect(
      tester.widget<Material>(selected).color,
      Theme.of(tester.element(selected)).colorScheme.primaryContainer,
    );
  });

  testWidgets('launch opens the action during its time window', (tester) async {
    await pumpAyumion(
      tester,
      withTarget: true,
      now: () => DateTime.utc(2026, 10, 16, 9, 10),
    );

    final NavigationBar bar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    expect(bar.selectedIndex, 1);
    expect(find.byKey(const ValueKey<String>('action-start')), findsOneWidget);
  });
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 40; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
  fail('Could not find $finder');
}

Future<void> _tick(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, String key) async {
  final Finder finder = find.byKey(ValueKey<String>(key));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
}

final class _CountingFeedback implements RunningTimerFeedback {
  int count = 0;

  @override
  Future<void> play() async {
    count += 1;
  }

  @override
  Future<void> stop() async {}
}
