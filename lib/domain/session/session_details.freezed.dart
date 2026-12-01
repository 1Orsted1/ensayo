// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_details.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionDetails {

 PracticeSession get session; List<PieceLog> get logs;
/// Create a copy of SessionDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionDetailsCopyWith<SessionDetails> get copyWith => _$SessionDetailsCopyWithImpl<SessionDetails>(this as SessionDetails, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionDetails&&(identical(other.session, session) || other.session == session)&&const DeepCollectionEquality().equals(other.logs, logs));
}


@override
int get hashCode => Object.hash(runtimeType,session,const DeepCollectionEquality().hash(logs));

@override
String toString() {
  return 'SessionDetails(session: $session, logs: $logs)';
}


}

/// @nodoc
abstract mixin class $SessionDetailsCopyWith<$Res>  {
  factory $SessionDetailsCopyWith(SessionDetails value, $Res Function(SessionDetails) _then) = _$SessionDetailsCopyWithImpl;
@useResult
$Res call({
 PracticeSession session, List<PieceLog> logs
});


$PracticeSessionCopyWith<$Res> get session;

}
/// @nodoc
class _$SessionDetailsCopyWithImpl<$Res>
    implements $SessionDetailsCopyWith<$Res> {
  _$SessionDetailsCopyWithImpl(this._self, this._then);

  final SessionDetails _self;
  final $Res Function(SessionDetails) _then;

/// Create a copy of SessionDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? session = null,Object? logs = null,}) {
  return _then(_self.copyWith(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as PracticeSession,logs: null == logs ? _self.logs : logs // ignore: cast_nullable_to_non_nullable
as List<PieceLog>,
  ));
}
/// Create a copy of SessionDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PracticeSessionCopyWith<$Res> get session {
  
  return $PracticeSessionCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}


/// Adds pattern-matching-related methods to [SessionDetails].
extension SessionDetailsPatterns on SessionDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionDetails value)  $default,){
final _that = this;
switch (_that) {
case _SessionDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionDetails value)?  $default,){
final _that = this;
switch (_that) {
case _SessionDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PracticeSession session,  List<PieceLog> logs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionDetails() when $default != null:
return $default(_that.session,_that.logs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PracticeSession session,  List<PieceLog> logs)  $default,) {final _that = this;
switch (_that) {
case _SessionDetails():
return $default(_that.session,_that.logs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PracticeSession session,  List<PieceLog> logs)?  $default,) {final _that = this;
switch (_that) {
case _SessionDetails() when $default != null:
return $default(_that.session,_that.logs);case _:
  return null;

}
}

}

/// @nodoc


class _SessionDetails implements SessionDetails {
  const _SessionDetails({required this.session, final  List<PieceLog> logs = const <PieceLog>[]}): _logs = logs;
  

@override final  PracticeSession session;
 final  List<PieceLog> _logs;
@override@JsonKey() List<PieceLog> get logs {
  if (_logs is EqualUnmodifiableListView) return _logs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_logs);
}


/// Create a copy of SessionDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionDetailsCopyWith<_SessionDetails> get copyWith => __$SessionDetailsCopyWithImpl<_SessionDetails>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionDetails&&(identical(other.session, session) || other.session == session)&&const DeepCollectionEquality().equals(other._logs, _logs));
}


@override
int get hashCode => Object.hash(runtimeType,session,const DeepCollectionEquality().hash(_logs));

@override
String toString() {
  return 'SessionDetails(session: $session, logs: $logs)';
}


}

/// @nodoc
abstract mixin class _$SessionDetailsCopyWith<$Res> implements $SessionDetailsCopyWith<$Res> {
  factory _$SessionDetailsCopyWith(_SessionDetails value, $Res Function(_SessionDetails) _then) = __$SessionDetailsCopyWithImpl;
@override @useResult
$Res call({
 PracticeSession session, List<PieceLog> logs
});


@override $PracticeSessionCopyWith<$Res> get session;

}
/// @nodoc
class __$SessionDetailsCopyWithImpl<$Res>
    implements _$SessionDetailsCopyWith<$Res> {
  __$SessionDetailsCopyWithImpl(this._self, this._then);

  final _SessionDetails _self;
  final $Res Function(_SessionDetails) _then;

/// Create a copy of SessionDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? session = null,Object? logs = null,}) {
  return _then(_SessionDetails(
session: null == session ? _self.session : session // ignore: cast_nullable_to_non_nullable
as PracticeSession,logs: null == logs ? _self._logs : logs // ignore: cast_nullable_to_non_nullable
as List<PieceLog>,
  ));
}

/// Create a copy of SessionDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PracticeSessionCopyWith<$Res> get session {
  
  return $PracticeSessionCopyWith<$Res>(_self.session, (value) {
    return _then(_self.copyWith(session: value));
  });
}
}

// dart format on
