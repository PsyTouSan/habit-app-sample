import 'package:ayumion/features/user/domain/models/user.dart';

/// 端末の利用者。1台に1人。
abstract class UserRepository {
  /// 保存済みの利用者。未初期化なら null。
  Future<User?> findCurrent();

  /// 未作成なら端末のタイムゾーンで作り、既にあればそれを返す。
  Future<User> ensureCurrent();
}
