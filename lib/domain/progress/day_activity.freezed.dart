// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_activity.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DayActivity {

 DateTime get day; int get minutes; bool get isToday;
/// Create a copy of DayActivity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayActivityCopyWith<DayActivity> get copyWith => _$DayActivityCopyWithImpl<DayActivity>(this as DayActivity, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayActivity&&(identical(other.day, day) || other.day == day)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.isToday, isToday) || other.isToday == isToday));
}


@override
int get hashCode => Object.hash(runtimeType,day,minutes,isToday);

@override
String toString() {
  return 'DayActivity(day: $day, minutes: $minutes, isToday: $isToday)';
}


}

/// @nodoc
abstract mixin class $DayActivityCopyWith<$Res>  {
  factory $DayActivityCopyWith(DayActivity value, $Res Function(DayActivity) _then) = _$DayActivityCopyWithImpl;
@useResult
$Res call({
 DateTime day, int minutes, bool isToday
});




}
/// @nodoc
class _$DayActivityCopyWithImpl<$Res>
    implements $DayActivityCopyWith<$Res> {
  _$DayActivityCopyWithImpl(this._self, this._then);

  final DayActivity _self;
  final $Res Function(DayActivity) _then;

/// Create a copy of DayActivity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? minutes = null,Object? isToday = null,}) {
  return _then(_self.copyWith(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,isToday: null == isToday ? _self.isToday : isToday // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [DayActivity].
extension DayActivityPatterns on DayActivity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayActivity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayActivity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayActivity value)  $default,){
final _that = this;
switch (_that) {
case _DayActivity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayActivity value)?  $default,){
final _that = this;
switch (_that) {
case _DayActivity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime day,  int minutes,  bool isToday)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayActivity() when $default != null:
return $default(_that.day,_that.minutes,_that.isToday);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime day,  int minutes,  bool isToday)  $default,) {final _that = this;
switch (_that) {
case _DayActivity():
return $default(_that.day,_that.minutes,_that.isToday);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime day,  int minutes,  bool isToday)?  $default,) {final _that = this;
switch (_that) {
case _DayActivity() when $default != null:
return $default(_that.day,_that.minutes,_that.isToday);case _:
  return null;

}
}

}

/// @nodoc


class _DayActivity implements DayActivity {
  const _DayActivity({required this.day, required this.minutes, required this.isToday});
  

@override final  DateTime day;
@override final  int minutes;
@override final  bool isToday;

/// Create a copy of DayActivity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayActivityCopyWith<_DayActivity> get copyWith => __$DayActivityCopyWithImpl<_DayActivity>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayActivity&&(identical(other.day, day) || other.day == day)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.isToday, isToday) || other.isToday == isToday));
}


@override
int get hashCode => Object.hash(runtimeType,day,minutes,isToday);

@override
String toString() {
  return 'DayActivity(day: $day, minutes: $minutes, isToday: $isToday)';
}


}

/// @nodoc
abstract mixin class _$DayActivityCopyWith<$Res> implements $DayActivityCopyWith<$Res> {
  factory _$DayActivityCopyWith(_DayActivity value, $Res Function(_DayActivity) _then) = __$DayActivityCopyWithImpl;
@override @useResult
$Res call({
 DateTime day, int minutes, bool isToday
});




}
/// @nodoc
class __$DayActivityCopyWithImpl<$Res>
    implements _$DayActivityCopyWith<$Res> {
  __$DayActivityCopyWithImpl(this._self, this._then);

  final _DayActivity _self;
  final $Res Function(_DayActivity) _then;

/// Create a copy of DayActivity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? minutes = null,Object? isToday = null,}) {
  return _then(_DayActivity(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,minutes: null == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int,isToday: null == isToday ? _self.isToday : isToday // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
