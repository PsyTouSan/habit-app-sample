import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

/// 端末の利用者。タイムゾーンは端末から決まる。
@freezed
class User with _$User {
  User({required int id, required String timezone})
    : id = requirePositiveId(id, 'ユーザID'),
      timezone = _timezone(timezone);

  @override
  final int id;

  @override
  final String timezone;

  static String _timezone(String timezone) {
    final String trimmed = timezone.trim();
    if (trimmed.isEmpty || RegExp(r'\s').hasMatch(trimmed)) {
      throw DomainInvariantException('タイムゾーンが不正です。');
    }
    return trimmed;
  }
}
