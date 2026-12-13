import 'package:ayumion/features/user/infrastructure/data_sources/users.dart';
import 'package:ayumion/shared/infrastructure/embedded_action_definition_columns.dart';
import 'package:drift/drift.dart';

/// メインターゲット。
@DataClassName('MainTargetRow')
class MainTargets extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get userId => integer().references(
    Users,
    #id,
    onDelete: KeyAction.restrict,
    initiallyDeferred: true,
  )();

  TextColumn get vision => text()();

  TextColumn get status => text()();
}

/// サブターゲット。目指す姿は空でもよい。
@DataClassName('SubTargetRow')
class SubTargets extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get mainTargetId => integer().references(
    MainTargets,
    #id,
    onDelete: KeyAction.restrict,
    initiallyDeferred: true,
  )();

  TextColumn get vision => text().nullable()();

  IntColumn get goalConsecutiveCount => integer()();
}

/// 区間。同一メインターゲット内の段は一意。到達先が空なら最終区間。
///
  /// `destinationAchieved` は ER 図の列には無い。段を下げて区間を再び
  /// 進行中にしても、到達先を達成済みとして残すために保存する。
  /// `overdueFoldedThrough` も ER 図の列には無い。同じ見逃しへ救済を
  /// 二度適用しないための、折り込み済み予定日である。
@DataClassName('SectionRow')
class Sections extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get mainTargetId => integer().references(
    MainTargets,
    #id,
    onDelete: KeyAction.restrict,
    initiallyDeferred: true,
  )();

  IntColumn get stage => integer()();

  IntColumn get destinationSubTargetId =>
      integer().unique().nullable().references(
        SubTargets,
        #id,
        onDelete: KeyAction.restrict,
        initiallyDeferred: true,
      )();

  IntColumn get goalConsecutiveCount => integer().nullable()();

  IntColumn get consecutiveCount => integer()();

  IntColumn get accumulatedMissCount => integer()();

  IntColumn get allowedMissCount => integer()();

  IntColumn get lowestStageReliefCount => integer()();

  TextColumn get status => text()();

  BoolColumn get destinationAchieved => boolean()();

  TextColumn get overdueFoldedThrough => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => <Set<Column>>[
    <Column>{mainTargetId, stage},
  ];
}

/// 区間と1対1のアクション。定義は列として埋め込む。
@DataClassName('ActionRow')
class Actions extends Table with EmbeddedActionDefinitionColumns {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get sectionId => integer().unique().references(
    Sections,
    #id,
    onDelete: KeyAction.restrict,
    initiallyDeferred: true,
  )();

  TextColumn get startOn => text()();

  /// 予定計算の起点日。ER 図の列には無い。途中変更や段を開いた日で、開始日から離れる。
  TextColumn get scheduleAnchorOn => text()();
}

/// アクションにつき次の1件。通知オフのときは行を作らない。
@DataClassName('ReminderNotificationRow')
class ReminderNotifications extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get actionId => integer().unique().references(
    Actions,
    #id,
    onDelete: KeyAction.restrict,
    initiallyDeferred: true,
  )();

  TextColumn get title => text()();

  TextColumn get body => text()();

  TextColumn get notifyAt => text()();
}
