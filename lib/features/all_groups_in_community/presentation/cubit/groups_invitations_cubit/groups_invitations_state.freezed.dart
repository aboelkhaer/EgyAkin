// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'groups_invitations_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GroupsInvitationsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupsInvitationsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupsInvitationsState()';
}


}

/// @nodoc
class $GroupsInvitationsStateCopyWith<$Res>  {
$GroupsInvitationsStateCopyWith(GroupsInvitationsState _, $Res Function(GroupsInvitationsState) __);
}


/// Adds pattern-matching-related methods to [GroupsInvitationsState].
extension GroupsInvitationsStatePatterns on GroupsInvitationsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _Loading value)?  loading,TResult Function( _Loaded value)?  loaded,TResult Function( _Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _Loaded() when loaded != null:
return loaded(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _Loading value)  loading,required TResult Function( _Loaded value)  loaded,required TResult Function( _Error value)  error,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _Loading():
return loading(_that);case _Loaded():
return loaded(_that);case _Error():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _Loading value)?  loading,TResult? Function( _Loaded value)?  loaded,TResult? Function( _Error value)?  error,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case _Loaded() when loaded != null:
return loaded(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( GetDoctorInvitationForGroupsModelResponse response,  String snackBarMessage,  String dialogMessage,  bool isSeeMore,  bool isAcceptLoading,  bool isDeclineLoading)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.response,_that.snackBarMessage,_that.dialogMessage,_that.isSeeMore,_that.isAcceptLoading,_that.isDeclineLoading);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( GetDoctorInvitationForGroupsModelResponse response,  String snackBarMessage,  String dialogMessage,  bool isSeeMore,  bool isAcceptLoading,  bool isDeclineLoading)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.response,_that.snackBarMessage,_that.dialogMessage,_that.isSeeMore,_that.isAcceptLoading,_that.isDeclineLoading);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( GetDoctorInvitationForGroupsModelResponse response,  String snackBarMessage,  String dialogMessage,  bool isSeeMore,  bool isAcceptLoading,  bool isDeclineLoading)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.response,_that.snackBarMessage,_that.dialogMessage,_that.isSeeMore,_that.isAcceptLoading,_that.isDeclineLoading);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements GroupsInvitationsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupsInvitationsState.initial()';
}


}




/// @nodoc


class _Loading implements GroupsInvitationsState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'GroupsInvitationsState.loading()';
}


}




/// @nodoc


class _Loaded implements GroupsInvitationsState {
  const _Loaded(this.response, this.snackBarMessage, this.dialogMessage, this.isSeeMore, this.isAcceptLoading, this.isDeclineLoading);
  

 final  GetDoctorInvitationForGroupsModelResponse response;
 final  String snackBarMessage;
 final  String dialogMessage;
 final  bool isSeeMore;
 final  bool isAcceptLoading;
 final  bool isDeclineLoading;

/// Create a copy of GroupsInvitationsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.response, response) || other.response == response)&&(identical(other.snackBarMessage, snackBarMessage) || other.snackBarMessage == snackBarMessage)&&(identical(other.dialogMessage, dialogMessage) || other.dialogMessage == dialogMessage)&&(identical(other.isSeeMore, isSeeMore) || other.isSeeMore == isSeeMore)&&(identical(other.isAcceptLoading, isAcceptLoading) || other.isAcceptLoading == isAcceptLoading)&&(identical(other.isDeclineLoading, isDeclineLoading) || other.isDeclineLoading == isDeclineLoading));
}


@override
int get hashCode {
    return Object.hash(runtimeType,response,snackBarMessage,dialogMessage,isSeeMore,isAcceptLoading,isDeclineLoading);
}

@override
String toString() {
    return 'GroupsInvitationsState.loaded(response: $response, snackBarMessage: $snackBarMessage, dialogMessage: $dialogMessage, isSeeMore: $isSeeMore, isAcceptLoading: $isAcceptLoading, isDeclineLoading: $isDeclineLoading)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $GroupsInvitationsStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 GetDoctorInvitationForGroupsModelResponse response, String snackBarMessage, String dialogMessage, bool isSeeMore, bool isAcceptLoading, bool isDeclineLoading
});


$GetDoctorInvitationForGroupsModelResponseCopyWith<$Res> get response;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of GroupsInvitationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? response = null,Object? snackBarMessage = null,Object? dialogMessage = null,Object? isSeeMore = null,Object? isAcceptLoading = null,Object? isDeclineLoading = null,}) {
  return _then(_Loaded(
null == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as GetDoctorInvitationForGroupsModelResponse,null == snackBarMessage ? _self.snackBarMessage : snackBarMessage // ignore: cast_nullable_to_non_nullable
as String,null == dialogMessage ? _self.dialogMessage : dialogMessage // ignore: cast_nullable_to_non_nullable
as String,null == isSeeMore ? _self.isSeeMore : isSeeMore // ignore: cast_nullable_to_non_nullable
as bool,null == isAcceptLoading ? _self.isAcceptLoading : isAcceptLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isDeclineLoading ? _self.isDeclineLoading : isDeclineLoading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of GroupsInvitationsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetDoctorInvitationForGroupsModelResponseCopyWith<$Res> get response {
  
  return $GetDoctorInvitationForGroupsModelResponseCopyWith<$Res>(_self.response, (value) {
    return _then(_self.copyWith(response: value));
  });
}
}

/// @nodoc


class _Error implements GroupsInvitationsState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of GroupsInvitationsState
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
    return 'GroupsInvitationsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $GroupsInvitationsStateCopyWith<$Res> {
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

/// Create a copy of GroupsInvitationsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
