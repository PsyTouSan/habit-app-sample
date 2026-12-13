import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/relief_result.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/progress_tracker.dart';
import 'package:ayumion/features/main_target/domain/services/relief_suggester.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/domain/services/session_rules.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 今回の自動適用で、ハードルを下げる提案が必要になった区間。
final class ReliefPrompt {
  const ReliefPrompt({
    required this.mainTargetId,
    required this.sectionId,
    required this.actionId,
    required this.lowestStageReliefCount,
    required this.adjustments,
  });

  final int mainTargetId;
  final int sectionId;
  final int actionId;
  final int lowestStageReliefCount;
  final List<ReliefAdjustment> adjustments;
}

/// 救済を折り込んだあとのメインターゲット、予定、提案。
final class DueReliefResult {
  const DueReliefResult({
    required this.targets,
    required this.sessions,
    required this.prompts,
  });

  final List<MainTarget> targets;
  final List<ScheduledSession> sessions;
  final List<ReliefPrompt> prompts;
}

/// 締切を過ぎた未完了へ、進行中の区間だけ救済を一度適用する。
///
/// 同じ予定日は [Section.overdueFoldedThrough] まで折り込み済みとして飛ばす。
/// 提案が必要なときだけ [ReliefPrompt] を返し、案そのものは保存しない。
final class ApplyDueRelief {
  const ApplyDueRelief(this._targets, this._sessions);

  final MainTargetRepository _targets;
  final ScheduledSessionRepository _sessions;

