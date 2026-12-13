import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/main_target/domain/models/action.dart'
    as domain;
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_notification.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:ayumion/shared/infrastructure/persistence_exception.dart';
import 'package:ayumion/shared/infrastructure/stored_values.dart';
import 'package:drift/drift.dart';

abstract final class MainTargetMapper {
  static MainTargetsCompanion mainTargetCompanion(MainTarget target) {
    return MainTargetsCompanion(
      id: Value(target.id),
      userId: Value(target.userId),
      vision: Value(target.vision),
      status: Value(target.status.name),
    );
  }

  static SubTargetsCompanion subTargetCompanion(
    int mainTargetId,
    SubTarget subTarget,
  ) {
    return SubTargetsCompanion(
      id: Value(subTarget.id),
      mainTargetId: Value(mainTargetId),
      vision: Value(subTarget.vision),
      goalConsecutiveCount: Value(subTarget.goalConsecutiveCount),
    );
  }

  static SectionsCompanion sectionCompanion(int mainTargetId, Section section) {
    return SectionsCompanion(
      id: Value(section.id),
      mainTargetId: Value(mainTargetId),
      stage: Value(section.stage.value),
      destinationSubTargetId: Value(section.destinationSubTargetId),
      goalConsecutiveCount: Value(section.goalConsecutiveCount),
      consecutiveCount: Value(section.consecutiveCount.value),
      accumulatedMissCount: Value(section.accumulatedMissCount.value),
      allowedMissCount: Value(section.allowedMissCount.value),
      lowestStageReliefCount: Value(section.lowestStageReliefCount),
      status: Value(section.status.name),
      destinationAchieved: Value(section.destinationAchieved),
      overdueFoldedThrough: Value(_date(section.overdueFoldedThrough)),
    );
  }

  static ActionsCompanion actionCompanion(Section section) {
    final StoredActionDefinition stored = StoredActionDefinition.fromDomain(
      section.action.definition,
    );
    return ActionsCompanion(
      id: Value(section.action.id),
      sectionId: Value(section.id),
      startOn: Value(StoredCalendarDate.encode(section.action.startOn)),
      scheduleAnchorOn: Value(
        StoredCalendarDate.encode(section.action.anchorOn),
      ),
      definitionStartTime: Value(stored.startTime),
      definitionStartText: Value(stored.startText),
      definitionCompletionTime: Value(stored.completionTime),
      definitionCompletionText: Value(stored.completionText),
      definitionPlace: Value(stored.place),
      definitionIntervalDays: Value(stored.intervalDays),
      definitionContent: Value(stored.content),
      definitionNotificationEnabled: Value(stored.notificationEnabled),
      definitionRemindLeadMinutes: Value(stored.remindLeadMinutes),
      definitionNotificationTime: Value(stored.notificationTime),
    );
  }

  static ReminderNotificationsCompanion reminderCompanion(
    ReminderNotification reminder,
  ) {
    return ReminderNotificationsCompanion(
      id: Value(reminder.id),
      actionId: Value(reminder.actionId),
      title: Value(reminder.title),
      body: Value(reminder.body),
      notifyAt: Value(StoredDateTime.encode(reminder.notifyAt)),
    );
  }

  static MainTarget toDomain({
    required MainTargetRow target,
    required List<SubTargetRow> subTargets,
    required List<SectionRow> sections,
    required List<ActionRow> actions,
    required List<ReminderNotificationRow> reminders,
  }) {
    final Map<int, ReminderNotificationRow> remindersByAction =
        <int, ReminderNotificationRow>{
          for (final ReminderNotificationRow reminder in reminders)
            reminder.actionId: reminder,
        };
    final Map<int, ActionRow> actionsBySection = <int, ActionRow>{
      for (final ActionRow action in actions) action.sectionId: action,
    };
    final List<SectionRow> byStage = List<SectionRow>.of(sections)
      ..sort(
        (SectionRow left, SectionRow right) =>
            left.stage.compareTo(right.stage),
      );

    return MainTarget(
      id: target.id,
      userId: target.userId,
      vision: target.vision,
      status: StoredEnums.targetStatus(target.status),
      subTargets: <SubTarget>[
        for (final SubTargetRow row in subTargets)
          SubTarget(
            id: row.id,
            vision: row.vision,
            goalConsecutiveCount: row.goalConsecutiveCount,
          ),
      ],
      sections: <Section>[
        for (final SectionRow row in byStage)
          Section(
            id: row.id,
            stage: Stage(value: row.stage),
            destinationSubTargetId: row.destinationSubTargetId,
            goalConsecutiveCount: row.goalConsecutiveCount,
            action: _action(row.id, actionsBySection, remindersByAction),
            consecutiveCount: ConsecutiveCount(value: row.consecutiveCount),
            accumulatedMissCount: AccumulatedMissCount(
              value: row.accumulatedMissCount,
            ),
            allowedMissCount: AllowedMissCount(value: row.allowedMissCount),
            lowestStageReliefCount: row.lowestStageReliefCount,
            destinationAchieved: row.destinationAchieved,
            overdueFoldedThrough: _calendarDate(row.overdueFoldedThrough),
            status: StoredEnums.targetStatus(row.status),
          ),
      ],
    );
  }

  static String? _date(CalendarDate? date) {
    if (date == null) {
      return null;
    }
    return StoredCalendarDate.encode(date);
  }

  static CalendarDate? _calendarDate(String? value) {
    if (value == null) {
      return null;
    }
    return StoredCalendarDate.decode(value);
  }

  static domain.Action _action(
    int sectionId,
    Map<int, ActionRow> actionsBySection,
    Map<int, ReminderNotificationRow> remindersByAction,
  ) {
    final ActionRow? row = actionsBySection[sectionId];
    if (row == null) {
      throw PersistenceException('区間にアクションがありません。');
    }
    final ReminderNotificationRow? reminder = remindersByAction[row.id];
    return domain.Action(
      id: row.id,
      startOn: StoredCalendarDate.decode(row.startOn),
      scheduleAnchorOn: StoredCalendarDate.decode(row.scheduleAnchorOn),
      definition: StoredActionDefinition(
        startTime: row.definitionStartTime,
        startText: row.definitionStartText,
        completionTime: row.definitionCompletionTime,
        completionText: row.definitionCompletionText,
        place: row.definitionPlace,
        intervalDays: row.definitionIntervalDays,
        content: row.definitionContent,
        notificationEnabled: row.definitionNotificationEnabled,
        remindLeadMinutes: row.definitionRemindLeadMinutes,
        notificationTime: row.definitionNotificationTime,
      ).toDomain(),
      reminder: reminder == null
          ? null
          : ReminderNotification(
              id: reminder.id,
              actionId: reminder.actionId,
              title: reminder.title,
              body: reminder.body,
              notifyAt: StoredDateTime.decode(reminder.notifyAt),
            ),
    );
  }
}
