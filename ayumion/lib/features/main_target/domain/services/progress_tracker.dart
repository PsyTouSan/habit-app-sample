import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/relief_result.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 完了・締切超過・救済のあと。救済が無ければ [relief] は null。
final class ProgressResult {
  const ProgressResult({required this.mainTarget, this.relief});

  final MainTarget mainTarget;
  final ReliefResult? relief;
}

/// 連続回数、未完了連続回数、救済を区間1件に適用する。
final class ProgressTracker {
  const ProgressTracker();

  /// 進行中の区間を1回完了する。未完了連続回数は 0 に戻す。
  ///
  /// 連続回数が N に達したら区間を完了にし、次の段を唯一の進行中にする。
  /// 次が無ければメインターゲットを完了にする。
  /// 開いた段の予定は、[today] より前から数えない。
  ProgressResult recordCompletion(
    MainTarget target, {
    required int sectionId,
    required CalendarDate today,
  }) {
    final Section section = _inProgress(target, sectionId);
    final int goal = goalConsecutiveCountOf(target, section);
    final Section counted = section.copyWith(
      consecutiveCount: ConsecutiveCount(
        value: section.consecutiveCount.value + 1,
      ),
      accumulatedMissCount: AccumulatedMissCount(),
    );
    if (counted.consecutiveCount.value < goal) {
      return ProgressResult(mainTarget: _replaceSection(target, counted));
    }
    return ProgressResult(mainTarget: advance(target, counted, today: today));
  }

  /// 締切を過ぎた未完了を1回数える。中断だけでは呼ばない。
  ///
  /// 未完了許容回数までなら連続回数を維持し、未完了連続回数だけ増やす。
  /// 超えたその区間だけ救済する。連続回数が2以上なら1つ下げ、1以下なら段を下げる。
  /// 救済のあと未完了連続回数は許容回数のままにし、次の未完了でもう一度救済する。
  ProgressResult recordOverdue(
    MainTarget target, {
    required int sectionId,
    required CalendarDate today,
  }) {
    final Section section = _inProgress(target, sectionId);
    final int nextMiss = section.accumulatedMissCount.value + 1;
    if (nextMiss <= section.allowedMissCount.value) {
      return ProgressResult(
        mainTarget: _replaceSection(
          target,
          section.copyWith(
            accumulatedMissCount: AccumulatedMissCount(value: nextMiss),
          ),
        ),
      );
    }
    return _relieve(target, section);
  }

  /// 残っている完了実績から連続回数と未完了連続回数を引き直す。
  ///
  /// N と段、到達先の達成済みは変えない。救済は再適用しない。
  /// [overdueSessionIds] に入った未完了だけを、締め切り超過として数える。
  MainTarget recountStreak(
    MainTarget target, {
    required int sectionId,
    required List<ScheduledSession> sessions,
    required Set<int> overdueSessionIds,
  }) {
    final Section section = _section(target, sectionId);
    final List<ScheduledSession> owned =
        sessions
            .where((ScheduledSession session) => session.sectionId == sectionId)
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
    for (final ScheduledSession session in owned) {
      if (session.status == ScheduledActionStatus.completed) {
        streak += 1;
        misses = 0;
        continue;
      }
      if (!overdueSessionIds.contains(session.id)) {
        continue;
      }
      misses += 1;
      if (misses > section.allowedMissCount.value) {
        streak = 0;
        misses = 0;
      }
    }
    return _replaceSection(
      target,
      section.copyWith(
        consecutiveCount: ConsecutiveCount(value: streak),
        accumulatedMissCount: AccumulatedMissCount(value: misses),
      ),
    );
  }

  /// 振り返りのあと、残った実績から引き直し、進行中で N 以上なら段を1回進める。
  ///
  /// 完了済みの区間は連続回数だけ更新する。N、段、救済は変えない。
  MainTarget recountAndCloseGoal(
    MainTarget target, {
    required int sectionId,
    required List<ScheduledSession> sessions,
    required Set<int> overdueSessionIds,
    required CalendarDate today,
  }) {
    final MainTarget recounted = recountStreak(
      target,
      sectionId: sectionId,
      sessions: sessions,
      overdueSessionIds: overdueSessionIds,
    );
    final Section section = _section(recounted, sectionId);
    if (section.status != TargetStatus.inProgress) {
      return recounted;
    }
    final int goal = goalConsecutiveCountOf(recounted, section);
    if (section.consecutiveCount.value < goal) {
      return recounted;
    }
    return advance(recounted, section, today: today);
  }

  ProgressResult _relieve(MainTarget target, Section section) {
    final int reliefCount = section.lowestStageReliefCount + 1;
    final bool suggestLowerHurdle = reliefCount >= 2;
    final Section counted = section.copyWith(
      accumulatedMissCount: AccumulatedMissCount(
        value: section.allowedMissCount.value,
      ),
      lowestStageReliefCount: reliefCount,
    );
    if (section.consecutiveCount.value >= 2) {
      return _lowerStreak(target, counted, suggestLowerHurdle);
    }
    final bool lowest = section.stage.value == 1;
    final bool onlyOne = target.sections.length == 1;
    if (!lowest && !onlyOne) {
      return _lowerStage(target, counted, suggestLowerHurdle);
    }
    return _continueSame(target, counted, suggestLowerHurdle);
  }

