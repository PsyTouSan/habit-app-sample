import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/services/progress_tracker.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 途中変更の対象区間が、いまどの扱いか。
enum RevisionPhase {
  /// まだ開いていない段、または最初の予定日が来ていない進行中の段。
  notStarted,

  /// 予定が始まっている進行中の区間。過去の予定は固定し、これから先だけ変える。
  running,

  /// 完了した区間。開始日・頻度・N は変えない。
  closed,
}

/// 利用者が保存しようとしている、アクション1件の新しい内容。
final class ActionRevision {
  const ActionRevision({
    required this.definition,
    required this.goalConsecutiveCount,
    this.startOn,
    this.confirmGoalReached = false,
    this.shiftFollowing = false,
  });

  final ActionDefinition definition;

  /// 途中区間ではサブターゲット側、最終区間では区間側の N。
  final int goalConsecutiveCount;

  /// [RevisionPhase.notStarted] では開始日、[RevisionPhase.running] では次回の予定日。
  /// null なら変えない。
  final CalendarDate? startOn;

  /// N を連続回数と同じにして区間を達成することを、利用者が了承したか。
  final bool confirmGoalReached;

  /// 後ろにある未実施の区間の開始日を、区間の終わりの日の差だけずらすか。
  final bool shiftFollowing;
}

/// 途中変更を当てはめた結果。
final class ActionRevisionOutcome {
  const ActionRevisionOutcome({
    required this.mainTarget,
    required this.sectionId,
    required this.previousDefinition,
    this.frozenDates = const <CalendarDate>[],
    this.goalConfirmationRequired = false,
  });

  /// 達成の確認が必要なときは、変更前のまま。
  final MainTarget mainTarget;
  final int sectionId;

  /// 変更前の定義。固定する予定にコピーする。
  final ActionDefinition previousDefinition;

  /// 変更前の起点日・頻度で数えた、今日までの予定日。記録の無い日を未完了として残す。
  final List<CalendarDate> frozenDates;

  /// N が連続回数と同じで、まだ了承されていない。
  final bool goalConfirmationRequired;
}

/// アクションの開始日・頻度・N の途中変更を、区間の状態ごとのルールで当てはめる。
///
/// 変更はこれから先の予定にだけ効く。過去の実績・予定・達成済みの区間は書き換えない。
/// リマインダーは作り直すため外す。
final class ActionRevisionPolicy {
  const ActionRevisionPolicy();

  RevisionPhase phaseOf(Section section, {required CalendarDate today}) {
    switch (section.status) {
      case TargetStatus.completed:
        return RevisionPhase.closed;
      case TargetStatus.incomplete:
        return RevisionPhase.notStarted;
      case TargetStatus.inProgress:
        final Action action = section.action;
        final bool waiting =
            action.scheduleAnchorOn == null &&
            calendarDayNumber(today) < calendarDayNumber(action.startOn);
        return waiting ? RevisionPhase.notStarted : RevisionPhase.running;
    }
  }

  /// 進行中の区間で入力できる N の下限。連続回数と1の大きいほう。
  int minimumGoalOf(Section section, {required CalendarDate today}) {
    if (phaseOf(section, today: today) != RevisionPhase.running) {
      return 1;
    }
    final int streak = section.consecutiveCount.value;
    return streak > 1 ? streak : 1;
  }

  /// 「後続もずらす」でずらす日数。選べないときは null。
  ///
  /// 未実施の区間で、後ろに未実施の区間があるときだけ選べる。
  int? followingShiftDays(
    MainTarget target, {
    required int actionId,
    required ActionRevision revision,
    required CalendarDate today,
  }) {
    final Section section = _sectionByAction(target, actionId);
    if (phaseOf(section, today: today) != RevisionPhase.notStarted) {
      return null;
    }
    if (_following(target, section).isEmpty) {
      return null;
    }
    return _spanEndShift(target, section, revision);
  }

