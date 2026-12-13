import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/drift_main_target_repository.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_progress_header.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/repository/drift_scheduled_session_repository.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('a sub target opens its action editor and saves the changes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppDatabase database = await pumpAyumion(
      tester,
      targets: <MainTarget>[_target()],
    );

    await tester.tap(find.byKey(const ValueKey<String>('home-target-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Current status'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('detail-sub-target-11')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SetupProgressHeader), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('setup-action-target-menu')),
      findsNothing,
    );
    expect(find.text('Edit this action'), findsOneWidget);
    expect(find.text('Planned start date'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('action-save')), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(AppBar, 'Edit this action'),
        matching: find.byType(BackButtonIcon),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('detail-sub-target-10')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SetupProgressHeader), findsNothing);
    // 段1はもう始まっているので、開始日ではなく次回の予定日を見せる。
    expect(find.text('Next scheduled date'), findsOneWidget);
    expect(find.text('Planned start date'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey<String>('action-content')),
      '音読',
    );
    await tester.ensureVisible(find.text('7 times'));
    await tester.tap(find.text('7 times'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('action-goal')),
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('action-goal')),
      '4',
    );
    await tester.tap(find.byKey(const ValueKey<String>('action-save')));
    await tester.pumpAndSettle();

    expect(find.text('Edit this action'), findsNothing);
    expect(find.textContaining('Goal streak: 4'), findsOneWidget);

    final MainTarget? saved = await DriftMainTargetRepository(
      database,
      DriftScheduledSessionRepository(database),
    ).findById(1);
    final SubTarget subTarget = saved!.subTargets.firstWhere(
      (SubTarget item) => item.id == 10,
    );
    final Section section = saved.sections.firstWhere(
      (Section item) => item.destinationSubTargetId == 10,
    );
    expect(subTarget.goalConsecutiveCount, 4);
    expect(section.action.definition.content, '音読');
  });

  testWidgets('an achieved stage is shown without a save button', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(
      tester,
      targets: <MainTarget>[_achievedFirstStage()],
      now: () => _morning,
    );

    await _openEditor(tester, subTargetId: 10);

    expect(
      find.byKey(const ValueKey<String>('action-closed-notice')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey<String>('action-save')), findsNothing);
  });

  testWidgets('a goal below the current streak is rejected', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await pumpAyumion(
      tester,
      targets: <MainTarget>[_target(streak: 3)],
      now: () => _morning,
    );

    await _openEditor(tester, subTargetId: 10);
    await _enterGoal(tester, from: 7, to: '2');
    await tester.tap(find.byKey(const ValueKey<String>('action-save')));
    await tester.pumpAndSettle();

    expect(find.text("Can't be lower than your current streak."), findsWidgets);
    expect(find.text('Edit this action'), findsOneWidget);
  });

  testWidgets('a goal equal to the streak asks before reaching it', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppDatabase database = await pumpAyumion(
      tester,
      targets: <MainTarget>[_target(streak: 3)],
      now: () => _morning,
    );

    await _openEditor(tester, subTargetId: 10);
    await _enterGoal(tester, from: 7, to: '3');
    await tester.tap(find.byKey(const ValueKey<String>('action-save')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('action-goal-reached-dialog')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('action-goal-reached-confirm')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit this action'), findsNothing);
    final MainTarget saved = (await DriftMainTargetRepository(
      database,
      DriftScheduledSessionRepository(database),
    ).findById(1))!;
    expect(saved.sections.first.status, TargetStatus.completed);
    expect(saved.sections[1].status, TargetStatus.inProgress);
    expect(
      saved.subTargets
          .firstWhere((SubTarget item) => item.id == 10)
          .goalConsecutiveCount,
      3,
    );
  });

  testWidgets('a waiting stage can shift the stages after it', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppDatabase database = await pumpAyumion(
      tester,
      targets: <MainTarget>[_plannedTarget()],
      now: () => _morning,
    );

    await _openEditor(tester, subTargetId: 11);
    expect(find.text('Planned start date'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('action-shift-following')),
      findsNothing,
    );
    await _enterGoal(tester, from: 5, to: '8');

    expect(find.text('Later steps start 3 days later.'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('action-shift-following')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('action-save')));
    await tester.pumpAndSettle();

    final MainTarget saved = (await DriftMainTargetRepository(
      database,
      DriftScheduledSessionRepository(database),
    ).findById(1))!;
    expect(saved.sections[1].action.startOn, _secondStart);
    expect(
      saved.sections.last.action.startOn,
      CalendarDate(year: 2026, month: 10, day: 30),
    );
  });
}

