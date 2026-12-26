// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reset_password_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ResetPasswordState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResetPasswordState()';
}


}

/// @nodoc
class $ResetPasswordStateCopyWith<$Res>  {
$ResetPasswordStateCopyWith(ResetPasswordState _, $Res Function(ResetPasswordState) __);
}


/// Adds pattern-matching-related methods to [ResetPasswordState].
extension ResetPasswordStatePatterns on ResetPasswordState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _Loading value)?  loading,TResult Function( _Loaded value)?  loaded,TResult Function( _CountDownInProgress value)?  countDownInProgress,TResult Function( _CountDownCompleted value)?  countDowncompleted,TResult Function( _PasswordChagedSuccessfully value)?  passwordChagedSuccessfully,TResult Function( _Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _Loaded() when loaded != null:
return loaded(_that);case _CountDownInProgress() when countDownInProgress != null:
return countDownInProgress(_that);case _CountDownCompleted() when countDowncompleted != null:
return countDowncompleted(_that);case _PasswordChagedSuccessfully() when passwordChagedSuccessfully != null:
return passwordChagedSuccessfully(_that);case _Error() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _Loading value)  loading,required TResult Function( _Loaded value)  loaded,required TResult Function( _CountDownInProgress value)  countDownInProgress,required TResult Function( _CountDownCompleted value)  countDowncompleted,required TResult Function( _PasswordChagedSuccessfully value)  passwordChagedSuccessfully,required TResult Function( _Error value)  error,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _Loading():
return loading(_that);case _Loaded():
return loaded(_that);case _CountDownInProgress():
return countDownInProgress(_that);case _CountDownCompleted():
return countDowncompleted(_that);case _PasswordChagedSuccessfully():
return passwordChagedSuccessfully(_that);case _Error():
return error(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _Loading value)?  loading,TResult? Function( _Loaded value)?  loaded,TResult? Function( _CountDownInProgress value)?  countDownInProgress,TResult? Function( _CountDownCompleted value)?  countDowncompleted,TResult? Function( _PasswordChagedSuccessfully value)?  passwordChagedSuccessfully,TResult? Function( _Error value)?  error,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _Loaded() when loaded != null:
return loaded(_that);case _CountDownInProgress() when countDownInProgress != null:
return countDownInProgress(_that);case _CountDownCompleted() when countDowncompleted != null:
return countDowncompleted(_that);case _PasswordChagedSuccessfully() when passwordChagedSuccessfully != null:
return passwordChagedSuccessfully(_that);case _Error() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  loaded,TResult Function( int remainingSeconds)?  countDownInProgress,TResult Function()?  countDowncompleted,TResult Function()?  passwordChagedSuccessfully,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded();case _CountDownInProgress() when countDownInProgress != null:
return countDownInProgress(_that.remainingSeconds);case _CountDownCompleted() when countDowncompleted != null:
return countDowncompleted();case _PasswordChagedSuccessfully() when passwordChagedSuccessfully != null:
return passwordChagedSuccessfully();case _Error() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  loaded,required TResult Function( int remainingSeconds)  countDownInProgress,required TResult Function()  countDowncompleted,required TResult Function()  passwordChagedSuccessfully,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded();case _CountDownInProgress():
return countDownInProgress(_that.remainingSeconds);case _CountDownCompleted():
return countDowncompleted();case _PasswordChagedSuccessfully():
return passwordChagedSuccessfully();case _Error():
return error(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  loaded,TResult? Function( int remainingSeconds)?  countDownInProgress,TResult? Function()?  countDowncompleted,TResult? Function()?  passwordChagedSuccessfully,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded();case _CountDownInProgress() when countDownInProgress != null:
return countDownInProgress(_that.remainingSeconds);case _CountDownCompleted() when countDowncompleted != null:
return countDowncompleted();case _PasswordChagedSuccessfully() when passwordChagedSuccessfully != null:
return passwordChagedSuccessfully();case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements ResetPasswordState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResetPasswordState.initial()';
}


}




/// @nodoc


class _Loading implements ResetPasswordState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResetPasswordState.loading()';
}


}




/// @nodoc


class _Loaded implements ResetPasswordState {
  const _Loaded();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResetPasswordState.loaded()';
}


}




/// @nodoc


class _CountDownInProgress implements ResetPasswordState {
  const _CountDownInProgress(this.remainingSeconds);
  

 final  int remainingSeconds;

/// Create a copy of ResetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CountDownInProgressCopyWith<_CountDownInProgress> get copyWith => __$CountDownInProgressCopyWithImpl<_CountDownInProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CountDownInProgress&&(identical(other.remainingSeconds, remainingSeconds) || other.remainingSeconds == remainingSeconds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,remainingSeconds);
}

@override
String toString() {
    return 'ResetPasswordState.countDownInProgress(remainingSeconds: $remainingSeconds)';
}


}

/// @nodoc
abstract mixin class _$CountDownInProgressCopyWith<$Res> implements $ResetPasswordStateCopyWith<$Res> {
  factory _$CountDownInProgressCopyWith(_CountDownInProgress value, $Res Function(_CountDownInProgress) _then) = __$CountDownInProgressCopyWithImpl;
@useResult
$Res call({
 int remainingSeconds
});




}
/// @nodoc
class __$CountDownInProgressCopyWithImpl<$Res>
    implements _$CountDownInProgressCopyWith<$Res> {
  __$CountDownInProgressCopyWithImpl(this._self, this._then);

  final _CountDownInProgress _self;
  final $Res Function(_CountDownInProgress) _then;

/// Create a copy of ResetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? remainingSeconds = null,}) {
  return _then(_CountDownInProgress(
null == remainingSeconds ? _self.remainingSeconds : remainingSeconds // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _CountDownCompleted implements ResetPasswordState {
  const _CountDownCompleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CountDownCompleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResetPasswordState.countDowncompleted()';
}


}




/// @nodoc


class _PasswordChagedSuccessfully implements ResetPasswordState {
  const _PasswordChagedSuccessfully();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PasswordChagedSuccessfully);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ResetPasswordState.passwordChagedSuccessfully()';
}


}




/// @nodoc


class _Error implements ResetPasswordState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of ResetPasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ErrorCopyWith<_Error> get copyWith => __$ErrorCopyWithImpl<_Error>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Error&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'ResetPasswordState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $ResetPasswordStateCopyWith<$Res> {
  factory _$ErrorCopyWith(_Error value, $Res Function(_Error) _then) = __$ErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class __$ErrorCopyWithImpl<$Res>
    implements _$ErrorCopyWith<$Res> {
  __$ErrorCopyWithImpl(this._self, this._then);

  final _Error _self;
  final $Res Function(_Error) _then;

/// Create a copy of ResetPasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
