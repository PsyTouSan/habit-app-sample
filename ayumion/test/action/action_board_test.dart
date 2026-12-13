import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import '../domain/support/fixtures.dart';

void main() {
  const ActionBoardBuilder builder = ActionBoardBuilder();
  const SessionRules rules = SessionRules();
  const Duration offset = Duration.zero;
  final CalendarDate today = CalendarDate(year: 2026, month: 10, day: 16);

  test('outside the window the next open day stays today', () {
    final ActionBoard board = builder.build(
      targets: <MainTarget>[sampleMainTarget()],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16),
      utcOffset: offset,
    );

    expect(board.openOnLaunch, isFalse);
    expect(board.focus, isNotNull);
    expect(board.focus!.running, isFalse);
    expect(board.focus!.definition.content, '1ページ読む');
    expect(board.focus!.scheduledOn, today);
    expect(board.focus!.sessionId, isNull);
    expect(board.later, hasLength(1));
    expect(
      board.later.single.scheduledOn,
      CalendarDate(year: 2026, month: 10, day: 17),
    );
  });

  test('a time window opens that occurrence without saving it', () {
    final ActionBoard board = builder.build(
      targets: <MainTarget>[sampleMainTarget()],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16, 9, 10),
      utcOffset: offset,
    );

    expect(board.openOnLaunch, isTrue);
    expect(board.focus!.scheduledOn, today);
    expect(board.focus!.running, isFalse);
    expect(board.focus!.sessionId, isNull);
  });

  test('a started session stays in front after its window', () {
    final MainTarget target = sampleMainTarget();
    final Section section = target.sections.single;
    final ScheduledSession started = rules.markStarted(
      rules.project(
        id: 3,
        userId: 1,
        sectionId: section.id,
        actionId: section.action.id,
        definition: section.action.definition,
        executedOn: CalendarDate(year: 2026, month: 10, day: 15),
      ),
    );
    final ActionBoard board = builder.build(
      targets: <MainTarget>[target],
      sessions: <ScheduledSession>[started],
      now: DateTime.utc(2026, 10, 16, 1),
      utcOffset: offset,
    );

    expect(board.openOnLaunch, isTrue);
    expect(board.focus!.running, isTrue);
    expect(board.focus!.sessionId, 3);
    expect(
      board.focus!.scheduledOn,
      CalendarDate(year: 2026, month: 10, day: 15),
    );
  });

  test('a completed day is skipped', () {
    final MainTarget target = sampleMainTarget();
    final Section section = target.sections.single;
    final ScheduledSession done = rules.markCompleted(
      rules.project(
        id: 5,
        userId: 1,
        sectionId: section.id,
        actionId: section.action.id,
        definition: section.action.definition,
        executedOn: today,
      ),
      path: ActionCompletionPath.app,
    );
    final ActionBoard board = builder.build(
      targets: <MainTarget>[target],
      sessions: <ScheduledSession>[done],
      now: DateTime.utc(2026, 10, 16, 9, 10),
      utcOffset: offset,
    );

    expect(board.openOnLaunch, isFalse);
    expect(
      board.focus!.scheduledOn,
      CalendarDate(year: 2026, month: 10, day: 17),
    );
  });

  test('nothing is scheduled before the schedule anchor', () {
    final MainTarget base = sampleMainTarget();
    final Section section = base.sections.single;
    final CalendarDate resume = CalendarDate(year: 2026, month: 10, day: 20);
    final MainTarget target = base.copyWith(
      sections: <Section>[
        section.copyWith(
          action: section.action.copyWith(scheduleAnchorOn: resume),
        ),
      ],
    );
    final ActionBoard board = builder.build(
      targets: <MainTarget>[target],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16, 9, 10),
      utcOffset: offset,
    );

    expect(board.openOnLaunch, isFalse);
    expect(board.focus!.scheduledOn, resume);
  });

  test('words-only actions do not open from the clock', () {
    final MainTarget walking = MainTarget(
      id: 2,
      userId: 1,
      vision: '歩く',
      subTargets: const <SubTarget>[],
      sections: <Section>[
        sampleFinalSection(id: 11, actionId: 11, definition: textDefinition()),
      ],
      status: TargetStatus.inProgress,
    );
    final ActionBoard board = builder.build(
      targets: <MainTarget>[walking],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16, 9, 10),
      utcOffset: offset,
    );

    expect(board.openOnLaunch, isFalse);
    expect(board.focus!.definition.content, '角まで歩く');
    expect(board.focus!.scheduledOn, today);
  });

  test('an overnight window belongs to the start day', () {
    final MainTarget target = MainTarget(
      id: 1,
      userId: 1,
      vision: '夜',
      subTargets: const <SubTarget>[],
      sections: <Section>[
        sampleFinalSection(
          definition: timedDefinition(start: clock(23, 30), end: clock(0, 30)),
        ),
      ],
      status: TargetStatus.inProgress,
    );
    final ActionBoard board = builder.build(
      targets: <MainTarget>[target],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16, 0, 10),
      utcOffset: offset,
    );

    expect(board.openOnLaunch, isTrue);
    expect(
      board.focus!.scheduledOn,
      CalendarDate(year: 2026, month: 10, day: 15),
    );
  });

  test('a requested main target stays in front of an open window', () {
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
    final List<MainTarget> targets = <MainTarget>[reading, walking];
    final DateTime now = DateTime.utc(2026, 10, 16, 9, 10);

    final ActionBoard openWindow = builder.build(
      targets: targets,
      sessions: const <ScheduledSession>[],
      now: now,
      utcOffset: offset,
    );
    expect(openWindow.openOnLaunch, isTrue);
    expect(openWindow.focus!.definition.content, '1ページ読む');

    final ActionBoard requested = builder.build(
      targets: targets,
      sessions: const <ScheduledSession>[],
      now: now,
      utcOffset: offset,
      focusMainTargetId: walking.id,
    );
    expect(requested.focus!.mainTargetId, walking.id);
    expect(requested.focus!.definition.content, '散歩');
    expect(requested.openOnLaunch, isFalse);
  });

  test('overlap warnings stay outside the same main target', () {
    final MainTarget first = sampleMainTarget();
    final MainTarget second = MainTarget(
      id: 2,
      userId: 1,
      vision: '歩く',
      subTargets: const <SubTarget>[],
      sections: <Section>[
        sampleFinalSection(
          id: 11,
          actionId: 11,
          definition: timedDefinition(start: clock(9), end: clock(9, 30)),
        ),
      ],
      status: TargetStatus.inProgress,
    );
    final Action action = first.sections.single.action;

    expect(
      scheduleWarning(
        mainTargetId: first.id,
        actionId: action.id,
        startOn: action.startOn,
        proposed: action.definition,
        targets: <MainTarget>[first],
      ),
      isNull,
    );
    expect(
      scheduleWarning(
        mainTargetId: first.id,
        actionId: action.id,
        startOn: action.startOn,
        proposed: action.definition,
        targets: <MainTarget>[first, second],
      ),
      isNotNull,
    );
  });
}
