import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/application/setup_schedule.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/shared/domain/action_definition.dart';
import 'package:ayumion/shared/domain/action_time_range.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/condition_form.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:ayumion/shared/domain/schedule_math.dart';

/// 画面上のサブターゲット。目指す姿は空でもよい。
final class SubTargetEditor {
  SubTargetEditor(this.id);

  final int id;

  /// 保存済みのサブターゲット。新規なら null。
  int? persistedId;
  String vision = '';
}

/// 画面上のアクション入力。時刻の初期値は朝の15分。
final class ActionEditor {
  ActionEditor({required CalendarDate startOn})
    : startDateText = formatDate(startOn);

  String content = '';
  String startDateText;

  /// 開始日の初期値を、この区間へ一度入れたか。
  bool startDateInitialized = false;

  /// 利用者が日付を直接変えた。構造が変わっても初期値では上書きしない。
  bool startDateTouched = false;
  SetupConditionKind kind = SetupConditionKind.time;
  String startTimeText = '07:00';
  String endTimeText = '07:15';
  String startText = '';
  String endText = '';
  String place = '';
  String intervalText = '1';
  bool reminder = true;
  String leadText = '30';
  String notificationTimeText = '07:00';
  String goalText = '7';

  /// 保存済みのアクションと区間。新規なら null。
  int? persistedActionId;
  int? persistedSectionId;

  /// 同じ長さのまま開始時刻を入れ替える。入れ替えられなければ false。
  bool applyCandidate(ClockTime start) {
    final ClockTime? currentStart = parseClock(startTimeText);
    final ClockTime? currentEnd = parseClock(endTimeText);
    if (currentStart == null || currentEnd == null) {
      return false;
    }
    late final int duration;
    try {
      duration = ActionTimeRange(
        start: currentStart,
        end: currentEnd,
      ).duration.inMinutes;
    } on DomainInvariantException {
      return false;
    }
    final int endMinute = (start.minutesFromMidnight + duration) % (24 * 60);
    if (endMinute == start.minutesFromMidnight) {
      return false;
    }
    final ClockTime end = clockFromMinutes(endMinute);
    final CalendarDate? date = parseDate(startDateText);
    final int? interval = parseAtLeast(intervalText, 1);
    if (date == null || interval == null) {
      return false;
    }
    if (tryTimedSchedule(
          actionId: -1,
          startOn: date,
          intervalDays: interval,
          start: start,
          end: end,
        ) ==
        null) {
      return false;
    }
    startTimeText = formatClock(start);
    endTimeText = formatClock(end);
    return true;
  }
}

/// 保存済みの、別メインターゲットの時刻指定アクション。
final class ExternalTimedAction {
  const ExternalTimedAction({required this.name, required this.schedule});

  final String name;
  final TimedSchedule schedule;
}

