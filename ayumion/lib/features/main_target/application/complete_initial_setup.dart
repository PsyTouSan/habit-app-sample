import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/current_state.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_notification.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/achievement_calculator.dart';
import 'package:ayumion/features/main_target/domain/services/reminder_planner.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/shared/domain/action_definition.dart';
import 'package:ayumion/shared/domain/action_interval.dart';
import 'package:ayumion/shared/domain/completion_condition.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:ayumion/shared/domain/remind_lead_time.dart';
import 'package:ayumion/shared/domain/start_condition.dart';

/// 初回セットアップを保存できなかった理由。
enum InitialSetupFailure {
  /// 目指す姿が1件もない。
  noVision,

  /// 区間の数がサブターゲット数より1つ多くない。
  sectionMismatch,

  /// アクションの定義が不変条件を満たさない。
  invalidAction,
}

/// 初回セットアップの保存を拒否した。
final class InitialSetupException implements Exception {
  const InitialSetupException(this.failure);

  final InitialSetupFailure failure;

  @override
  String toString() => 'InitialSetupException(${failure.name})';
}

/// 初回セットアップで、メインターゲットをまとめて保存する。
///
/// 達成割合は受け取らない。時刻の重なりは保存を止めない。
/// 別メインターゲットとの重なりは、画面側の警告で案内する。
final class CompleteInitialSetup {
  const CompleteInitialSetup(this._users, this._targets);

  final UserRepository _users;
  final MainTargetRepository _targets;

