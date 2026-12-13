import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/infrastructure/data_sources/main_target_tables.dart';
import 'package:ayumion/features/user/infrastructure/data_sources/users.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_notification.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/infrastructure/mappers/main_target_mapper.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/shared/infrastructure/persistence_exception.dart';
import 'package:drift/drift.dart';

final class DriftMainTargetRepository implements MainTargetRepository {
  DriftMainTargetRepository(this._db, this._sessions);

  final AppDatabase _db;
  final ScheduledSessionRepository _sessions;

  @override
  Future<MainTarget?> findById(int id) async {
    final MainTargetRow? row = await (_db.select(
      _db.mainTargets,
    )..where((MainTargets table) => table.id.equals(id))).getSingleOrNull();
    if (row == null) {
      return null;
    }
    return _load(row);
  }

  @override
  Future<List<MainTarget>> findByUserId(int userId) async {
    final List<MainTargetRow> rows =
        await (_db.select(_db.mainTargets)
              ..where((MainTargets table) => table.userId.equals(userId))
              ..orderBy([(table) => OrderingTerm.asc(table.id)]))
            .get();
    return <MainTarget>[for (final MainTargetRow row in rows) await _load(row)];
  }

  @override
  Future<void> save(MainTarget target) {
    return _db.transaction(() async {
      final UserRow? user =
          await (_db.select(_db.users)
                ..where((Users table) => table.id.equals(target.userId)))
              .getSingleOrNull();
      if (user == null) {
        throw PersistenceException('ユーザが存在しません。');
      }

      await _db
          .into(_db.mainTargets)
          .insertOnConflictUpdate(MainTargetMapper.mainTargetCompanion(target));

      final List<SectionRow> existingSections = await (_db.select(
        _db.sections,
      )..where((Sections table) => table.mainTargetId.equals(target.id))).get();
      final Set<int> existingSectionIds = existingSections
          .map((SectionRow row) => row.id)
          .toSet();
      final List<ActionRow> existingActions = existingSectionIds.isEmpty
          ? <ActionRow>[]
          : await (_db.select(_db.actions)..where(
                  (Actions table) =>
                      table.sectionId.isIn(existingSectionIds.toList()),
                ))
                .get();
      final Set<int> existingActionIds = existingActions
          .map((ActionRow row) => row.id)
          .toSet();
      final Set<int> nextSectionIds = target.sections
          .map((Section section) => section.id)
          .toSet();
      final Set<int> nextActionIds = target.sections
          .map((Section section) => section.action.id)
          .toSet();
      final Set<int> removedSectionIds = existingSectionIds.difference(
        nextSectionIds,
      );
      final Set<int> removedActionIds = existingActionIds.difference(
        nextActionIds,
      );

      await _sessions.releaseLinks(
        sectionIds: removedSectionIds,
        actionIds: removedActionIds,
      );

      final List<int> reminderTargets = <int>{
        ...removedActionIds,
        ...nextActionIds,
      }.toList();
      if (reminderTargets.isNotEmpty) {
        await (_db.delete(_db.reminderNotifications)..where(
              (ReminderNotifications table) =>
                  table.actionId.isIn(reminderTargets),
            ))
            .go();
      }
      if (removedActionIds.isNotEmpty) {
        await (_db.delete(_db.actions)..where(
              (Actions table) => table.id.isIn(removedActionIds.toList()),
            ))
            .go();
      }
      if (existingSectionIds.isNotEmpty) {
        await _parkSectionKeys(target.id);
      }
      if (removedSectionIds.isNotEmpty) {
        await (_db.delete(_db.sections)..where(
              (Sections table) => table.id.isIn(removedSectionIds.toList()),
            ))
            .go();
      }

      for (final SubTarget subTarget in target.subTargets) {
        await _db
            .into(_db.subTargets)
            .insertOnConflictUpdate(
              MainTargetMapper.subTargetCompanion(target.id, subTarget),
            );
      }
      final List<int> nextSubTargetIds = target.subTargets
          .map((SubTarget subTarget) => subTarget.id)
          .toList();
      final DeleteStatement<SubTargets, SubTargetRow> deleteSubTargets =
          _db.delete(_db.subTargets)
            ..where((SubTargets table) => table.mainTargetId.equals(target.id));
      if (nextSubTargetIds.isNotEmpty) {
        deleteSubTargets.where(
          (SubTargets table) => table.id.isNotIn(nextSubTargetIds),
        );
      }
      await deleteSubTargets.go();

      for (final Section section in target.sections) {
        await _db
            .into(_db.sections)
            .insertOnConflictUpdate(
              MainTargetMapper.sectionCompanion(target.id, section),
            );
        await _db
            .into(_db.actions)
            .insertOnConflictUpdate(MainTargetMapper.actionCompanion(section));
        final ReminderNotification? reminder = section.action.reminder;
        if (reminder != null) {
          await _db
              .into(_db.reminderNotifications)
              .insert(MainTargetMapper.reminderCompanion(reminder));
        }
      }
    });
  }

