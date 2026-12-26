// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_consultation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SendConsultationState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SendConsultationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SendConsultationState()';
}


}

/// @nodoc
class $SendConsultationStateCopyWith<$Res>  {
$SendConsultationStateCopyWith(SendConsultationState _, $Res Function(SendConsultationState) __);
}


/// Adds pattern-matching-related methods to [SendConsultationState].
extension SendConsultationStatePatterns on SendConsultationState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( bool isSearching,  bool isSearched,  String message,  GetConsultationSearchModelResponse? response,  int counterChanges,  bool isSendingConsultation,  bool isSendedConsultation,  GetMembersForConsultationModelResponse? membersForConsultation,  bool isRemoveMemberFromConsultationLoading,  bool isRemoveMemberFromConsultationLoaded)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.isSearching,_that.isSearched,_that.message,_that.response,_that.counterChanges,_that.isSendingConsultation,_that.isSendedConsultation,_that.membersForConsultation,_that.isRemoveMemberFromConsultationLoading,_that.isRemoveMemberFromConsultationLoaded);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( bool isSearching,  bool isSearched,  String message,  GetConsultationSearchModelResponse? response,  int counterChanges,  bool isSendingConsultation,  bool isSendedConsultation,  GetMembersForConsultationModelResponse? membersForConsultation,  bool isRemoveMemberFromConsultationLoading,  bool isRemoveMemberFromConsultationLoaded)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.isSearching,_that.isSearched,_that.message,_that.response,_that.counterChanges,_that.isSendingConsultation,_that.isSendedConsultation,_that.membersForConsultation,_that.isRemoveMemberFromConsultationLoading,_that.isRemoveMemberFromConsultationLoaded);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( bool isSearching,  bool isSearched,  String message,  GetConsultationSearchModelResponse? response,  int counterChanges,  bool isSendingConsultation,  bool isSendedConsultation,  GetMembersForConsultationModelResponse? membersForConsultation,  bool isRemoveMemberFromConsultationLoading,  bool isRemoveMemberFromConsultationLoaded)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.isSearching,_that.isSearched,_that.message,_that.response,_that.counterChanges,_that.isSendingConsultation,_that.isSendedConsultation,_that.membersForConsultation,_that.isRemoveMemberFromConsultationLoading,_that.isRemoveMemberFromConsultationLoaded);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements SendConsultationState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SendConsultationState.initial()';
}


}




/// @nodoc


class _Loading implements SendConsultationState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SendConsultationState.loading()';
}


}




/// @nodoc


class _Loaded implements SendConsultationState {
  const _Loaded(this.isSearching, this.isSearched, this.message, this.response, this.counterChanges, this.isSendingConsultation, this.isSendedConsultation, this.membersForConsultation, this.isRemoveMemberFromConsultationLoading, this.isRemoveMemberFromConsultationLoaded);
  

 final  bool isSearching;
 final  bool isSearched;
 final  String message;
 final  GetConsultationSearchModelResponse? response;
 final  int counterChanges;
 final  bool isSendingConsultation;
 final  bool isSendedConsultation;
 final  GetMembersForConsultationModelResponse? membersForConsultation;
 final  bool isRemoveMemberFromConsultationLoading;
 final  bool isRemoveMemberFromConsultationLoaded;

/// Create a copy of SendConsultationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.isSearching, isSearching) || other.isSearching == isSearching)&&(identical(other.isSearched, isSearched) || other.isSearched == isSearched)&&(identical(other.message, message) || other.message == message)&&(identical(other.response, response) || other.response == response)&&(identical(other.counterChanges, counterChanges) || other.counterChanges == counterChanges)&&(identical(other.isSendingConsultation, isSendingConsultation) || other.isSendingConsultation == isSendingConsultation)&&(identical(other.isSendedConsultation, isSendedConsultation) || other.isSendedConsultation == isSendedConsultation)&&(identical(other.membersForConsultation, membersForConsultation) || other.membersForConsultation == membersForConsultation)&&(identical(other.isRemoveMemberFromConsultationLoading, isRemoveMemberFromConsultationLoading) || other.isRemoveMemberFromConsultationLoading == isRemoveMemberFromConsultationLoading)&&(identical(other.isRemoveMemberFromConsultationLoaded, isRemoveMemberFromConsultationLoaded) || other.isRemoveMemberFromConsultationLoaded == isRemoveMemberFromConsultationLoaded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,isSearching,isSearched,message,response,counterChanges,isSendingConsultation,isSendedConsultation,membersForConsultation,isRemoveMemberFromConsultationLoading,isRemoveMemberFromConsultationLoaded);
}

