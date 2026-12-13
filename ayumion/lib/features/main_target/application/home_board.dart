import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/current_state.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/services/achievement_calculator.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/features/scheduled_session/application/action_board.dart';
import 'package:ayumion/features/scheduled_session/application/apply_due_relief.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 挨拶の時間帯。端末の壁時計の時だけで決める。
enum GreetingPeriod {
  /// 5時から11時。
  morning,

  /// 12時から17時。
  afternoon,

  /// 18時から4時。
  evening,
}

/// ホームに出す直近の一手。
final class UpcomingActionGuide {
  const UpcomingActionGuide({
    required this.mainTargetId,
    required this.actionName,
    required this.scheduledOn,
    this.startTime,
    this.startText,
  });

  final int mainTargetId;
  final String actionName;
  final CalendarDate scheduledOn;
  final ClockTime? startTime;
  final String? startText;
}

/// ホームのメインターゲット1件。
final class HomeTargetCard {
  const HomeTargetCard({
    required this.mainTargetId,
    required this.vision,
    this.currentSubTargetVision,
    required this.achievementRatio,
    required this.consecutiveCount,
    required this.stage,
    required this.stageCount,
    required this.nextActionName,
    required this.nextScheduledOn,
    this.nextStartTime,
    this.nextStartText,
  });

  final int mainTargetId;
  final String vision;
  final String? currentSubTargetVision;
  final AchievementRatio achievementRatio;
  final ConsecutiveCount consecutiveCount;
  final Stage stage;
  final int stageCount;
  final String nextActionName;
  final CalendarDate nextScheduledOn;
  final ClockTime? nextStartTime;
  final String? nextStartText;
}

/// ホームに並べる現在状況。
final class HomeBoard {
  const HomeBoard({required this.greeting, this.upcoming, required this.cards});

  final GreetingPeriod greeting;
  final UpcomingActionGuide? upcoming;
  final List<HomeTargetCard> cards;
}

/// 詳細の現在状況1件。最後の1件は、メインターゲットへ向かう最終区間。
final class SubTargetRow {
  const SubTargetRow({
    required this.id,
    this.vision,
    required this.goalConsecutiveCount,
    required this.status,
    required this.actionId,
    required this.actionContent,
    this.isMainTarget = false,
  });

  final int id;
  final String? vision;
  final int goalConsecutiveCount;
  final TargetStatus status;
  final int actionId;
  final String actionContent;

  /// メインターゲットへ向かう最終区間なら true。
  final bool isMainTarget;
}

/// ある日のアクション1件。振り返りシートがこの回を開くために使う。
final class DayActionRow {
  const DayActionRow({
    required this.mainTargetId,
    required this.mainTargetVision,
    required this.sectionId,
    required this.actionId,
    required this.executedOn,
    required this.name,
    required this.status,
    this.sessionId,
    this.startTime,
    this.startText,
    this.completionTime,
    this.completionText,
  });

  final int mainTargetId;
  final String mainTargetVision;
  final int sectionId;
  final int actionId;

  /// 保存済みの回。投影だけの日は null。
  final int? sessionId;
  final CalendarDate executedOn;
  final String name;
  final ScheduledActionStatus status;
  final ClockTime? startTime;
  final String? startText;
  final ClockTime? completionTime;
  final String? completionText;
}

/// 詳細カレンダーの1日。
final class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.scheduled,
    required this.actions,
  });

  final CalendarDate date;
  final int completed;
  final int scheduled;
  final List<DayActionRow> actions;

  double get fraction => scheduled == 0 ? 0 : completed / scheduled;
}

/// 表示月の達成カレンダー。
final class DetailMonth {
  const DetailMonth({
    required this.year,
    required this.month,
    required this.days,
  });

  final int year;
  final int month;
  final List<DayProgress> days;
}

/// ホームと詳細が共有する読み込み結果。
final class HomeSnapshot {
  const HomeSnapshot({
    required this.board,
    required this.targets,
    required this.sessions,
    required this.today,
    this.prompts = const <ReliefPrompt>[],
  });

  final HomeBoard board;
  final List<MainTarget> targets;
  final List<ScheduledSession> sessions;
  final CalendarDate today;

  /// この読み込みで新しく必要になった救済提案。
  final List<ReliefPrompt> prompts;
}