  ActionRevisionOutcome revise(
    MainTarget target, {
    required int actionId,
    required ActionRevision revision,
    required CalendarDate today,
  }) {
    if (revision.goalConsecutiveCount < 1) {
      throw DomainInvariantException('目標連続回数は1以上です。');
    }
    final Section section = _sectionByAction(target, actionId);
    switch (phaseOf(section, today: today)) {
      case RevisionPhase.closed:
        return _reviseClosed(target, section, revision);
      case RevisionPhase.notStarted:
        return _reviseNotStarted(target, section, revision, today);
      case RevisionPhase.running:
        return _reviseRunning(target, section, revision, today);
    }
  }

  ActionRevisionOutcome _reviseClosed(
    MainTarget target,
    Section section,
    ActionRevision revision,
  ) {
    final Action action = section.action;
    final CalendarDate? startOn = revision.startOn;
    final bool moved = startOn != null && startOn != action.startOn;
    final bool reinterval =
        revision.definition.interval != action.definition.interval;
    final bool regoal =
        revision.goalConsecutiveCount !=
        goalConsecutiveCountOf(target, section);
    if (moved || reinterval || regoal || revision.shiftFollowing) {
      throw DomainInvariantException('完了した区間の開始日・頻度・目標連続回数は変えられません。');
    }
    final Section updated = section.copyWith(
      action: Action(
        id: action.id,
        startOn: action.startOn,
        definition: revision.definition,
        scheduleAnchorOn: action.scheduleAnchorOn,
      ),
    );
    return ActionRevisionOutcome(
      mainTarget: _swap(target, <Section>[updated]),
      sectionId: section.id,
      previousDefinition: action.definition,
    );
  }

  ActionRevisionOutcome _reviseNotStarted(
    MainTarget target,
    Section section,
    ActionRevision revision,
    CalendarDate today,
  ) {
    final Action action = section.action;
    final CalendarDate startOn = revision.startOn ?? action.startOn;
    final bool moved = startOn != action.startOn;
    if (moved && calendarDayNumber(startOn) < calendarDayNumber(today)) {
      throw DomainInvariantException('開始日は今日以降にします。');
    }
    final Section updated = section.copyWith(
      action: Action(
        id: action.id,
        startOn: startOn,
        definition: revision.definition,
        scheduleAnchorOn: moved ? null : action.scheduleAnchorOn,
      ),
    );
    final List<Section> changes = <Section>[updated];
    if (revision.shiftFollowing) {
      final int days = _spanEndShift(target, section, revision);
      for (final Section later in _following(target, section)) {
        changes.add(_shifted(later, days, today));
      }
    }
    return ActionRevisionOutcome(
      mainTarget: _withGoal(
        _swap(target, changes),
        updated,
        revision.goalConsecutiveCount,
      ),
      sectionId: section.id,
      previousDefinition: action.definition,
    );
  }

  ActionRevisionOutcome _reviseRunning(
    MainTarget target,
    Section section,
    ActionRevision revision,
    CalendarDate today,
  ) {
    if (revision.shiftFollowing) {
      throw DomainInvariantException('後続をずらせるのは、未実施の区間を変えたときだけです。');
    }
    final Action action = section.action;
    final int goal = revision.goalConsecutiveCount;
    final int streak = section.consecutiveCount.value;
    final bool regoal = goal != goalConsecutiveCountOf(target, section);
    if (regoal && goal < minimumGoalOf(section, today: today)) {
      throw DomainInvariantException('目標連続回数は、いまの連続回数より小さくできません。');
    }
    final bool reached = regoal && goal == streak;
    if (reached && !revision.confirmGoalReached) {
      return ActionRevisionOutcome(
        mainTarget: target,
        sectionId: section.id,
        previousDefinition: action.definition,
        goalConfirmationRequired: true,
      );
    }
    final CalendarDate? resumeOn = revision.startOn;
    if (resumeOn != null &&
        calendarDayNumber(resumeOn) < calendarDayNumber(today)) {
      throw DomainInvariantException('次回の予定日は今日以降にします。');
    }
    final ActionInterval previousInterval = action.definition.interval;
    final bool reinterval = revision.definition.interval != previousInterval;
    CalendarDate anchor = action.anchorOn;
    List<CalendarDate> frozen = const <CalendarDate>[];
    CalendarDate? cursor = section.overdueFoldedThrough;
    if (resumeOn != null || reinterval) {
      frozen = scheduledDatesThrough(
        startOn: action.anchorOn,
        interval: previousInterval,
        from: action.anchorOn,
        through: today,
      );
      anchor =
          resumeOn ??
          _anchorAfterInterval(
            previous: action.anchorOn,
            frozen: frozen,
            interval: revision.definition.interval,
            today: today,
          );
      cursor = _later(cursor, plusCalendarDays(anchor, -1));
    }
    final Section updated = section.copyWith(
      action: Action(
        id: action.id,
        startOn: action.startOn,
        definition: revision.definition,
        scheduleAnchorOn: anchor,
      ),
      overdueFoldedThrough: cursor,
    );
    MainTarget revised = _withGoal(
      _swap(target, <Section>[updated]),
      updated,
      goal,
    );
    if (reached) {
      revised = const ProgressTracker().advance(
        revised,
        _sectionByAction(revised, action.id),
        today: today,
      );
    }
    return ActionRevisionOutcome(
      mainTarget: revised,
      sectionId: section.id,
      previousDefinition: action.definition,
      frozenDates: frozen,
    );
  }

