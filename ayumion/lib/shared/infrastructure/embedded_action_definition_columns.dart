import 'package:drift/drift.dart';

/// [ActionDefinition] を親テーブルへ埋め込む列。
///
/// 開始条件、完了条件、実行頻度、通知先行時間は独自のテーブルにしない。
mixin EmbeddedActionDefinitionColumns on Table {
  TextColumn get definitionStartTime => text().nullable()();

  TextColumn get definitionStartText => text().nullable()();

  TextColumn get definitionCompletionTime => text().nullable()();

  TextColumn get definitionCompletionText => text().nullable()();

  TextColumn get definitionPlace => text().nullable()();

  IntColumn get definitionIntervalDays => integer()();

  TextColumn get definitionContent => text()();

  BoolColumn get definitionNotificationEnabled => boolean()();

  IntColumn get definitionRemindLeadMinutes => integer().nullable()();

  TextColumn get definitionNotificationTime => text().nullable()();
}