@override
String toString() {
    return 'SendConsultationState.loaded(isSearching: $isSearching, isSearched: $isSearched, message: $message, response: $response, counterChanges: $counterChanges, isSendingConsultation: $isSendingConsultation, isSendedConsultation: $isSendedConsultation, membersForConsultation: $membersForConsultation, isRemoveMemberFromConsultationLoading: $isRemoveMemberFromConsultationLoading, isRemoveMemberFromConsultationLoaded: $isRemoveMemberFromConsultationLoaded)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $SendConsultationStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 bool isSearching, bool isSearched, String message, GetConsultationSearchModelResponse? response, int counterChanges, bool isSendingConsultation, bool isSendedConsultation, GetMembersForConsultationModelResponse? membersForConsultation, bool isRemoveMemberFromConsultationLoading, bool isRemoveMemberFromConsultationLoaded
});


$GetConsultationSearchModelResponseCopyWith<$Res>? get response;$GetMembersForConsultationModelResponseCopyWith<$Res>? get membersForConsultation;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of SendConsultationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? isSearching = null,Object? isSearched = null,Object? message = null,Object? response = freezed,Object? counterChanges = null,Object? isSendingConsultation = null,Object? isSendedConsultation = null,Object? membersForConsultation = freezed,Object? isRemoveMemberFromConsultationLoading = null,Object? isRemoveMemberFromConsultationLoaded = null,}) {
  return _then(_Loaded(
null == isSearching ? _self.isSearching : isSearching // ignore: cast_nullable_to_non_nullable
as bool,null == isSearched ? _self.isSearched : isSearched // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,freezed == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as GetConsultationSearchModelResponse?,null == counterChanges ? _self.counterChanges : counterChanges // ignore: cast_nullable_to_non_nullable
as int,null == isSendingConsultation ? _self.isSendingConsultation : isSendingConsultation // ignore: cast_nullable_to_non_nullable
as bool,null == isSendedConsultation ? _self.isSendedConsultation : isSendedConsultation // ignore: cast_nullable_to_non_nullable
as bool,freezed == membersForConsultation ? _self.membersForConsultation : membersForConsultation // ignore: cast_nullable_to_non_nullable
as GetMembersForConsultationModelResponse?,null == isRemoveMemberFromConsultationLoading ? _self.isRemoveMemberFromConsultationLoading : isRemoveMemberFromConsultationLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isRemoveMemberFromConsultationLoaded ? _self.isRemoveMemberFromConsultationLoaded : isRemoveMemberFromConsultationLoaded // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SendConsultationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetConsultationSearchModelResponseCopyWith<$Res>? get response {
    if (_self.response == null) {
    return null;
  }

  return $GetConsultationSearchModelResponseCopyWith<$Res>(_self.response!, (value) {
    return _then(_self.copyWith(response: value));
  });
}/// Create a copy of SendConsultationState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetMembersForConsultationModelResponseCopyWith<$Res>? get membersForConsultation {
    if (_self.membersForConsultation == null) {
    return null;
  }

  return $GetMembersForConsultationModelResponseCopyWith<$Res>(_self.membersForConsultation!, (value) {
    return _then(_self.copyWith(membersForConsultation: value));
  });
}
}

/// @nodoc


class _Error implements SendConsultationState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of SendConsultationState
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
    return 'SendConsultationState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $SendConsultationStateCopyWith<$Res> {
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

/// Create a copy of SendConsultationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
