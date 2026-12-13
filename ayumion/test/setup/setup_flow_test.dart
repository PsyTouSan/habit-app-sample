import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

import '../domain/support/fixtures.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/application/setup_schedule.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_flow.dart';
import 'package:test/test.dart';

void main() {
  test('editing copies the saved main target into the form', () {
    final MainTarget target = sampleMainTarget();
    final SetupFlow flow = SetupFlow.editing(
      target,
      now: DateTime.utc(2026, 10, 16),
    );

    expect(flow.vision, '毎日読む');
    expect(flow.subTargets, isEmpty);
    expect(flow.actions, hasLength(1));
    final ActionEditor editor = flow.actions.single;
    expect(editor.content, '1ページ読む');
    expect(editor.startDateText, '2026-10-15');
    expect(editor.startTimeText, '09:00');
    expect(editor.endTimeText, '09:30');
    expect(editor.place, '机');
    expect(editor.intervalText, '1');
    expect(editor.goalText, '7');
    expect(editor.reminder, isFalse);
    expect(editor.startDateTouched, isTrue);
    expect(editor.persistedActionId, 1);
    expect(editor.persistedSectionId, 1);

    final SetupMainTargetDraft? draft = flow.toDraft();
    expect(draft, isNotNull);
    expect(draft!.id, 1);
    expect(draft.actions.single.actionId, 1);
    expect(draft.actions.single.sectionId, 1);
    expect(draft.actions.single.startOn.day, 15);
  });

  test('editing keeps a sub target vision with its action', () {
    final SubTarget chapter = SubTarget(
      id: 2,
      vision: '1章まで読む',
      goalConsecutiveCount: 3,
    );
    final MainTarget target = MainTarget(
      id: 8,
      userId: 1,
      vision: '毎日読む',
      subTargets: <SubTarget>[chapter],
      sections: <Section>[
        Section.towardSubTarget(
          id: 3,
          stage: Stage(value: 1),
          destinationSubTargetId: chapter.id,
          action: sampleAction(id: 4, definition: textDefinition()),
          status: TargetStatus.incomplete,
        ),
        sampleFinalSection(id: 5, stage: 2, actionId: 6),
      ],
      status: TargetStatus.inProgress,
    );
    final SetupFlow flow = SetupFlow.editing(
      target,
      now: DateTime.utc(2026, 10, 16),
    );

    expect(flow.subTargets.single.vision, '1章まで読む');
    expect(flow.subTargets.single.persistedId, 2);
    expect(flow.actions.first.kind, SetupConditionKind.text);
    expect(flow.actions.first.content, '角まで歩く');
    expect(flow.actions.first.startText, '家を出たら');
    expect(flow.actions.first.endText, '角まで歩いたら');
    expect(flow.actions.first.goalText, '3');
    expect(flow.actions.last.content, '1ページ読む');
    expect(flow.actions.last.persistedSectionId, 5);
    final SetupMainTargetDraft? draft = flow.toDraft();
    expect(draft!.id, 8);
    expect(draft.subTargets.single.id, 2);
    expect(draft.subTargets.single.vision, '1章まで読む');
    expect(draft.actions.first.actionId, 4);
    expect(draft.actions.last.sectionId, 5);
  });

  test('parses dates and times and moves list items', () {
    expect(parseClock('7:05'), ClockTime(hour: 7, minute: 5));
    expect(parseClock('24:00'), isNull);
    expect(parseClock('7:5'), isNull);
    expect(parseDate('2026-02-31'), isNull);
    expect(
      parseDate('2026-10-16'),
      CalendarDate(year: 2026, month: 10, day: 16),
    );
    expect(formatClock(ClockTime(hour: 0, minute: 0)), '00:00');
    expect(parseAtLeast('0', 1), isNull);
    expect(parseAtLeast('0', 0), 0);
    expect(moveListItem(<String>['a', 'b', 'c'], 0, 2), <String>[
      'b',
      'a',
      'c',
    ]);
    expect(moveListItem(<String>['a', 'b', 'c'], 2, 0), <String>[
      'c',
      'a',
      'b',
    ]);
  });

  test('one main target keeps a final action and optional sub targets', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 16));
    expect(flow.toDraft(), isNull);

    flow.vision = 'Read daily';
    flow.actions.single.content = 'Read one page';
    final SetupMainTargetDraft? alone = flow.toDraft();
    expect(alone, isNotNull);
    expect(alone!.subTargets, isEmpty);
    expect(alone.actions, hasLength(1));
    expect(alone.actions.single.goalConsecutiveCount, 7);
    expect(alone.actions.single.content, 'Read one page');

    flow.addSubTarget();
    flow.actions.first.content = 'Open the book';
    flow.subTargets.single.vision = '   ';
    final SetupMainTargetDraft? withSub = flow.toDraft();
    expect(withSub, isNotNull);
    expect(withSub!.subTargets, hasLength(1));
    expect(withSub.subTargets.single.vision, isNull);
    expect(withSub.subTargets.single.goalConsecutiveCount, 7);
    expect(withSub.actions, hasLength(2));
    expect(withSub.actions.last.content, 'Read one page');
  });

  test('sections of one main target may share a time', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 16));
    flow.addSubTarget();
    flow.actions.first.content = 'Walk for 10 minutes';
    flow.actions.last.content = 'Walk a little longer';

    expect(flow.overlapAt(0), isNull);
    expect(flow.overlapAt(1), isNull);
    expect(flow.actions.first.startTimeText, '07:00');
    expect(flow.actions.last.startTimeText, '07:00');
  });

  test('another main target warns until the time is accepted', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 16));
    flow.replaceExternal(<ExternalTimedAction>[
      ExternalTimedAction(
        name: 'Walk for 10 minutes',
        schedule: tryTimedSchedule(
          actionId: 4,
          startOn: CalendarDate(year: 2026, month: 10, day: 16),
          intervalDays: 1,
          start: ClockTime(hour: 7, minute: 0),
          end: ClockTime(hour: 7, minute: 15),
        )!,
      ),
    ]);

    final ActionOverlapNotice? notice = flow.overlapAt(0);
    expect(notice, isNotNull);
    expect(notice!.otherName, 'Walk for 10 minutes');
    expect(notice.otherStart, ClockTime(hour: 7, minute: 0));
    expect(notice.candidateStarts.first, ClockTime(hour: 0, minute: 0));
    expect(flow.hasUnacceptedOverlap, isTrue);

    expect(
      flow.actions.single.applyCandidate(notice.candidateStarts.first),
      isTrue,
    );
    expect(flow.overlapAt(0), isNull);
    flow.actions.single.startTimeText = '07:10';
    flow.actions.single.endTimeText = '07:25';
    expect(flow.overlapAt(0), isNotNull);
    flow.acceptOverlap(0);
    expect(flow.overlapAt(0), isNull);

    flow.actions.single.content = 'Read one page';
    flow.vision = 'Read';
    final SetupMainTargetDraft? draft = flow.toDraft();
    expect(draft, isNotNull);
    expect(draft!.actions.single.startTime!.hour, 7);
    expect(draft.actions.single.startTime!.minute, 10);
  });

  test('a text action does not warn about another main target', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 16));
    flow.actions.single.kind = SetupConditionKind.text;
    flow.replaceExternal(<ExternalTimedAction>[
      ExternalTimedAction(
        name: 'Walk',
        schedule: tryTimedSchedule(
          actionId: 4,
          startOn: CalendarDate(year: 2026, month: 10, day: 16),
          intervalDays: 1,
          start: ClockTime(hour: 7, minute: 0),
          end: ClockTime(hour: 7, minute: 15),
        )!,
      ),
    ]);
    expect(flow.overlapAt(0), isNull);
  });

  test('a later action takes its default start once', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 1));
    flow.addSubTarget();
    flow.addSubTarget();
    flow.actions[0].goalText = '7';
    flow.actions[0].intervalText = '1';
    flow.actions[1].goalText = '10';
    flow.actions[1].intervalText = '1';

    flow.lockStartDate(0);
    flow.lockStartDate(1);
    flow.lockStartDate(2);
    expect(flow.actions[0].startDateText, '2026-10-01');
    expect(flow.actions[1].startDateText, '2026-10-08');
    expect(flow.actions[2].startDateText, '2026-10-18');

    final String third = flow.actions[2].startDateText;
    flow.actions[0].goalText = '3';
    flow.lockStartDate(2);
    expect(flow.actions[2].startDateText, third);
  });

  test('an unreadable earlier goal keeps today and does not retry', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 16));
    flow.addSubTarget();
    flow.actions.first.goalText = '0';
    flow.lockStartDate(0);
    flow.lockStartDate(1);

    expect(flow.actions.last.startDateText, '2026-10-16');
    expect(flow.actions.last.startDateInitialized, isTrue);
    flow.actions.first.goalText = '7';
    flow.lockStartDate(1);
    expect(flow.actions.last.startDateText, '2026-10-16');
  });

  test('a touched start date stays when a sub target is inserted', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 16));
    flow.lockStartDate(0);
    flow.touchStartDate(0);
    flow.actions.single.startDateText = '2026-12-01';
    flow.addSubTarget();
    flow.lockPendingStartDates();

    expect(flow.actions.last.startDateText, '2026-12-01');
    expect(flow.actions.first.startDateText, '2026-10-16');
  });

  test('later start dates follow the first date, goals, and intervals', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 1));
    flow.addSubTarget();
    flow.addSubTarget();
    flow.actions[0].goalText = '7';
    flow.actions[0].intervalText = '1';
    flow.actions[1].goalText = '10';
    flow.actions[1].intervalText = '1';
    flow.recalculateLaterStartDates();

    expect(flow.actions[0].startDateText, '2026-10-01');
    expect(flow.actions[1].startDateText, '2026-10-08');
    expect(flow.actions[2].startDateText, '2026-10-18');

    flow.actions[0].startDateText = '2026-10-03';
    flow.recalculateLaterStartDates(fromIndex: 0);
    expect(flow.actions[0].startDateText, '2026-10-03');
    expect(flow.actions[1].startDateText, '2026-10-10');
    expect(flow.actions[2].startDateText, '2026-10-20');

    flow.actions[0].intervalText = '2';
    flow.recalculateLaterStartDates(fromIndex: 0);
    expect(flow.actions[1].startDateText, '2026-10-17');
    expect(flow.actions[2].startDateText, '2026-10-27');
  });

  test('a middle goal rewrites that stage and the ones after it', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 1));
    flow.addSubTarget();
    flow.addSubTarget();
    flow.actions[0].goalText = '7';
    flow.actions[0].intervalText = '1';
    flow.actions[1].goalText = '10';
    flow.actions[1].intervalText = '1';
    flow.recalculateLaterStartDates();

    flow.actions[1].goalText = '4';
    flow.recalculateLaterStartDates(fromIndex: 1);
    expect(flow.actions[0].startDateText, '2026-10-01');
    expect(flow.actions[1].startDateText, '2026-10-08');
    expect(flow.actions[2].startDateText, '2026-10-12');
  });

  test('an unreadable goal leaves later start dates as they are', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 1));
    flow.addSubTarget();
    flow.actions.first.goalText = '7';
    flow.recalculateLaterStartDates();
    expect(flow.actions.last.startDateText, '2026-10-08');

    flow.actions.first.goalText = '0';
    flow.recalculateLaterStartDates(fromIndex: 0);
    expect(flow.actions.last.startDateText, '2026-10-08');
  });

  test('editing a saved target does not rewrite start dates', () {
    final SetupFlow flow = SetupFlow.editing(
      sampleMainTarget(),
      now: DateTime.utc(2026, 10, 16),
    );
    flow.actions.single.goalText = '3';
    flow.recalculateLaterStartDates();
    expect(flow.actions.single.startDateText, '2026-10-15');
  });

  test('removing a sub target drops its action and keeps the final one', () {
    final SetupFlow flow = SetupFlow(now: DateTime.utc(2026, 10, 16));
    flow.addSubTarget();
    flow.addSubTarget();
    final ActionEditor finalAction = flow.actions.last;
    flow.removeSubTarget(0);

    expect(flow.subTargets, hasLength(1));
    expect(flow.actions, hasLength(2));
    expect(flow.actions.last, same(finalAction));
    flow.removeSubTarget(4);
    expect(flow.actions, hasLength(2));
  });
}
