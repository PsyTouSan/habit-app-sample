import 'package:ayumion/features/main_target/infrastructure/data_sources/main_target_tables.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/data_sources/scheduled_sessions.dart';
import 'package:ayumion/features/user/infrastructure/data_sources/users.dart';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// ローカルデータベース。スキーマは v4。
@DriftDatabase(
  tables: <Type>[
    Users,
    MainTargets,
    SubTargets,
    Sections,
    Actions,
    ReminderNotifications,
    ScheduledSessions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? openAyumionDatabase());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (Migrator migrator, int from, int to) async {
      if (from < 2) {
        await migrator.addColumn(sections, sections.overdueFoldedThrough);
      }
      if (from < 3) {
        // SQLite は NOT NULL の列を既定値なしで追加できないので、仮の値で足してから埋める。
        await customStatement(
          "ALTER TABLE actions ADD COLUMN schedule_anchor_on TEXT NOT NULL DEFAULT ''",
        );
        await customStatement(
          'UPDATE actions SET schedule_anchor_on = start_on',
        );
      }
      if (from < 4) {
        await migrator.dropColumn(actions, 'definition_name');
        await migrator.dropColumn(scheduledSessions, 'definition_name');
      }
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

/// アプリのドキュメントディレクトリへ開く。
QueryExecutor openAyumionDatabase() {
  return driftDatabase(name: 'ayumion');
}
