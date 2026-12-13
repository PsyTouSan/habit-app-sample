// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'relief_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReliefResult {

 ReliefKind get kind; int? get nextGoalConsecutiveCount; Stage? get nextStage; bool get suggestLowerHurdle;
/// Create a copy of ReliefResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReliefResultCopyWith<ReliefResult> get copyWith => _$ReliefResultCopyWithImpl<ReliefResult>(this as ReliefResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReliefResult&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.nextGoalConsecutiveCount, nextGoalConsecutiveCount) || other.nextGoalConsecutiveCount == nextGoalConsecutiveCount)&&(identical(other.nextStage, nextStage) || other.nextStage == nextStage)&&(identical(other.suggestLowerHurdle, suggestLowerHurdle) || other.suggestLowerHurdle == suggestLowerHurdle));
}


@override
int get hashCode => Object.hash(runtimeType,kind,nextGoalConsecutiveCount,nextStage,suggestLowerHurdle);

@override
String toString() {
  return 'ReliefResult(kind: $kind, nextGoalConsecutiveCount: $nextGoalConsecutiveCount, nextStage: $nextStage, suggestLowerHurdle: $suggestLowerHurdle)';
}


}

/// @nodoc
abstract mixin class $ReliefResultCopyWith<$Res>  {
  factory $ReliefResultCopyWith(ReliefResult value, $Res Function(ReliefResult) _then) = _$ReliefResultCopyWithImpl;
@useResult
$Res call({
 ReliefKind kind, int? nextGoalConsecutiveCount, Stage? nextStage, bool suggestLowerHurdle
});




}
/// @nodoc
class _$ReliefResultCopyWithImpl<$Res>
    implements $ReliefResultCopyWith<$Res> {
  _$ReliefResultCopyWithImpl(this._self, this._then);

  final ReliefResult _self;
  final $Res Function(ReliefResult) _then;

/// Create a copy of ReliefResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? nextGoalConsecutiveCount = freezed,Object? nextStage = freezed,Object? suggestLowerHurdle = null,}) {
  return _then(ReliefResult(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ReliefKind,nextGoalConsecutiveCount: freezed == nextGoalConsecutiveCount ? _self.nextGoalConsecutiveCount : nextGoalConsecutiveCount // ignore: cast_nullable_to_non_nullable
as int?,nextStage: freezed == nextStage ? _self.nextStage : nextStage // ignore: cast_nullable_to_non_nullable
as Stage?,suggestLowerHurdle: null == suggestLowerHurdle ? _self.suggestLowerHurdle : suggestLowerHurdle // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReliefResult].
extension ReliefResultPatterns on ReliefResult {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

// dart format on
