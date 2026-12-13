// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'section.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Section {

 int get id; Stage get stage; int? get destinationSubTargetId; int? get goalConsecutiveCount; Action get action; ConsecutiveCount get consecutiveCount; AccumulatedMissCount get accumulatedMissCount; AllowedMissCount get allowedMissCount; int get lowestStageReliefCount; TargetStatus get status; bool get destinationAchieved; CalendarDate? get overdueFoldedThrough;
/// Create a copy of Section
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SectionCopyWith<Section> get copyWith => _$SectionCopyWithImpl<Section>(this as Section, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Section&&(identical(other.id, id) || other.id == id)&&(identical(other.stage, stage) || other.stage == stage)&&(identical(other.destinationSubTargetId, destinationSubTargetId) || other.destinationSubTargetId == destinationSubTargetId)&&(identical(other.goalConsecutiveCount, goalConsecutiveCount) || other.goalConsecutiveCount == goalConsecutiveCount)&&(identical(other.action, action) || other.action == action)&&(identical(other.consecutiveCount, consecutiveCount) || other.consecutiveCount == consecutiveCount)&&(identical(other.accumulatedMissCount, accumulatedMissCount) || other.accumulatedMissCount == accumulatedMissCount)&&(identical(other.allowedMissCount, allowedMissCount) || other.allowedMissCount == allowedMissCount)&&(identical(other.lowestStageReliefCount, lowestStageReliefCount) || other.lowestStageReliefCount == lowestStageReliefCount)&&(identical(other.status, status) || other.status == status)&&(identical(other.destinationAchieved, destinationAchieved) || other.destinationAchieved == destinationAchieved)&&(identical(other.overdueFoldedThrough, overdueFoldedThrough) || other.overdueFoldedThrough == overdueFoldedThrough));
}


@override
int get hashCode => Object.hash(runtimeType,id,stage,destinationSubTargetId,goalConsecutiveCount,action,consecutiveCount,accumulatedMissCount,allowedMissCount,lowestStageReliefCount,status,destinationAchieved,overdueFoldedThrough);

@override
String toString() {
  return 'Section(id: $id, stage: $stage, destinationSubTargetId: $destinationSubTargetId, goalConsecutiveCount: $goalConsecutiveCount, action: $action, consecutiveCount: $consecutiveCount, accumulatedMissCount: $accumulatedMissCount, allowedMissCount: $allowedMissCount, lowestStageReliefCount: $lowestStageReliefCount, status: $status, destinationAchieved: $destinationAchieved, overdueFoldedThrough: $overdueFoldedThrough)';
}


}

/// @nodoc
abstract mixin class $SectionCopyWith<$Res>  {
  factory $SectionCopyWith(Section value, $Res Function(Section) _then) = _$SectionCopyWithImpl;
@useResult
$Res call({
 int id, Stage stage, int? destinationSubTargetId, int? goalConsecutiveCount, Action action, ConsecutiveCount consecutiveCount, AccumulatedMissCount accumulatedMissCount, AllowedMissCount allowedMissCount, int lowestStageReliefCount, TargetStatus status, bool destinationAchieved, CalendarDate? overdueFoldedThrough
});




}
/// @nodoc
class _$SectionCopyWithImpl<$Res>
    implements $SectionCopyWith<$Res> {
  _$SectionCopyWithImpl(this._self, this._then);

  final Section _self;
  final $Res Function(Section) _then;

/// Create a copy of Section
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? stage = null,Object? destinationSubTargetId = freezed,Object? goalConsecutiveCount = freezed,Object? action = null,Object? consecutiveCount = null,Object? accumulatedMissCount = null,Object? allowedMissCount = null,Object? lowestStageReliefCount = null,Object? status = null,Object? destinationAchieved = null,Object? overdueFoldedThrough = freezed,}) {
  return _then(Section(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as Stage,destinationSubTargetId: freezed == destinationSubTargetId ? _self.destinationSubTargetId : destinationSubTargetId // ignore: cast_nullable_to_non_nullable
as int?,goalConsecutiveCount: freezed == goalConsecutiveCount ? _self.goalConsecutiveCount : goalConsecutiveCount // ignore: cast_nullable_to_non_nullable
as int?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as Action,consecutiveCount: null == consecutiveCount ? _self.consecutiveCount : consecutiveCount // ignore: cast_nullable_to_non_nullable
as ConsecutiveCount,accumulatedMissCount: null == accumulatedMissCount ? _self.accumulatedMissCount : accumulatedMissCount // ignore: cast_nullable_to_non_nullable
as AccumulatedMissCount,allowedMissCount: null == allowedMissCount ? _self.allowedMissCount : allowedMissCount // ignore: cast_nullable_to_non_nullable
as AllowedMissCount,lowestStageReliefCount: null == lowestStageReliefCount ? _self.lowestStageReliefCount : lowestStageReliefCount // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TargetStatus,destinationAchieved: null == destinationAchieved ? _self.destinationAchieved : destinationAchieved // ignore: cast_nullable_to_non_nullable
as bool,overdueFoldedThrough: freezed == overdueFoldedThrough ? _self.overdueFoldedThrough : overdueFoldedThrough // ignore: cast_nullable_to_non_nullable
as CalendarDate?,
  ));
}

}


/// Adds pattern-matching-related methods to [Section].
extension SectionPatterns on Section {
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