  /// 検証を通った草案だけを保存し、保存した集約を返す。
  Future<List<MainTarget>> execute({
    required List<SetupMainTargetDraft> drafts,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    final User user = await _users.ensureCurrent();
    final List<MainTarget> existing = await _targets.findByUserId(user.id);
    _validate(drafts);
    final _IdSource ids = _IdSource(_maxId(existing) + 1);
    final DateTime now = nowUtc.toUtc();
    final List<MainTarget> created = <MainTarget>[
      for (final SetupMainTargetDraft draft in drafts)
        _assemble(
          ids: ids,
          userId: user.id,
          draft: draft,
          nowUtc: now,
          utcOffset: utcOffset,
        ),
    ];
    for (final MainTarget target in created) {
      await _targets.save(target);
    }
    return created;
  }
}

void _validate(List<SetupMainTargetDraft> drafts) {
  if (drafts.isEmpty) {
    throw const InitialSetupException(InitialSetupFailure.noVision);
  }
  for (final SetupMainTargetDraft draft in drafts) {
    if (draft.vision.trim().isEmpty) {
      throw const InitialSetupException(InitialSetupFailure.noVision);
    }
    if (draft.actions.length != draft.subTargets.length + 1) {
      throw const InitialSetupException(InitialSetupFailure.sectionMismatch);
    }
    for (final SetupSubTargetDraft subTarget in draft.subTargets) {
      if (subTarget.goalConsecutiveCount < 1) {
        throw const InitialSetupException(InitialSetupFailure.invalidAction);
      }
    }
    for (final SetupActionDraft action in draft.actions) {
      if (action.goalConsecutiveCount < 1) {
        throw const InitialSetupException(InitialSetupFailure.invalidAction);
      }
      try {
        definitionFromSetupDraft(action);
      } on DomainInvariantException {
        throw const InitialSetupException(InitialSetupFailure.invalidAction);
      }
    }
  }
}

MainTarget _assemble({
  required _IdSource ids,
  required int userId,
  required SetupMainTargetDraft draft,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final List<SubTarget> subTargets = <SubTarget>[
    for (final SetupSubTargetDraft subTarget in draft.subTargets)
      SubTarget(
        id: ids.next(),
        vision: _optional(subTarget.vision),
        goalConsecutiveCount: subTarget.goalConsecutiveCount,
      ),
  ];
  final List<Action> actions = <Action>[
    for (final SetupActionDraft action in draft.actions)
      Action(
        id: ids.next(),
        startOn: action.startOn,
        definition: definitionFromSetupDraft(action),
      ),
  ];
  final List<int> sectionIds = <int>[
    for (var index = 0; index < actions.length; index++) ids.next(),
  ];
  final MainTarget provisional = composeMainTarget(
    id: ids.next(),
    userId: userId,
    vision: draft.vision.trim(),
    subTargets: subTargets,
    sectionsInStageOrder: <SectionDraft>[
      for (var index = 0; index < actions.length; index++)
        SectionDraft(
          sectionId: sectionIds[index],
          action: actions[index],
          goalConsecutiveCount: draft.actions[index].goalConsecutiveCount,
        ),
    ],
  );
  final CurrentState state = const AchievementCalculator().currentStateOf(
    provisional,
  );
  const ReminderPlanner planner = ReminderPlanner();
  return provisional.copyWith(
    sections: <Section>[
      for (final Section section in provisional.sections)
        _withReminder(
          section: section,
          planner: planner,
          state: state,
          ids: ids,
          nowUtc: nowUtc,
          utcOffset: utcOffset,
        ),
    ],
  );
}

Section _withReminder({
  required Section section,
  required ReminderPlanner planner,
  required CurrentState state,
  required _IdSource ids,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  if (!section.action.definition.notificationEnabled) {
    return section;
  }
  final ReminderNotification reminder = planner.plan(
    id: ids.next(),
    action: section.action,
    state: state,
    nowUtc: nowUtc,
    utcOffset: utcOffset,
  );
  return section.copyWith(action: section.action.copyWith(reminder: reminder));
}

/// 草案からアクション定義を作る。足りない値は [InitialSetupException] にする。
ActionDefinition definitionFromSetupDraft(SetupActionDraft draft) {
  final String? place = _optional(draft.place);
  switch (draft.kind) {
    case SetupConditionKind.time:
      final start = draft.startTime;
      final end = draft.endTime;
      if (start == null || end == null) {
        throw const InitialSetupException(InitialSetupFailure.invalidAction);
      }
      if (draft.notificationEnabled && draft.remindLeadMinutes == null) {
        throw const InitialSetupException(InitialSetupFailure.invalidAction);
      }
      return ActionDefinition(
        startCondition: StartCondition(time: start),
        completionCondition: CompletionCondition(time: end),
        place: place,
        interval: ActionInterval(days: draft.intervalDays),
        content: draft.content,
        notificationEnabled: draft.notificationEnabled,
        remindLeadTime: draft.notificationEnabled
            ? RemindLeadTime(minutes: draft.remindLeadMinutes!)
            : null,
      );
    case SetupConditionKind.text:
      final String? startText = _optional(draft.startText);
      final String? endText = _optional(draft.endText);
      if (startText == null || endText == null) {
        throw const InitialSetupException(InitialSetupFailure.invalidAction);
      }
      if (draft.notificationEnabled && draft.notificationTime == null) {
        throw const InitialSetupException(InitialSetupFailure.invalidAction);
      }
      return ActionDefinition(
        startCondition: StartCondition(text: startText),
        completionCondition: CompletionCondition(text: endText),
        place: place,
        interval: ActionInterval(days: draft.intervalDays),
        content: draft.content,
        notificationEnabled: draft.notificationEnabled,
        notificationTime: draft.notificationEnabled
            ? draft.notificationTime
            : null,
      );
  }
}

String? _optional(String? value) {
  if (value == null) {
    return null;
  }
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

int _maxId(Iterable<MainTarget> targets) {
  var maxId = 0;
  for (final MainTarget target in targets) {
    maxId = _larger(maxId, target.id);
    for (final SubTarget subTarget in target.subTargets) {
      maxId = _larger(maxId, subTarget.id);
    }
    for (final Section section in target.sections) {
      maxId = _larger(maxId, section.id);
      maxId = _larger(maxId, section.action.id);
      final ReminderNotification? reminder = section.action.reminder;
      if (reminder != null) {
        maxId = _larger(maxId, reminder.id);
      }
    }
  }
  return maxId;
}

int _larger(int left, int right) => left > right ? left : right;

final class _IdSource {
  _IdSource(this._next);

  int _next;

  int next() {
    final int id = _next;
    _next += 1;
    return id;
  }
}
