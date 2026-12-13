import 'package:ayumion/features/main_target/infrastructure/data_sources/main_target_tables.dart';
import 'package:ayumion/features/user/infrastructure/data_sources/users.dart';
import 'package:ayumion/shared/infrastructure/embedded_action_definition_columns.dart';
import 'package:drift/drift.dart';

/// 予定アクション。定義はその回が作られた時点のコピー。
@DataClassName('ScheduledSessionRow')
class ScheduledSessions extends Table with EmbeddedActionDefinitionColumns {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get userId => integer().references(
    Users,
    #id,
    onDelete: KeyAction.restrict,
    initiallyDeferred: true,
  )();

  IntColumn get sectionId => integer().nullable().references(
    Sections,
    #id,
    onDelete: KeyAction.restrict,
    initiallyDeferred: true,
  )();

  IntColumn get actionId => integer().nullable().references(
    Actions,
    #id,
    onDelete: KeyAction.restrict,
    initiallyDeferred: true,
  )();

  TextColumn get executedOn => text()();

  TextColumn get startTime => text().nullable()();

  TextColumn get completionTime => text().nullable()();

  TextColumn get status => text()();

  TextColumn get completionPath => text().nullable()();
}
