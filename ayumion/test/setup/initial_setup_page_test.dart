import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/drift_main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/repository/drift_scheduled_session_repository.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/target_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('setup is one page outside the navigation bar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(tester, themeMode: ThemeMode.dark);

    expect(find.text('Set up concrete actions'), findsOneWidget);
    expect(find.text('What do you want to become?'), findsOneWidget);
    expect(find.text('Step 1 / 3'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Main target action setup'), findsOneWidget);
    expect(find.text('Save draft'), findsNothing);
    expect(find.text('Finish setup and start'), findsOneWidget);

    final BuildContext context = tester.element(
      find.text('What do you want to become?'),
    );
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('Arabic setup lays out from right to left', (tester) async {
    await pumpAyumion(tester, locale: const Locale('ar'));
    final BuildContext context = tester.element(
      find.text('ما الصورة التي تريد أن تصبحها؟'),
    );
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('a vision and one action save and return home', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final database = await pumpAyumion(tester);

    await tester.tap(find.byKey(const ValueKey<String>('setup-primary')));
    await tester.pump();
    expect(find.text('Enter at least one goal.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('vision-0')),
      'Read daily',
    );
    await tester.tap(find.byKey(const ValueKey<String>('setup-primary')));
    await tester.pump();
    expect(find.text('This field is required.'), findsWidgets);

    await tester.enterText(
      find.byKey(const ValueKey<String>('action-content-0')),
      'Read one page aloud',
    );
    await tester.tap(find.byKey(const ValueKey<String>('setup-primary')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
    expect(find.text('Read daily'), findsWidgets);
    final List<MainTarget> stored = await DriftMainTargetRepository(
      database,
      DriftScheduledSessionRepository(database),
    ).findByUserId(1);
    expect(stored, hasLength(1));
    expect(stored.single.subTargets, isEmpty);
    expect(stored.single.sections, hasLength(1));
    expect(
      stored.single.sections.single.action.definition.content,
      'Read one page aloud',
    );
    expect(stored.single.sections.single.action.startOn.day, 16);
  });

  testWidgets('sub targets are optional and later dates default once', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 3200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final database = await pumpAyumion(tester);

    await tester.enterText(
      find.byKey(const ValueKey<String>('vision-0')),
      'Become someone who exercises every morning',
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('setup-add-sub-target')),
    );
    await tester.pump();

    expect(find.text('Sub target action setup'), findsOneWidget);
    expect(_label('Start date'), findsOneWidget);
    expect(_label('Planned start date'), findsOneWidget);
    expect(find.text('2026-10-16'), findsOneWidget);
    expect(find.text('2026-10-23'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('setup-overlap-0')), findsNothing);
    expect(find.byKey(const ValueKey<String>('setup-overlap-1')), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey<String>('action-content-0')),
      'Walk for 10 minutes',
    );
    final Finder visionToggle = find.byKey(
      const ValueKey<String>('sub-vision-toggle-1'),
    );
    await tester.ensureVisible(visionToggle);
    await tester.tap(visionToggle);
    await tester.pump();
    await tester.enterText(
      find.byKey(const ValueKey<String>('sub-vision-1')),
      'Exercise twice a week',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('action-content-1')),
      'Walk a little longer',
    );
    final Finder save = find.byKey(const ValueKey<String>('setup-primary'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
    final List<MainTarget> stored = await DriftMainTargetRepository(
      database,
      DriftScheduledSessionRepository(database),
    ).findByUserId(1);
    expect(stored, hasLength(1));
    expect(stored.single.subTargets.single.vision, 'Exercise twice a week');
    expect(stored.single.subTargets.single.goalConsecutiveCount, 7);
    expect(stored.single.sections.first.status, TargetStatus.inProgress);
    expect(stored.single.sections.last.status, TargetStatus.incomplete);
    expect(stored.single.sections.last.isFinal, isTrue);
    expect(
      stored.single.sections.first.action.definition.timeRange!.start,
      ClockTime(hour: 7, minute: 0),
    );
    expect(
      stored.single.sections.last.action.definition.timeRange!.start,
      ClockTime(hour: 7, minute: 0),
    );
    expect(stored.single.sections.first.action.startOn.day, 16);
    expect(stored.single.sections.last.action.startOn.day, 23);
  });

  testWidgets('later start dates follow the goal and cannot be picked', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 3200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(tester);

    await tester.tap(
      find.byKey(const ValueKey<String>('setup-add-sub-target')),
    );
    await tester.pump();
    expect(find.text('2026-10-23'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('action-start-date-1')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);

    final Finder goal = find.byKey(const ValueKey<String>('action-goal-0'));
    await tester.ensureVisible(goal);
    await tester.enterText(goal, '3');
    await tester.pump();

    expect(find.text('2026-10-16'), findsWidgets);
    expect(find.text('2026-10-19'), findsOneWidget);
    expect(find.text('2026-10-23'), findsNothing);
  });

  testWidgets('keeping an overlap with a saved main target saves it', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final database = await pumpAyumion(
      tester,
      targets: <MainTarget>[
        sampleMainTarget(
          sections: <Section>[
            sampleFinalSection(
              definition: timedDefinition(start: clock(7), end: clock(7, 15)),
            ),
          ],
        ),
      ],
    );

    await tester.tap(find.byKey(const ValueKey<String>('home-add-goal')));
    await tester.pumpAndSettle();
    expect(find.text('What do you want to become?'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('setup-overlap-0')),
      findsOneWidget,
    );
    expect(find.text('This time is close to another plan'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('vision-0')),
      'Read every night',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('action-content-0')),
      'Read one page aloud',
    );
    final Finder keep = find.byKey(
      const ValueKey<String>('setup-keep-overlap-0'),
    );
    await tester.ensureVisible(keep);
    await tester.tap(keep);
    await tester.pump();
    expect(find.byKey(const ValueKey<String>('setup-overlap-0')), findsNothing);

    final Finder save = find.byKey(const ValueKey<String>('setup-primary'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
    final List<MainTarget> stored = await DriftMainTargetRepository(
      database,
      DriftScheduledSessionRepository(database),
    ).findByUserId(1);
    expect(stored, hasLength(2));
    expect(
      stored.last.sections.single.action.definition.timeRange!.start,
      ClockTime(hour: 7, minute: 0),
    );
  });
}

Finder _label(String text) {
  return find.byWidgetPredicate((Widget widget) {
    if (widget is! Text) {
      return false;
    }
    final String? plain = widget.data ?? widget.textSpan?.toPlainText();
    return plain == text || plain == '$text *';
  });
}