  /// 進行中の連続回数を1つ下げる。目標連続回数は変えない。
  ProgressResult _lowerStreak(
    MainTarget target,
    Section section,
    bool suggestLowerHurdle,
  ) {
    final int next = section.consecutiveCount.value - 1;
    return ProgressResult(
      mainTarget: _replaceSection(
        target,
        section.copyWith(consecutiveCount: ConsecutiveCount(value: next)),
      ),
      relief: ReliefResult.lowerGoal(
        nextGoalConsecutiveCount: next,
        suggestLowerHurdle: suggestLowerHurdle,
      ),
    );
  }

  ProgressResult _lowerStage(
    MainTarget target,
    Section failed,
    bool suggestLowerHurdle,
  ) {
    final Section previous = _sectionAtStage(target, failed.stage.value - 1);
    final Section closed = failed.copyWith(status: TargetStatus.incomplete);
    final int kept = goalConsecutiveCountOf(target, previous);
    final Section reopened = previous.copyWith(
      status: TargetStatus.inProgress,
      consecutiveCount: ConsecutiveCount(value: kept),
      accumulatedMissCount: AccumulatedMissCount(
        value: previous.allowedMissCount.value,
      ),
    );
    return ProgressResult(
      mainTarget: _replaceSections(target, <Section>[closed, reopened]),
      relief: ReliefResult.lowerStage(
        nextStage: previous.stage,
        suggestLowerHurdle: suggestLowerHurdle,
      ),
    );
  }

  ProgressResult _continueSame(
    MainTarget target,
    Section section,
    bool suggestLowerHurdle,
  ) {
    return ProgressResult(
      mainTarget: _replaceSection(target, section),
      relief: ReliefResult.continueSameAction(
        suggestLowerHurdle: suggestLowerHurdle,
      ),
    );
  }

  /// [finished] を完了にし、次の段を進行中にする。次が無ければメインターゲットを完了にする。
  ///
  /// 開いた段の起点日が [today] より前なら [today] にする。開始日は変えない。
  MainTarget advance(
    MainTarget target,
    Section finished, {
    required CalendarDate today,
  }) {
    final Section done = finished.copyWith(status: TargetStatus.completed);
    final int nextStage = finished.stage.value + 1;
    Section? next;
    for (final Section section in target.sections) {
      if (section.stage.value == nextStage) {
        next = section;
        break;
      }
    }
    if (next == null) {
      return _rebuild(
        target,
        sections: _swap(target.sections, <Section>[done]),
        status: TargetStatus.completed,
      );
    }
    final Section opened = _openOn(
      next.copyWith(status: TargetStatus.inProgress),
      today,
    );
    return _rebuild(
      target,
      sections: _swap(target.sections, <Section>[done, opened]),
    );
  }

  Section _openOn(Section section, CalendarDate today) {
    final Action action = section.action;
    if (calendarDayNumber(action.anchorOn) >= calendarDayNumber(today)) {
      return section;
    }
    return section.copyWith(action: action.copyWith(scheduleAnchorOn: today));
  }

  Section _inProgress(MainTarget target, int sectionId) {
    final Section section = _section(target, sectionId);
    if (section.status != TargetStatus.inProgress) {
      throw DomainInvariantException('進行中の区間だけを、完了または締め切り超過にできます。');
    }
    return section;
  }

  Section _section(MainTarget target, int sectionId) {
    for (final Section section in target.sections) {
      if (section.id == sectionId) {
        return section;
      }
    }
    throw DomainInvariantException('区間が見つかりません。');
  }

  Section _sectionAtStage(MainTarget target, int stage) {
    for (final Section section in target.sections) {
      if (section.stage.value == stage) {
        return section;
      }
    }
    throw DomainInvariantException('段が見つかりません。');
  }

  MainTarget _replaceSection(MainTarget target, Section section) {
    return _rebuild(
      target,
      sections: _swap(target.sections, <Section>[section]),
    );
  }

  MainTarget _replaceSections(MainTarget target, List<Section> sections) {
    return _rebuild(target, sections: _swap(target.sections, sections));
  }

  List<Section> _swap(List<Section> current, List<Section> updates) {
    final Map<int, Section> byId = <int, Section>{
      for (final Section section in updates) section.id: section,
    };
    return <Section>[
      for (final Section section in current) byId[section.id] ?? section,
    ];
  }

  MainTarget _rebuild(
    MainTarget target, {
    List<SubTarget>? subTargets,
    List<Section>? sections,
    TargetStatus? status,
  }) {
    return MainTarget(
      id: target.id,
      userId: target.userId,
      vision: target.vision,
      subTargets: subTargets ?? target.subTargets,
      sections: sections ?? target.sections,
      status: status ?? target.status,
    );
  }
}
