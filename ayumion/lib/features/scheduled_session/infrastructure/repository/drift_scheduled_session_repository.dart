import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/data_sources/scheduled_sessions.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/mappers/scheduled_session_mapper.dart';
import 'package:ayumion/shared/domain/scheduled_action_status.dart';
import 'package:drift/drift.dart';

final class DriftScheduledSessionRepository
    implements ScheduledSessionRepository {
  DriftScheduledSessionRepository(this._db);

  final AppDatabase _db;

  @override
  Future<ScheduledSession?> findById(int id) async {
    final ScheduledSessionRow? row =
        await (_db.select(_db.scheduledSessions)
              ..where((ScheduledSessions table) => table.id.equals(id)))
            .getSingleOrNull();
    if (row == null) {
      return null;
    }
    return ScheduledSessionMapper.toDomain(row);
  }

  @override
  Future<List<ScheduledSession>> findByUserId(int userId) async {
    final List<ScheduledSessionRow> rows =
        await (_db.select(_db.scheduledSessions)
              ..where((ScheduledSessions table) => table.userId.equals(userId))
              ..orderBy([(table) => OrderingTerm.asc(table.id)]))
            .get();
    return <ScheduledSession>[
      for (final ScheduledSessionRow row in rows)
        ScheduledSessionMapper.toDomain(row),
    ];
  }

  @override
  Future<void> save(ScheduledSession session) {
    return _db
        .into(_db.scheduledSessions)
        .insertOnConflictUpdate(ScheduledSessionMapper.companion(session));
  }

  @override
  Future<void> releaseLinks({
    required Iterable<int> sectionIds,
    required Iterable<int> actionIds,
  }) {
    return _db.transaction(() async {
      final List<int> sections = sectionIds.toSet().toList();
      final List<int> actions = actionIds.toSet().toList();
      if (sections.isEmpty && actions.isEmpty) {
        return;
      }
      final String completed = ScheduledActionStatus.completed.name;

      Expression<bool> matches(ScheduledSessions table) {
        final List<Expression<bool>> parts = <Expression<bool>>[];
        if (sections.isNotEmpty) {
          parts.add(table.sectionId.isIn(sections));
        }
        if (actions.isNotEmpty) {
          parts.add(table.actionId.isIn(actions));
        }
        return parts.reduce((Expression<bool> left, Expression<bool> right) {
          return left | right;
        });
      }

      await (_db.delete(_db.scheduledSessions)..where(
            (ScheduledSessions table) =>
                matches(table) & table.status.equals(completed).not(),
          ))
          .go();
      await (_db.update(_db.scheduledSessions)..where(
            (ScheduledSessions table) =>
                matches(table) & table.status.equals(completed),
          ))
          .write(
            const ScheduledSessionsCompanion(
              sectionId: Value(null),
              actionId: Value(null),
            ),
          );
    });
  }
}
