// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_group_in_community_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CreateGroupInCommunityState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateGroupInCommunityState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CreateGroupInCommunityState()';
}


}

/// @nodoc
class $CreateGroupInCommunityStateCopyWith<$Res>  {
$CreateGroupInCommunityStateCopyWith(CreateGroupInCommunityState _, $Res Function(CreateGroupInCommunityState) __);
}


/// Adds pattern-matching-related methods to [CreateGroupInCommunityState].
extension CreateGroupInCommunityStatePatterns on CreateGroupInCommunityState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( String snackBarMessage,  String dialogMessage,  bool isPickGroupHeaderLoading,  bool isPickGroupImageLoading,  int counterChanges,  bool isCreateGroupLoading,  bool isCreateGroupLoaded)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.snackBarMessage,_that.dialogMessage,_that.isPickGroupHeaderLoading,_that.isPickGroupImageLoading,_that.counterChanges,_that.isCreateGroupLoading,_that.isCreateGroupLoaded);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( String snackBarMessage,  String dialogMessage,  bool isPickGroupHeaderLoading,  bool isPickGroupImageLoading,  int counterChanges,  bool isCreateGroupLoading,  bool isCreateGroupLoaded)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.snackBarMessage,_that.dialogMessage,_that.isPickGroupHeaderLoading,_that.isPickGroupImageLoading,_that.counterChanges,_that.isCreateGroupLoading,_that.isCreateGroupLoaded);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( String snackBarMessage,  String dialogMessage,  bool isPickGroupHeaderLoading,  bool isPickGroupImageLoading,  int counterChanges,  bool isCreateGroupLoading,  bool isCreateGroupLoaded)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.snackBarMessage,_that.dialogMessage,_that.isPickGroupHeaderLoading,_that.isPickGroupImageLoading,_that.counterChanges,_that.isCreateGroupLoading,_that.isCreateGroupLoaded);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements CreateGroupInCommunityState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CreateGroupInCommunityState.initial()';
}


}




/// @nodoc


class _Loading implements CreateGroupInCommunityState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CreateGroupInCommunityState.loading()';
}


}




/// @nodoc


class _Loaded implements CreateGroupInCommunityState {
  const _Loaded(this.snackBarMessage, this.dialogMessage, this.isPickGroupHeaderLoading, this.isPickGroupImageLoading, this.counterChanges, this.isCreateGroupLoading, this.isCreateGroupLoaded);
  

 final  String snackBarMessage;
 final  String dialogMessage;
 final  bool isPickGroupHeaderLoading;
 final  bool isPickGroupImageLoading;
 final  int counterChanges;
 final  bool isCreateGroupLoading;
 final  bool isCreateGroupLoaded;

/// Create a copy of CreateGroupInCommunityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.snackBarMessage, snackBarMessage) || other.snackBarMessage == snackBarMessage)&&(identical(other.dialogMessage, dialogMessage) || other.dialogMessage == dialogMessage)&&(identical(other.isPickGroupHeaderLoading, isPickGroupHeaderLoading) || other.isPickGroupHeaderLoading == isPickGroupHeaderLoading)&&(identical(other.isPickGroupImageLoading, isPickGroupImageLoading) || other.isPickGroupImageLoading == isPickGroupImageLoading)&&(identical(other.counterChanges, counterChanges) || other.counterChanges == counterChanges)&&(identical(other.isCreateGroupLoading, isCreateGroupLoading) || other.isCreateGroupLoading == isCreateGroupLoading)&&(identical(other.isCreateGroupLoaded, isCreateGroupLoaded) || other.isCreateGroupLoaded == isCreateGroupLoaded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,snackBarMessage,dialogMessage,isPickGroupHeaderLoading,isPickGroupImageLoading,counterChanges,isCreateGroupLoading,isCreateGroupLoaded);
}

@override
String toString() {
    return 'CreateGroupInCommunityState.loaded(snackBarMessage: $snackBarMessage, dialogMessage: $dialogMessage, isPickGroupHeaderLoading: $isPickGroupHeaderLoading, isPickGroupImageLoading: $isPickGroupImageLoading, counterChanges: $counterChanges, isCreateGroupLoading: $isCreateGroupLoading, isCreateGroupLoaded: $isCreateGroupLoaded)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $CreateGroupInCommunityStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 String snackBarMessage, String dialogMessage, bool isPickGroupHeaderLoading, bool isPickGroupImageLoading, int counterChanges, bool isCreateGroupLoading, bool isCreateGroupLoaded
});




}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of CreateGroupInCommunityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? snackBarMessage = null,Object? dialogMessage = null,Object? isPickGroupHeaderLoading = null,Object? isPickGroupImageLoading = null,Object? counterChanges = null,Object? isCreateGroupLoading = null,Object? isCreateGroupLoaded = null,}) {
  return _then(_Loaded(
null == snackBarMessage ? _self.snackBarMessage : snackBarMessage // ignore: cast_nullable_to_non_nullable
as String,null == dialogMessage ? _self.dialogMessage : dialogMessage // ignore: cast_nullable_to_non_nullable
as String,null == isPickGroupHeaderLoading ? _self.isPickGroupHeaderLoading : isPickGroupHeaderLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isPickGroupImageLoading ? _self.isPickGroupImageLoading : isPickGroupImageLoading // ignore: cast_nullable_to_non_nullable
as bool,null == counterChanges ? _self.counterChanges : counterChanges // ignore: cast_nullable_to_non_nullable
as int,null == isCreateGroupLoading ? _self.isCreateGroupLoading : isCreateGroupLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isCreateGroupLoaded ? _self.isCreateGroupLoaded : isCreateGroupLoaded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _Error implements CreateGroupInCommunityState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of CreateGroupInCommunityState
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
    return 'CreateGroupInCommunityState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $CreateGroupInCommunityStateCopyWith<$Res> {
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

/// Create a copy of CreateGroupInCommunityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