  /// 変更前の頻度で今日以前に最後だった予定日に、新しい頻度を足す。
  ///
  /// 今日以前になるなら明日。今日以前に予定日が無ければ、変更前の起点日のまま。
  CalendarDate _anchorAfterInterval({
    required CalendarDate previous,
    required List<CalendarDate> frozen,
    required ActionInterval interval,
    required CalendarDate today,
  }) {
    if (frozen.isEmpty) {
      return previous;
    }
    final CalendarDate next = nextScheduledDate(
      scheduledOn: frozen.last,
      interval: interval,
    );
    if (calendarDayNumber(next) <= calendarDayNumber(today)) {
      return plusCalendarDays(today, 1);
    }
    return next;
  }

  /// 区間の終わりの日（開始日 + N × 頻度）が、変更前と後でどれだけ動くか。
  int _spanEndShift(
    MainTarget target,
    Section section,
    ActionRevision revision,
  ) {
    final Action action = section.action;
    final int before =
        calendarDayNumber(action.startOn) +
        goalConsecutiveCountOf(target, section) *
            action.definition.interval.days;
    final int after =
        calendarDayNumber(revision.startOn ?? action.startOn) +
        revision.goalConsecutiveCount * revision.definition.interval.days;
    return after - before;
  }

  List<Section> _following(MainTarget target, Section section) {
    return <Section>[
      for (final Section later in target.sections)
        if (later.stage.value > section.stage.value &&
            later.status == TargetStatus.incomplete)
          later,
    ];
  }

  Section _shifted(Section section, int days, CalendarDate today) {
    CalendarDate startOn = plusCalendarDays(section.action.startOn, days);
    if (calendarDayNumber(startOn) < calendarDayNumber(today)) {
      startOn = today;
    }
    return section.copyWith(
      action: section.action.copyWith(startOn: startOn, scheduleAnchorOn: null),
    );
  }

  MainTarget _withGoal(MainTarget target, Section section, int goal) {
    if (section.isFinal) {
      return _swap(target, <Section>[
        section.copyWith(goalConsecutiveCount: goal),
      ]);
    }
    return target.copyWith(
      subTargets: <SubTarget>[
        for (final SubTarget subTarget in target.subTargets)
          if (subTarget.id == section.destinationSubTargetId)
            subTarget.copyWith(goalConsecutiveCount: goal)
          else
            subTarget,
      ],
    );
  }

  MainTarget _swap(MainTarget target, List<Section> updates) {
    final Map<int, Section> byId = <int, Section>{
      for (final Section section in updates) section.id: section,
    };
    return target.copyWith(
      sections: <Section>[
        for (final Section section in target.sections)
          byId[section.id] ?? section,
      ],
    );
  }

  Section _sectionByAction(MainTarget target, int actionId) {
    for (final Section section in target.sections) {
      if (section.action.id == actionId) {
        return section;
      }
    }
    throw DomainInvariantException('アクションが見つかりません。');
  }
}

CalendarDate? _later(CalendarDate? current, CalendarDate candidate) {
  if (current != null &&
      calendarDayNumber(current) >= calendarDayNumber(candidate)) {
    return current;
  }
  return candidate;
}
