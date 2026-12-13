import 'package:ayumion/features/main_target/application/complete_initial_setup.dart';
import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/achievement_calculator.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:test/test.dart';

import '../domain/support/fixtures.dart';

void main() {
  late MemoryUserRepository users;
  late MemoryMainTargetRepository targets;
  late CompleteInitialSetup setup;
  final DateTime now = DateTime.utc(2026, 10, 16);
  const Duration offset = Duration.zero;

  setUp(() {
    users = MemoryUserRepository();
    targets = MemoryMainTargetRepository();
    setup = CompleteInitialSetup(users, targets);
  });

  test('stores sections, a reminder, and a calculated ratio', () async {
    final List<MainTarget> saved = await setup.execute(
      drafts: <SetupMainTargetDraft>[
        SetupMainTargetDraft(
          vision: '  Read every day  ',
          subTargets: const <SetupSubTargetDraft>[
            SetupSubTargetDraft(
              vision: 'Finish chapter 1',
              goalConsecutiveCount: 3,
            ),
            SetupSubTargetDraft(vision: '   ', goalConsecutiveCount: 4),
          ],
          actions: <SetupActionDraft>[
            _timed(hour: 8, endHour: 8, endMinute: 30, goal: 3),
            _timed(
              hour: 9,
              endHour: 9,
              endMinute: 30,
              goal: 4,
            ),
            _timed(
              hour: 20,
              endHour: 20,
              endMinute: 30,
              goal: 9,
            ),
          ],
        ),
      ],
      nowUtc: now,
      utcOffset: offset,
    );

    expect(saved, hasLength(1));
    final MainTarget target = saved.single;
    expect(target.userId, 1);
    expect(target.vision, 'Read every day');
    expect(target.subTargets.map((sub) => sub.vision), <String?>[
      'Finish chapter 1',
      null,
    ]);
    expect(target.sections, hasLength(3));
    expect(target.sections[0].status.name, 'inProgress');
    expect(target.sections[0].destinationSubTargetId, target.subTargets[0].id);
    expect(target.sections[1].destinationSubTargetId, target.subTargets[1].id);
    expect(target.sections[1].status.name, 'incomplete');
    expect(target.sections[2].isFinal, isTrue);
    expect(target.sections[2].goalConsecutiveCount, 9);
    expect(const AchievementCalculator().ratioOf(target).denominator, 16);
    expect(target.sections[0].action.reminder, isNotNull);
    expect(target.sections[0].action.reminder!.title, 'Read one page');
    expect(target.sections[0].action.reminder!.body, '段1、連続0、達成0/16');
    expect(
      target.sections[0].action.reminder!.notifyAt,
      DateTime.utc(2026, 10, 17, 7, 30),
    );
    expect(await targets.findByUserId(1), saved);
  });

  test('words-only actions and touching times are saved', () async {
    final List<MainTarget> saved = await setup.execute(
      drafts: <SetupMainTargetDraft>[
        SetupMainTargetDraft(
          vision: 'Walk',
          subTargets: const <SetupSubTargetDraft>[
            SetupSubTargetDraft(vision: 'To the corner'),
          ],
          actions: <SetupActionDraft>[
            _text(),
            _timed(
              hour: 7,
              minute: 15,
              endHour: 7,
              endMinute: 30,
              notificationEnabled: false,
            ),
          ],
        ),
      ],
      nowUtc: now,
      utcOffset: offset,
    );

    expect(saved.single.sections.first.action.definition.timeRange, isNull);
    expect(saved.single.sections.first.action.reminder, isNotNull);
    expect(saved.single.sections.last.action.reminder, isNull);
    expect(
      saved.single.sections.last.action.definition.timeRange!.start.hour,
      7,
    );
  });

  test('saves overlapping sections inside one main target', () async {
    final List<MainTarget> saved = await setup.execute(
      drafts: <SetupMainTargetDraft>[
        SetupMainTargetDraft(
          vision: 'Exercise',
          subTargets: const <SetupSubTargetDraft>[
            SetupSubTargetDraft(vision: 'Twice a week'),
          ],
          actions: <SetupActionDraft>[
            _timed(hour: 7, endHour: 7, endMinute: 15),
            _timed(
              hour: 7,
              minute: 5,
              endHour: 7,
              endMinute: 20,
            ),
          ],
        ),
      ],
      nowUtc: now,
      utcOffset: offset,
    );

    expect(saved, hasLength(1));
    expect(
      saved.single.sections.first.action.definition.timeRange!.start.minute,
      0,
    );
    expect(
      saved.single.sections.last.action.definition.timeRange!.start.minute,
      5,
    );
  });

  test('saves a new target that overlaps a saved action', () async {
    users.current = User(id: 1, timezone: 'Asia/Tokyo');
    await targets.save(sampleMainTarget());

    final List<MainTarget> saved = await setup.execute(
      drafts: <SetupMainTargetDraft>[
        SetupMainTargetDraft(
          vision: 'Another goal',
          subTargets: const <SetupSubTargetDraft>[],
          actions: <SetupActionDraft>[
            _timed(
              hour: 9,
              minute: 15,
              endHour: 9,
              endMinute: 20,
            ),
          ],
        ),
      ],
      nowUtc: now,
      utcOffset: offset,
    );
    expect(
      saved.single.sections.single.action.definition.content,
      'Read one page',
    );
    expect(saved.single.id, isNot(1));
    expect(await targets.findByUserId(1), hasLength(2));
  });

  test(
    'rejects an empty vision, a bad section count, and an empty content',
    () async {
      await expectLater(
        setup.execute(
          drafts: const <SetupMainTargetDraft>[],
          nowUtc: now,
          utcOffset: offset,
        ),
        throwsA(
          isA<InitialSetupException>().having(
            (InitialSetupException error) => error.failure,
            'failure',
            InitialSetupFailure.noVision,
          ),
        ),
      );
      await expectLater(
        setup.execute(
          drafts: <SetupMainTargetDraft>[
            SetupMainTargetDraft(
              vision: 'Read',
              subTargets: const <SetupSubTargetDraft>[SetupSubTargetDraft()],
              actions: <SetupActionDraft>[_timed()],
            ),
          ],
          nowUtc: now,
          utcOffset: offset,
        ),
        throwsA(
          isA<InitialSetupException>().having(
            (InitialSetupException error) => error.failure,
            'failure',
            InitialSetupFailure.sectionMismatch,
          ),
        ),
      );
      await expectLater(
        setup.execute(
          drafts: <SetupMainTargetDraft>[
            SetupMainTargetDraft(
              vision: 'Read',
              subTargets: const <SetupSubTargetDraft>[],
              actions: <SetupActionDraft>[_timed(content: '   ')],
            ),
          ],
          nowUtc: now,
          utcOffset: offset,
        ),
        throwsA(
          isA<InitialSetupException>().having(
            (InitialSetupException error) => error.failure,
            'failure',
            InitialSetupFailure.invalidAction,
          ),
        ),
      );
      expect(await targets.findByUserId(1), isEmpty);
    },
  );
}

