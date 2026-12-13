// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Ayumion';

  @override
  String get navHome => 'ホーム';

  @override
  String get navAction => 'アクション';

  @override
  String get navCalendar => 'カレンダー';

  @override
  String get homePlaceholder => 'メインターゲットがここに表示されます。';

  @override
  String get actionPlaceholder => '次のアクションがここに表示されます。';

  @override
  String get calendarPlaceholder => 'これまでの記録がここに表示されます。';

  @override
  String get setupTitle => 'セットアップ';

  @override
  String get setupLoading => '読み込み中';

  @override
  String get setupLoadFailed => '目標を開けませんでした。';

  @override
  String get setupRetry => 'もう一度試す';

  @override
  String get setupSaveFailed => '目標を保存できませんでした。';

  @override
  String setupStep(int current, int total) {
    return 'ステップ $current / $total';
  }

  @override
  String get setupMainHeading => '最終的に目指す姿は？';

  @override
  String get setupMainIntro => 'まずは「どんな自分になりたいか」を思い描きましょう。途中で変更しても大丈夫です。';

  @override
  String setupVisionCardLabel(int number) {
    return 'メインターゲット $number';
  }

  @override
  String get setupVisionExample => '入力例：毎朝運動できる自分になる';

  @override
  String get setupVisionConfirmed => '確定済';

  @override
  String get setupVisionAdvice =>
      '大きな目標は1〜2個から始めるのがおすすめです。いつでも小さなステップに細分化できます。';

  @override
  String get setupNextSubTarget => '次へ：サブターゲット設定';

  @override
  String get setupVisionLabel => 'メインターゲット';

  @override
  String get setupVisionHint => '毎朝運動できる自分になる';

  @override
  String get setupAddMainTarget => '目標を追加する';

  @override
  String get setupRemove => '削除';

  @override
  String get setupNext => '次へ';

  @override
  String get setupVisionRequired => '目標を1つ以上入力してください。';

  @override
  String get setupSubHeading => '小さな段階に分けましょう';

  @override
  String get setupSubIntro => 'まずは低めのハードルから。並べ替えアイコンで順番をいつでも変更できます。';

  @override
  String get setupSelectedMainTarget => '対象のメインターゲット';

  @override
  String setupTargetProgress(int current, int total) {
    return '目標 $current / $total';
  }

  @override
  String get setupSubTargetLabel => 'サブターゲット';

  @override
  String get setupSubTargetHint => '週に2回運動する';

  @override
  String get setupSubTargetEmpty => '小さな段階を追加するか、「あとで設定」を選んでください。';

  @override
  String setupGoalCount(int count) {
    return '$count回';
  }

  @override
  String get setupGoalCountLabel => '目標連続回数';

  @override
  String get setupAddSubTarget => 'サブターゲットを追加';

  @override
  String get setupNextAction => '次へ：アクション設定';

  @override
  String get setupCurrentPosition => '現在地';

  @override
  String setupGoalStreak(int count) {
    return '目標連続回数: $count回';
  }

  @override
  String get setupExpandSubTarget => '開く';

  @override
  String get setupCollapseSubTarget => '閉じる';

  @override
  String get setupSetLater => 'あとで設定';

  @override
  String get setupReorder => 'ドラッグして並べ替え';

  @override
  String get setupMoveUp => '上へ移動';

  @override
  String get setupMoveDown => '下へ移動';

  @override
  String get setupActionHeading => '具体的に行うアクション';

  @override
  String get setupActionIntro => 'いつ・どこで・何をするかを決めることで、迷わず実行できます。';

  @override
  String get setupFinalStep => '最終ステップ';

  @override
  String get setupSelectedSubTarget => '対象のサブターゲット';

  @override
  String setupSectionProgress(int current, int total) {
    return '段 $current / $total';
  }

  @override
  String setupToward(String name) {
    return '$nameに向けて';
  }

  @override
  String get setupUnnamedSubTarget => 'この段階';

  @override
  String get setupContentLabel => '行動内容';

  @override
  String get setupContentHint => '10分歩く';

  @override
  String get setupStartDateLabel => '開始日';

  @override
  String get setupPlannedStartDateLabel => '開始日（予定）';

  @override
  String get setupPickDate => '日付を選ぶ';

  @override
  String get setupPickTime => '時刻を選ぶ';

  @override
  String get setupConditionLabel => '開始条件のタイプ';

  @override
  String get setupConditionTime => '時刻で指定';

  @override
  String get setupConditionText => '文章で指定';

  @override
  String get setupCompletionLabel => '完了条件';

  @override
  String setupCompletionSummary(String text, String time) {
    return '$text（$time）';
  }

  @override
  String get setupStartTimeLabel => '開始時刻';

  @override
  String get setupEndTimeLabel => '終了時刻';

  @override
  String get setupStartTextLabel => '始めるきっかけ';

  @override
  String get setupStartTextHint => '朝食のあと';

  @override
  String get setupEndTextLabel => '終了の目安';

  @override
  String get setupEndTextHint => '10分歩いたら';

  @override
  String get setupPlaceLabel => '場所';

  @override
  String get setupPlaceHint => '近所';

  @override
  String get setupIntervalLabel => '頻度';

  @override
  String get setupIntervalHelp => '1は毎日です。';

  @override
  String setupIntervalEvery(int count) {
    return '$count日おき';
  }

  @override
  String get setupReminderLabel => 'リマインダー';

  @override
  String setupReminderLead(int count) {
    return '$count分前';
  }

  @override
  String get setupReminderOff => 'オフ';

  @override
  String get setupLeadMinutesLabel => '開始の何分前';

  @override
  String get setupNotificationTimeLabel => '通知時刻';

  @override
  String get setupComplete => '設定を完了して始める';

  @override
  String get setupKeepSchedule => 'このまま設定';

  @override
  String get setupRequired => '入力してください。';

  @override
  String get setupTimeInvalid => '07:00 のような時刻にしてください。';

  @override
  String get setupDateInvalid => '2026-10-17 のような日付にしてください。';

  @override
  String get setupNumberInvalid => '1以上の整数を入力してください。';

  @override
  String get setupLeadInvalid => '0分以上を入力してください。';

  @override
  String get setupTimeRangeInvalid => '終了時刻を開始時刻と同じにはできません。';

  @override
  String get setupOverlapTitle => '他の予定と時間が近いようです';

  @override
  String setupOverlapBody(String name, String start, String end) {
    return '「$name（$start〜$end）」と重なる可能性があります。余裕をもった候補時間はこちらです。';
  }

  @override
  String get setupCandidatesLabel => '空いている時刻';

  @override
  String setupCandidateButton(String time) {
    return '$timeにずらす';
  }

  @override
  String get homeGreetingMorning => 'おはようございます';

  @override
  String get homeGreetingAfternoon => 'こんにちは';

  @override
  String get homeGreetingEvening => 'こんばんは';

  @override
  String get homeUpcomingLabel => '直近のアクション';

  @override
  String homeStreak(int count) {
    return '$count回継続中';
  }

  @override
  String homeStage(int current, int total) {
    return 'ステップ$current / $total';
  }

  @override
  String homeRatio(int numerator, int denominator) {
    return '$numerator / $denominator';
  }

  @override
  String homeOpenTarget(String vision) {
    return '$visionを開く';
  }

  @override
  String homeHeaderDate(int month, int day, String weekday) {
    return '$month月$day日 ($weekday)';
  }

  @override
  String get homeUpcomingMorning => '今朝のアクション';

  @override
  String get homeUpcomingAfternoon => '今日のアクション';

  @override
  String get homeUpcomingEvening => '今夜のアクション';

  @override
  String get homeUpcomingOpen => '開く';

  @override
  String homeUpcomingSchedule(String when) {
    return '予定: $when';
  }

  @override
  String homeUpcomingScheduleRemaining(String when, String remaining) {
    return '予定: $when（$remaining）';
  }

  @override
  String homeRemainingMinutes(int minutes) {
    return 'あと$minutes分';
  }

  @override
  String homeRemainingHours(int hours) {
    return 'あと$hours時間';
  }

  @override
  String homeRemainingHoursMinutes(int hours, int minutes) {
    return 'あと$hours時間$minutes分';
  }

  @override
  String get homeSectionTitle => '進行中のメインターゲット';

  @override
  String homeGoalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countつの目標',
    );
    return '$_temp0';
  }

  @override
  String homeCurrentSubTarget(String vision) {
    return '現在のサブ目標: $vision';
  }

  @override
  String homeStreakChip(int count) {
    return '継続: $count回継続中';
  }

  @override
  String homeAchievementChip(int numerator, int denominator) {
    return '達成度: $numerator / $denominator回';
  }

  @override
  String homeDayAndTime(String day, String time) {
    return '$day $time';
  }

  @override
  String homeNextAction(String when, String name) {
    return '次: $when 「$name」';
  }

  @override
  String get homeWhenToday => '今日';

  @override
  String get homeWhenTomorrow => '明日';

  @override
  String homePercent(int percent) {
    return '$percent%';
  }

  @override
  String get detailCalendarTab => '達成カレンダー';

  @override
  String get detailSubTargetsTab => '現在状況';

  @override
  String get detailMainTargetStep => 'メインターゲット';

  @override
  String get detailNoActions => 'この日のアクションはありません。';

  @override
  String get detailStatusIncomplete => '未完了';

  @override
  String get detailStatusStarted => '実行中';

  @override
  String get detailStatusCompleted => '完了';

  @override
  String get detailSubTargetReached => '達成';

  @override
  String get detailSubTargetActive => '進行中';

  @override
  String get detailSubTargetWaiting => 'これから';

  @override
  String get detailEmptySubTargets => 'サブターゲットはありません。';

  @override
  String get detailMissing => 'この目標は見つかりませんでした。';

  @override
  String get detailPreviousMonth => '前の月';

  @override
  String get detailNextMonth => '次の月';

  @override
  String get actionUpNext => '次のアクション';

  @override
  String get actionEdit => '編集';

  @override
  String get actionStartNow => '今すぐ始める';

  @override
  String actionStreak(int current, int goal) {
    return '連続 $current / $goal回';
  }

  @override
  String actionForVision(String vision) {
    return 'メインターゲット: $vision';
  }

  @override
  String get actionStartCondition => '開始条件';

  @override
  String get actionCompletionCondition => '完了条件';

  @override
  String actionTimeAndText(String time, String text) {
    return '$time（$text）';
  }

  @override
  String get actionLaterHeading => 'このあと';

  @override
  String get actionPlanned => '予定';

  @override
  String get actionRunning => '実行中';

  @override
  String actionStartedAt(String time) {
    return '$timeに開始';
  }

  @override
  String actionGoalDuration(String duration) {
    return '目標: $duration';
  }

  @override
  String get actionComplete => '完了';

  @override
  String get actionInterrupt => '中断してあとで行う';

  @override
  String get actionReturnsHome => '完了するとホームに戻ります。';

  @override
  String get actionEditTitle => 'アクションを編集';

  @override
  String get actionSave => '保存';

  @override
  String get actionCommandFailed => 'このアクションを更新できませんでした。';

  @override
  String get actionTimerPause => '一時停止';

  @override
  String get actionTimerResume => '再開';

  @override
  String get calendarHistoryTitle => '履歴カレンダー';

  @override
  String calendarDaySummary(int completed, int scheduled) {
    return '$scheduled件中$completed件完了';
  }

  @override
  String get calendarLegendComplete => 'すべて完了';

  @override
  String get calendarLegendPartial => '一部完了';

  @override
  String get calendarLegendNone => '予定なし';

  @override
  String calendarPlannedAt(String when) {
    return '予定 $when';
  }

  @override
  String calendarDoneAt(String when) {
    return '$when 完了';
  }

  @override
  String get reviewRecordButton => '完了として記録';

  @override
  String get reviewUndoButton => '完了を取り消す';

  @override
  String get reviewEditDefinition => 'これからの定義を編集';

  @override
  String get reviewClose => '閉じる';

  @override
  String reviewOccurrenceBadge(String date) {
    return '$dateの記録';
  }

  @override
  String get reviewStatusOpen => 'まだ記録していません';

  @override
  String get reviewScheduledTime => '予定時刻';

  @override
  String get reviewTreatment => 'この記録の扱い';

  @override
  String get reviewNoPenalty => 'ペナルティなし';

  @override
  String get reviewRecordScopeTitle => 'この日の記録について';

  @override
  String get reviewRecordScopeBody =>
      '変更されるのはこの日の記録だけです。これからの予定とアクションの定義はそのままです。';

  @override
  String reviewTimeRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get reviewValueMissing => '—';

  @override
  String get reviewCommandFailed => 'この記録を更新できませんでした。';

  @override
  String get reliefPromptTitle => 'もう少し続けやすい形にしますか？';

  @override
  String get reliefPromptBody => '忙しい時期はあります。続けやすい形に調整できます。これまでの記録は残ります。';

  @override
  String get reliefPromptPlans => '始めやすい案';

  @override
  String get reliefShorterTimeTitle => '時間を半分に';

  @override
  String get reliefShorterTimeBody => '開始はそのままに、予定の長さを短くします。';

  @override
  String get reliefSlowerPaceTitle => '週に1回';

  @override
  String get reliefSlowerPaceBody => '回数を減らし、続けやすいペースにします。';

  @override
  String get reliefRecommended => 'おすすめ';

  @override
  String get reliefReviewSelected => '選んだ変更を確認';

  @override
  String get reliefKeepCurrent => '今の目標のままにする';

  @override
  String homeTargetMenu(String vision) {
    return '$visionのメニュー';
  }

  @override
  String get homeEditTarget => '編集';

  @override
  String get homeDeleteTarget => '削除';

  @override
  String get homeEditTitle => 'メインターゲットを編集';

  @override
  String get homeEditVisionLabel => '目指す姿';

  @override
  String get homeEditStartDateLabel => '計画開始日';

  @override
  String get homeEditStartDateHelp => '最初のアクションの開始日です。あとの段階の開始日は変わりません。';

  @override
  String get homeEditSave => '保存';

  @override
  String get homeEditFailed => 'この目標を更新できませんでした。';

  @override
  String get homeCancel => 'キャンセル';

  @override
  String get homeDeleteTitle => 'このメインターゲットを削除しますか？';

  @override
  String homeDeleteBody(String vision) {
    return '「$vision」を削除します。サブターゲット、アクション、未完了の予定も一緒に消えます。';
  }

  @override
  String get homeDeleteConfirm => '削除';

  @override
  String get homeDeleteFailed => 'この目標を削除できませんでした。';

  @override
  String get setupNextScheduledDateLabel => '次回の予定日';

  @override
  String get setupDateBeforeToday => '今日以降の日付を選んでください。';

  @override
  String get setupGoalBelowStreak => 'いまの連続回数より小さくはできません。';

  @override
  String get actionClosedNotice => 'この区間は達成済みのため、変更できません。';

  @override
  String get actionGoalReachedTitle => 'この目標を達成しますか？';

  @override
  String get actionGoalReachedSubTarget => '保存すると、このサブターゲットを達成し、次の段に進みます。';

  @override
  String get actionGoalReachedMainTarget => '保存すると、このメインターゲットを達成します。';

  @override
  String get actionGoalReachedConfirm => '達成する';

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionShiftFollowing => '後続もずらす';

  @override
  String actionShiftFollowingLater(int days) {
    return '後ろの段の開始日を$days日遅らせます。';
  }

  @override
  String actionShiftFollowingEarlier(int days) {
    return '後ろの段の開始日を$days日早めます。';
  }

  @override
  String get homeEditStageClosed => '最初の段は達成済みのため、開始日は変更できません。';

  @override
  String get actionPlanTitle => '具体的なアクションの設定';

  @override
  String get actionPlanSubtitle => '小さなサブターゲットを重ねて、大きな目標を着実に達成しましょう。';

  @override
  String actionPlanStepLabel(int number) {
    return 'ステップ $number';
  }

  @override
  String get actionPlanStatusDone => '設定済み';

  @override
  String get actionPlanStatusEditing => '編集中';

  @override
  String get actionPlanSubTargetHeading => 'サブターゲットのアクション設定';

  @override
  String get actionPlanEditingIntro => '足がかりとなる準備アクションを定義';

  @override
  String get actionPlanActionContentLabel => '具体的な行動内容';

  @override
  String get actionPlanConditionTypeLabel => '開始条件のタイプ';

  @override
  String get actionPlanConditionTime => '時刻で指定';

  @override
  String get actionPlanConditionText => '文章で指定';

  @override
  String get actionPlanVisionToggle => 'サブターゲットで目指す姿を追加';

  @override
  String get actionPlanOptional => '任意';

  @override
  String get actionPlanDeleteSubTarget => 'このサブターゲットを削除';

  @override
  String get actionPlanVisionHint => '例：朝起きてすぐスムーズに行動に移せる自分になる';

  @override
  String get actionPlanAddSubTarget => 'サブターゲットの追加';

  @override
  String get actionPlanFinalBadge => '最終ステップ';

  @override
  String get actionPlanFinalEyebrow => '本質的なゴール';

  @override
  String get actionPlanFinalHeading => 'メインターゲットアクション設定';

  @override
  String get actionPlanFinalIntro => '最終的にたどり着きたいメインの行動習慣';

  @override
  String get actionPlanFinalActionLabel => 'メインターゲットの達成アクション';

  @override
  String get actionPlanFinish => '設定を完了して始める';

  @override
  String get reminderChannelName => 'リマインダー';

  @override
  String get reminderChannelDescription => '次のアクションの前に知らせます。';

  @override
  String get reminderStartAction => '開始';

  @override
  String get reminderCompleteAction => '完了';
}
