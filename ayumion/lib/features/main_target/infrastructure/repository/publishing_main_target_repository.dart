import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';

/// 保存と削除のあと、次の通知予約を組み直す。
///
/// 組み直しに失敗しても、保存そのものは残す。
final class PublishingMainTargetRepository implements MainTargetRepository {
  const PublishingMainTargetRepository(this._inner, this._afterWrite);

  final MainTargetRepository _inner;
  final Future<void> Function() _afterWrite;

  @override
  Future<MainTarget?> findById(int id) => _inner.findById(id);

  @override
  Future<List<MainTarget>> findByUserId(int userId) =>
      _inner.findByUserId(userId);

  @override
  Future<void> save(MainTarget target) async {
    await _inner.save(target);
    await _publish();
  }

  @override
  Future<void> delete(int id) async {
    await _inner.delete(id);
    await _publish();
  }

  Future<void> _publish() async {
    try {
      await _afterWrite();
    } catch (_) {
      // 通知の予約に失敗しても、メインターゲットの保存は取り消さない。
    }
  }
}
