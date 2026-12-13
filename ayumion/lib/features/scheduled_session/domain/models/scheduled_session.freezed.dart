// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scheduled_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScheduledSession {

 int get id; int get userId; int? get sectionId; int? get actionId; ActionDefinition get definition; CalendarDate get executedOn; ClockTime? get startTime; ClockTime? get completionTime; ScheduledActionStatus get status; ActionCompletionPath? get completionPath;
/// Create a copy of ScheduledSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduledSessionCopyWith<ScheduledSession> get copyWith => _$ScheduledSessionCopyWithImpl<ScheduledSession>(this as ScheduledSession, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScheduledSession&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.actionId, actionId) || other.actionId == actionId)&&(identical(other.definition, definition) || other.definition == definition)&&(identical(other.executedOn, executedOn) || other.executedOn == executedOn)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.completionTime, completionTime) || other.completionTime == completionTime)&&(identical(other.status, status) || other.status == status)&&(identical(other.completionPath, completionPath) || other.completionPath == completionPath));
}


@override
int get hashCode => Object.hash(runtimeType,id,userId,sectionId,actionId,definition,executedOn,startTime,completionTime,status,completionPath);

@override
String toString() {
  return 'ScheduledSession(id: $id, userId: $userId, sectionId: $sectionId, actionId: $actionId, definition: $definition, executedOn: $executedOn, startTime: $startTime, completionTime: $completionTime, status: $status, completionPath: $completionPath)';
}


}

/// @nodoc
abstract mixin class $ScheduledSessionCopyWith<$Res>  {
  factory $ScheduledSessionCopyWith(ScheduledSession value, $Res Function(ScheduledSession) _then) = _$ScheduledSessionCopyWithImpl;
@useResult
$Res call({
 int id, int userId, int? sectionId, int? actionId, ActionDefinition definition, CalendarDate executedOn, ClockTime? startTime, ClockTime? completionTime, ScheduledActionStatus status, ActionCompletionPath? completionPath
});




}
/// @nodoc
class _$ScheduledSessionCopyWithImpl<$Res>
    implements $ScheduledSessionCopyWith<$Res> {
  _$ScheduledSessionCopyWithImpl(this._self, this._then);

  final ScheduledSession _self;
  final $Res Function(ScheduledSession) _then;

/// Create a copy of ScheduledSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? sectionId = freezed,Object? actionId = freezed,Object? definition = null,Object? executedOn = null,Object? startTime = freezed,Object? completionTime = freezed,Object? status = null,Object? completionPath = freezed,}) {
  return _then(ScheduledSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,sectionId: freezed == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as int?,actionId: freezed == actionId ? _self.actionId : actionId // ignore: cast_nullable_to_non_nullable
as int?,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as ActionDefinition,executedOn: null == executedOn ? _self.executedOn : executedOn // ignore: cast_nullable_to_non_nullable
as CalendarDate,startTime: freezed == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as ClockTime?,completionTime: freezed == completionTime ? _self.completionTime : completionTime // ignore: cast_nullable_to_non_nullable
as ClockTime?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ScheduledActionStatus,completionPath: freezed == completionPath ? _self.completionPath : completionPath // ignore: cast_nullable_to_non_nullable
as ActionCompletionPath?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScheduledSession].
extension ScheduledSessionPatterns on ScheduledSession {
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
