import 'package:ayumion/features/main_target/application/morning_exercise_main_target.dart';
import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:clock/clock.dart';
import 'package:test/test.dart';

void main() {
  const ReminderPlanner planner = ReminderPlanner();
  const SessionRules sessions = SessionRules();

  // 通知が発火され、通知のクリックでアプリが開くことを確認する。手順1から6。
  test('the 05:30 reminder stays due at 06:30 without being recomputed', () {
    final _DeviceClock device = _DeviceClock(DateTime(2026, 1, 1));
    withClock(device.clock, () {
      // 手順1。時刻を 2026/1/1 00:00 にする。
      expect(clock.now(), DateTime(2026, 1, 1));
      // 手順2。ファクトリでメインターゲットを作る。
      final MainTarget target = morningExerciseMainTarget();
      final CurrentState state = const AchievementCalculator().currentStateOf(
        target,
      );
      final Action walk = _action(target, '毎朝5分歩く');
      final ReminderNotification reminder = planner.plan(
        id: 1,
        action: walk,
        state: state,
        nowUtc: clock.now().toUtc(),
        utcOffset: clock.now().timeZoneOffset,
      );

      expect(reminder.title, '毎朝5分歩く');
      expect(reminder.body, planner.bodyFor(state));
      expect(reminder.notifyAt, DateTime(2026, 1, 1, 5, 30).toUtc());

      // 手順3。時刻を 2026/1/1 05:00 にする。
      device.current = DateTime(2026, 1, 1, 5);
      expect(clock.now(), DateTime(2026, 1, 1, 5));
      // 手順4。通知はまだ届かない。
      expect(_delivered(reminder, clock.now()), isFalse);

      // 手順5。時刻を 2026/1/1 06:30 にする。
      device.current = DateTime(2026, 1, 1, 6, 30);
      expect(clock.now(), DateTime(2026, 1, 1, 6, 30));
      // 手順6。00:00 に決めた 05:30 の通知が届いている。
      expect(_delivered(reminder, clock.now()), isTrue);
      expect(
        planner.nextNotifyAt(
          action: walk,
          nowUtc: clock.now().toUtc(),
          utcOffset: clock.now().timeZoneOffset,
        ),
        DateTime(2026, 1, 2, 5, 30).toUtc(),
      );
    });
  });

  // 通知が発火され、通知のクリックでアプリが開くことを確認する。手順6。
  // 1/1 06:30 に届くのは「毎朝5分歩く」だけで、段3は通知しない。
  test('only the first walk is due on January 1, and the third is silent', () {
    final MainTarget target = morningExerciseMainTarget();
    final CurrentState state = const AchievementCalculator().currentStateOf(
      target,
    );
    final DateTime midnight = DateTime(2026, 1, 1);
    final ReminderNotification later = planner.plan(
      id: 2,
      action: _action(target, '毎朝10分歩く'),
      state: state,
      nowUtc: midnight.toUtc(),
      utcOffset: midnight.timeZoneOffset,
    );
    expect(later.notifyAt, DateTime(2026, 1, 6, 5, 30).toUtc());
    expect(_delivered(later, DateTime(2026, 1, 1, 6, 30)), isFalse);
    expect(
      planner.nextNotifyAt(
        action: _action(target, '毎朝20分歩く'),
        nowUtc: midnight.toUtc(),
        utcOffset: midnight.timeZoneOffset,
      ),
      isNull,
    );
  });

  // 通知が発火され、通知のクリックでアプリが開くことを確認する。手順8。
  // 通知からアクションを完了できることを確認する。手順6の完了経路。
  test(
    'starting keeps the session open at 06:30, and completion can be from the notification',
    () {
      final Action walk = _action(morningExerciseMainTarget(), '毎朝5分歩く');
      final CalendarDate day = CalendarDate(year: 2026, month: 1, day: 1);
      final ScheduledSession planned = sessions.project(
        id: 1,
        userId: 1,
        sectionId: 1,
        actionId: walk.id,
        definition: walk.definition,
        executedOn: day,
      );
      // 手順8。06:30 は実施時間帯の外なので、着手した予定だけが実行中で開く。
      final DateTime at = DateTime(2026, 1, 1, 6, 30);
      expect(
        launchSessionIdAt(
          nowUtc: at.toUtc(),
          sessions: <ScheduledSession>[planned],
          utcOffset: at.timeZoneOffset,
        ),
        isNull,
      );

      final ScheduledSession started = sessions.markStarted(planned);
      expect(
        launchSessionIdAt(
          nowUtc: at.toUtc(),
          sessions: <ScheduledSession>[started],
          utcOffset: at.timeZoneOffset,
        ),
        started.id,
      );
      // 完了の手順6。完了経路は通知。
      final ScheduledSession completed = sessions.markCompleted(
        started,
        path: ActionCompletionPath.notification,
      );
      expect(completed.status, ScheduledActionStatus.completed);
      expect(completed.completionPath, ActionCompletionPath.notification);
    },
  );
}

final class _DeviceClock {
  _DeviceClock(this.current);

  DateTime current;
  late final Clock clock = Clock(() => current);
}

Action _action(MainTarget target, String content) {
  for (final Section section in target.sections) {
    if (section.action.definition.content == content) {
      return section.action;
    }
  }
  throw StateError(content);
}

/// 00:00 に決めた通知時刻を、あとから組み直さずに届いたか見る。
bool _delivered(ReminderNotification reminder, DateTime now) {
  return !reminder.notifyAt.isAfter(now.toUtc());
}
