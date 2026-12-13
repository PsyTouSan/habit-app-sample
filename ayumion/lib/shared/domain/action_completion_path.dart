/// 完了操作がどこから記録されたか。完了のときだけ持つ。
enum ActionCompletionPath {
  /// アプリ
  app,

  /// 通知
  notification,

  /// 振り返り
  review,
}
