// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress_recap.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProgressRecap {

 int get sessionId; DateTime get startedAt;/// Wall-clock `duration.inMinutes`, so it matches the session's Logs tile.
 int get totalMinutes;/// Null hides the chip: only above-average sessions are compared.
 int? get aboveAveragePercent; int get goalMinutes; int get streakDays;/// Null hides the flow card: no log in the session has a mood.
 PieceMood? get flow; List<FocusArea> get focusAreas;/// Always seven days, Monday first.
 List<DayActivity> get week;
/// Create a copy of ProgressRecap
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProgressRecapCopyWith<ProgressRecap> get copyWith => _$ProgressRecapCopyWithImpl<ProgressRecap>(this as ProgressRecap, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProgressRecap&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.totalMinutes, totalMinutes) || other.totalMinutes == totalMinutes)&&(identical(other.aboveAveragePercent, aboveAveragePercent) || other.aboveAveragePercent == aboveAveragePercent)&&(identical(other.goalMinutes, goalMinutes) || other.goalMinutes == goalMinutes)&&(identical(other.streakDays, streakDays) || other.streakDays == streakDays)&&(identical(other.flow, flow) || other.flow == flow)&&const DeepCollectionEquality().equals(other.focusAreas, focusAreas)&&const DeepCollectionEquality().equals(other.week, week));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,startedAt,totalMinutes,aboveAveragePercent,goalMinutes,streakDays,flow,const DeepCollectionEquality().hash(focusAreas),const DeepCollectionEquality().hash(week));

@override
String toString() {
  return 'ProgressRecap(sessionId: $sessionId, startedAt: $startedAt, totalMinutes: $totalMinutes, aboveAveragePercent: $aboveAveragePercent, goalMinutes: $goalMinutes, streakDays: $streakDays, flow: $flow, focusAreas: $focusAreas, week: $week)';
}


}

/// @nodoc
abstract mixin class $ProgressRecapCopyWith<$Res>  {
  factory $ProgressRecapCopyWith(ProgressRecap value, $Res Function(ProgressRecap) _then) = _$ProgressRecapCopyWithImpl;
@useResult
$Res call({
 int sessionId, DateTime startedAt, int totalMinutes, int? aboveAveragePercent, int goalMinutes, int streakDays, PieceMood? flow, List<FocusArea> focusAreas, List<DayActivity> week
});




}
/// @nodoc
class _$ProgressRecapCopyWithImpl<$Res>
    implements $ProgressRecapCopyWith<$Res> {
  _$ProgressRecapCopyWithImpl(this._self, this._then);

  final ProgressRecap _self;
  final $Res Function(ProgressRecap) _then;

/// Create a copy of ProgressRecap
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? startedAt = null,Object? totalMinutes = null,Object? aboveAveragePercent = freezed,Object? goalMinutes = null,Object? streakDays = null,Object? flow = freezed,Object? focusAreas = null,Object? week = null,}) {
  return _then(_self.copyWith(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,totalMinutes: null == totalMinutes ? _self.totalMinutes : totalMinutes // ignore: cast_nullable_to_non_nullable
as int,aboveAveragePercent: freezed == aboveAveragePercent ? _self.aboveAveragePercent : aboveAveragePercent // ignore: cast_nullable_to_non_nullable
as int?,goalMinutes: null == goalMinutes ? _self.goalMinutes : goalMinutes // ignore: cast_nullable_to_non_nullable
as int,streakDays: null == streakDays ? _self.streakDays : streakDays // ignore: cast_nullable_to_non_nullable
as int,flow: freezed == flow ? _self.flow : flow // ignore: cast_nullable_to_non_nullable
as PieceMood?,focusAreas: null == focusAreas ? _self.focusAreas : focusAreas // ignore: cast_nullable_to_non_nullable
as List<FocusArea>,week: null == week ? _self.week : week // ignore: cast_nullable_to_non_nullable
as List<DayActivity>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProgressRecap].
extension ProgressRecapPatterns on ProgressRecap {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProgressRecap value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProgressRecap() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProgressRecap value)  $default,){
final _that = this;
switch (_that) {
case _ProgressRecap():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProgressRecap value)?  $default,){
final _that = this;
switch (_that) {
case _ProgressRecap() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int sessionId,  DateTime startedAt,  int totalMinutes,  int? aboveAveragePercent,  int goalMinutes,  int streakDays,  PieceMood? flow,  List<FocusArea> focusAreas,  List<DayActivity> week)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProgressRecap() when $default != null:
return $default(_that.sessionId,_that.startedAt,_that.totalMinutes,_that.aboveAveragePercent,_that.goalMinutes,_that.streakDays,_that.flow,_that.focusAreas,_that.week);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int sessionId,  DateTime startedAt,  int totalMinutes,  int? aboveAveragePercent,  int goalMinutes,  int streakDays,  PieceMood? flow,  List<FocusArea> focusAreas,  List<DayActivity> week)  $default,) {final _that = this;
switch (_that) {
case _ProgressRecap():
return $default(_that.sessionId,_that.startedAt,_that.totalMinutes,_that.aboveAveragePercent,_that.goalMinutes,_that.streakDays,_that.flow,_that.focusAreas,_that.week);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int sessionId,  DateTime startedAt,  int totalMinutes,  int? aboveAveragePercent,  int goalMinutes,  int streakDays,  PieceMood? flow,  List<FocusArea> focusAreas,  List<DayActivity> week)?  $default,) {final _that = this;
switch (_that) {
case _ProgressRecap() when $default != null:
return $default(_that.sessionId,_that.startedAt,_that.totalMinutes,_that.aboveAveragePercent,_that.goalMinutes,_that.streakDays,_that.flow,_that.focusAreas,_that.week);case _:
  return null;

}
}

}