  @override
  Future<void> delete(int id) {
    return _db.transaction(() async {
      final MainTargetRow? existing = await (_db.select(
        _db.mainTargets,
      )..where((MainTargets table) => table.id.equals(id))).getSingleOrNull();
      if (existing == null) {
        return;
      }
      final List<SectionRow> sections = await (_db.select(
        _db.sections,
      )..where((Sections table) => table.mainTargetId.equals(id))).get();
      final List<int> sectionIds = sections
          .map((SectionRow row) => row.id)
          .toList();
      final List<ActionRow> actions = sectionIds.isEmpty
          ? <ActionRow>[]
          : await (_db.select(_db.actions)
                  ..where((Actions table) => table.sectionId.isIn(sectionIds)))
                .get();
      final List<int> actionIds = actions
          .map((ActionRow row) => row.id)
          .toList();
      await _sessions.releaseLinks(
        sectionIds: sectionIds,
        actionIds: actionIds,
      );
      if (actionIds.isNotEmpty) {
        await (_db.delete(_db.reminderNotifications)..where(
              (ReminderNotifications table) => table.actionId.isIn(actionIds),
            ))
            .go();
        await (_db.delete(
          _db.actions,
        )..where((Actions table) => table.id.isIn(actionIds))).go();
      }
      if (sectionIds.isNotEmpty) {
        await (_db.delete(
          _db.sections,
        )..where((Sections table) => table.id.isIn(sectionIds))).go();
      }
      await (_db.delete(
        _db.subTargets,
      )..where((SubTargets table) => table.mainTargetId.equals(id))).go();
      await (_db.delete(
        _db.mainTargets,
      )..where((MainTargets table) => table.id.equals(id))).go();
    });
  }

  Future<MainTarget> _load(MainTargetRow target) async {
    final List<SubTargetRow> subTargets =
        await (_db.select(_db.subTargets)
              ..where(
                (SubTargets table) => table.mainTargetId.equals(target.id),
              )
              ..orderBy([(table) => OrderingTerm.asc(table.id)]))
            .get();
    final List<SectionRow> sections = await (_db.select(
      _db.sections,
    )..where((Sections table) => table.mainTargetId.equals(target.id))).get();
    final List<int> sectionIds = sections
        .map((SectionRow row) => row.id)
        .toList();
    final List<ActionRow> actions = sectionIds.isEmpty
        ? <ActionRow>[]
        : await (_db.select(
            _db.actions,
          )..where((Actions table) => table.sectionId.isIn(sectionIds))).get();
    final List<int> actionIds = actions.map((ActionRow row) => row.id).toList();
    final List<ReminderNotificationRow> reminders = actionIds.isEmpty
        ? <ReminderNotificationRow>[]
        : await (_db.select(_db.reminderNotifications)..where(
                (ReminderNotifications table) => table.actionId.isIn(actionIds),
              ))
              .get();
    return MainTargetMapper.toDomain(
      target: target,
      subTargets: subTargets,
      sections: sections,
      actions: actions,
      reminders: reminders,
    );
  }

  /// 段と到達先の一意制約を一時的に空け、入れ替えを許す。
  Future<void> _parkSectionKeys(int mainTargetId) {
    return _db.customStatement(
      'UPDATE sections SET stage = stage + 100000, '
      'destination_sub_target_id = NULL WHERE main_target_id = ?',
      <Object>[mainTargetId],
    );
  }
}
