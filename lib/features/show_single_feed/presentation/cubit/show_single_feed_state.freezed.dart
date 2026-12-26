// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'show_single_feed_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ShowSingleFeedState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShowSingleFeedState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShowSingleFeedState()';
}


}

/// @nodoc
class $ShowSingleFeedStateCopyWith<$Res>  {
$ShowSingleFeedStateCopyWith(ShowSingleFeedState _, $Res Function(ShowSingleFeedState) __);
}


/// Adds pattern-matching-related methods to [ShowSingleFeedState].
extension ShowSingleFeedStatePatterns on ShowSingleFeedState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( GetCommentsInCommunityModelResponse commentsResponse,  int changeCounter,  PostCommunityModel feed,  bool isSendCommentLoading,  bool isSendCommentLoaded,  String message,  String? highlightedCommentId,  bool isDeleteCommentLoading,  bool isDeleteCommentLoaded,  bool isSendReplyLoading,  bool isSendReplyLoaded,  bool isSeeMore)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.commentsResponse,_that.changeCounter,_that.feed,_that.isSendCommentLoading,_that.isSendCommentLoaded,_that.message,_that.highlightedCommentId,_that.isDeleteCommentLoading,_that.isDeleteCommentLoaded,_that.isSendReplyLoading,_that.isSendReplyLoaded,_that.isSeeMore);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( GetCommentsInCommunityModelResponse commentsResponse,  int changeCounter,  PostCommunityModel feed,  bool isSendCommentLoading,  bool isSendCommentLoaded,  String message,  String? highlightedCommentId,  bool isDeleteCommentLoading,  bool isDeleteCommentLoaded,  bool isSendReplyLoading,  bool isSendReplyLoaded,  bool isSeeMore)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.commentsResponse,_that.changeCounter,_that.feed,_that.isSendCommentLoading,_that.isSendCommentLoaded,_that.message,_that.highlightedCommentId,_that.isDeleteCommentLoading,_that.isDeleteCommentLoaded,_that.isSendReplyLoading,_that.isSendReplyLoaded,_that.isSeeMore);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( GetCommentsInCommunityModelResponse commentsResponse,  int changeCounter,  PostCommunityModel feed,  bool isSendCommentLoading,  bool isSendCommentLoaded,  String message,  String? highlightedCommentId,  bool isDeleteCommentLoading,  bool isDeleteCommentLoaded,  bool isSendReplyLoading,  bool isSendReplyLoaded,  bool isSeeMore)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.commentsResponse,_that.changeCounter,_that.feed,_that.isSendCommentLoading,_that.isSendCommentLoaded,_that.message,_that.highlightedCommentId,_that.isDeleteCommentLoading,_that.isDeleteCommentLoaded,_that.isSendReplyLoading,_that.isSendReplyLoaded,_that.isSeeMore);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements ShowSingleFeedState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShowSingleFeedState.initial()';
}


}




/// @nodoc


class _Loading implements ShowSingleFeedState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShowSingleFeedState.loading()';
}


}




/// @nodoc


class _Loaded implements ShowSingleFeedState {
  const _Loaded(this.commentsResponse, this.changeCounter, this.feed, this.isSendCommentLoading, this.isSendCommentLoaded, this.message, this.highlightedCommentId, this.isDeleteCommentLoading, this.isDeleteCommentLoaded, this.isSendReplyLoading, this.isSendReplyLoaded, this.isSeeMore);
  

 final  GetCommentsInCommunityModelResponse commentsResponse;
 final  int changeCounter;
 final  PostCommunityModel feed;
 final  bool isSendCommentLoading;
 final  bool isSendCommentLoaded;
 final  String message;
 final  String? highlightedCommentId;
 final  bool isDeleteCommentLoading;
 final  bool isDeleteCommentLoaded;
 final  bool isSendReplyLoading;
 final  bool isSendReplyLoaded;
 final  bool isSeeMore;

/// Create a copy of ShowSingleFeedState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.commentsResponse, commentsResponse) || other.commentsResponse == commentsResponse)&&(identical(other.changeCounter, changeCounter) || other.changeCounter == changeCounter)&&(identical(other.feed, feed) || other.feed == feed)&&(identical(other.isSendCommentLoading, isSendCommentLoading) || other.isSendCommentLoading == isSendCommentLoading)&&(identical(other.isSendCommentLoaded, isSendCommentLoaded) || other.isSendCommentLoaded == isSendCommentLoaded)&&(identical(other.message, message) || other.message == message)&&(identical(other.highlightedCommentId, highlightedCommentId) || other.highlightedCommentId == highlightedCommentId)&&(identical(other.isDeleteCommentLoading, isDeleteCommentLoading) || other.isDeleteCommentLoading == isDeleteCommentLoading)&&(identical(other.isDeleteCommentLoaded, isDeleteCommentLoaded) || other.isDeleteCommentLoaded == isDeleteCommentLoaded)&&(identical(other.isSendReplyLoading, isSendReplyLoading) || other.isSendReplyLoading == isSendReplyLoading)&&(identical(other.isSendReplyLoaded, isSendReplyLoaded) || other.isSendReplyLoaded == isSendReplyLoaded)&&(identical(other.isSeeMore, isSeeMore) || other.isSeeMore == isSeeMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,commentsResponse,changeCounter,feed,isSendCommentLoading,isSendCommentLoaded,message,highlightedCommentId,isDeleteCommentLoading,isDeleteCommentLoaded,isSendReplyLoading,isSendReplyLoaded,isSeeMore);
}

