// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_log_detail_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionLogDetailEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionLogDetailEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SessionLogDetailEvent()';
}


}

/// @nodoc
class $SessionLogDetailEventCopyWith<$Res>  {
$SessionLogDetailEventCopyWith(SessionLogDetailEvent _, $Res Function(SessionLogDetailEvent) __);
}


/// Adds pattern-matching-related methods to [SessionLogDetailEvent].
extension SessionLogDetailEventPatterns on SessionLogDetailEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Started value)?  started,TResult Function( _MoodSaved value)?  moodSaved,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that);case _MoodSaved() when moodSaved != null:
return moodSaved(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Started value)  started,required TResult Function( _MoodSaved value)  moodSaved,}){
final _that = this;
switch (_that) {
case _Started():
return started(_that);case _MoodSaved():
return moodSaved(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Started value)?  started,TResult? Function( _MoodSaved value)?  moodSaved,}){
final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that);case _MoodSaved() when moodSaved != null:
return moodSaved(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int sessionId)?  started,TResult Function( int logId,  PieceMood? mood)?  moodSaved,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that.sessionId);case _MoodSaved() when moodSaved != null:
return moodSaved(_that.logId,_that.mood);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int sessionId)  started,required TResult Function( int logId,  PieceMood? mood)  moodSaved,}) {final _that = this;
switch (_that) {
case _Started():
return started(_that.sessionId);case _MoodSaved():
return moodSaved(_that.logId,_that.mood);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int sessionId)?  started,TResult? Function( int logId,  PieceMood? mood)?  moodSaved,}) {final _that = this;
switch (_that) {
case _Started() when started != null:
return started(_that.sessionId);case _MoodSaved() when moodSaved != null:
return moodSaved(_that.logId,_that.mood);case _:
  return null;

}
}

}

/// @nodoc


class _Started implements SessionLogDetailEvent {
  const _Started(this.sessionId);
  

 final  int sessionId;

/// Create a copy of SessionLogDetailEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StartedCopyWith<_Started> get copyWith => __$StartedCopyWithImpl<_Started>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Started&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId);

@override
String toString() {
  return 'SessionLogDetailEvent.started(sessionId: $sessionId)';
}


}

