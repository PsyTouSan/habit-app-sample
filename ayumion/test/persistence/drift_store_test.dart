import 'dart:io';

import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/drift_main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/repository/drift_scheduled_session_repository.dart';
import 'package:ayumion/features/user/index.dart';
import 'package:ayumion/features/user/infrastructure/device_timezone.dart';
import 'package:ayumion/features/user/infrastructure/repository/drift_user_repository.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:ayumion/shared/infrastructure/persistence_exception.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../domain/support/fixtures.dart';

void main() {
  late AppDatabase database;
  late _MutableTimezone timezones;
  late DriftUserRepository users;
  late DriftScheduledSessionRepository sessions;
  late DriftMainTargetRepository targets;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    timezones = _MutableTimezone('Asia/Tokyo');
    users = DriftUserRepository(database, timezones: timezones);
    sessions = DriftScheduledSessionRepository(database);
    targets = DriftMainTargetRepository(database, sessions);
  });

  tearDown(() => database.close());

  test('device timezone prefers a spaceless name', () {
    expect(
      deviceTimezoneLabel(
        reportedName: ' Asia/Tokyo ',
        offset: const Duration(hours: 9),
      ),
      'Asia/Tokyo',
    );
    expect(
      deviceTimezoneLabel(
        reportedName: 'Tokyo Standard Time',
        offset: const Duration(hours: 9),
      ),
      'UTC+09:00',
    );
    expect(
      deviceTimezoneLabel(
        reportedName: '',
        offset: const Duration(hours: -5, minutes: -30),
      ),
      'UTC-05:30',
    );
    expect(
      () => User(id: 1, timezone: const DeviceTimezoneSource().read()),
      returnsNormally,
    );
  });

  test('schema is version 4 and foreign keys are on', () async {
    expect(database.schemaVersion, 4);
    final row = await database.customSelect('PRAGMA foreign_keys').getSingle();
    expect(row.data.values.single, 1);
    final tables = await database
        .customSelect(
          "SELECT name FROM sqlite_master "
          "WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
        )
        .get();
    expect(
      tables.map((row) => row.read<String>('name')).toSet(),
      containsAll(<String>[
        'users',
        'main_targets',
        'sub_targets',
        'sections',
        'actions',
        'reminder_notifications',
        'scheduled_sessions',
      ]),
    );
  });

  test('one device user is created from the timezone and then kept', () async {
    expect(await users.findCurrent(), isNull);

    final User created = await users.ensureCurrent();
    expect(created, User(id: 1, timezone: 'Asia/Tokyo'));

    timezones.value = 'Europe/Madrid';
    expect(await users.ensureCurrent(), created);

    final DriftUserRepository fromDevice = DriftUserRepository(database);
    expect(await fromDevice.ensureCurrent(), created);

    await database.customStatement(
      "INSERT INTO users (id, timezone) VALUES (2, 'Europe/Madrid')",
    );
    expect(users.findCurrent(), throwsA(isA<PersistenceException>()));
  });

  test('a fresh database stores the timezone reported by the device', () async {
    final DriftUserRepository repository = DriftUserRepository(database);
    final User user = await repository.ensureCurrent();
    expect(user.id, 1);
    expect(user.timezone, const DeviceTimezoneSource().read());
    expect(await repository.ensureCurrent(), user);
  });

  test('main target round trip keeps the embedded definition', () async {
    await users.ensureCurrent();
    final MainTarget target = _sampleTarget();
    await targets.save(target);
    expect(await targets.findById(target.id), target);
    expect(await targets.findByUserId(target.userId), <MainTarget>[target]);

    final Section first = target.sections.first;
    final MainTarget updated = target.copyWith(
      sections: <Section>[
        first.copyWith(consecutiveCount: ConsecutiveCount(value: 5)),
        target.sections.last,
      ],
    );
    await targets.save(updated);
    expect(await targets.findById(target.id), updated);
  });

  test('a moved schedule anchor survives a round trip', () async {
    await users.ensureCurrent();
    final MainTarget target = _sampleTarget();
    final Section first = target.sections.first;
    final CalendarDate anchor = CalendarDate(year: 2026, month: 10, day: 30);
    final MainTarget moved = target.copyWith(
      sections: <Section>[
        first.copyWith(action: first.action.copyWith(scheduleAnchorOn: anchor)),
        target.sections.last,
      ],
    );
    await targets.save(moved);
    final MainTarget stored = (await targets.findById(target.id))!;
    expect(stored, moved);
    expect(stored.sections.first.action.anchorOn, anchor);
    expect(stored.sections.first.action.startOn, first.action.startOn);
  });

  test(
    'upgrading from version 2 fills the anchor with the start date',
    () async {
      final Directory directory = await Directory.systemTemp.createTemp(
        'ayumion_migration',
      );
      final File file = File('${directory.path}/ayumion.sqlite');
      final AppDatabase current = AppDatabase(NativeDatabase(file));
      await DriftUserRepository(current, timezones: timezones).ensureCurrent();
      final MainTarget target = _sampleTarget();
      await DriftMainTargetRepository(
        current,
        DriftScheduledSessionRepository(current),
      ).save(target);
      await current.customStatement(
        'ALTER TABLE actions DROP COLUMN schedule_anchor_on',
      );
      // v2 と v3 は行動内容とは別にアクション名を持っていた。
      await current.customStatement(
        "ALTER TABLE actions ADD COLUMN definition_name TEXT NOT NULL DEFAULT ''",
      );
      await current.customStatement(
        "ALTER TABLE scheduled_sessions ADD COLUMN definition_name TEXT NOT NULL DEFAULT ''",
      );
      await current.customStatement('PRAGMA user_version = 2');
      await current.close();

      final AppDatabase upgraded = AppDatabase(NativeDatabase(file));
      addTearDown(() async {
        await upgraded.close();
        await directory.delete(recursive: true);
      });
      final rows = await upgraded
          .customSelect('SELECT start_on, schedule_anchor_on FROM actions')
          .get();
      expect(rows, hasLength(target.sections.length));
      for (final row in rows) {
        expect(
          row.read<String>('schedule_anchor_on'),
          row.read<String>('start_on'),
        );
      }
      final MainTarget? reloaded = await DriftMainTargetRepository(
        upgraded,
        DriftScheduledSessionRepository(upgraded),
      ).findById(target.id);
      expect(reloaded, target);
    },
  );

  test('editing a definition leaves the copied session definition', () async {
    await users.ensureCurrent();
    final MainTarget target = _sampleTarget();
    await targets.save(target);
    final ActionDefinition original = target.sections.first.action.definition;
    final ScheduledSession session = const SessionRules().project(
      id: 1,
      userId: target.userId,
      sectionId: target.sections.first.id,
      actionId: target.sections.first.action.id,
      definition: original,
      executedOn: sampleDate(),
    );
    await sessions.save(session);

    final Section first = target.sections.first;
    final MainTarget renamed = target.copyWith(
      sections: <Section>[
        first.copyWith(
          action: first.action.copyWith(
            definition: original.copyWith(
              content: '音読する',
              notificationEnabled: false,
              remindLeadTime: null,
            ),
            reminder: null,
          ),
        ),
        target.sections.last,
      ],
    );
    await targets.save(renamed);

    final ScheduledSession? stored = await sessions.findById(session.id);
    expect(stored, session);
    final MainTarget? loaded = await targets.findById(target.id);
    expect(loaded!.sections.first.action.definition.content, '音読する');
    expect(loaded.sections.first.action.reminder, isNull);
    expect(loaded.sections.last.action.reminder, isNotNull);
  });

  test('deleting a main target keeps completed sessions only', () async {
    await users.ensureCurrent();
    final MainTarget target = _sampleTarget();
    await targets.save(target);
    const SessionRules rules = SessionRules();
    final ScheduledSession open = rules.project(
      id: 1,
      userId: 1,
      sectionId: 1,
      actionId: 1,
      definition: target.sections.first.action.definition,
      executedOn: sampleDate(),
    );
    final ScheduledSession started = rules.markStarted(
      rules.project(
        id: 2,
        userId: 1,
        sectionId: 1,
        actionId: 1,
        definition: target.sections.first.action.definition,
        executedOn: CalendarDate(year: 2026, month: 10, day: 16),
      ),
    );
    final ScheduledSession completed = rules.markCompleted(
      rules.project(
        id: 3,
        userId: 1,
        sectionId: 1,
        actionId: 1,
        definition: target.sections.last.action.definition,
        executedOn: CalendarDate(year: 2026, month: 10, day: 17),
      ),
      path: ActionCompletionPath.review,
    );
    await sessions.save(open);
    await sessions.save(started);
    await sessions.save(completed);

    await targets.delete(target.id);

    expect(await targets.findById(target.id), isNull);
    expect(await sessions.findById(open.id), isNull);
    expect(await sessions.findById(started.id), isNull);
    expect(await sessions.findByUserId(1), <ScheduledSession>[
      completed.copyWith(sectionId: null, actionId: null),
    ]);
  });

  test('two final sections may both omit a destination', () async {
    await users.ensureCurrent();
    await targets.save(_finalOnly(1));
    await targets.save(_finalOnly(2));
    expect((await targets.findByUserId(1)).map((MainTarget item) => item.id), [
      1,
      2,
    ]);
  });

  test('unique keys and foreign keys reject broken rows', () async {
    await users.ensureCurrent();
    await targets.save(_sampleTarget());

    await _expectConstraint(
      () => database.customStatement(
        'UPDATE sections SET stage = 1 WHERE id = 2',
      ),
      'UNIQUE',
    );
    await _expectConstraint(
      () => database.customStatement(
        'UPDATE sections SET destination_sub_target_id = 10 WHERE id = 2',
      ),
      'UNIQUE',
    );
    await _expectConstraint(
      () => database.customStatement(
        "INSERT INTO main_targets (id, user_id, vision, status) "
        "VALUES (9, 99, 'x', 'inProgress')",
      ),
      'FOREIGN KEY',
    );
  });

  test('saving a main target requires the user', () async {
    expect(
      () => targets.save(_finalOnly(1)),
      throwsA(isA<PersistenceException>()),
    );
  });
}

