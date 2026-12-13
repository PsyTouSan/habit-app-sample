import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/services/launch_router.dart';
import 'package:ayumion/features/scheduled_session/domain/services/session_rules.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// アクション画面の前面に出す1回。
final class ActionOccurrence {
  const ActionOccurrence({
    required this.mainTargetId,
    required this.mainTargetVision,
    required this.sectionId,
    required this.actionId,
    required this.scheduledOn,
    required this.definition,
    required this.consecutiveCount,
    required this.goalCount,
    required this.intervalDays,
    required this.status,
    this.sessionId,
  });

  final int mainTargetId;
  final String mainTargetVision;
  final int sectionId;
  final int actionId;
  final CalendarDate scheduledOn;
  final ActionDefinition definition;
  final int consecutiveCount;
  final int goalCount;
  final int intervalDays;
  final ScheduledActionStatus status;
  final int? sessionId;

  bool get running => status == ScheduledActionStatus.started;
}

/// 開始前に並べる、いまの一手とそれ以降。
final class ActionBoard {
  const ActionBoard({
    required this.focus,
    required this.later,
    required this.openOnLaunch,
  });

  final ActionOccurrence? focus;
  final List<ActionOccurrence> later;

  /// 着手中、または実施時間帯の途中なら true。
  final bool openOnLaunch;
}

/// 別メインターゲットの時刻と重なるときの案内。保存は止めない。
final class ActionScheduleWarning {
  const ActionScheduleWarning({
    required this.otherName,
    required this.otherStart,
    required this.otherEnd,
    required this.candidateStarts,
  });

  final String otherName;
  final ClockTime otherStart;
  final ClockTime otherEnd;
  final List<ClockTime> candidateStarts;
}

/// 完了していない次の予定日。完了済みの日は、その次へ進む。
CalendarDate nextOpenDate({
  required CalendarDate startOn,
  required ActionInterval interval,
  required int sectionId,
  required List<ScheduledSession> sessions,
  required CalendarDate from,
}) {
  var cursor = from;
  for (var guard = 0; guard < 3660; guard++) {
    final CalendarDate date = firstScheduledOnOrAfter(
      startOn: startOn,
      interval: interval,
      from: cursor,
    );
    if (!_completedOn(sessions, sectionId, date)) {
      return date;
    }
    cursor = plusCalendarDays(date, 1);
  }
  return firstScheduledOnOrAfter(
    startOn: startOn,
    interval: interval,
    from: from,
  );
}

/// 着手中、実施時間帯、次の未完了日から、アクション画面の中身を作る。
///
/// 開始前は、保存済みのコピーではなく、いまのアクション定義を読む。
/// 時間帯の判定に使う予定は、開始するまで保存しない。
final class ActionBoardBuilder {
  const ActionBoardBuilder();

  ActionBoard build({
    required List<MainTarget> targets,
    required List<ScheduledSession> sessions,
    required DateTime now,
    required Duration utcOffset,
    int? focusMainTargetId,
  }) {
    final DateTime nowUtc = now.toUtc();
    final CalendarDate today = calendarDateAt(nowUtc, utcOffset);
    final List<_Located> actives = _inProgress(targets);
    final List<_Located> scope = focusMainTargetId == null
        ? actives
        : <_Located>[
            for (final _Located active in actives)
              if (active.target.id == focusMainTargetId) active,
          ];
    final Set<int> scopeSectionIds = <int>{
      for (final _Located active in scope) active.section.id,
    };
    final List<ScheduledSession> scopeSessions = focusMainTargetId == null
        ? sessions
        : <ScheduledSession>[
            for (final ScheduledSession session in sessions)
              if (session.sectionId != null &&
                  scopeSectionIds.contains(session.sectionId))
                session,
          ];
    final Set<int> persistedIds = <int>{
      for (final ScheduledSession session in sessions) session.id,
    };
    final List<ScheduledSession> candidates = _candidates(
      actives: scope,
      sessions: scopeSessions,
      today: today,
    );
    final int? launchId = launchSessionIdAt(
      nowUtc: nowUtc,
      sessions: candidates,
      utcOffset: utcOffset,
    );
    final ActionOccurrence? launched = _launched(
      launchId: launchId,
      candidates: candidates,
      targets: targets,
      persistedIds: persistedIds,
    );
    final ActionOccurrence? focus =
        launched ?? _nextFocus(scope, scopeSessions, today);
    return ActionBoard(
      focus: focus,
      later: _later(
        actives: actives,
        sessions: sessions,
        today: today,
        focus: focus,
      ),
      openOnLaunch: launched != null,
    );
  }
}

