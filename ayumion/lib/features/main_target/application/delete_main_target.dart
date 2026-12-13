import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';

/// メインターゲット一式を削除する。
///
/// 完了済みの予定は参照を外して残し、未完了の予定は消す。
final class DeleteMainTarget {
  const DeleteMainTarget(this._targets);

  final MainTargetRepository _targets;

  Future<void> execute(int mainTargetId) {
    return _targets.delete(mainTargetId);
  }
}