/// @nodoc


class _ProgressRecap implements ProgressRecap {
  const _ProgressRecap({required this.sessionId, required this.startedAt, required this.totalMinutes, this.aboveAveragePercent, required this.goalMinutes, required this.streakDays, this.flow, final  List<FocusArea> focusAreas = const <FocusArea>[], required final  List<DayActivity> week}): _focusAreas = focusAreas,_week = week;
  

@override final  int sessionId;
@override final  DateTime startedAt;
/// Wall-clock `duration.inMinutes`, so it matches the session's Logs tile.
@override final  int totalMinutes;
/// Null hides the chip: only above-average sessions are compared.
@override final  int? aboveAveragePercent;
@override final  int goalMinutes;
@override final  int streakDays;
/// Null hides the flow card: no log in the session has a mood.
@override final  PieceMood? flow;
 final  List<FocusArea> _focusAreas;
@override@JsonKey() List<FocusArea> get focusAreas {
  if (_focusAreas is EqualUnmodifiableListView) return _focusAreas;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_focusAreas);
}

/// Always seven days, Monday first.
 final  List<DayActivity> _week;
/// Always seven days, Monday first.
@override List<DayActivity> get week {
  if (_week is EqualUnmodifiableListView) return _week;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_week);
}


/// Create a copy of ProgressRecap
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProgressRecapCopyWith<_ProgressRecap> get copyWith => __$ProgressRecapCopyWithImpl<_ProgressRecap>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProgressRecap&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.totalMinutes, totalMinutes) || other.totalMinutes == totalMinutes)&&(identical(other.aboveAveragePercent, aboveAveragePercent) || other.aboveAveragePercent == aboveAveragePercent)&&(identical(other.goalMinutes, goalMinutes) || other.goalMinutes == goalMinutes)&&(identical(other.streakDays, streakDays) || other.streakDays == streakDays)&&(identical(other.flow, flow) || other.flow == flow)&&const DeepCollectionEquality().equals(other._focusAreas, _focusAreas)&&const DeepCollectionEquality().equals(other._week, _week));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,startedAt,totalMinutes,aboveAveragePercent,goalMinutes,streakDays,flow,const DeepCollectionEquality().hash(_focusAreas),const DeepCollectionEquality().hash(_week));

@override
String toString() {
  return 'ProgressRecap(sessionId: $sessionId, startedAt: $startedAt, totalMinutes: $totalMinutes, aboveAveragePercent: $aboveAveragePercent, goalMinutes: $goalMinutes, streakDays: $streakDays, flow: $flow, focusAreas: $focusAreas, week: $week)';
}


}

/// @nodoc
abstract mixin class _$ProgressRecapCopyWith<$Res> implements $ProgressRecapCopyWith<$Res> {
  factory _$ProgressRecapCopyWith(_ProgressRecap value, $Res Function(_ProgressRecap) _then) = __$ProgressRecapCopyWithImpl;
@override @useResult
$Res call({
 int sessionId, DateTime startedAt, int totalMinutes, int? aboveAveragePercent, int goalMinutes, int streakDays, PieceMood? flow, List<FocusArea> focusAreas, List<DayActivity> week
});




}
/// @nodoc
class __$ProgressRecapCopyWithImpl<$Res>
    implements _$ProgressRecapCopyWith<$Res> {
  __$ProgressRecapCopyWithImpl(this._self, this._then);

  final _ProgressRecap _self;
  final $Res Function(_ProgressRecap) _then;

/// Create a copy of ProgressRecap
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? startedAt = null,Object? totalMinutes = null,Object? aboveAveragePercent = freezed,Object? goalMinutes = null,Object? streakDays = null,Object? flow = freezed,Object? focusAreas = null,Object? week = null,}) {
  return _then(_ProgressRecap(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,totalMinutes: null == totalMinutes ? _self.totalMinutes : totalMinutes // ignore: cast_nullable_to_non_nullable
as int,aboveAveragePercent: freezed == aboveAveragePercent ? _self.aboveAveragePercent : aboveAveragePercent // ignore: cast_nullable_to_non_nullable
as int?,goalMinutes: null == goalMinutes ? _self.goalMinutes : goalMinutes // ignore: cast_nullable_to_non_nullable
as int,streakDays: null == streakDays ? _self.streakDays : streakDays // ignore: cast_nullable_to_non_nullable
as int,flow: freezed == flow ? _self.flow : flow // ignore: cast_nullable_to_non_nullable
as PieceMood?,focusAreas: null == focusAreas ? _self._focusAreas : focusAreas // ignore: cast_nullable_to_non_nullable
as List<FocusArea>,week: null == week ? _self._week : week // ignore: cast_nullable_to_non_nullable
as List<DayActivity>,
  ));
}


}

// dart format on
