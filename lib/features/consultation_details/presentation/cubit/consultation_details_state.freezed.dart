// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'consultation_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConsultationDetailsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConsultationDetailsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConsultationDetailsState()';
}


}

/// @nodoc
class $ConsultationDetailsStateCopyWith<$Res>  {
$ConsultationDetailsStateCopyWith(ConsultationDetailsState _, $Res Function(ConsultationDetailsState) __);
}


/// Adds pattern-matching-related methods to [ConsultationDetailsState].
extension ConsultationDetailsStatePatterns on ConsultationDetailsState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( GetConsultationDetailsModelResponse consultDetails,  String newCommentValue,  bool isSendingConsultation,  bool isSendedConsultation,  String message,  bool isLocking,  bool isLocked)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.consultDetails,_that.newCommentValue,_that.isSendingConsultation,_that.isSendedConsultation,_that.message,_that.isLocking,_that.isLocked);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( GetConsultationDetailsModelResponse consultDetails,  String newCommentValue,  bool isSendingConsultation,  bool isSendedConsultation,  String message,  bool isLocking,  bool isLocked)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.consultDetails,_that.newCommentValue,_that.isSendingConsultation,_that.isSendedConsultation,_that.message,_that.isLocking,_that.isLocked);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( GetConsultationDetailsModelResponse consultDetails,  String newCommentValue,  bool isSendingConsultation,  bool isSendedConsultation,  String message,  bool isLocking,  bool isLocked)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.consultDetails,_that.newCommentValue,_that.isSendingConsultation,_that.isSendedConsultation,_that.message,_that.isLocking,_that.isLocked);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements ConsultationDetailsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConsultationDetailsState.initial()';
}


}




/// @nodoc


class _Loading implements ConsultationDetailsState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConsultationDetailsState.loading()';
}


}




/// @nodoc


class _Loaded implements ConsultationDetailsState {
  const _Loaded(this.consultDetails, this.newCommentValue, this.isSendingConsultation, this.isSendedConsultation, this.message, this.isLocking, this.isLocked);
  

 final  GetConsultationDetailsModelResponse consultDetails;
 final  String newCommentValue;
 final  bool isSendingConsultation;
 final  bool isSendedConsultation;
 final  String message;
 final  bool isLocking;
 final  bool isLocked;

/// Create a copy of ConsultationDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.consultDetails, consultDetails) || other.consultDetails == consultDetails)&&(identical(other.newCommentValue, newCommentValue) || other.newCommentValue == newCommentValue)&&(identical(other.isSendingConsultation, isSendingConsultation) || other.isSendingConsultation == isSendingConsultation)&&(identical(other.isSendedConsultation, isSendedConsultation) || other.isSendedConsultation == isSendedConsultation)&&(identical(other.message, message) || other.message == message)&&(identical(other.isLocking, isLocking) || other.isLocking == isLocking)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked));
}


@override
int get hashCode {
    return Object.hash(runtimeType,consultDetails,newCommentValue,isSendingConsultation,isSendedConsultation,message,isLocking,isLocked);
}

@override
String toString() {
    return 'ConsultationDetailsState.loaded(consultDetails: $consultDetails, newCommentValue: $newCommentValue, isSendingConsultation: $isSendingConsultation, isSendedConsultation: $isSendedConsultation, message: $message, isLocking: $isLocking, isLocked: $isLocked)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $ConsultationDetailsStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 GetConsultationDetailsModelResponse consultDetails, String newCommentValue, bool isSendingConsultation, bool isSendedConsultation, String message, bool isLocking, bool isLocked
});


$GetConsultationDetailsModelResponseCopyWith<$Res> get consultDetails;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of ConsultationDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? consultDetails = null,Object? newCommentValue = null,Object? isSendingConsultation = null,Object? isSendedConsultation = null,Object? message = null,Object? isLocking = null,Object? isLocked = null,}) {
  return _then(_Loaded(
null == consultDetails ? _self.consultDetails : consultDetails // ignore: cast_nullable_to_non_nullable
as GetConsultationDetailsModelResponse,null == newCommentValue ? _self.newCommentValue : newCommentValue // ignore: cast_nullable_to_non_nullable
as String,null == isSendingConsultation ? _self.isSendingConsultation : isSendingConsultation // ignore: cast_nullable_to_non_nullable
as bool,null == isSendedConsultation ? _self.isSendedConsultation : isSendedConsultation // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,null == isLocking ? _self.isLocking : isLocking // ignore: cast_nullable_to_non_nullable
as bool,null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ConsultationDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetConsultationDetailsModelResponseCopyWith<$Res> get consultDetails {
  
  return $GetConsultationDetailsModelResponseCopyWith<$Res>(_self.consultDetails, (value) {
    return _then(_self.copyWith(consultDetails: value));
  });
}
}

/// @nodoc


class _Error implements ConsultationDetailsState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of ConsultationDetailsState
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
    return 'ConsultationDetailsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $ConsultationDetailsStateCopyWith<$Res> {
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

/// Create a copy of ConsultationDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