@override
String toString() {
    return 'ShowSingleFeedState.loaded(commentsResponse: $commentsResponse, changeCounter: $changeCounter, feed: $feed, isSendCommentLoading: $isSendCommentLoading, isSendCommentLoaded: $isSendCommentLoaded, message: $message, highlightedCommentId: $highlightedCommentId, isDeleteCommentLoading: $isDeleteCommentLoading, isDeleteCommentLoaded: $isDeleteCommentLoaded, isSendReplyLoading: $isSendReplyLoading, isSendReplyLoaded: $isSendReplyLoaded, isSeeMore: $isSeeMore)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $ShowSingleFeedStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 GetCommentsInCommunityModelResponse commentsResponse, int changeCounter, PostCommunityModel feed, bool isSendCommentLoading, bool isSendCommentLoaded, String message, String? highlightedCommentId, bool isDeleteCommentLoading, bool isDeleteCommentLoaded, bool isSendReplyLoading, bool isSendReplyLoaded, bool isSeeMore
});


$GetCommentsInCommunityModelResponseCopyWith<$Res> get commentsResponse;$PostCommunityModelCopyWith<$Res> get feed;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of ShowSingleFeedState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? commentsResponse = null,Object? changeCounter = null,Object? feed = null,Object? isSendCommentLoading = null,Object? isSendCommentLoaded = null,Object? message = null,Object? highlightedCommentId = freezed,Object? isDeleteCommentLoading = null,Object? isDeleteCommentLoaded = null,Object? isSendReplyLoading = null,Object? isSendReplyLoaded = null,Object? isSeeMore = null,}) {
  return _then(_Loaded(
null == commentsResponse ? _self.commentsResponse : commentsResponse // ignore: cast_nullable_to_non_nullable
as GetCommentsInCommunityModelResponse,null == changeCounter ? _self.changeCounter : changeCounter // ignore: cast_nullable_to_non_nullable
as int,null == feed ? _self.feed : feed // ignore: cast_nullable_to_non_nullable
as PostCommunityModel,null == isSendCommentLoading ? _self.isSendCommentLoading : isSendCommentLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isSendCommentLoaded ? _self.isSendCommentLoaded : isSendCommentLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,freezed == highlightedCommentId ? _self.highlightedCommentId : highlightedCommentId // ignore: cast_nullable_to_non_nullable
as String?,null == isDeleteCommentLoading ? _self.isDeleteCommentLoading : isDeleteCommentLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isDeleteCommentLoaded ? _self.isDeleteCommentLoaded : isDeleteCommentLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == isSendReplyLoading ? _self.isSendReplyLoading : isSendReplyLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isSendReplyLoaded ? _self.isSendReplyLoaded : isSendReplyLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == isSeeMore ? _self.isSeeMore : isSeeMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShowSingleFeedState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetCommentsInCommunityModelResponseCopyWith<$Res> get commentsResponse {
  
  return $GetCommentsInCommunityModelResponseCopyWith<$Res>(_self.commentsResponse, (value) {
    return _then(_self.copyWith(commentsResponse: value));
  });
}/// Create a copy of ShowSingleFeedState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PostCommunityModelCopyWith<$Res> get feed {
  
  return $PostCommunityModelCopyWith<$Res>(_self.feed, (value) {
    return _then(_self.copyWith(feed: value));
  });
}
}

/// @nodoc


class _Error implements ShowSingleFeedState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of ShowSingleFeedState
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
    return 'ShowSingleFeedState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $ShowSingleFeedStateCopyWith<$Res> {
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

/// Create a copy of ShowSingleFeedState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
