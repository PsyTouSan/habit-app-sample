# ローカル通知の発行条件を追加する

実装手順10番目の、リマインダ機能実装の段階で行った修正事項。
完了済みアクション、ターゲットのリマインダについては削除するようにロジックを調整するプロンプトを、Grok4.7を使用して生成。

-- 以下生成内容　--


## 目標

アクションの完了とターゲットの達成に応じて、ローカル通知の予約を出し分ける。既存の「次の1件を予約し、定義変更・完了・削除のあとに組み直す」流れは維持する。pubspec.yaml の依存バージョンは上げない。ドメインは Flutter と Riverpod に依存させない。

## 現状

予約の正本は `ayumion/lib/features/main_target/application/sync_reminders.dart` の `SyncReminders`。区間ごとに `nextNotificationMoment`（`ayumion/lib/shared/domain/schedule_math.dart`）で次の時刻を求め、`ReminderScheduler.replace` で保留中の通知をまとめて置き換える。`replace` は `cancelAllPendingNotifications` のあと、渡された一覧だけを予約する。一覧に無いアクションの保留は消える。すでにシェードへ出た通知は消さない。`cancelAll` には切り替えない。

`nextNotificationMoment` は通知オンと「いま以降の次の時刻」だけを見る。その日の完了も、メインターゲットの達成も見ない。

完了保存のあと組み直しは既に走る。`ExecuteSession.completeOccurrence` がセッションを保存したあとメインターゲットを保存し、`PublishingMainTargetRepository.save` が `SyncReminders.execute` を呼ぶ。振り返りの完了・取り消し、定義の変更、削除もメインターゲットの保存か削除を通る。ここに判定を足せば、それらの経路は同じ組み直しに乗る。セッション保存だけを追加でフックしない。

時刻変更でシェードへ出す処理は `ayumion/android/app/src/main/kotlin/com/example/ayumion/DueReminderRelease.kt`。プラグインの予約キャッシュのうち、時刻を過ぎたものを表示する。完了は見ない。発行してよい予約だけがキャッシュに残るようにすれば、この表示もそれに従う。

その日の完了は `ScheduledSession`。同じ `sectionId` と `executedOn` で `status == ScheduledActionStatus.completed` なら、その予定日は完了済み。判定の仕方は `action_board.dart` の `_completedOn` と同じ。

メインターゲットの達成は `MainTarget.status == TargetStatus.completed`。最終区間が目標連続回数に達したとき、`ProgressTracker.advance` がこの状態にする。このときサブターゲットへ向かう区間も達成済みである。

## 追加するルール

1. 通知を発行する前に、その予定日のアクションが完了済みなら、その1件は通知しない。
   - 例: 段1「毎朝5分歩く」の通知が1月1日 05:30。1月1日 05:00 にその日を完了したあとの組み直しでは、1月1日 05:30 を予約しない。頻度が1日なら次は1月2日 05:30。
   - 完了済みの予定日を飛ばし、未完了で、いま以降の次の予定日を1件だけ予約する。
   - すでにシェードへ出た通知の削除はしない。対象はこれからの発行。

2. そのアクションが属するメインターゲットまたはサブターゲットが達成済み（サブターゲット OR メインターゲットが達成済み。例：`MainTarget.status == TargetStatus.completed`）なら、そのメインターゲットのアクションは予約一覧に入れない。
   - `replace` が保留を置き換えるので、既存の予約は削除される。
   - メインターゲットがまだ進行中なら、達成済みの手前の区間や、まだ開いていない後ろの区間の予約条件は変えない。今回足すのは、メインターゲット自体が達成済みのときだけ。

## 触る場所

- 完了済み予定日を飛ばす判定と、達成済みメインターゲットを予約から外す判定は、セッションとメインターゲットを読めるアプリケーション層に置く。`nextNotificationMoment` は時刻計算のままにしてよい。完了の集合を受け取る純粋関数に分けるなら、ドメインに置いて Flutter と Riverpod を import しない。
- `SyncReminders` に `ScheduledSessionRepository` を渡す。`syncRemindersProvider` の生成箇所だけ合わせる。
- `DueReminderRelease` は、予約キャッシュに残った期限到来分を表示する役割のままにする。発行してはいけない予定がキャッシュに残らないことを、上の組み直しで満たす。

## テスト

単体テストを追加する。プラグインは起動しない。

- 通知時刻より前にその予定日が完了済みなら、その時刻は予約されず、次の未完了の予定日になる。
- 完了を取り消したあとの組み直しでは、その予定日が次の発行対象なら再び予約される。
- `MainTarget.status` が完了のメインターゲットに属するアクションは、予約一覧に無い。
- メインターゲットが進行中のあいだは、通知オンの区間は従来どおり次の1件が予約される。

`ayumion/patrol_test/reminder_notification_test.dart` は変更しない。既存の通知テストが落ちる変更は、実装側で吸収する。

## 完了条件

追加した単体テストと、既存の通知まわりのテストが通ること。