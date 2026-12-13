// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'current_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CurrentState {

 int get mainTargetId; ConsecutiveCount get consecutiveCount; Stage get stage; AchievementRatio get achievementRatio;
/// Create a copy of CurrentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CurrentStateCopyWith<CurrentState> get copyWith => _$CurrentStateCopyWithImpl<CurrentState>(this as CurrentState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentState&&(identical(other.mainTargetId, mainTargetId) || other.mainTargetId == mainTargetId)&&(identical(other.consecutiveCount, consecutiveCount) || other.consecutiveCount == consecutiveCount)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.achievementRatio, achievementRatio) || other.achievementRatio == achievementRatio));
}


@override
int get hashCode => Object.hash(runtimeType,mainTargetId,consecutiveCount,stage,achievementRatio);

@override
String toString() {
  return 'CurrentState(mainTargetId: $mainTargetId, consecutiveCount: $consecutiveCount, stage: $stage, achievementRatio: $achievementRatio)';
}


}

/// @nodoc
abstract mixin class $CurrentStateCopyWith<$Res>  {
  factory $CurrentStateCopyWith(CurrentState value, $Res Function(CurrentState) _then) = _$CurrentStateCopyWithImpl;
@useResult
$Res call({
 int mainTargetId, ConsecutiveCount consecutiveCount, Stage stage, AchievementRatio achievementRatio
});




}
/// @nodoc
class _$CurrentStateCopyWithImpl<$Res>
    implements $CurrentStateCopyWith<$Res> {
  _$CurrentStateCopyWithImpl(this._self, this._then);

  final CurrentState _self;
  final $Res Function(CurrentState) _then;

/// Create a copy of CurrentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mainTargetId = null,Object? consecutiveCount = null,Object? stage = null,Object? achievementRatio = null,}) {
  return _then(CurrentState(
mainTargetId: null == mainTargetId ? _self.mainTargetId : mainTargetId // ignore: cast_nullable_to_non_nullable
as int,consecutiveCount: null == consecutiveCount ? _self.consecutiveCount : consecutiveCount // ignore: cast_nullable_to_non_nullable
as ConsecutiveCount,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as Stage,achievementRatio: null == achievementRatio ? _self.achievementRatio : achievementRatio // ignore: cast_nullable_to_non_nullable
as AchievementRatio,
  ));
}

}


/// Adds pattern-matching-related methods to [CurrentState].
extension CurrentStatePatterns on CurrentState {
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