/// 時刻指定の定義が、別のメインターゲットと重なるときだけ警告を返す。
ActionScheduleWarning? scheduleWarning({
  required int mainTargetId,
  required int actionId,
  required CalendarDate startOn,
  required ActionDefinition proposed,
  required List<MainTarget> targets,
}) {
  final TimedSchedule? proposedSchedule = timedScheduleOf(
    actionId: actionId,
    startOn: startOn,
    definition: proposed,
  );
  if (proposedSchedule == null) {
    return null;
  }
  final List<TimedSchedule> others = <TimedSchedule>[];
  TimedSchedule? colliding;
  var otherName = '';
  for (final MainTarget target in targets) {
    if (target.id == mainTargetId) {
      continue;
    }
    for (final Section section in target.sections) {
      final TimedSchedule? schedule = timedScheduleOf(
        actionId: section.action.id,
        startOn: section.action.anchorOn,
        definition: section.action.definition,
      );
      if (schedule == null) {
        continue;
      }
      others.add(schedule);
      if (colliding == null && schedulesOverlap(proposedSchedule, schedule)) {
        colliding = schedule;
        otherName = section.action.definition.content;
      }
    }
  }
  if (colliding == null) {
    return null;
  }
  final ScheduleConflict conflict = evaluateScheduleConflict(
    proposed: proposedSchedule,
    others: others,
  );
  return ActionScheduleWarning(
    otherName: otherName,
    otherStart: colliding.timeRange.start,
    otherEnd: colliding.timeRange.end,
    candidateStarts: conflict.candidateStarts,
  );
}

final class _Located {
  const _Located(this.target, this.section);

  final MainTarget target;
  final Section section;
}

List<_Located> _inProgress(List<MainTarget> targets) {
  final List<_Located> located = <_Located>[];
  for (final MainTarget target in targets) {
    if (target.status != TargetStatus.inProgress) {
      continue;
    }
    for (final Section section in target.sections) {
      if (section.status == TargetStatus.inProgress) {
        located.add(_Located(target, section));
      }
    }
  }
  return located;
}

List<ScheduledSession> _candidates({
  required List<_Located> actives,
  required List<ScheduledSession> sessions,
  required CalendarDate today,
}) {
  final List<ScheduledSession> candidates = <ScheduledSession>[];
  var nextVirtual = 1;
  for (final ScheduledSession session in sessions) {
    if (session.id >= nextVirtual) {
      nextVirtual = session.id + 1;
    }
    if (session.status == ScheduledActionStatus.started) {
      _addOnce(candidates, session);
    }
  }
  final List<CalendarDate> windowDays = <CalendarDate>[
    plusCalendarDays(today, -1),
    today,
  ];
  for (final _Located active in actives) {
    for (final CalendarDate date in windowDays) {
      if (!_isScheduled(active.section, date)) {
        continue;
      }
      final ScheduledSession? existing = _sessionOn(
        sessions,
        active.section.id,
        date,
      );
      if (existing != null) {
        _addOnce(candidates, existing);
        continue;
      }
      _addOnce(
        candidates,
        const SessionRules().project(
          id: nextVirtual,
          userId: active.target.userId,
          sectionId: active.section.id,
          actionId: active.section.action.id,
          definition: active.section.action.definition,
          executedOn: date,
        ),
      );
      nextVirtual += 1;
    }
  }
  return candidates;
}

void _addOnce(List<ScheduledSession> sessions, ScheduledSession session) {
  for (final ScheduledSession existing in sessions) {
    if (existing.id == session.id) {
      return;
    }
  }
  sessions.add(session);
}

ActionOccurrence? _launched({
  required int? launchId,
  required List<ScheduledSession> candidates,
  required List<MainTarget> targets,
  required Set<int> persistedIds,
}) {
  if (launchId == null) {
    return null;
  }
  ScheduledSession? session;
  for (final ScheduledSession candidate in candidates) {
    if (candidate.id == launchId) {
      session = candidate;
      break;
    }
  }
  if (session == null) {
    return null;
  }
  final _Located? located = _findSection(targets, session.sectionId);
  if (located == null) {
    return null;
  }
  final bool started = session.status == ScheduledActionStatus.started;
  return _occurrence(
    located: located,
    scheduledOn: session.executedOn,
    definition: started
        ? session.definition
        : located.section.action.definition,
    status: session.status,
    sessionId: persistedIds.contains(session.id) ? session.id : null,
  );
}

ActionOccurrence? _nextFocus(
  List<_Located> actives,
  List<ScheduledSession> sessions,
  CalendarDate today,
) {
  _Located? chosen;
  CalendarDate? chosenDate;
  for (final _Located active in actives) {
    final CalendarDate date = nextOpenDate(
      startOn: active.section.action.anchorOn,
      interval: active.section.action.definition.interval,
      sectionId: active.section.id,
      sessions: sessions,
      from: today,
    );
    if (chosen == null ||
        chosenDate == null ||
        _isSooner(active, date, chosen, chosenDate)) {
      chosen = active;
      chosenDate = date;
    }
  }
  if (chosen == null || chosenDate == null) {
    return null;
  }
  return _ready(chosen, chosenDate, sessions);
}

