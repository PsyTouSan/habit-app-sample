import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'stage.freezed.dart';

/// 区間の順番。1が最低の段。
@freezed
class Stage with _$Stage {
  Stage({required int value}) : value = _require(value);

  @override
  final int value;

  static int _require(int value) {
    if (value < 1) {
      throw DomainInvariantException('段は1以上です。');
    }
    return value;
  }
}
