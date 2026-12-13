# ER図

- データベース設計において、データ構造やデータ同士の関係を視覚的に図示したもの。
- モデル (概念)から具体的な実装へ落とし込むのに使える。

ER図を以下に示す。ローカル永続化を前提に、ドメインのエンティティをテーブルとする。ドメインで宣言した値オブジェクトは識別子を持たせず、属性の型として埋め込む。値オブジェクトとして宣言されていない属性は、DateTime・String・int 等のプリミティブ型のままとする。

```mermaid
erDiagram
    User ||--o{ MainTarget : "設定する"
    MainTarget ||--o{ SubTarget : "含む"
    MainTarget ||--|{ Section : "区間を持つ"
    Section ||--o| SubTarget : "到達先"
    Section ||--|| Action : "1種類の行動"
    Action ||--o| ReminderNotification : "次の通知"
    User ||--o{ ScheduledSession : "履歴の所有者"
    Section |o--o{ ScheduledSession : "実施回"
    Action |o--o{ ScheduledSession : "実施回"

    User {
        int id PK "ユーザID"
        string timezone "タイムゾーン"
    }

    MainTarget {
        int id PK "識別子"
        int user_id FK "ユーザID"
        string vision "目指す姿"
        TargetStatus status "ターゲット状態"
    }

    SubTarget {
        int id PK "識別子"
        int main_target_id FK "メインターゲット"
        string vision "目指す姿 NULL可"
        int goal_consecutive_count "目標連続回数N 初期値7"
    }

    Section {
        int id PK "識別子"
        int main_target_id FK "メインターゲット"
        Stage stage "段 1が最低"
        int destination_sub_target_id FK "到達先 NULLなら最終区間"
        int goal_consecutive_count "最終区間のN NULL可"
        ConsecutiveCount consecutive_count "区間内の連続回数"
        AccumulatedMissCount accumulated_miss_count "未完了連続回数"
        AllowedMissCount allowed_miss_count "未完了許容回数X 初期値1"
        int lowest_stage_relief_count "その区間での救済策発動回数"
        TargetStatus status "ターゲット状態"
    }

    Action {
        int id PK "識別子"
        int section_id FK "区間 UK"
        date start_on "開始日"
        ActionDefinition definition "現在の定義"
    }

    ReminderNotification {
        int id PK "識別子"
        int action_id FK "アクション UK"
        string title "通知タイトル"
        string body "通知内容"
        datetime notify_at "通知時間"
    }

    ScheduledSession {
        int id PK "識別子"
        int user_id FK "履歴の所有者"
        int section_id FK "区間 NULL可"
        int action_id FK "アクション NULL可"
        ActionDefinition definition "実施時の定義のコピー"
        date executed_on "実行日 開始時刻の日"
        time start_time "その回の開始時刻 NULL可"
        time completion_time "その回の完了時刻 NULL可"
        ScheduledActionStatus status "予定アクション状態"
        ActionCompletionPath completion_path "完了時のみ NULL可"
    }
```

複合の値オブジェクトの内部構造は、次のとおり。これらはテーブルではなく、親エンティティへ埋め込む型である。

```mermaid
erDiagram
    ActionDefinition {
        StartCondition start_condition "開始条件"
        CompletionCondition completion_condition "完了条件"
        string place "場所 NULL可"
        ActionInterval interval "実行頻度 初期値1日"
        string content "行動内容"
        bool notification_enabled "通知の有無"
        RemindLeadTime remind_lead_time "通知先行時間 NULL可"
        time notification_time "通知時間 NULL可"
    }

    StartCondition {
        time start_time "開始時刻 NULL可"
        string text "開始条件テキスト NULL可"
    }

    CompletionCondition {
        time completion_time "完了時刻 NULL可"
        string text "完了条件テキスト NULL可"
    }

    ActionTimeRange {
        time start_time "開始時刻"
        time end_time "終了時刻"
    }

    Stage {
        int value "1以上 1が最低"
    }

    ActionInterval {
        int days "1以上 1は毎日"
    }

    RemindLeadTime {
        int minutes "0以上 初期値30"
    }

    ConsecutiveCount {
        int value "0以上"
    }

    AllowedMissCount {
        int value "0以上 初期値1"
    }

    AccumulatedMissCount {
        int value "0以上"
    }

    TargetStatus {
        string value "進行中 完了 未完了"
    }

    ScheduledActionStatus {
        string value "開始 完了 未完了"
    }

    ActionCompletionPath {
        string value "アプリ 通知 振り返り"
    }
```

## 対応関係

集約は3つに分かれる。メインターゲット集約が目標と行動定義を持ち、予定アクション集約が1回分の実施を持ち、ユーザ集約が利用者自身を持つ。

