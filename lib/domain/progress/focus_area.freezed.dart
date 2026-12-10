// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'focus_area.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FocusArea {

 String get title; int get minutes; int? get tempoBpm;
/// Create a copy of FocusArea
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FocusAreaCopyWith<FocusArea> get copyWith => _$FocusAreaCopyWithImpl<FocusArea>(this as FocusArea, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FocusArea&&(identical(other.title, title) || other.title == title)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.tempoBpm, tempoBpm) || other.tempoBpm == tempoBpm));
}


@override
int get hashCode => Object.hash(runtimeType,title,minutes,tempoBpm);

@override
String toString() {
  return 'FocusArea(title: $title, minutes: $minutes, tempoBpm: $tempoBpm)';
}


}

/// @nodoc
abstract mixin class $FocusAreaCopyWith<$Res>  {
  factory $FocusAreaCopyWith(FocusArea value, $Res Function(FocusArea) _then) = _$FocusAreaCopyWithImpl;
@useResult
$Res call({
 String title, int minutes, int? tempoBpm
});




}
/// @nodoc
class _$FocusAreaCopyWithImpl<$Res>
    implements $FocusAreaCopyWith<$Res> {
  _$FocusAreaCopyWithImpl(this._self, this._then);

  final FocusArea _self;
  final $Res Function(FocusArea) _then;

/// Create a copy of FocusArea
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? minutes = null,Object? tempoBpm = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,tempoBpm: freezed == tempoBpm ? _self.tempoBpm : tempoBpm // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [FocusArea].
extension FocusAreaPatterns on FocusArea {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FocusArea value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FocusArea() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FocusArea value)  $default,){
final _that = this;
switch (_that) {
case _FocusArea():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FocusArea value)?  $default,){
final _that = this;
switch (_that) {
case _FocusArea() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  int minutes,  int? tempoBpm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FocusArea() when $default != null:
return $default(_that.title,_that.minutes,_that.tempoBpm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  int minutes,  int? tempoBpm)  $default,) {final _that = this;
switch (_that) {
case _FocusArea():
return $default(_that.title,_that.minutes,_that.tempoBpm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  int minutes,  int? tempoBpm)?  $default,) {final _that = this;
switch (_that) {
case _FocusArea() when $default != null:
return $default(_that.title,_that.minutes,_that.tempoBpm);case _:
  return null;

}
}

}

/// @nodoc


class _FocusArea implements FocusArea {
  const _FocusArea({required this.title, required this.minutes, this.tempoBpm});
  

@override final  String title;
@override final  int minutes;
@override final  int? tempoBpm;

/// Create a copy of FocusArea
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FocusAreaCopyWith<_FocusArea> get copyWith => __$FocusAreaCopyWithImpl<_FocusArea>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FocusArea&&(identical(other.title, title) || other.title == title)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.tempoBpm, tempoBpm) || other.tempoBpm == tempoBpm));
}


@override
int get hashCode => Object.hash(runtimeType,title,minutes,tempoBpm);

@override
String toString() {
  return 'FocusArea(title: $title, minutes: $minutes, tempoBpm: $tempoBpm)';
}


}

/// @nodoc
abstract mixin class _$FocusAreaCopyWith<$Res> implements $FocusAreaCopyWith<$Res> {
  factory _$FocusAreaCopyWith(_FocusArea value, $Res Function(_FocusArea) _then) = __$FocusAreaCopyWithImpl;
@override @useResult
$Res call({
 String title, int minutes, int? tempoBpm
});




}
/// @nodoc
class __$FocusAreaCopyWithImpl<$Res>
    implements _$FocusAreaCopyWith<$Res> {
  __$FocusAreaCopyWithImpl(this._self, this._then);

  final _FocusArea _self;
  final $Res Function(_FocusArea) _then;

/// Create a copy of FocusArea
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? minutes = null,Object? tempoBpm = freezed,}) {
  return _then(_FocusArea(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,tempoBpm: freezed == tempoBpm ? _self.tempoBpm : tempoBpm // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
