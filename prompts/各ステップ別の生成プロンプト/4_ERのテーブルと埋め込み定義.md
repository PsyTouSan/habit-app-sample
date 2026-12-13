<!-- チャット名: Drift implementation plan -->

# 1回目

.cursor\plans\習慣化アプリ実装計画_fe9a697b.plan.md の「4. Drift。ERのテーブルと埋め込み定義。」相当だけを実装してください。
1から3は完了しています。この段階が終わるまで、5以降には進まないでください。
pubspec.yaml の依存バージョンは上げないでください。Dart 3.11 で生成パッケージの analyzer を揃えるために固定しています。
ドメインは Flutter と Riverpod に依存させないでください。
完了条件は、この段階の flutter test が通ることです。

---

以下は、上記が参照している計画（`prompts/習慣化アプリ実装計画.md`）の該当箇所です。

4. Drift。ERのテーブルと埋め込み定義。ユーザは端末に1人、タイムゾーンは端末から初期化する。リポジトリ実装とマッパー。マイグレーションは v1。

各チャットは前の段階のテストが通ることを完了条件にする。生成物（`*.freezed.dart`、`*.g.dart`、Drift）は手編集せず、`dart run build_runner build --delete-conflicting-outputs` で更新する。

永続化は Drift。Drift の `@DriftDatabase` は composition root の `lib/app/database/` に置き、テーブル定義は各 feature の infrastructure に置く。

`ActionDefinition` はアクションと予定アクションの両方に埋め込まれる。循環を避けるため、両集約が使う値オブジェクト（定義、時刻、頻度、状態）は `lib/shared/domain/` に置く。メインターゲット削除で完了済み予定の外部キーを外す処理は、`main_target` のユースケースが `scheduled_session` の具象に依存しないよう、ドメイン側のポート経由で composition root が結ぶ。

集約はユーザ、メインターゲット、予定アクションの3つ。完了済み予定はメインターゲット削除後も残す。

計算結果の `CurrentState`、`AchievementRatio`、日次達成割合、`ReliefResult` は保存しない。救済の結果だけ、区間とサブターゲットの属性更新として残す。
