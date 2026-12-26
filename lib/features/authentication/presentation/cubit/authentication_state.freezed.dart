// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthenticationState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticationState()';
}


}

/// @nodoc
class $AuthenticationStateCopyWith<$Res>  {
$AuthenticationStateCopyWith(AuthenticationState _, $Res Function(AuthenticationState) __);
}


/// Adds pattern-matching-related methods to [AuthenticationState].
extension AuthenticationStatePatterns on AuthenticationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _Loading value)?  loading,TResult Function( _ChangePasswordVisibility value)?  changePasswordVisibility,TResult Function( _CheckConfirmation value)?  checkConfirmation,TResult Function( _Loaded value)?  loaded,TResult Function( _LoadingWithSocialLogin value)?  loadingWithSocialLogin,TResult Function( _LoadedWithSocialLogin value)?  loadedWithSocialLogin,TResult Function( _Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _ChangePasswordVisibility() when changePasswordVisibility != null:
return changePasswordVisibility(_that);case _CheckConfirmation() when checkConfirmation != null:
return checkConfirmation(_that);case _Loaded() when loaded != null:
return loaded(_that);case _LoadingWithSocialLogin() when loadingWithSocialLogin != null:
return loadingWithSocialLogin(_that);case _LoadedWithSocialLogin() when loadedWithSocialLogin != null:
return loadedWithSocialLogin(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _Loading value)  loading,required TResult Function( _ChangePasswordVisibility value)  changePasswordVisibility,required TResult Function( _CheckConfirmation value)  checkConfirmation,required TResult Function( _Loaded value)  loaded,required TResult Function( _LoadingWithSocialLogin value)  loadingWithSocialLogin,required TResult Function( _LoadedWithSocialLogin value)  loadedWithSocialLogin,required TResult Function( _Error value)  error,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _Loading():
return loading(_that);case _ChangePasswordVisibility():
return changePasswordVisibility(_that);case _CheckConfirmation():
return checkConfirmation(_that);case _Loaded():
return loaded(_that);case _LoadingWithSocialLogin():
return loadingWithSocialLogin(_that);case _LoadedWithSocialLogin():
return loadedWithSocialLogin(_that);case _Error():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _Loading value)?  loading,TResult? Function( _ChangePasswordVisibility value)?  changePasswordVisibility,TResult? Function( _CheckConfirmation value)?  checkConfirmation,TResult? Function( _Loaded value)?  loaded,TResult? Function( _LoadingWithSocialLogin value)?  loadingWithSocialLogin,TResult? Function( _LoadedWithSocialLogin value)?  loadedWithSocialLogin,TResult? Function( _Error value)?  error,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _ChangePasswordVisibility() when changePasswordVisibility != null:
return changePasswordVisibility(_that);case _CheckConfirmation() when checkConfirmation != null:
return checkConfirmation(_that);case _Loaded() when loaded != null:
return loaded(_that);case _LoadingWithSocialLogin() when loadingWithSocialLogin != null:
return loadingWithSocialLogin(_that);case _LoadedWithSocialLogin() when loadedWithSocialLogin != null:
return loadedWithSocialLogin(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( bool signInObscureText,  bool signInVisiblePasswordIcon)?  changePasswordVisibility,TResult Function( int changedCounter)?  checkConfirmation,TResult Function( AuthenticationModelResponse doctorData,  bool isSignInSuccess,  bool isRegisterSuccess)?  loaded,TResult Function()?  loadingWithSocialLogin,TResult Function()?  loadedWithSocialLogin,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _ChangePasswordVisibility() when changePasswordVisibility != null:
return changePasswordVisibility(_that.signInObscureText,_that.signInVisiblePasswordIcon);case _CheckConfirmation() when checkConfirmation != null:
return checkConfirmation(_that.changedCounter);case _Loaded() when loaded != null:
return loaded(_that.doctorData,_that.isSignInSuccess,_that.isRegisterSuccess);case _LoadingWithSocialLogin() when loadingWithSocialLogin != null:
return loadingWithSocialLogin();case _LoadedWithSocialLogin() when loadedWithSocialLogin != null:
return loadedWithSocialLogin();case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( bool signInObscureText,  bool signInVisiblePasswordIcon)  changePasswordVisibility,required TResult Function( int changedCounter)  checkConfirmation,required TResult Function( AuthenticationModelResponse doctorData,  bool isSignInSuccess,  bool isRegisterSuccess)  loaded,required TResult Function()  loadingWithSocialLogin,required TResult Function()  loadedWithSocialLogin,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _ChangePasswordVisibility():
return changePasswordVisibility(_that.signInObscureText,_that.signInVisiblePasswordIcon);case _CheckConfirmation():
return checkConfirmation(_that.changedCounter);case _Loaded():
return loaded(_that.doctorData,_that.isSignInSuccess,_that.isRegisterSuccess);case _LoadingWithSocialLogin():
return loadingWithSocialLogin();case _LoadedWithSocialLogin():
return loadedWithSocialLogin();case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( bool signInObscureText,  bool signInVisiblePasswordIcon)?  changePasswordVisibility,TResult? Function( int changedCounter)?  checkConfirmation,TResult? Function( AuthenticationModelResponse doctorData,  bool isSignInSuccess,  bool isRegisterSuccess)?  loaded,TResult? Function()?  loadingWithSocialLogin,TResult? Function()?  loadedWithSocialLogin,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _ChangePasswordVisibility() when changePasswordVisibility != null:
return changePasswordVisibility(_that.signInObscureText,_that.signInVisiblePasswordIcon);case _CheckConfirmation() when checkConfirmation != null:
return checkConfirmation(_that.changedCounter);case _Loaded() when loaded != null:
return loaded(_that.doctorData,_that.isSignInSuccess,_that.isRegisterSuccess);case _LoadingWithSocialLogin() when loadingWithSocialLogin != null:
return loadingWithSocialLogin();case _LoadedWithSocialLogin() when loadedWithSocialLogin != null:
return loadedWithSocialLogin();case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements AuthenticationState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticationState.initial()';
}


}