/// 別のメインターゲットと時刻が重なっているときの案内。
final class ActionOverlapNotice {
  const ActionOverlapNotice({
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

/// アクション欄の検証結果。
final class ActionIssues {
  const ActionIssues({
    this.content,
    this.date,
    this.startTime,
    this.endTime,
    this.range,
    this.startText,
    this.endText,
    this.interval,
    this.lead,
    this.notificationTime,
    this.goal,
  });

  final FieldIssue? content;
  final FieldIssue? date;
  final FieldIssue? startTime;
  final FieldIssue? endTime;
  final FieldIssue? range;
  final FieldIssue? startText;
  final FieldIssue? endText;
  final FieldIssue? interval;
  final FieldIssue? lead;
  final FieldIssue? notificationTime;
  final FieldIssue? goal;

  bool get hasAny =>
      content != null ||
      date != null ||
      startTime != null ||
      endTime != null ||
      range != null ||
      startText != null ||
      endText != null ||
      interval != null ||
      lead != null ||
      notificationTime != null ||
      goal != null;
}

/// メインターゲット1件分の、1画面の入力。
///
/// サブターゲットは0件以上。最後のアクションはメインターゲットへ向かう1件で、消せない。
/// 目標連続回数は各アクションが持つ。
final class SetupFlow {
  SetupFlow({required DateTime now})
    : today = CalendarDate(year: now.year, month: now.month, day: now.day),
      actions = <ActionEditor>[
        ActionEditor(
          startOn: CalendarDate(year: now.year, month: now.month, day: now.day),
        ),
      ];

  final CalendarDate today;
  String vision = '';
  final List<SubTargetEditor> subTargets = <SubTargetEditor>[];
  final List<ActionEditor> actions;
  final List<ExternalTimedAction> external = <ExternalTimedAction>[];
  int _nextId = 1;

  /// 編集中のメインターゲット。新規作成なら null。
  int? _editingTargetId;

  /// 保存済みのメインターゲットを、入力欄へ写す。
  ///
  /// 開始日は自動計算で上書きしない。区間の並びは段の順。
  factory SetupFlow.editing(MainTarget target, {required DateTime now}) {
    final SetupFlow flow = SetupFlow(now: now);
    flow._editingTargetId = target.id;
    flow.vision = target.vision;
    flow.actions.clear();
    final List<Section> ordered = List<Section>.of(target.sections)
      ..sort(
        (Section left, Section right) =>
            left.stage.value.compareTo(right.stage.value),
      );
    int nextUiId = 1;
    for (final Section section in ordered) {
      flow.actions.add(
        _editorFromSection(section, goalConsecutiveCountOf(target, section)),
      );
      if (section.isFinal) {
        continue;
      }
      final SubTarget subTarget = _subTargetOf(
        target,
        section.destinationSubTargetId!,
      );
      flow.subTargets.add(
        SubTargetEditor(nextUiId)
          ..persistedId = subTarget.id
          ..vision = subTarget.vision ?? '',
      );
      nextUiId += 1;
    }
    flow._nextId = nextUiId;
    return flow;
  }

  /// 別メインターゲットとの重なりを、了承したときの時刻の署名。
  final Map<ActionEditor, String> _acceptedOverlap = <ActionEditor, String>{};

  void replaceExternal(List<ExternalTimedAction> next) {
    external
      ..clear()
      ..addAll(next);
  }

  /// 最終区間の直前に、サブターゲットとそのアクションを足す。
  ActionEditor addSubTarget() {
    subTargets.add(SubTargetEditor(_id()));
    final int insertAt = actions.length - 1;
    final ActionEditor created = ActionEditor(startOn: today);
    actions.insert(insertAt, created);
    _invalidateUntouched(insertAt + 1);
    return created;
  }

  void removeSubTarget(int index) {
    if (index < 0 || index >= subTargets.length) {
      return;
    }
    subTargets.removeAt(index);
    actions.removeAt(index);
    _invalidateUntouched(index);
  }

  /// まだ初期値を入れていない区間へ、今の並びで一度だけ開始日を入れる。
  ///
  /// 段1はセットアップ当日のまま残す。段2以降は、段1の開始日に手前の
  /// 目標連続回数と頻度の積を足した日にする。読めない手前の値があるときは
  /// 当日のまま確定する。手前の日付・回数・頻度をあとから変えてもやり直さない。
  /// 利用者が日付を直接変えた区間は、並びが変わっても対象にしない。
  void lockStartDate(int index) {
    if (index < 0 || index >= actions.length) {
      return;
    }
    final ActionEditor editor = actions[index];
    if (editor.startDateInitialized || editor.startDateTouched) {
      return;
    }
    editor.startDateInitialized = true;
    if (index == 0) {
      return;
    }
    final CalendarDate? first = parseDate(actions.first.startDateText);
    if (first == null) {
      return;
    }
    final List<ActionStartSpan> preceding = <ActionStartSpan>[];
    for (var cursor = 0; cursor < index; cursor++) {
      final int? goal = parseAtLeast(actions[cursor].goalText, 1);
      final int? interval = parseAtLeast(actions[cursor].intervalText, 1);
      if (goal == null || interval == null) {
        return;
      }
      preceding.add(
        ActionStartSpan(goalConsecutiveCount: goal, intervalDays: interval),
      );
    }
    editor.startDateText = formatDate(
      defaultLaterActionStartOn(firstStartOn: first, preceding: preceding),
    );
  }

  /// 開いているカードと、まだ開いていないカードの開始日を、段の順に確定する。
  void lockPendingStartDates() {
    for (var index = 0; index < actions.length; index++) {
      lockStartDate(index);
    }
  }

  /// 段 [fromIndex] 以降の開始日を、段1の開始日と手前の回数・頻度から書き直す。
  ///
  /// 段1の日付は変えない。[fromIndex] が 1 未満なら、段2から始める。
  /// 保存済み目標の編集では何もしない。手前の回数か頻度が読めない段があれば、
  /// その段以降は今の日付のままにする。
  void recalculateLaterStartDates({int fromIndex = 1}) {
    if (_editingTargetId != null || actions.isEmpty) {
      return;
    }
    final int start = fromIndex < 1 ? 1 : fromIndex;
    if (start >= actions.length) {
      return;
    }
    final CalendarDate? first = parseDate(actions.first.startDateText);
    if (first == null) {
      return;
    }
    for (var index = start; index < actions.length; index++) {
      final List<ActionStartSpan> preceding = <ActionStartSpan>[];
      var readable = true;
      for (var cursor = 0; cursor < index; cursor++) {
        final int? goal = parseAtLeast(actions[cursor].goalText, 1);
        final int? interval = parseAtLeast(actions[cursor].intervalText, 1);
        if (goal == null || interval == null) {
          readable = false;
          break;
        }
        preceding.add(
          ActionStartSpan(goalConsecutiveCount: goal, intervalDays: interval),
        );
      }
      if (!readable) {
        return;
      }
      final ActionEditor editor = actions[index];
      editor.startDateText = formatDate(
        defaultLaterActionStartOn(firstStartOn: first, preceding: preceding),
      );
      editor.startDateInitialized = true;
      editor.startDateTouched = false;
    }
  }

  void touchStartDate(int index) {
    if (index < 0 || index >= actions.length) {
      return;
    }
    actions[index].startDateTouched = true;
    actions[index].startDateInitialized = true;
  }

  ActionIssues issuesFor(int index) {
    return analyzeAction(actions[index], goalText: actions[index].goalText);
  }

  /// 入力が足りない最初の区間。全部そろっていれば null。
  int? firstInvalidSection() {
    for (var index = 0; index < actions.length; index++) {
      if (issuesFor(index).hasAny) {
        return index;
      }
    }
    return null;
  }

  /// 別メインターゲットの時刻指定アクションと重なるときだけ返す。
  /// 同じ時刻を了承済みなら null。同一メインターゲット内は見ない。
  ActionOverlapNotice? overlapAt(int index) {
    if (index < 0 || index >= actions.length) {
      return null;
    }
    final ActionEditor editor = actions[index];
    final TimedSchedule? proposed = _scheduleOf(editor, -(index + 1));
    if (proposed == null) {
      return null;
    }
    final List<TimedSchedule> others = <TimedSchedule>[];
    TimedSchedule? colliding;
    var name = '';
    for (final ExternalTimedAction item in external) {
      others.add(item.schedule);
      if (colliding == null && schedulesOverlap(proposed, item.schedule)) {
        colliding = item.schedule;
        name = item.name;
      }
    }
    if (colliding == null) {
      return null;
    }
    if (_acceptedOverlap[editor] == _signature(editor)) {
      return null;
    }
    final ScheduleConflict conflict = evaluateScheduleConflict(
      proposed: proposed,
      others: others,
    );
    return ActionOverlapNotice(
      otherName: name,
      otherStart: colliding.timeRange.start,
      otherEnd: colliding.timeRange.end,
      candidateStarts: conflict.candidateStarts,
    );
  }

  /// 別メインターゲットとの重なりを、一度でも了承したか。
  bool get hasAcceptedOverlap => _acceptedOverlap.isNotEmpty;

  bool get hasUnacceptedOverlap {
    for (var index = 0; index < actions.length; index++) {
      if (overlapAt(index) != null) {
        return true;
      }
    }
    return false;
  }

  /// 別メインターゲットとの重なりを了承する。時刻を変えると、了承は外れる。
  void acceptOverlap(int index) {
    if (overlapAt(index) == null) {
      return;
    }
    _acceptedOverlap[actions[index]] = _signature(actions[index]);
  }

  /// 検証を通った1件。目指す姿が空、または区間が足りなければ null。
  SetupMainTargetDraft? toDraft() {
    final String text = vision.trim();
    if (text.isEmpty || actions.length != subTargets.length + 1) {
      return null;
    }
    final List<SetupSubTargetDraft> subs = <SetupSubTargetDraft>[];
    for (var index = 0; index < subTargets.length; index++) {
      final int? goal = parseAtLeast(actions[index].goalText, 1);
      if (goal == null) {
        return null;
      }
      final String visionText = subTargets[index].vision.trim();
      subs.add(
        SetupSubTargetDraft(
          id: subTargets[index].persistedId,
          vision: visionText.isEmpty ? null : visionText,
          goalConsecutiveCount: goal,
        ),
      );
    }
    final List<SetupActionDraft> actionDrafts = <SetupActionDraft>[];
    for (final ActionEditor editor in actions) {
      final SetupActionDraft? draft = _actionDraft(editor);
      if (draft == null) {
        return null;
      }
      actionDrafts.add(draft);
    }
    return SetupMainTargetDraft(
      id: _editingTargetId,
      vision: text,
      subTargets: subs,
      actions: actionDrafts,
    );
  }

  void _invalidateUntouched(int from) {
    for (var index = from; index < actions.length; index++) {
      final ActionEditor editor = actions[index];
      if (editor.startDateTouched) {
        continue;
      }
      editor.startDateInitialized = false;
    }
  }

  TimedSchedule? _scheduleOf(ActionEditor editor, int actionId) {
    if (editor.kind != SetupConditionKind.time) {
      return null;
    }
    final ClockTime? start = parseClock(editor.startTimeText);
    final ClockTime? end = parseClock(editor.endTimeText);
    final CalendarDate? date = parseDate(editor.startDateText);
    final int? interval = parseAtLeast(editor.intervalText, 1);
    if (start == null || end == null || date == null || interval == null) {
      return null;
    }
    return tryTimedSchedule(
      actionId: actionId,
      startOn: date,
      intervalDays: interval,
      start: start,
      end: end,
    );
  }

  SetupActionDraft? _actionDraft(ActionEditor editor) {
    if (analyzeAction(editor, goalText: editor.goalText).hasAny) {
      return null;
    }
    final CalendarDate date = parseDate(editor.startDateText)!;
    final int interval = parseAtLeast(editor.intervalText, 1)!;
    final int goal = parseAtLeast(editor.goalText, 1)!;
    final String? place = editor.place.trim().isEmpty
        ? null
        : editor.place.trim();
    if (editor.kind == SetupConditionKind.time) {
      return SetupActionDraft(
        actionId: editor.persistedActionId,
        sectionId: editor.persistedSectionId,
        content: editor.content.trim(),
        startOn: date,
        kind: SetupConditionKind.time,
        startTime: parseClock(editor.startTimeText),
        endTime: parseClock(editor.endTimeText),
        place: place,
        intervalDays: interval,
        notificationEnabled: editor.reminder,
        remindLeadMinutes: editor.reminder
            ? parseAtLeast(editor.leadText, 0)
            : null,
        goalConsecutiveCount: goal,
      );
    }
    return SetupActionDraft(
      actionId: editor.persistedActionId,
      sectionId: editor.persistedSectionId,
      content: editor.content.trim(),
      startOn: date,
      kind: SetupConditionKind.text,
      startText: editor.startText.trim(),
      endText: editor.endText.trim(),
      place: place,
      intervalDays: interval,
      notificationEnabled: editor.reminder,
      notificationTime: editor.reminder
          ? parseClock(editor.notificationTimeText)
          : null,
      goalConsecutiveCount: goal,
    );
  }

  String _signature(ActionEditor editor) {
    return '${editor.startDateText}|${editor.startTimeText}|'
        '${editor.endTimeText}|${editor.intervalText}';
  }

  int _id() {
    final int id = _nextId;
    _nextId += 1;
    return id;
  }
}

ActionEditor _editorFromSection(Section section, int goal) {
  final ActionDefinition definition = section.action.definition;
  final ActionEditor editor = ActionEditor(startOn: section.action.startOn)
    ..content = definition.content
    ..place = definition.place ?? ''
    ..intervalText = '${definition.interval.days}'
    ..goalText = '$goal'
    ..reminder = definition.notificationEnabled
    ..startDateInitialized = true
    ..startDateTouched = true
    ..persistedActionId = section.action.id
    ..persistedSectionId = section.id;
  if (definition.startCondition.form == ConditionForm.textOnly) {
    editor.kind = SetupConditionKind.text;
    editor.startText = definition.startCondition.text ?? '';
    editor.endText = definition.completionCondition.text ?? '';
    final ClockTime? notificationTime = definition.notificationTime;
    if (notificationTime != null) {
      editor.notificationTimeText = formatClock(notificationTime);
    }
    return editor;
  }
  editor.kind = SetupConditionKind.time;
  editor.startTimeText = formatClock(definition.startCondition.time!);
  editor.endTimeText = formatClock(definition.completionCondition.time!);
  editor.leadText = '${definition.remindLeadTime?.minutes ?? 30}';
  return editor;
}

SubTarget _subTargetOf(MainTarget target, int id) {
  for (final SubTarget subTarget in target.subTargets) {
    if (subTarget.id == id) {
      return subTarget;
    }
  }
  throw DomainInvariantException('到達先のサブターゲットが見つかりません。');
}

/// [goalText] は、その区間のアクションが持つ目標連続回数。
///
/// 登録済みのアクションを変えるときだけ、日付の下限 [earliestDate] と N の下限
/// [minimumGoal] を渡す。[keptDate] と [keptGoal] は元の値で、変えていなければ下限を問わない。
ActionIssues analyzeAction(
  ActionEditor editor, {
  required String goalText,
  CalendarDate? earliestDate,
  CalendarDate? keptDate,
  int minimumGoal = 1,
  int? keptGoal,
}) {
  final int? goalCount = parseAtLeast(goalText, 1);
  final FieldIssue? goal = goalCount == null
      ? FieldIssue.atLeastOne
      : goalCount < minimumGoal && goalCount != keptGoal
      ? FieldIssue.belowStreak
      : null;
  final FieldIssue? content = editor.content.trim().isEmpty
      ? FieldIssue.required
      : null;
  final CalendarDate? startOn = parseDate(editor.startDateText);
  final FieldIssue? date = startOn == null
      ? FieldIssue.date
      : earliestDate != null &&
            startOn != keptDate &&
            calendarDayNumber(startOn) < calendarDayNumber(earliestDate)
      ? FieldIssue.notBeforeToday
      : null;
  final FieldIssue? interval = parseAtLeast(editor.intervalText, 1) == null
      ? FieldIssue.atLeastOne
      : null;
  if (editor.kind == SetupConditionKind.text) {
    return ActionIssues(
      content: content,
      date: date,
      interval: interval,
      goal: goal,
      startText: editor.startText.trim().isEmpty ? FieldIssue.required : null,
      endText: editor.endText.trim().isEmpty ? FieldIssue.required : null,
      notificationTime:
          editor.reminder && parseClock(editor.notificationTimeText) == null
          ? FieldIssue.time
          : null,
    );
  }
  final ClockTime? start = parseClock(editor.startTimeText);
  final ClockTime? end = parseClock(editor.endTimeText);
  FieldIssue? range;
  if (start != null && end != null) {
    if (tryTimedSchedule(
          actionId: -1,
          startOn: parseDate(editor.startDateText) ?? editorFallbackDate,
          intervalDays: 1,
          start: start,
          end: end,
        ) ==
        null) {
      range = FieldIssue.range;
    }
  }
  return ActionIssues(
    content: content,
    date: date,
    interval: interval,
    goal: goal,
    startTime: start == null ? FieldIssue.time : null,
    endTime: end == null ? FieldIssue.time : null,
    range: range,
    lead: editor.reminder && parseAtLeast(editor.leadText, 0) == null
        ? FieldIssue.atLeastZero
        : null,
  );
}

/// 日付がまだ無効なとき、時間帯の長さだけを確かめるために使う。
final CalendarDate editorFallbackDate = CalendarDate(
  year: 2026,
  month: 1,
  day: 1,
);