| テーブル | ドメイン上の位置 | 件数の決まり |
|---|---|---|
| User | 集約ルート | 端末の利用者 |
| MainTarget | 集約ルート | ユーザあたり0件以上。複数指定できる |
| SubTarget | メインターゲット集約 | メインターゲットあたり0件以上 |
| Section | メインターゲット集約 | サブターゲット数 + 1。サブターゲットが0件なら段1の区間が1つ |
| Action | メインターゲット集約 | 区間と1対1。1区間につき1種類 |
| ReminderNotification | メインターゲット集約 | 通知が有効なアクションにつき、次に出す1件 |
| ScheduledSession | 集約ルート | 実行すべき1回分。完了後はメインターゲットを消しても残せる |

区間の到達先は、途中の区間ではサブターゲット、最後の区間ではメインターゲットである。最後の区間だけ `destination_sub_target_id` を持たない。サブターゲットが無いメインターゲットは、メインターゲットへ向かう区間1つのみを持つ。

`Stage` は1以上の整数で、1が最低である。同一メインターゲット内では `(main_target_id, stage)` を一意にする。各サブターゲットは、同じメインターゲット配下のちょうど1区間の到達先になる。

予定計算の起点は `actions.schedule_anchor_on` に置く。`start_on` は、その区間の行動を始める日である。起点の初期値は `start_on` と同じ日である。次の段を開いた日が開始日より後のとき、または進行中に次回の予定日や実行頻度を変えたときは、起点の列だけをその日へ進める。起点より前の日は予定日にしない。

最終区間の達成閾値は、サブターゲットが持たないため区間側の `goal_consecutive_count` に置く。これはドメイン上「目標連続回数」であり、値オブジェクトとしては宣言されていないため int のままとする。初期値はサブターゲットのNと同じ7とする。到達先がサブターゲットの区間では、Nの正は `SubTarget.goal_consecutive_count` であり、区間側のこの列は空にする。達成割合の分母は、要求仕様どおり全サブターゲットのNの合計だけを使い、最終区間のNは分母に含めない。

## 埋め込む値オブジェクト

次の値オブジェクトはテーブルにしない。親エンティティの属性として埋め込む。

- `Action.definition` と `ScheduledSession.definition` は `ActionDefinition` である。編集時は列の一部だけを書き換えず、定義一式を新しい値で置き換える。予定アクションは、その回が作られた時点の定義をコピーする。あとからアクションを編集しても、過去の予定回の表示と実績は変えない。
- `ActionDefinition` の内側では、開始条件を `StartCondition`、完了条件を `CompletionCondition`、実行頻度を `ActionInterval`、通知先行時間を `RemindLeadTime` とする。場所、行動内容、通知の有無、通知時間は値オブジェクトとして宣言されていないためプリミティブのままとする。
- `ActionTimeRange` は開始条件の時刻と完了条件の時刻から決まる実施時間帯であり、独自の列としては持たない。完了時刻が開始時刻より時計の上で前でもよく、その場合は日をまたぐ。属する日は常に開始時刻の日であり、`executed_on` もその日にする。
- `Stage`、`ConsecutiveCount`、`AllowedMissCount`、`AccumulatedMissCount`、`TargetStatus` は `Section` の属性である。`MainTarget` も `TargetStatus` を持つ。
- `ScheduledActionStatus` と `ActionCompletionPath` は `ScheduledSession` の属性である。

状態の値は次のとおり。

- `TargetStatus`: 進行中、完了、未完了。メインターゲットと区間が持つ。
- `ScheduledActionStatus`: 開始、完了、未完了。生成直後は未完了。着手で開始、完了操作で完了になる。開始前も、着手後に途中で止めているあいだも、締め切りを過ぎた実績も、完了以外は未完了である。
- `ActionCompletionPath`: アプリ、通知、振り返り。完了のときだけ入り、完了取り消しで空に戻す。

## 永続化しないもの

算出結果と、操作のたびに決まる提案は保存しない。