/// @nodoc


class _Loading implements AuthenticationState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticationState.loading()';
}


}




/// @nodoc


class _ChangePasswordVisibility implements AuthenticationState {
  const _ChangePasswordVisibility(this.signInObscureText, this.signInVisiblePasswordIcon);
  

 final  bool signInObscureText;
 final  bool signInVisiblePasswordIcon;

/// Create a copy of AuthenticationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangePasswordVisibilityCopyWith<_ChangePasswordVisibility> get copyWith => __$ChangePasswordVisibilityCopyWithImpl<_ChangePasswordVisibility>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangePasswordVisibility&&(identical(other.signInObscureText, signInObscureText) || other.signInObscureText == signInObscureText)&&(identical(other.signInVisiblePasswordIcon, signInVisiblePasswordIcon) || other.signInVisiblePasswordIcon == signInVisiblePasswordIcon));
}


@override
int get hashCode {
    return Object.hash(runtimeType,signInObscureText,signInVisiblePasswordIcon);
}

@override
String toString() {
    return 'AuthenticationState.changePasswordVisibility(signInObscureText: $signInObscureText, signInVisiblePasswordIcon: $signInVisiblePasswordIcon)';
}


}

/// @nodoc
abstract mixin class _$ChangePasswordVisibilityCopyWith<$Res> implements $AuthenticationStateCopyWith<$Res> {
  factory _$ChangePasswordVisibilityCopyWith(_ChangePasswordVisibility value, $Res Function(_ChangePasswordVisibility) _then) = __$ChangePasswordVisibilityCopyWithImpl;
@useResult
$Res call({
 bool signInObscureText, bool signInVisiblePasswordIcon
});




}
/// @nodoc
class __$ChangePasswordVisibilityCopyWithImpl<$Res>
    implements _$ChangePasswordVisibilityCopyWith<$Res> {
  __$ChangePasswordVisibilityCopyWithImpl(this._self, this._then);

  final _ChangePasswordVisibility _self;
  final $Res Function(_ChangePasswordVisibility) _then;

/// Create a copy of AuthenticationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? signInObscureText = null,Object? signInVisiblePasswordIcon = null,}) {
  return _then(_ChangePasswordVisibility(
null == signInObscureText ? _self.signInObscureText : signInObscureText // ignore: cast_nullable_to_non_nullable
as bool,null == signInVisiblePasswordIcon ? _self.signInVisiblePasswordIcon : signInVisiblePasswordIcon // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _CheckConfirmation implements AuthenticationState {
  const _CheckConfirmation(this.changedCounter);
  

 final  int changedCounter;

/// Create a copy of AuthenticationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CheckConfirmationCopyWith<_CheckConfirmation> get copyWith => __$CheckConfirmationCopyWithImpl<_CheckConfirmation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CheckConfirmation&&(identical(other.changedCounter, changedCounter) || other.changedCounter == changedCounter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,changedCounter);
}

@override
String toString() {
    return 'AuthenticationState.checkConfirmation(changedCounter: $changedCounter)';
}


}

/// @nodoc
abstract mixin class _$CheckConfirmationCopyWith<$Res> implements $AuthenticationStateCopyWith<$Res> {
  factory _$CheckConfirmationCopyWith(_CheckConfirmation value, $Res Function(_CheckConfirmation) _then) = __$CheckConfirmationCopyWithImpl;
@useResult
$Res call({
 int changedCounter
});




}
/// @nodoc
class __$CheckConfirmationCopyWithImpl<$Res>
    implements _$CheckConfirmationCopyWith<$Res> {
  __$CheckConfirmationCopyWithImpl(this._self, this._then);

  final _CheckConfirmation _self;
  final $Res Function(_CheckConfirmation) _then;

/// Create a copy of AuthenticationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? changedCounter = null,}) {
  return _then(_CheckConfirmation(
null == changedCounter ? _self.changedCounter : changedCounter // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Loaded implements AuthenticationState {
  const _Loaded(this.doctorData, this.isSignInSuccess, this.isRegisterSuccess);
  

 final  AuthenticationModelResponse doctorData;
 final  bool isSignInSuccess;
 final  bool isRegisterSuccess;

/// Create a copy of AuthenticationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.doctorData, doctorData) || other.doctorData == doctorData)&&(identical(other.isSignInSuccess, isSignInSuccess) || other.isSignInSuccess == isSignInSuccess)&&(identical(other.isRegisterSuccess, isRegisterSuccess) || other.isRegisterSuccess == isRegisterSuccess));
}


@override
int get hashCode {
    return Object.hash(runtimeType,doctorData,isSignInSuccess,isRegisterSuccess);
}

@override
String toString() {
    return 'AuthenticationState.loaded(doctorData: $doctorData, isSignInSuccess: $isSignInSuccess, isRegisterSuccess: $isRegisterSuccess)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $AuthenticationStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 AuthenticationModelResponse doctorData, bool isSignInSuccess, bool isRegisterSuccess
});


$AuthenticationModelResponseCopyWith<$Res> get doctorData;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of AuthenticationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? doctorData = null,Object? isSignInSuccess = null,Object? isRegisterSuccess = null,}) {
  return _then(_Loaded(
null == doctorData ? _self.doctorData : doctorData // ignore: cast_nullable_to_non_nullable
as AuthenticationModelResponse,null == isSignInSuccess ? _self.isSignInSuccess : isSignInSuccess // ignore: cast_nullable_to_non_nullable
as bool,null == isRegisterSuccess ? _self.isRegisterSuccess : isRegisterSuccess // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AuthenticationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthenticationModelResponseCopyWith<$Res> get doctorData {
  
  return $AuthenticationModelResponseCopyWith<$Res>(_self.doctorData, (value) {
    return _then(_self.copyWith(doctorData: value));
  });
}
}

/// @nodoc


class _LoadingWithSocialLogin implements AuthenticationState {
  const _LoadingWithSocialLogin();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoadingWithSocialLogin);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticationState.loadingWithSocialLogin()';
}


}




/// @nodoc


class _LoadedWithSocialLogin implements AuthenticationState {
  const _LoadedWithSocialLogin();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoadedWithSocialLogin);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthenticationState.loadedWithSocialLogin()';
}


}




/// @nodoc


class _Error implements AuthenticationState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of AuthenticationState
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
    return 'AuthenticationState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $AuthenticationStateCopyWith<$Res> {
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

/// Create a copy of AuthenticationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
