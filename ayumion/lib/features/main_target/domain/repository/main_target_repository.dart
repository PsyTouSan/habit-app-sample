import 'package:ayumion/features/main_target/domain/models/main_target.dart';

/// メインターゲット集約の保存と読み出し。
abstract class MainTargetRepository {
  Future<MainTarget?> findById(int id);

  Future<List<MainTarget>> findByUserId(int userId);

  Future<void> save(MainTarget target);

  /// 完了済み予定は履歴として残し、未完了予定は消す。
  Future<void> delete(int id);
}
