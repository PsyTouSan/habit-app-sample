// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'main_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MainTarget {

 int get id; int get userId; String get vision; List<SubTarget> get subTargets; List<Section> get sections; TargetStatus get status;
/// Create a copy of MainTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MainTargetCopyWith<MainTarget> get copyWith => _$MainTargetCopyWithImpl<MainTarget>(this as MainTarget, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MainTarget&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.vision, vision) || other.vision == vision)&&const DeepCollectionEquality().equals(other.subTargets, subTargets)&&const DeepCollectionEquality().equals(other.sections, sections)&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode => Object.hash(runtimeType,id,userId,vision,const DeepCollectionEquality().hash(subTargets),const DeepCollectionEquality().hash(sections),status);

@override
String toString() {
  return 'MainTarget(id: $id, userId: $userId, vision: $vision, subTargets: $subTargets, sections: $sections, status: $status)';
}


}

/// @nodoc
abstract mixin class $MainTargetCopyWith<$Res>  {
  factory $MainTargetCopyWith(MainTarget value, $Res Function(MainTarget) _then) = _$MainTargetCopyWithImpl;
@useResult
$Res call({
 int id, int userId, String vision, List<SubTarget> subTargets, List<Section> sections, TargetStatus status
});




}
/// @nodoc
class _$MainTargetCopyWithImpl<$Res>
    implements $MainTargetCopyWith<$Res> {
  _$MainTargetCopyWithImpl(this._self, this._then);

  final MainTarget _self;
  final $Res Function(MainTarget) _then;

/// Create a copy of MainTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? vision = null,Object? subTargets = null,Object? sections = null,Object? status = null,}) {
  return _then(MainTarget(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,vision: null == vision ? _self.vision : vision // ignore: cast_nullable_to_non_nullable
as String,subTargets: null == subTargets ? _self.subTargets : subTargets // ignore: cast_nullable_to_non_nullable
as List<SubTarget>,sections: null == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as List<Section>,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TargetStatus,
  ));
}

}


/// Adds pattern-matching-related methods to [MainTarget].
extension MainTargetPatterns on MainTarget {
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