SetupActionDraft _timed({
  String content = 'Read one page',
  int hour = 9,
  int minute = 0,
  int endHour = 9,
  int endMinute = 30,
  int goal = 7,
  bool notificationEnabled = true,
}) {
  return SetupActionDraft(
    content: content,
    startOn: CalendarDate(year: 2026, month: 10, day: 17),
    kind: SetupConditionKind.time,
    startTime: ClockTime(hour: hour, minute: minute),
    endTime: ClockTime(hour: endHour, minute: endMinute),
    intervalDays: 1,
    notificationEnabled: notificationEnabled,
    remindLeadMinutes: notificationEnabled ? 30 : null,
    goalConsecutiveCount: goal,
  );
}

SetupActionDraft _text() {
  return SetupActionDraft(
    content: 'Walk to the corner',
    startOn: CalendarDate(year: 2026, month: 10, day: 17),
    kind: SetupConditionKind.text,
    startText: 'After leaving home',
    endText: 'At the corner',
    intervalDays: 1,
    notificationEnabled: true,
    notificationTime: ClockTime(hour: 8, minute: 0),
  );
}

final class MemoryUserRepository implements UserRepository {
  User? current;

  @override
  Future<User> ensureCurrent() async {
    return current ??= User(id: 1, timezone: 'Asia/Tokyo');
  }

  @override
  Future<User?> findCurrent() async => current;
}

final class MemoryMainTargetRepository implements MainTargetRepository {
  final List<MainTarget> stored = <MainTarget>[];

  @override
  Future<void> delete(int id) async {
    stored.removeWhere((MainTarget target) => target.id == id);
  }

  @override
  Future<MainTarget?> findById(int id) async {
    for (final MainTarget target in stored) {
      if (target.id == id) {
        return target;
      }
    }
    return null;
  }

  @override
  Future<List<MainTarget>> findByUserId(int userId) async {
    return stored
        .where((MainTarget target) => target.userId == userId)
        .toList();
  }

  @override
  Future<void> save(MainTarget target) async {
    stored.removeWhere((MainTarget item) => item.id == target.id);
    stored.add(target);
  }
}