- `CurrentState`（現在状況）の継続は、予定の完了と締切超過からその都度算出する。区間を達成して次に進んでもリセットせず、未完了許容回数を超えたときに0に戻る。進行中区間の連続回数とは別である。ユーザは入力しない。
- `AchievementRatio`（達成割合）の分子は、達成済みサブターゲットのNと、進行中サブターゲットの区間内の連続回数の和である。区間内の連続回数は当該サブターゲットのNを上限とする。分母は配下サブターゲットのNの合計であり、分母が0のときは割合を0にする。分子は分母を超えない。
- 日次達成割合は、その日の完了した予定アクション数を、その日に実行されるべき予定アクション数で割った値である。カレンダーのドーナツ表示はこれを使う。日次達成割合は値オブジェクトとして宣言されていない。
- `ReliefResult`（救済策）自体は保存しない。結果は対象区間と対象サブターゲットの属性を更新することで残す。Nが2以上ならそのNを1下げる。Nが1なら `Stage` を1下げる。開いた手前の区間の連続達成回数Nは、その区間が持つ最大値のままとする。以降、その区間でNが2以上のまま救済するたびに、Nは最大-1、最大-2、と一つずつ下がる。既に最低の段、または区間が1つだけなら同じアクションを出し続ける。同一の区間で救済策が2回以上発動したことは `lowest_stage_relief_count` から分かり、段にかかわらずハードルをさらに下げる提案を出す。提案の自動適用はしない。
- リマインダーのタイトルと本文は現在状況に応じて作り直し、`ReminderNotification` のその時点の文面として置く。通知時刻は次のどちらかで算出し、行はアクションにつき次の1件だけを持つ。
    - `RemindLeadTime` があるとき: 開始日、開始時刻、`ActionInterval`、先行分数から求める。初期の先行分数は30。
    - 通知時間があるとき: 開始日、`ActionInterval`、通知時間から求める。開始条件がテキストだけのアクションは、この形だけを使える。

## 整合制約

データベースの一意制約だけでは表せない規則は、ドメインサービスで判定する。

- `StartCondition` と `CompletionCondition` は、時刻どうし、またはテキストどうしで揃える。時刻とテキストの併記は、開始側と完了側の両方で行う場合に限る。
- 両方に時刻があるとき、他アクションの開始日、`ActionTimeRange`、`ActionInterval` から実施時間帯を展開し、1分の重なりも許さない。テキストで定義されたアクションはこの制約の対象外である。
- `RemindLeadTime` と通知時間は、どちらか一方だけを設定できる。通知無しのときは両方とも空であり、`ReminderNotification` も作らない。
- `ActionInterval` は1以上の日数である。1は毎日を意味し、1日より短くしない。週あたり回数のような指定はしない。
- 予定日は次の予定を空ける起点であり、完了した日そのものは起点にしない。締め切りを過ぎた未完了は、その区間の `AllowedMissCount` までは継続と区間内の連続回数を維持し、未完了連続回数だけ増やす。それを超えると継続を0に戻し、その1件の区間だけ救済する。未完了連続回数は許容回数のままにする。
- メインターゲットを削除しても、完了済みの予定アクションはユーザの履歴として残す。そのとき `section_id` と `action_id` は空にし、埋め込まれた `ActionDefinition` で内容を読めるようにする。未完了の予定回は、目標の削除に合わせて消してよい。


- フレームワークと言語
    フレームワークはFlutter、言語はDartである。

- ローカルDB
    Driftを使用

- 状態管理
    - Riverpod及びflutter_hooksとFreezedを組合せて使用
        - Riverpod
            値が変化したときだけ再描画することができる状態管理ライブラリ。値の変化は画面間を超えて検出できる。
        - flutter_hooks
            画面内のローカル変数の状態を管理するライブラリ。StatefulWidgetの記述を劇的に短縮することができ、画面間を超えない変数（ローカル変数）の管理はこれで行う。
        - freezed
            不変なデータクラスを、お決まりの定型コードを書かずに自動生成出来るコードジェネレータ。
            copyWith, ==演算子, Jsonエンコード・デコードなども自動で作ってくれる。

    - その他周辺ライブラリ
        - riverpod_generator
        - build_runner
        - hooks_riverpod

- アーキテクチャ
    クリーンアーキテクチャを使用
        1. Entity（最内部）
            - エンティティや値オブジェクトなどの習慣化のために必要なルールを定義する
            - モデルはfreezedを使用して定義する
            - Repositoryのインターフェースもここに分類
        2. Use Case
            - アプリケーション固有のドメインロジックやユースケースが分類
                例：メインターゲット一覧を取得する、アクション実行時にアプリ起動でアクションの画面がデフォルト表示されるなど。
        3. Interface Adapter
            - 状態管理に関するコード(RiverpodのNotifierや@riverpodなど)はここに分類
            - Entity/Use CaseのデータをDBに保存するための変換ロジックはここに分類（DTO）
            - Entityの抽象リポジトリを具現化するクラス（Repositoryの実装）はここに分類
        4．Frameworks, Drivers（最外部）
            - UI表示に関するコードはここに分類。また状態管理が必要なウィジェットに関してはHookConsumerWidgetを使うようにする。
            - DB、通信、デバイス特有の機能などの外部要素が該当