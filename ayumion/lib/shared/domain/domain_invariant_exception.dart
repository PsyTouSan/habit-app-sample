/// 値オブジェクトやエンティティの不変条件を満たさないときに投げる。
final class DomainInvariantException implements Exception {
  DomainInvariantException(this.message);

  final String message;

  @override
  String toString() => message;
}