/// 保存せず、いまの集約と予定からホームと詳細を組み立てる。
final class HomeBoardBuilder {
  const HomeBoardBuilder();

  /// ユーザのメインターゲットと予定から、ホームの一覧を作る。
  HomeBoard build({
    required List<MainTarget> targets,
    required List<ScheduledSession> sessions,
    required DateTime now,
    required Duration utcOffset,
  }) {
    final DateTime nowUtc = now.toUtc();
    final CalendarDate today = calendarDateAt(nowUtc, utcOffset);
    final List<HomeTargetCard> cards = <HomeTargetCard>[
      for (final MainTarget target in targets)
        _card(target, sessions, today, nowUtc: nowUtc, utcOffset: utcOffset),
    ];
    return HomeBoard(
      greeting: greetingAt(now),
      upcoming: _upcoming(cards),
      cards: cards,
    );
  }

  /// リポジトリから読んだ値を、画面が使い回せる形にまとめる。
  HomeSnapshot assemble({
    required List<MainTarget> targets,
    required List<ScheduledSession> sessions,
    required DateTime now,
    required Duration utcOffset,
    List<ReliefPrompt> prompts = const <ReliefPrompt>[],
  }) {
    return HomeSnapshot(
      board: build(
        targets: targets,
        sessions: sessions,
        now: now,
        utcOffset: utcOffset,
      ),
      targets: targets,
      sessions: sessions,
      today: calendarDateAt(now.toUtc(), utcOffset),
      prompts: prompts,
    );
  }

  /// 進行中と、その先の区間の予定日に、保存済みの予定を重ねた月。
  ///
  /// 先の区間がいつ始まるかは、起点・頻度・目標連続回数に、未完了と
  /// 未回復のペナルティを足して決める。次の区間の開始日より前だけを、
  /// その区間の予定日にする。
  DetailMonth monthOf({
    required MainTarget target,
    required List<ScheduledSession> sessions,
    required int year,
    required int month,
  }) {
    final CalendarDate from = CalendarDate(year: year, month: month, day: 1);
    final CalendarDate through = _lastDayOfMonth(year, month);
    final Set<int> ownedSectionIds = <int>{
      for (final Section section in target.sections) section.id,
    };
    final Map<int, Set<int>> projected = _projectedSectionsByDay(
      target: target,
      sessions: sessions,
      year: year,
      month: month,
    );
    final List<ScheduledSession> owned =
        sessions
            .where(
              (ScheduledSession session) =>
                  session.sectionId != null &&
                  ownedSectionIds.contains(session.sectionId),
            )
            .toList()
          ..sort(
            (ScheduledSession left, ScheduledSession right) =>
                left.id.compareTo(right.id),
          );
    final List<DayProgress> days = <DayProgress>[];
    for (
      CalendarDate date = from;
      calendarDayNumber(date) <= calendarDayNumber(through);
      date = plusCalendarDays(date, 1)
    ) {
      days.add(
        _day(
          target: target,
          date: date,
          projectedSectionIds:
              projected[calendarDayNumber(date)] ?? const <int>{},
          sessions: owned,
        ),
      );
    }
    return DetailMonth(year: year, month: month, days: days);
  }

  /// 全メインターゲットの予定を、1つの月に重ねる。
  ///
  /// 同じ区間の同じ日は [monthOf] と同じく1件にまとめる。目標が違えば別の件として足す。
  DetailMonth calendarMonth({
    required List<MainTarget> targets,
    required List<ScheduledSession> sessions,
    required int year,
    required int month,
  }) {
    if (targets.isEmpty) {
      return _emptyMonth(year, month);
    }
    final List<DetailMonth> months = <DetailMonth>[
      for (final MainTarget target in targets)
        monthOf(target: target, sessions: sessions, year: year, month: month),
    ];
    final List<DayProgress> days = <DayProgress>[];
    for (var index = 0; index < months.first.days.length; index++) {
      final List<DayActionRow> actions = <DayActionRow>[
        for (final DetailMonth item in months) ...item.days[index].actions,
      ];
      days.add(
        DayProgress(
          date: months.first.days[index].date,
          completed: months.fold<int>(
            0,
            (int sum, DetailMonth item) => sum + item.days[index].completed,
          ),
          scheduled: months.fold<int>(
            0,
            (int sum, DetailMonth item) => sum + item.days[index].scheduled,
          ),
          actions: actions,
        ),
      );
    }
    return DetailMonth(year: year, month: month, days: days);
  }

