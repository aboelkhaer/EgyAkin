// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_post_in_community_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CreatePostInCommunityState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatePostInCommunityState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CreatePostInCommunityState()';
}


}

/// @nodoc
class $CreatePostInCommunityStateCopyWith<$Res>  {
$CreatePostInCommunityStateCopyWith(CreatePostInCommunityState _, $Res Function(CreatePostInCommunityState) __);
}


/// Adds pattern-matching-related methods to [CreatePostInCommunityState].
extension CreatePostInCommunityStatePatterns on CreatePostInCommunityState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( int tabIndex)?  loading,TResult Function( int postLength,  int changeCounter,  bool isImagePick,  bool isUploadPostLoading,  bool isUploadPostLoaded,  String message)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading(_that.tabIndex);case _Loaded() when loaded != null:
return loaded(_that.postLength,_that.changeCounter,_that.isImagePick,_that.isUploadPostLoading,_that.isUploadPostLoaded,_that.message);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( int tabIndex)  loading,required TResult Function( int postLength,  int changeCounter,  bool isImagePick,  bool isUploadPostLoading,  bool isUploadPostLoaded,  String message)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading(_that.tabIndex);case _Loaded():
return loaded(_that.postLength,_that.changeCounter,_that.isImagePick,_that.isUploadPostLoading,_that.isUploadPostLoaded,_that.message);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( int tabIndex)?  loading,TResult? Function( int postLength,  int changeCounter,  bool isImagePick,  bool isUploadPostLoading,  bool isUploadPostLoaded,  String message)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading(_that.tabIndex);case _Loaded() when loaded != null:
return loaded(_that.postLength,_that.changeCounter,_that.isImagePick,_that.isUploadPostLoading,_that.isUploadPostLoaded,_that.message);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements CreatePostInCommunityState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CreatePostInCommunityState.initial()';
}


}




/// @nodoc


class _Loading implements CreatePostInCommunityState {
  const _Loading(this.tabIndex);
  

 final  int tabIndex;

/// Create a copy of CreatePostInCommunityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadingCopyWith<_Loading> get copyWith => __$LoadingCopyWithImpl<_Loading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading&&(identical(other.tabIndex, tabIndex) || other.tabIndex == tabIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tabIndex);
}

@override
String toString() {
    return 'CreatePostInCommunityState.loading(tabIndex: $tabIndex)';
}


}

/// @nodoc
abstract mixin class _$LoadingCopyWith<$Res> implements $CreatePostInCommunityStateCopyWith<$Res> {
  factory _$LoadingCopyWith(_Loading value, $Res Function(_Loading) _then) = __$LoadingCopyWithImpl;
@useResult
$Res call({
 int tabIndex
});




}
/// @nodoc
class __$LoadingCopyWithImpl<$Res>
    implements _$LoadingCopyWith<$Res> {
  __$LoadingCopyWithImpl(this._self, this._then);

  final _Loading _self;
  final $Res Function(_Loading) _then;

/// Create a copy of CreatePostInCommunityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tabIndex = null,}) {
  return _then(_Loading(
null == tabIndex ? _self.tabIndex : tabIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Loaded implements CreatePostInCommunityState {
  const _Loaded(this.postLength, this.changeCounter, this.isImagePick, this.isUploadPostLoading, this.isUploadPostLoaded, this.message);
  

 final  int postLength;
 final  int changeCounter;
 final  bool isImagePick;
 final  bool isUploadPostLoading;
 final  bool isUploadPostLoaded;
 final  String message;

/// Create a copy of CreatePostInCommunityState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.postLength, postLength) || other.postLength == postLength)&&(identical(other.changeCounter, changeCounter) || other.changeCounter == changeCounter)&&(identical(other.isImagePick, isImagePick) || other.isImagePick == isImagePick)&&(identical(other.isUploadPostLoading, isUploadPostLoading) || other.isUploadPostLoading == isUploadPostLoading)&&(identical(other.isUploadPostLoaded, isUploadPostLoaded) || other.isUploadPostLoaded == isUploadPostLoaded)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,postLength,changeCounter,isImagePick,isUploadPostLoading,isUploadPostLoaded,message);
}

@override
String toString() {
    return 'CreatePostInCommunityState.loaded(postLength: $postLength, changeCounter: $changeCounter, isImagePick: $isImagePick, isUploadPostLoading: $isUploadPostLoading, isUploadPostLoaded: $isUploadPostLoaded, message: $message)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $CreatePostInCommunityStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 int postLength, int changeCounter, bool isImagePick, bool isUploadPostLoading, bool isUploadPostLoaded, String message
});




}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of CreatePostInCommunityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? postLength = null,Object? changeCounter = null,Object? isImagePick = null,Object? isUploadPostLoading = null,Object? isUploadPostLoaded = null,Object? message = null,}) {
  return _then(_Loaded(
null == postLength ? _self.postLength : postLength // ignore: cast_nullable_to_non_nullable
as int,null == changeCounter ? _self.changeCounter : changeCounter // ignore: cast_nullable_to_non_nullable
as int,null == isImagePick ? _self.isImagePick : isImagePick // ignore: cast_nullable_to_non_nullable
as bool,null == isUploadPostLoading ? _self.isUploadPostLoading : isUploadPostLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isUploadPostLoaded ? _self.isUploadPostLoaded : isUploadPostLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class _Error implements CreatePostInCommunityState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of CreatePostInCommunityState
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
    return 'CreatePostInCommunityState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $CreatePostInCommunityStateCopyWith<$Res> {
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

/// Create a copy of CreatePostInCommunityState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
