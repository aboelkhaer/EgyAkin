// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_room_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatRoomState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatRoomState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatRoomState()';
}


}

/// @nodoc
class $ChatRoomStateCopyWith<$Res>  {
$ChatRoomStateCopyWith(ChatRoomState _, $Res Function(ChatRoomState) __);
}


/// Adds pattern-matching-related methods to [ChatRoomState].
extension ChatRoomStatePatterns on ChatRoomState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<ChatMessageItem> messages,  int? conversationId,  bool hasMore,  bool isSending,  bool isLoadingMore,  bool peerIsTyping,  ChatComposerActivity peerActivity,  String? peerTypingName,  bool peerIsOnline,  ChatMessageItem? replyToMessage,  ChatMessageItem? editingMessage,  int rosterVersion)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.messages,_that.conversationId,_that.hasMore,_that.isSending,_that.isLoadingMore,_that.peerIsTyping,_that.peerActivity,_that.peerTypingName,_that.peerIsOnline,_that.replyToMessage,_that.editingMessage,_that.rosterVersion);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<ChatMessageItem> messages,  int? conversationId,  bool hasMore,  bool isSending,  bool isLoadingMore,  bool peerIsTyping,  ChatComposerActivity peerActivity,  String? peerTypingName,  bool peerIsOnline,  ChatMessageItem? replyToMessage,  ChatMessageItem? editingMessage,  int rosterVersion)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.messages,_that.conversationId,_that.hasMore,_that.isSending,_that.isLoadingMore,_that.peerIsTyping,_that.peerActivity,_that.peerTypingName,_that.peerIsOnline,_that.replyToMessage,_that.editingMessage,_that.rosterVersion);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<ChatMessageItem> messages,  int? conversationId,  bool hasMore,  bool isSending,  bool isLoadingMore,  bool peerIsTyping,  ChatComposerActivity peerActivity,  String? peerTypingName,  bool peerIsOnline,  ChatMessageItem? replyToMessage,  ChatMessageItem? editingMessage,  int rosterVersion)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.messages,_that.conversationId,_that.hasMore,_that.isSending,_that.isLoadingMore,_that.peerIsTyping,_that.peerActivity,_that.peerTypingName,_that.peerIsOnline,_that.replyToMessage,_that.editingMessage,_that.rosterVersion);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements ChatRoomState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatRoomState.initial()';
}


}




/// @nodoc


class _Loading implements ChatRoomState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ChatRoomState.loading()';
}


}




/// @nodoc


class _Loaded implements ChatRoomState {
  const _Loaded({required  List<ChatMessageItem> messages, this.conversationId, this.hasMore = false, this.isSending = false, this.isLoadingMore = false, this.peerIsTyping = false, this.peerActivity = ChatComposerActivity.none, this.peerTypingName, this.peerIsOnline = false, this.replyToMessage, this.editingMessage, this.rosterVersion = 0}): _messages = messages;
  

 final  List<ChatMessageItem> _messages;
 List<ChatMessageItem> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

 final  int? conversationId;
@JsonKey() final  bool hasMore;
@JsonKey() final  bool isSending;
@JsonKey() final  bool isLoadingMore;
@JsonKey() final  bool peerIsTyping;
@JsonKey() final  ChatComposerActivity peerActivity;
 final  String? peerTypingName;
/// Peer is currently in this conversation channel (Ably presence).
@JsonKey() final  bool peerIsOnline;
/// Message the user is replying to (shown as a banner above input).
 final  ChatMessageItem? replyToMessage;
/// Message currently being edited (WhatsApp-style banner above input).
 final  ChatMessageItem? editingMessage;
/// Bumps when group roster changes so the header subtitle rebuilds.
@JsonKey() final  int rosterVersion;

/// Create a copy of ChatRoomState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&const DeepCollectionEquality().equals(other.messages, _messages)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.peerIsTyping, peerIsTyping) || other.peerIsTyping == peerIsTyping)&&(identical(other.peerActivity, peerActivity) || other.peerActivity == peerActivity)&&(identical(other.peerTypingName, peerTypingName) || other.peerTypingName == peerTypingName)&&(identical(other.peerIsOnline, peerIsOnline) || other.peerIsOnline == peerIsOnline)&&(identical(other.replyToMessage, replyToMessage) || other.replyToMessage == replyToMessage)&&(identical(other.editingMessage, editingMessage) || other.editingMessage == editingMessage)&&(identical(other.rosterVersion, rosterVersion) || other.rosterVersion == rosterVersion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_messages),conversationId,hasMore,isSending,isLoadingMore,peerIsTyping,peerActivity,peerTypingName,peerIsOnline,replyToMessage,editingMessage,rosterVersion);
}

@override
String toString() {
    return 'ChatRoomState.loaded(messages: $messages, conversationId: $conversationId, hasMore: $hasMore, isSending: $isSending, isLoadingMore: $isLoadingMore, peerIsTyping: $peerIsTyping, peerActivity: $peerActivity, peerTypingName: $peerTypingName, peerIsOnline: $peerIsOnline, replyToMessage: $replyToMessage, editingMessage: $editingMessage, rosterVersion: $rosterVersion)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $ChatRoomStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 List<ChatMessageItem> messages, int? conversationId, bool hasMore, bool isSending, bool isLoadingMore, bool peerIsTyping, ChatComposerActivity peerActivity, String? peerTypingName, bool peerIsOnline, ChatMessageItem? replyToMessage, ChatMessageItem? editingMessage, int rosterVersion
});




}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of ChatRoomState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? messages = null,Object? conversationId = freezed,Object? hasMore = null,Object? isSending = null,Object? isLoadingMore = null,Object? peerIsTyping = null,Object? peerActivity = null,Object? peerTypingName = freezed,Object? peerIsOnline = null,Object? replyToMessage = freezed,Object? editingMessage = freezed,Object? rosterVersion = null,}) {
  return _then(_Loaded(
messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageItem>,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as int?,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,peerIsTyping: null == peerIsTyping ? _self.peerIsTyping : peerIsTyping // ignore: cast_nullable_to_non_nullable
as bool,peerActivity: null == peerActivity ? _self.peerActivity : peerActivity // ignore: cast_nullable_to_non_nullable
as ChatComposerActivity,peerTypingName: freezed == peerTypingName ? _self.peerTypingName : peerTypingName // ignore: cast_nullable_to_non_nullable
as String?,peerIsOnline: null == peerIsOnline ? _self.peerIsOnline : peerIsOnline // ignore: cast_nullable_to_non_nullable
as bool,replyToMessage: freezed == replyToMessage ? _self.replyToMessage : replyToMessage // ignore: cast_nullable_to_non_nullable
as ChatMessageItem?,editingMessage: freezed == editingMessage ? _self.editingMessage : editingMessage // ignore: cast_nullable_to_non_nullable
as ChatMessageItem?,rosterVersion: null == rosterVersion ? _self.rosterVersion : rosterVersion // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Error implements ChatRoomState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of ChatRoomState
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
    return 'ChatRoomState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $ChatRoomStateCopyWith<$Res> {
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

/// Create a copy of ChatRoomState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