  /// 段の順に、サブターゲットと最後のメインターゲットを並べる。
  List<SubTargetRow> subTargetRows(MainTarget target) {
    final List<Section> sections = List<Section>.of(target.sections)
      ..sort(
        (Section left, Section right) =>
            left.stage.value.compareTo(right.stage.value),
      );
    return <SubTargetRow>[
      for (final Section section in sections) _subTargetRow(target, section),
    ];
  }

  /// 壁時計の時から挨拶を決める。5–11が朝、12–17が昼、ほかは夜。
  GreetingPeriod greetingAt(DateTime now) {
    final int hour = now.hour;
    if (hour >= 5 && hour <= 11) {
      return GreetingPeriod.morning;
    }
    if (hour >= 12 && hour <= 17) {
      return GreetingPeriod.afternoon;
    }
    return GreetingPeriod.evening;
  }
}

HomeTargetCard _card(
  MainTarget target,
  List<ScheduledSession> sessions,
  CalendarDate today, {
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final Section active = _activeSection(target);
  const AchievementCalculator calculator = AchievementCalculator();
  final CurrentState state = calculator.currentStateOf(target);
  final Action action = active.action;
  final CalendarDate next = nextOpenDate(
    startOn: action.anchorOn,
    interval: action.definition.interval,
    sectionId: active.id,
    sessions: sessions,
    from: today,
  );
  return HomeTargetCard(
    mainTargetId: target.id,
    vision: target.vision,
    currentSubTargetVision: _currentSubTargetVision(target, active),
    achievementRatio: state.achievementRatio,
    consecutiveCount: ConsecutiveCount(
      value: calculator.runningStreakOf(
        target,
        sessions: sessions,
        nowUtc: nowUtc,
        utcOffset: utcOffset,
      ),
    ),
    stage: state.stage,
    stageCount: target.sections.length,
    nextActionName: action.definition.content,
    nextScheduledOn: next,
    nextStartTime: action.definition.startCondition.time,
    nextStartText: action.definition.startCondition.text,
  );
}

UpcomingActionGuide? _upcoming(List<HomeTargetCard> cards) {
  HomeTargetCard? chosen;
  for (final HomeTargetCard card in cards) {
    if (chosen == null || _isSooner(card, chosen)) {
      chosen = card;
    }
  }
  if (chosen == null) {
    return null;
  }
  return UpcomingActionGuide(
    mainTargetId: chosen.mainTargetId,
    actionName: chosen.nextActionName,
    scheduledOn: chosen.nextScheduledOn,
    startTime: chosen.nextStartTime,
    startText: chosen.nextStartText,
  );
}

bool _isSooner(HomeTargetCard candidate, HomeTargetCard current) {
  final int byDate = calendarDayNumber(
    candidate.nextScheduledOn,
  ).compareTo(calendarDayNumber(current.nextScheduledOn));
  if (byDate != 0) {
    return byDate < 0;
  }
  final int byTime = _timeSortKey(
    candidate.nextStartTime,
  ).compareTo(_timeSortKey(current.nextStartTime));
  if (byTime != 0) {
    return byTime < 0;
  }
  return candidate.mainTargetId < current.mainTargetId;
}

int _timeSortKey(ClockTime? time) {
  if (time == null) {
    return 24 * 60;
  }
  return time.minutesFromMidnight;
}

String? _currentSubTargetVision(MainTarget target, Section active) {
  final int? destinationId = active.destinationSubTargetId;
  if (destinationId == null) {
    return null;
  }
  for (final SubTarget subTarget in target.subTargets) {
    if (subTarget.id == destinationId) {
      return subTarget.vision;
    }
  }
  return null;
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

SubTargetRow _subTargetRow(MainTarget target, Section section) {
  final TargetStatus status = _rowStatus(section);
  final Action action = section.action;
  if (section.isFinal) {
    return SubTargetRow(
      id: target.id,
      vision: target.vision,
      goalConsecutiveCount: section.goalConsecutiveCount!,
      status: status,
      actionId: action.id,
      actionContent: action.definition.content,
      isMainTarget: true,
    );
  }
  final SubTarget subTarget = _subTargetById(
    target,
    section.destinationSubTargetId!,
  );
  return SubTargetRow(
    id: subTarget.id,
    vision: subTarget.vision,
    goalConsecutiveCount: subTarget.goalConsecutiveCount,
    status: status,
    actionId: action.id,
    actionContent: action.definition.content,
  );
}

/// 今進めている段は進行中のままにする。到達済みで、いまの段でなければ達成とする。
TargetStatus _rowStatus(Section section) {
  if (section.status == TargetStatus.inProgress) {
    return TargetStatus.inProgress;
  }
  if (section.destinationAchieved || section.status == TargetStatus.completed) {
    return TargetStatus.completed;
  }
  return section.status;
}

SubTarget _subTargetById(MainTarget target, int subTargetId) {
  for (final SubTarget subTarget in target.subTargets) {
    if (subTarget.id == subTargetId) {
      return subTarget;
    }
  }
  throw DomainInvariantException('到達先のサブターゲットが見つかりません。');
}

/// 進行中の区間から先を、その月の日付へ割り当てる。
///
/// 各区間の長さは、目標連続回数に未完了と未回復のペナルティを足した回数。
/// 次の区間は、その終わりと保存済みの開始日のうち遅い方から始まる。
/// 最後の区間は、月の終わりまで予定日にする。
Map<int, Set<int>> _projectedSectionsByDay({
  required MainTarget target,
  required List<ScheduledSession> sessions,
  required int year,
  required int month,
}) {
  final CalendarDate from = CalendarDate(year: year, month: month, day: 1);
  final CalendarDate through = _lastDayOfMonth(year, month);
  final List<Section> ordered = List<Section>.of(target.sections)
    ..sort(
      (Section left, Section right) =>
          left.stage.value.compareTo(right.stage.value),
    );
  final Section active = _activeSection(target);
  final List<Section> upcoming = <Section>[
    for (final Section section in ordered)
      if (section.stage.value >= active.stage.value &&
          (section.id == active.id || section.status != TargetStatus.completed))
        section,
  ];
  final Map<int, Set<int>> byDay = <int, Set<int>>{};
  CalendarDate? previousEnd;
  for (final Section section in upcoming) {
    final CalendarDate anchor = section.action.anchorOn;
    final CalendarDate start = previousEnd == null
        ? anchor
        : _laterDate(anchor, previousEnd);
    final bool isLast = section.id == upcoming.last.id;
    final CalendarDate? next = isLast
        ? null
        : _windowEnd(
            start: start,
            occurrences:
                goalConsecutiveCountOf(target, section) +
                _scheduleDelay(section, sessions),
            intervalDays: section.action.definition.interval.days,
          );
    previousEnd = next ?? previousEnd;
    final CalendarDate last = next == null
        ? through
        : plusCalendarDays(next, -1);
    if (calendarDayNumber(last) < calendarDayNumber(from)) {
      continue;
    }
    final CalendarDate windowThrough =
        calendarDayNumber(last) < calendarDayNumber(through) ? last : through;
    for (final CalendarDate date in scheduledDatesThrough(
      startOn: start,
      interval: section.action.definition.interval,
      from: from,
      through: windowThrough,
    )) {
      byDay.putIfAbsent(calendarDayNumber(date), () => <int>{}).add(section.id);
    }
  }
  return byDay;
}

/// この開始日から、回数と頻度の分だけ進んだ日。その日は次の区間に属する。
CalendarDate _windowEnd({
  required CalendarDate start,
  required int occurrences,
  required int intervalDays,
}) {
  return defaultLaterActionStartOn(
    firstStartOn: start,
    preceding: <ActionStartSpan>[
      ActionStartSpan(
        goalConsecutiveCount: occurrences,
        intervalDays: intervalDays,
      ),
    ],
  );
}

/// 未完了の件数と、その後の完了で消えるペナルティ日数。
///
/// 未完了が許容回数を超えるたびにペナルティを1日足す。
/// その後に完了があればペナルティは0に戻り、未完了の件数は残る。
int _scheduleDelay(Section section, List<ScheduledSession> sessions) {
  final List<ScheduledSession> owned =
      <ScheduledSession>[
        for (final ScheduledSession session in sessions)
          if (session.sectionId == section.id) session,
      ]..sort((ScheduledSession left, ScheduledSession right) {
        final int byDate = calendarDayNumber(
          left.executedOn,
        ).compareTo(calendarDayNumber(right.executedOn));
        if (byDate != 0) {
          return byDate;
        }
        return left.id.compareTo(right.id);
      });
  var incomplete = 0;
  var penalty = 0;
  var misses = 0;
  final int allowed = section.allowedMissCount.value;
  for (final ScheduledSession session in owned) {
    if (session.status == ScheduledActionStatus.completed) {
      penalty = 0;
      misses = 0;
      continue;
    }
    if (session.status != ScheduledActionStatus.incomplete) {
      continue;
    }
    incomplete += 1;
    misses += 1;
    if (misses > allowed) {
      penalty += 1;
      misses = allowed;
    }
  }
  return incomplete + penalty;
}

CalendarDate _laterDate(CalendarDate left, CalendarDate right) {
  if (calendarDayNumber(left) >= calendarDayNumber(right)) {
    return left;
  }
  return right;
}

DayProgress _day({
  required MainTarget target,
  required CalendarDate date,
  required Set<int> projectedSectionIds,
  required List<ScheduledSession> sessions,
}) {
  final Set<int> counted = <int>{};
  final List<DayActionRow> actions = <DayActionRow>[];
  var scheduled = 0;
  var completed = 0;
  final List<Section> ordered = List<Section>.of(target.sections)
    ..sort(
      (Section left, Section right) =>
          left.stage.value.compareTo(right.stage.value),
    );

  void add({
    required Section section,
    required ScheduledSession? session,
    required ScheduledActionStatus status,
  }) {
    if (!counted.add(section.id)) {
      return;
    }
    scheduled += 1;
    if (status == ScheduledActionStatus.completed) {
      completed += 1;
    }
    final ActionDefinition definition =
        session?.definition ?? section.action.definition;
    actions.add(
      DayActionRow(
        mainTargetId: target.id,
        mainTargetVision: target.vision,
        sectionId: section.id,
        actionId: session?.actionId ?? section.action.id,
        sessionId: session?.id,
        executedOn: date,
        name: definition.content,
        status: status,
        startTime: definition.startCondition.time,
        startText: definition.startCondition.text,
        completionTime: definition.completionCondition.time,
        completionText: definition.completionCondition.text,
      ),
    );
  }

  for (final Section section in ordered) {
    if (!projectedSectionIds.contains(section.id)) {
      continue;
    }
    final ScheduledSession? matching = _firstOn(sessions, section.id, date);
    add(
      section: section,
      session: matching,
      status: matching?.status ?? ScheduledActionStatus.incomplete,
    );
  }
  for (final ScheduledSession session in sessions) {
    if (session.executedOn != date || session.sectionId == null) {
      continue;
    }
    final Section? section = _sectionById(target, session.sectionId!);
    if (section == null) {
      continue;
    }
    add(section: section, session: session, status: session.status);
  }
  return DayProgress(
    date: date,
    completed: completed,
    scheduled: scheduled,
    actions: actions,
  );
}

Section? _sectionById(MainTarget target, int sectionId) {
  for (final Section section in target.sections) {
    if (section.id == sectionId) {
      return section;
    }
  }
  return null;
}

DetailMonth _emptyMonth(int year, int month) {
  final CalendarDate from = CalendarDate(year: year, month: month, day: 1);
  final CalendarDate through = _lastDayOfMonth(year, month);
  final List<DayProgress> days = <DayProgress>[];
  for (
    CalendarDate date = from;
    calendarDayNumber(date) <= calendarDayNumber(through);
    date = plusCalendarDays(date, 1)
  ) {
    days.add(
      DayProgress(
        date: date,
        completed: 0,
        scheduled: 0,
        actions: const <DayActionRow>[],
      ),
    );
  }
  return DetailMonth(year: year, month: month, days: days);
}

ScheduledSession? _firstOn(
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

CalendarDate _lastDayOfMonth(int year, int month) {
  final DateTime last = DateTime.utc(year, month + 1, 0);
  return CalendarDate(year: last.year, month: last.month, day: last.day);
}