/// 段1の開始日と同じ朝。過去の予定日がまだ無い。
final DateTime _morning = DateTime.utc(2026, 10, 15);

final CalendarDate _secondStart = CalendarDate(year: 2026, month: 10, day: 22);

Future<void> _openEditor(
  WidgetTester tester, {
  required int subTargetId,
}) async {
  await tester.tap(find.byKey(const ValueKey<String>('home-target-1')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Current status'));
  await tester.pumpAndSettle();
  await tester.tap(
    find.byKey(ValueKey<String>('detail-sub-target-$subTargetId')),
  );
  await tester.pumpAndSettle();
}

Future<void> _enterGoal(
  WidgetTester tester, {
  required int from,
  required String to,
}) async {
  await tester.ensureVisible(find.text('$from times'));
  await tester.tap(find.text('$from times'));
  await tester.pumpAndSettle();
  final Finder goal = find.byKey(const ValueKey<String>('action-goal'));
  await tester.ensureVisible(goal);
  await tester.enterText(goal, to);
  await tester.pumpAndSettle();
}

MainTarget _achievedFirstStage() {
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '毎日読む',
    subTargets: <SubTarget>[
      SubTarget(id: 10, vision: '1ページ', goalConsecutiveCount: 7),
      SubTarget(id: 11, vision: '章を終える', goalConsecutiveCount: 5),
    ],
    sections: <Section>[
      Section.towardSubTarget(
        id: 1,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        action: sampleAction(id: 1),
        consecutiveCount: ConsecutiveCount(value: 7),
        status: TargetStatus.completed,
      ),
      Section.towardSubTarget(
        id: 2,
        stage: Stage(value: 2),
        destinationSubTargetId: 11,
        action: sampleAction(
          id: 2,
          definition: timedDefinition().copyWith(content: '復習'),
        ),
        status: TargetStatus.inProgress,
      ),
      sampleFinalSection(
        id: 3,
        stage: 3,
        actionId: 3,
        status: TargetStatus.incomplete,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

/// 段2が10/22、段3が10/27に始まる予定の計画。
MainTarget _plannedTarget() {
  final MainTarget base = _target();
  final List<Section> sections = base.sections;
  return base.copyWith(
    sections: <Section>[
      sections[0],
      sections[1].copyWith(
        action: sections[1].action.copyWith(startOn: _secondStart),
      ),
      sections[2].copyWith(
        action: sections[2].action.copyWith(
          startOn: CalendarDate(year: 2026, month: 10, day: 27),
        ),
      ),
    ],
  );
}

MainTarget _target({int streak = 0}) {
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '毎日読む',
    subTargets: <SubTarget>[
      SubTarget(id: 10, vision: '1ページ', goalConsecutiveCount: 7),
      SubTarget(id: 11, vision: '章を終える', goalConsecutiveCount: 5),
    ],
    sections: <Section>[
      Section.towardSubTarget(
        id: 1,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        action: sampleAction(id: 1),
        consecutiveCount: ConsecutiveCount(value: streak),
        status: TargetStatus.inProgress,
      ),
      Section.towardSubTarget(
        id: 2,
        stage: Stage(value: 2),
        destinationSubTargetId: 11,
        action: sampleAction(
          id: 2,
          definition: timedDefinition().copyWith(content: '復習'),
        ),
        status: TargetStatus.incomplete,
      ),
      sampleFinalSection(
        id: 3,
        stage: 3,
        actionId: 3,
        status: TargetStatus.incomplete,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}
