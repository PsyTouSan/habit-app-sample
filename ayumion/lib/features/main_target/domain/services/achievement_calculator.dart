import 'package:ayumion/features/main_target/domain/models/current_state.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// その日の完了数と、その日に実行されるべき数。保存しない。
final class DailyAchievement {
  const DailyAchievement({required this.completed, required this.scheduled});

  final int completed;
  final int scheduled;

  double get fraction => scheduled == 0 ? 0 : completed / scheduled;
}

/// 達成割合、現在状況、日次達成割合をその都度計算する。
final class AchievementCalculator {
  const AchievementCalculator();

  /// 分母は全区間の目標連続回数の合計。最終区間の N も含める。
  ///
  /// 分子は、達成済みの区間をその N、進行中の区間を連続回数（N が上限）で数える。
  /// 段を下げて再び進行中になっても、到達済みの区間は N のまま数える。
  AchievementRatio ratioOf(MainTarget target) {
    var denominator = 0;
    var numerator = 0;
    for (final Section section in target.sections) {
      final int goal = goalConsecutiveCountOf(target, section);
      denominator += goal;
      if (section.status == TargetStatus.inProgress) {
        final int capped = section.consecutiveCount.value > goal
            ? goal
            : section.consecutiveCount.value;
        numerator += capped;
      } else if (section.destinationAchieved ||
          section.status == TargetStatus.completed) {
        numerator += goal;
      }
    }
    if (denominator == 0) {
      return AchievementRatio(numerator: 0, denominator: 0);
    }
    if (numerator > denominator) {
      numerator = denominator;
    }
    return AchievementRatio(numerator: numerator, denominator: denominator);
  }

  /// 進行中の区間の段と、その区間内の連続回数。無ければ最終区間を使う。
  ///
  /// ここでの連続回数は、その区間の中だけで N に向かって数えた値である。
  /// ホームに出す継続は [runningStreakOf] を使う。
  CurrentState currentStateOf(MainTarget target) {
    final Section active = _activeSection(target);
    return CurrentState(
      mainTargetId: target.id,
      consecutiveCount: active.consecutiveCount,
      stage: active.stage,
      achievementRatio: ratioOf(target),
    );
  }

  /// ホームに出す継続。区間を達成して次へ進んでも、リセットしない。
  ///
  /// 完了のたびに 1 増える。締切を過ぎた未完了は、その区間の未完了許容回数まで
  /// 維持し、超えたら 0 に戻す。今日の未完了で、まだ締切前のものは数えない。
  int runningStreakOf(
    MainTarget target, {
    required List<ScheduledSession> sessions,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) {
    final Map<int, Section> sections = <int, Section>{
      for (final Section section in target.sections) section.id: section,
    };
    final CalendarDate today = calendarDateAt(nowUtc, utcOffset);
    final int todayNumber = calendarDayNumber(today);
    final List<ScheduledSession> owned =
        sessions
            .where((ScheduledSession session) {
              final int? sectionId = session.sectionId;
              return sectionId != null && sections.containsKey(sectionId);
            })
            .toList()
          ..sort((ScheduledSession left, ScheduledSession right) {
            final int byDate = calendarDayNumber(
              left.executedOn,
            ).compareTo(calendarDayNumber(right.executedOn));
            if (byDate != 0) {
              return byDate;
            }
            return left.id.compareTo(right.id);
          });
    var streak = 0;
    var misses = 0;
    int? sectionId;
    for (final ScheduledSession session in owned) {
      final int day = calendarDayNumber(session.executedOn);
      if (day > todayNumber) {
        continue;
      }
      final bool completed = session.status == ScheduledActionStatus.completed;
      if (!completed &&
          !scheduledDayHasPassed(
            date: session.executedOn,
            definition: session.definition,
            today: today,
            nowUtc: nowUtc,
            utcOffset: utcOffset,
          )) {
        continue;
      }
      if (session.sectionId != sectionId) {
        misses = 0;
        sectionId = session.sectionId;
      }
      if (completed) {
        streak += 1;
        misses = 0;
        continue;
      }
      misses += 1;
      final Section section = sections[session.sectionId]!;
      if (misses > section.allowedMissCount.value) {
        streak = 0;
        misses = 0;
      }
    }
    return streak;
  }

  /// その日の予定を等しい重みで数える。予定が無ければ割合は 0。
  DailyAchievement dailyOf(List<ScheduledSession> sessions, CalendarDate date) {
    var scheduled = 0;
    var completed = 0;
    for (final ScheduledSession session in sessions) {
      if (session.executedOn != date) {
        continue;
      }
      scheduled += 1;
      if (session.status == ScheduledActionStatus.completed) {
        completed += 1;
      }
    }
    return DailyAchievement(completed: completed, scheduled: scheduled);
  }

  Section _activeSection(MainTarget target) {
    for (final Section section in target.sections) {
      if (section.status == TargetStatus.inProgress) {
        return section;
      }
    }
    for (final Section section in target.sections) {
      if (section.isFinal) {
        return section;
      }
    }
    throw DomainInvariantException('メインターゲットへ向かう最終区間は1つです。');
  }
}
