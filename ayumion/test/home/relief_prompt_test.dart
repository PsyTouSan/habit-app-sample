import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/drift_main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/repository/drift_scheduled_session_repository.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  final CalendarDate start = CalendarDate(year: 2026, month: 10, day: 16);

  testWidgets('keeping the current goal closes the sheet', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final AppDatabase database = await pumpAyumion(
      tester,
      targets: <MainTarget>[_ready(start)],
      now: () => DateTime.utc(2026, 10, 17, 12),
    );

    expect(find.text('Want to make this a little easier?'), findsOneWidget);
    expect(find.text('Half the time'), findsOneWidget);
    expect(find.text('Once a week'), findsOneWidget);
    expect(find.text('Recommended'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey<String>('relief-keep')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey<String>('relief-sheet')), findsNothing);
    final MainTarget stored = await _stored(database);
    expect(
      stored.sections.single.action.definition.timeRange!.end,
      clock(9, 30),
    );
    expect(stored.sections.single.lowestStageReliefCount, 2);
  });

  testWidgets(
    'review opens the halved time and leaving keeps the saved definition',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final AppDatabase database = await pumpAyumion(
        tester,
        targets: <MainTarget>[_ready(start)],
        now: () => DateTime.utc(2026, 10, 17, 12),
      );

      await tester.tap(find.byKey(const ValueKey<String>('relief-review')));
      await tester.pumpAndSettle();

      expect(find.text('Edit this action'), findsOneWidget);
      expect(find.text('09:15'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.text('Edit this action'), findsNothing);
      final MainTarget stored = await _stored(database);
      expect(
        stored.sections.single.action.definition.timeRange!.end,
        clock(9, 30),
      );
    },
  );
}

MainTarget _ready(CalendarDate start) {
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '毎日読む',
    subTargets: const <SubTarget>[],
    sections: <Section>[
      Section.towardMainTarget(
        id: 1,
        stage: Stage(value: 1),
        goalConsecutiveCount: 1,
        action: sampleAction().copyWith(startOn: start),
        allowedMissCount: AllowedMissCount(value: 0),
        lowestStageReliefCount: 1,
        status: TargetStatus.inProgress,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

Future<MainTarget> _stored(AppDatabase database) async {
  final MainTarget? target = await DriftMainTargetRepository(
    database,
    DriftScheduledSessionRepository(database),
  ).findById(1);
  return target!;
}