List<ActionOccurrence> _later({
  required List<_Located> actives,
  required List<ScheduledSession> sessions,
  required CalendarDate today,
  required ActionOccurrence? focus,
}) {
  final List<ActionOccurrence> later = <ActionOccurrence>[];
  for (final _Located active in actives) {
    final CalendarDate upcoming = nextOpenDate(
      startOn: active.section.action.anchorOn,
      interval: active.section.action.definition.interval,
      sectionId: active.section.id,
      sessions: sessions,
      from: today,
    );
    if (!_sameSlot(focus, active.section.id, upcoming)) {
      later.add(_ready(active, upcoming, sessions));
    }
    if (focus == null || focus.sectionId != active.section.id) {
      continue;
    }
    final CalendarDate follow = nextOpenDate(
      startOn: active.section.action.anchorOn,
      interval: active.section.action.definition.interval,
      sectionId: active.section.id,
      sessions: sessions,
      from: plusCalendarDays(focus.scheduledOn, 1),
    );
    if (_sameSlot(focus, active.section.id, follow) ||
        _listed(later, active.section.id, follow)) {
      continue;
    }
    later.add(_ready(active, follow, sessions));
  }
  later.sort(_bySchedule);
  return later;
}

ActionOccurrence _ready(
  _Located located,
  CalendarDate date,
  List<ScheduledSession> sessions,
) {
  final ScheduledSession? existing = _sessionOn(
    sessions,
    located.section.id,
    date,
  );
  return _occurrence(
    located: located,
    scheduledOn: date,
    definition: located.section.action.definition,
    status: existing?.status ?? ScheduledActionStatus.incomplete,
    sessionId: existing?.id,
  );
}

ActionOccurrence _occurrence({
  required _Located located,
  required CalendarDate scheduledOn,
  required ActionDefinition definition,
  required ScheduledActionStatus status,
  required int? sessionId,
}) {
  return ActionOccurrence(
    mainTargetId: located.target.id,
    mainTargetVision: located.target.vision,
    sectionId: located.section.id,
    actionId: located.section.action.id,
    scheduledOn: scheduledOn,
    definition: definition,
    consecutiveCount: located.section.consecutiveCount.value,
    goalCount: goalConsecutiveCountOf(located.target, located.section),
    intervalDays: definition.interval.days,
    status: status,
    sessionId: sessionId,
  );
}

_Located? _findSection(List<MainTarget> targets, int? sectionId) {
  if (sectionId == null) {
    return null;
  }
  for (final MainTarget target in targets) {
    for (final Section section in target.sections) {
      if (section.id == sectionId) {
        return _Located(target, section);
      }
    }
  }
  return null;
}

bool _isScheduled(Section section, CalendarDate date) {
  final int start = calendarDayNumber(section.action.anchorOn);
  final int day = calendarDayNumber(date);
  if (day < start) {
    return false;
  }
  return (day - start) % section.action.definition.interval.days == 0;
}

bool _completedOn(
  List<ScheduledSession> sessions,
  int sectionId,
  CalendarDate date,
) {
  final ScheduledSession? session = _sessionOn(sessions, sectionId, date);
  return session?.status == ScheduledActionStatus.completed;
}

ScheduledSession? _sessionOn(
  List<ScheduledSession> sessions,
  int sectionId,
  CalendarDate date,
) {
  for (final ScheduledSession session in sessions) {
    if (session.sectionId == sectionId && session.executedOn == date) {
      return session;
    }
  }
  return null;
}

bool _sameSlot(ActionOccurrence? focus, int sectionId, CalendarDate date) {
  return focus != null &&
      focus.sectionId == sectionId &&
      focus.scheduledOn == date;
}

bool _listed(List<ActionOccurrence> items, int sectionId, CalendarDate date) {
  for (final ActionOccurrence item in items) {
    if (item.sectionId == sectionId && item.scheduledOn == date) {
      return true;
    }
  }
  return false;
}

bool _isSooner(
  _Located candidate,
  CalendarDate candidateDate,
  _Located current,
  CalendarDate currentDate,
) {
  final int byDate = calendarDayNumber(
    candidateDate,
  ).compareTo(calendarDayNumber(currentDate));
  if (byDate != 0) {
    return byDate < 0;
  }
  final int byTime = _timeKey(
    candidate.section.action.definition,
  ).compareTo(_timeKey(current.section.action.definition));
  if (byTime != 0) {
    return byTime < 0;
  }
  return candidate.target.id < current.target.id;
}

int _bySchedule(ActionOccurrence left, ActionOccurrence right) {
  final int byDate = calendarDayNumber(
    left.scheduledOn,
  ).compareTo(calendarDayNumber(right.scheduledOn));
  if (byDate != 0) {
    return byDate;
  }
  final int byTime = _timeKey(
    left.definition,
  ).compareTo(_timeKey(right.definition));
  if (byTime != 0) {
    return byTime;
  }
  return left.mainTargetId.compareTo(right.mainTargetId);
}

int _timeKey(ActionDefinition definition) {
  final ClockTime? time = definition.startCondition.time;
  if (time == null) {
    return 24 * 60;
  }
  return time.minutesFromMidnight;
}
