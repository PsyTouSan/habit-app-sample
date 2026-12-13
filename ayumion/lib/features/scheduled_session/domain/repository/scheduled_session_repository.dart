import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';

/// 1回分の実施の保存と読み出し。
abstract class ScheduledSessionRepository {
  Future<ScheduledSession?> findById(int id);

  Future<List<ScheduledSession>> findByUserId(int userId);

  Future<void> save(ScheduledSession session);

  /// 完了済みは区間とアクションの参照を外す。それ以外は削除する。
  Future<void> releaseLinks({
    required Iterable<int> sectionIds,
    required Iterable<int> actionIds,
  });
}
