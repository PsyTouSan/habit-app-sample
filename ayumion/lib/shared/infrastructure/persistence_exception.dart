/// 永続化がドメインの前提を満たせないときの失敗。
final class PersistenceException implements Exception {
  PersistenceException(this.message);

  final String message;

  @override
  String toString() => message;
}