/// @nodoc
abstract mixin class _$StartedCopyWith<$Res> implements $SessionLogDetailEventCopyWith<$Res> {
  factory _$StartedCopyWith(_Started value, $Res Function(_Started) _then) = __$StartedCopyWithImpl;
@useResult
$Res call({
 int sessionId
});




}
/// @nodoc
class __$StartedCopyWithImpl<$Res>
    implements _$StartedCopyWith<$Res> {
  __$StartedCopyWithImpl(this._self, this._then);

  final _Started _self;
  final $Res Function(_Started) _then;

/// Create a copy of SessionLogDetailEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sessionId = null,}) {
  return _then(_Started(
null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _MoodSaved implements SessionLogDetailEvent {
  const _MoodSaved({required this.logId, required this.mood});
  

 final  int logId;
 final  PieceMood? mood;

/// Create a copy of SessionLogDetailEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoodSavedCopyWith<_MoodSaved> get copyWith => __$MoodSavedCopyWithImpl<_MoodSaved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoodSaved&&(identical(other.logId, logId) || other.logId == logId)&&(identical(other.mood, mood) || other.mood == mood));
}


@override
int get hashCode => Object.hash(runtimeType,logId,mood);

@override
String toString() {
  return 'SessionLogDetailEvent.moodSaved(logId: $logId, mood: $mood)';
}


}

/// @nodoc
abstract mixin class _$MoodSavedCopyWith<$Res> implements $SessionLogDetailEventCopyWith<$Res> {
  factory _$MoodSavedCopyWith(_MoodSaved value, $Res Function(_MoodSaved) _then) = __$MoodSavedCopyWithImpl;
@useResult
$Res call({
 int logId, PieceMood? mood
});




}
/// @nodoc
class __$MoodSavedCopyWithImpl<$Res>
    implements _$MoodSavedCopyWith<$Res> {
  __$MoodSavedCopyWithImpl(this._self, this._then);

  final _MoodSaved _self;
  final $Res Function(_MoodSaved) _then;

/// Create a copy of SessionLogDetailEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? logId = null,Object? mood = freezed,}) {
  return _then(_MoodSaved(
logId: null == logId ? _self.logId : logId // ignore: cast_nullable_to_non_nullable
as int,mood: freezed == mood ? _self.mood : mood // ignore: cast_nullable_to_non_nullable
as PieceMood?,
  ));
}


}

/// @nodoc
mixin _$SessionLogDetailState {

 int? get sessionId; SessionDetails? get details; SessionLogDetailLoadStatus get loadStatus; SessionLogDetailActionStatus get actionStatus;
/// Create a copy of SessionLogDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionLogDetailStateCopyWith<SessionLogDetailState> get copyWith => _$SessionLogDetailStateCopyWithImpl<SessionLogDetailState>(this as SessionLogDetailState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionLogDetailState&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.details, details) || other.details == details)&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.actionStatus, actionStatus) || other.actionStatus == actionStatus));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,details,loadStatus,actionStatus);

@override
String toString() {
  return 'SessionLogDetailState(sessionId: $sessionId, details: $details, loadStatus: $loadStatus, actionStatus: $actionStatus)';
}


}

/// @nodoc
abstract mixin class $SessionLogDetailStateCopyWith<$Res>  {
  factory $SessionLogDetailStateCopyWith(SessionLogDetailState value, $Res Function(SessionLogDetailState) _then) = _$SessionLogDetailStateCopyWithImpl;
@useResult
$Res call({
 int? sessionId, SessionDetails? details, SessionLogDetailLoadStatus loadStatus, SessionLogDetailActionStatus actionStatus
});


$SessionDetailsCopyWith<$Res>? get details;

}
/// @nodoc
class _$SessionLogDetailStateCopyWithImpl<$Res>
    implements $SessionLogDetailStateCopyWith<$Res> {
  _$SessionLogDetailStateCopyWithImpl(this._self, this._then);

  final SessionLogDetailState _self;
  final $Res Function(SessionLogDetailState) _then;

/// Create a copy of SessionLogDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = freezed,Object? details = freezed,Object? loadStatus = null,Object? actionStatus = null,}) {
  return _then(_self.copyWith(
sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int?,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as SessionDetails?,loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as SessionLogDetailLoadStatus,actionStatus: null == actionStatus ? _self.actionStatus : actionStatus // ignore: cast_nullable_to_non_nullable
as SessionLogDetailActionStatus,
  ));
}
/// Create a copy of SessionLogDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionDetailsCopyWith<$Res>? get details {
    if (_self.details == null) {
    return null;
  }

  return $SessionDetailsCopyWith<$Res>(_self.details!, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}


/// Adds pattern-matching-related methods to [SessionLogDetailState].
extension SessionLogDetailStatePatterns on SessionLogDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionLogDetailState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionLogDetailState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionLogDetailState value)  $default,){
final _that = this;
switch (_that) {
case _SessionLogDetailState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionLogDetailState value)?  $default,){
final _that = this;
switch (_that) {
case _SessionLogDetailState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? sessionId,  SessionDetails? details,  SessionLogDetailLoadStatus loadStatus,  SessionLogDetailActionStatus actionStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionLogDetailState() when $default != null:
return $default(_that.sessionId,_that.details,_that.loadStatus,_that.actionStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? sessionId,  SessionDetails? details,  SessionLogDetailLoadStatus loadStatus,  SessionLogDetailActionStatus actionStatus)  $default,) {final _that = this;
switch (_that) {
case _SessionLogDetailState():
return $default(_that.sessionId,_that.details,_that.loadStatus,_that.actionStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? sessionId,  SessionDetails? details,  SessionLogDetailLoadStatus loadStatus,  SessionLogDetailActionStatus actionStatus)?  $default,) {final _that = this;
switch (_that) {
case _SessionLogDetailState() when $default != null:
return $default(_that.sessionId,_that.details,_that.loadStatus,_that.actionStatus);case _:
  return null;

}
}

}

/// @nodoc


class _SessionLogDetailState implements SessionLogDetailState {
  const _SessionLogDetailState({this.sessionId, this.details, this.loadStatus = SessionLogDetailLoadStatus.loading, this.actionStatus = SessionLogDetailActionStatus.idle});
  

@override final  int? sessionId;
@override final  SessionDetails? details;
@override@JsonKey() final  SessionLogDetailLoadStatus loadStatus;
@override@JsonKey() final  SessionLogDetailActionStatus actionStatus;

/// Create a copy of SessionLogDetailState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionLogDetailStateCopyWith<_SessionLogDetailState> get copyWith => __$SessionLogDetailStateCopyWithImpl<_SessionLogDetailState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionLogDetailState&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.details, details) || other.details == details)&&(identical(other.loadStatus, loadStatus) || other.loadStatus == loadStatus)&&(identical(other.actionStatus, actionStatus) || other.actionStatus == actionStatus));
}


@override
int get hashCode => Object.hash(runtimeType,sessionId,details,loadStatus,actionStatus);

@override
String toString() {
  return 'SessionLogDetailState(sessionId: $sessionId, details: $details, loadStatus: $loadStatus, actionStatus: $actionStatus)';
}


}

/// @nodoc
abstract mixin class _$SessionLogDetailStateCopyWith<$Res> implements $SessionLogDetailStateCopyWith<$Res> {
  factory _$SessionLogDetailStateCopyWith(_SessionLogDetailState value, $Res Function(_SessionLogDetailState) _then) = __$SessionLogDetailStateCopyWithImpl;
@override @useResult
$Res call({
 int? sessionId, SessionDetails? details, SessionLogDetailLoadStatus loadStatus, SessionLogDetailActionStatus actionStatus
});


@override $SessionDetailsCopyWith<$Res>? get details;

}
/// @nodoc
class __$SessionLogDetailStateCopyWithImpl<$Res>
    implements _$SessionLogDetailStateCopyWith<$Res> {
  __$SessionLogDetailStateCopyWithImpl(this._self, this._then);

  final _SessionLogDetailState _self;
  final $Res Function(_SessionLogDetailState) _then;

/// Create a copy of SessionLogDetailState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = freezed,Object? details = freezed,Object? loadStatus = null,Object? actionStatus = null,}) {
  return _then(_SessionLogDetailState(
sessionId: freezed == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as int?,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as SessionDetails?,loadStatus: null == loadStatus ? _self.loadStatus : loadStatus // ignore: cast_nullable_to_non_nullable
as SessionLogDetailLoadStatus,actionStatus: null == actionStatus ? _self.actionStatus : actionStatus // ignore: cast_nullable_to_non_nullable
as SessionLogDetailActionStatus,
  ));
}

/// Create a copy of SessionLogDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SessionDetailsCopyWith<$Res>? get details {
    if (_self.details == null) {
    return null;
  }

  return $SessionDetailsCopyWith<$Res>(_self.details!, (value) {
    return _then(_self.copyWith(details: value));
  });
}
}

// dart format on
