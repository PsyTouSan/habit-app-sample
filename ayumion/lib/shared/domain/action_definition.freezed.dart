// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'action_definition.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ActionDefinition {

 StartCondition get startCondition; CompletionCondition get completionCondition; String? get place; ActionInterval get interval; String get content; bool get notificationEnabled; RemindLeadTime? get remindLeadTime; ClockTime? get notificationTime;
/// Create a copy of ActionDefinition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActionDefinitionCopyWith<ActionDefinition> get copyWith => _$ActionDefinitionCopyWithImpl<ActionDefinition>(this as ActionDefinition, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActionDefinition&&(identical(other.startCondition, startCondition) || other.startCondition == startCondition)&&(identical(other.completionCondition, completionCondition) || other.completionCondition == completionCondition)&&(identical(other.place, place) || other.place == place)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.content, content) || other.content == content)&&(identical(other.notificationEnabled, notificationEnabled) || other.notificationEnabled == notificationEnabled)&&(identical(other.remindLeadTime, remindLeadTime) || other.remindLeadTime == remindLeadTime)&&(identical(other.notificationTime, notificationTime) || other.notificationTime == notificationTime));
}


@override
int get hashCode => Object.hash(runtimeType,startCondition,completionCondition,place,interval,content,notificationEnabled,remindLeadTime,notificationTime);

@override
String toString() {
  return 'ActionDefinition(startCondition: $startCondition, completionCondition: $completionCondition, place: $place, interval: $interval, content: $content, notificationEnabled: $notificationEnabled, remindLeadTime: $remindLeadTime, notificationTime: $notificationTime)';
}


}

/// @nodoc
abstract mixin class $ActionDefinitionCopyWith<$Res>  {
  factory $ActionDefinitionCopyWith(ActionDefinition value, $Res Function(ActionDefinition) _then) = _$ActionDefinitionCopyWithImpl;
@useResult
$Res call({
 StartCondition startCondition, CompletionCondition completionCondition, String? place, ActionInterval interval, String content, bool notificationEnabled, RemindLeadTime? remindLeadTime, ClockTime? notificationTime
});




}
/// @nodoc
class _$ActionDefinitionCopyWithImpl<$Res>
    implements $ActionDefinitionCopyWith<$Res> {
  _$ActionDefinitionCopyWithImpl(this._self, this._then);

  final ActionDefinition _self;
  final $Res Function(ActionDefinition) _then;

/// Create a copy of ActionDefinition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? startCondition = null,Object? completionCondition = null,Object? place = freezed,Object? interval = null,Object? content = null,Object? notificationEnabled = null,Object? remindLeadTime = freezed,Object? notificationTime = freezed,}) {
  return _then(ActionDefinition(
startCondition: null == startCondition ? _self.startCondition : startCondition // ignore: cast_nullable_to_non_nullable
as StartCondition,completionCondition: null == completionCondition ? _self.completionCondition : completionCondition // ignore: cast_nullable_to_non_nullable
as CompletionCondition,place: freezed == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String?,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as ActionInterval,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,notificationEnabled: null == notificationEnabled ? _self.notificationEnabled : notificationEnabled // ignore: cast_nullable_to_non_nullable
as bool,remindLeadTime: freezed == remindLeadTime ? _self.remindLeadTime : remindLeadTime // ignore: cast_nullable_to_non_nullable
as RemindLeadTime?,notificationTime: freezed == notificationTime ? _self.notificationTime : notificationTime // ignore: cast_nullable_to_non_nullable
as ClockTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ActionDefinition].
extension ActionDefinitionPatterns on ActionDefinition {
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