  Future<DueReliefResult> apply({
    required int userId,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    final List<MainTarget> stored = await _targets.findByUserId(userId);
    final List<ScheduledSession> sessions = List<ScheduledSession>.of(
      await _sessions.findByUserId(userId),
    );
    final List<MainTarget> updated = <MainTarget>[];
    final List<ReliefPrompt> prompts = <ReliefPrompt>[];
    for (final MainTarget target in stored) {
      final _TargetPass pass = await _applyTarget(
        target: target,
        sessions: sessions,
        nowUtc: nowUtc,
        utcOffset: utcOffset,
      );
      updated.add(pass.target);
      prompts.addAll(pass.prompts);
    }
    return DueReliefResult(
      targets: updated,
      sessions: sessions,
      prompts: prompts,
    );
  }

  Future<_TargetPass> _applyTarget({
    required MainTarget target,
    required List<ScheduledSession> sessions,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    MainTarget current = target;
    final List<ReliefPrompt> prompts = <ReliefPrompt>[];
    for (var guard = 0; guard < current.sections.length + 1; guard++) {
      final Section? active = _inProgress(current);
      if (active == null) {
        break;
      }
      final _SectionPass pass = await _foldSection(
        target: current,
        section: active,
        sessions: sessions,
        nowUtc: nowUtc,
        utcOffset: utcOffset,
        prompts: prompts,
      );
      if (pass.target != current) {
        await _targets.save(pass.target);
      }
      current = pass.target;
      if (!pass.openedLowerStage) {
        break;
      }
      final Section? opened = _inProgress(current);
      if (opened == null || opened.id == active.id) {
        break;
      }
    }
    return _TargetPass(target: current, prompts: prompts);
  }

  Future<_SectionPass> _foldSection({
    required MainTarget target,
    required Section section,
    required List<ScheduledSession> sessions,
    required DateTime nowUtc,
    required Duration utcOffset,
    required List<ReliefPrompt> prompts,
  }) async {
    final List<CalendarDate> past = _pastDates(
      section: section,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
    );
    if (past.isEmpty) {
      return _SectionPass(target: target, openedLowerStage: false);
    }
    final _MissWindow window = _missWindow(
      section: section,
      past: past,
      sessions: sessions,
    );
    MainTarget current = target;
    if (section.overdueFoldedThrough == null) {
      for (final CalendarDate date in window.alreadyCounted) {
        await _ensureIncomplete(
          target: current,
          section: section,
          date: date,
          sessions: sessions,
        );
      }
    }
    var openedLowerStage = false;
    for (final CalendarDate date in window.pending) {
      final Section? live = _sectionById(current, section.id);
      if (live == null || live.status != TargetStatus.inProgress) {
        break;
      }
      await _ensureIncomplete(
        target: current,
        section: live,
        date: date,
        sessions: sessions,
      );
      final ProgressResult result = const ProgressTracker().recordOverdue(
        current,
        sectionId: section.id,
        today: calendarDateAt(nowUtc, utcOffset),
      );
      current = _withCursor(result.mainTarget, section.id, date);
      final ReliefResult? relief = result.relief;
      if (relief != null && relief.suggestLowerHurdle) {
        final Section prompted = _sectionById(current, section.id)!;
        prompts.add(
          ReliefPrompt(
            mainTargetId: current.id,
            sectionId: prompted.id,
            actionId: prompted.action.id,
            lowestStageReliefCount: prompted.lowestStageReliefCount,
            adjustments: const ReliefSuggester().suggest(
              prompted.action.definition,
            ),
          ),
        );
      }
      if (relief?.kind == ReliefKind.lowerStage) {
        current = _withCursor(current, section.id, past.last);
        final Section? opened = _inProgress(current);
        if (opened != null) {
          current = _withCursor(current, opened.id, date);
        }
        openedLowerStage = true;
        break;
      }
    }
    if (!openedLowerStage) {
      current = _withCursor(current, section.id, past.last);
    }
    return _SectionPass(target: current, openedLowerStage: openedLowerStage);
  }

  Future<void> _ensureIncomplete({
    required MainTarget target,
    required Section section,
    required CalendarDate date,
    required List<ScheduledSession> sessions,
  }) async {
    if (_sessionOn(sessions, section.id, date) != null) {
      return;
    }
    final ScheduledSession created = const SessionRules().project(
      id: _nextId(sessions),
      userId: target.userId,
      sectionId: section.id,
      actionId: section.action.id,
      definition: section.action.definition,
      executedOn: date,
    );
    await _sessions.save(created);
    sessions.add(created);
  }
}

final class _TargetPass {
  const _TargetPass({required this.target, required this.prompts});

  final MainTarget target;
  final List<ReliefPrompt> prompts;
}

final class _SectionPass {
  const _SectionPass({required this.target, required this.openedLowerStage});

  final MainTarget target;
  final bool openedLowerStage;
}

final class _MissWindow {
  const _MissWindow({required this.alreadyCounted, required this.pending});

  final List<CalendarDate> alreadyCounted;
  final List<CalendarDate> pending;
}

_MissWindow _missWindow({
  required Section section,
  required List<CalendarDate> past,
  required List<ScheduledSession> sessions,
}) {
  final CalendarDate? cursor = section.overdueFoldedThrough;
  if (cursor != null) {
    return _MissWindow(
      alreadyCounted: const <CalendarDate>[],
      pending: <CalendarDate>[
        for (final CalendarDate date in past)
          if (calendarDayNumber(date) > calendarDayNumber(cursor) &&
              !_completed(sessions, section.id, date))
            date,
      ],
    );
  }
  CalendarDate? lastCompleted;
  for (final CalendarDate date in past) {
    if (_completed(sessions, section.id, date)) {
      lastCompleted = date;
    }
  }
  final List<CalendarDate> trailing = <CalendarDate>[
    for (final CalendarDate date in past)
      if ((lastCompleted == null ||
              calendarDayNumber(date) > calendarDayNumber(lastCompleted)) &&
          !_completed(sessions, section.id, date))
        date,
  ];
  final int skip = section.accumulatedMissCount.value < trailing.length
      ? section.accumulatedMissCount.value
      : trailing.length;
  return _MissWindow(
    alreadyCounted: trailing.take(skip).toList(),
    pending: trailing.skip(skip).toList(),
  );
}

List<CalendarDate> _pastDates({
  required Section section,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final CalendarDate today = calendarDateAt(nowUtc, utcOffset);
  final List<CalendarDate> scheduled = scheduledDatesThrough(
    startOn: section.action.anchorOn,
    interval: section.action.definition.interval,
    from: section.action.anchorOn,
    through: today,
  );
  return <CalendarDate>[
    for (final CalendarDate date in scheduled)
      if (scheduledDayHasPassed(
        date: date,
        definition: section.action.definition,
        today: today,
        nowUtc: nowUtc,
        utcOffset: utcOffset,
      ))
        date,
  ];
}

MainTarget _withCursor(MainTarget target, int sectionId, CalendarDate date) {
  final Section? section = _sectionById(target, sectionId);
  if (section == null) {
    return target;
  }
  final CalendarDate? current = section.overdueFoldedThrough;
  if (current != null &&
      calendarDayNumber(current) >= calendarDayNumber(date)) {
    return target;
  }
  return target.copyWith(
    sections: <Section>[
      for (final Section item in target.sections)
        if (item.id == sectionId)
          item.copyWith(overdueFoldedThrough: date)
        else
          item,
    ],
  );
}

Section? _inProgress(MainTarget target) {
  for (final Section section in target.sections) {
    if (section.status == TargetStatus.inProgress) {
      return section;
    }
  }
  return null;
}

Section? _sectionById(MainTarget target, int sectionId) {
  for (final Section section in target.sections) {
    if (section.id == sectionId) {
      return section;
    }
  }
  return null;
}

bool _completed(
  List<ScheduledSession> sessions,
  int sectionId,
  CalendarDate date,
) {
  return _sessionOn(sessions, sectionId, date)?.status ==
      ScheduledActionStatus.completed;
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

int _nextId(List<ScheduledSession> sessions) {
  var maxId = 0;
  for (final ScheduledSession session in sessions) {
    if (session.id > maxId) {
      maxId = session.id;
    }
  }
  return maxId + 1;
}
