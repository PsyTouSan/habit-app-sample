import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/shared/infrastructure/stored_values.dart';
import 'package:drift/drift.dart';

abstract final class ScheduledSessionMapper {
  static ScheduledSessionsCompanion companion(ScheduledSession session) {
    final StoredActionDefinition stored = StoredActionDefinition.fromDomain(
      session.definition,
    );
    return ScheduledSessionsCompanion(
      id: Value(session.id),
      userId: Value(session.userId),
      sectionId: Value(session.sectionId),
      actionId: Value(session.actionId),
      executedOn: Value(StoredCalendarDate.encode(session.executedOn)),
      startTime: Value(StoredClockTime.encode(session.startTime)),
      completionTime: Value(StoredClockTime.encode(session.completionTime)),
      status: Value(session.status.name),
      completionPath: Value(session.completionPath?.name),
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

  static ScheduledSession toDomain(ScheduledSessionRow row) {
    return ScheduledSession(
      id: row.id,
      userId: row.userId,
      sectionId: row.sectionId,
      actionId: row.actionId,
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
      executedOn: StoredCalendarDate.decode(row.executedOn),
      startTime: StoredClockTime.decode(row.startTime),
      completionTime: StoredClockTime.decode(row.completionTime),
      status: StoredEnums.scheduledStatus(row.status),
      completionPath: row.completionPath == null
          ? null
          : StoredEnums.completionPath(row.completionPath!),
    );
  }
}
