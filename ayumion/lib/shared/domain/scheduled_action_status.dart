/// 予定アクションの状態。生成直後は未完了。
enum ScheduledActionStatus {
  /// 未完了。開始前、中断中、締め切りを過ぎた実績を含む。
  incomplete,

  /// 開始
  started,

  /// 完了
  completed,
}