Future<void> _expectConstraint(
  Future<void> Function() action,
  String snippet,
) async {
  Object? caught;
  try {
    await action();
  } catch (error) {
    caught = error;
  }
  expect(caught, isNotNull);
  expect(caught.toString(), contains(snippet));
}

MainTarget _sampleTarget() {
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '毎日読む',
    status: TargetStatus.inProgress,
    subTargets: <SubTarget>[SubTarget(id: 10, goalConsecutiveCount: 5)],
    sections: <Section>[
      Section.towardSubTarget(
        id: 1,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        destinationAchieved: true,
        consecutiveCount: ConsecutiveCount(value: 4),
        accumulatedMissCount: AccumulatedMissCount(value: 1),
        allowedMissCount: AllowedMissCount(value: 2),
        lowestStageReliefCount: 3,
        overdueFoldedThrough: sampleDate(),
        status: TargetStatus.inProgress,
        action: Action(
          id: 1,
          startOn: sampleDate(),
          definition: timedDefinition(
            startText: '机に着いたら',
            endText: 'ページを閉じたら',
            notificationEnabled: true,
            remindLeadTime: RemindLeadTime(minutes: 15),
          ),
          reminder: ReminderNotification(
            id: 1,
            actionId: 1,
            title: '始める',
            body: '1ページ',
            notifyAt: DateTime.utc(2026, 10, 15, 8, 45),
          ),
        ),
      ),
      Section.towardMainTarget(
        id: 2,
        stage: Stage(value: 2),
        goalConsecutiveCount: 9,
        status: TargetStatus.incomplete,
        action: Action(
          id: 2,
          startOn: sampleDate(),
          definition: textDefinition(
            notificationEnabled: true,
            notificationTime: clock(21, 15),
          ),
          reminder: ReminderNotification(
            id: 2,
            actionId: 2,
            title: '夜',
            body: '歩く',
            notifyAt: DateTime.utc(2026, 10, 15, 21, 15),
          ),
        ),
      ),
    ],
  );
}

MainTarget _finalOnly(int id) {
  return MainTarget(
    id: id,
    userId: 1,
    vision: '目標$id',
    status: TargetStatus.inProgress,
    subTargets: <SubTarget>[],
    sections: <Section>[
      Section.towardMainTarget(
        id: id,
        stage: Stage(value: 1),
        status: TargetStatus.inProgress,
        action: sampleAction(id: id),
      ),
    ],
  );
}

final class _MutableTimezone implements TimezoneSource {
  _MutableTimezone(this.value);

  String value;

  @override
  String read() => value;
}
