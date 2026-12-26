// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'consultation_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConsultationState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConsultationState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConsultationState()';
}


}

/// @nodoc
class $ConsultationStateCopyWith<$Res>  {
$ConsultationStateCopyWith(ConsultationState _, $Res Function(ConsultationState) __);
}


/// Adds pattern-matching-related methods to [ConsultationState].
extension ConsultationStatePatterns on ConsultationState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _MyConsultationsLoading value)?  myConsultationsLoading,TResult Function( _MyConsultationsLoaded value)?  myConsultationsLoaded,TResult Function( _ReceivedConsultationsLoading value)?  receivedConsultationsLoading,TResult Function( _ReceivedConsultationsLoaded value)?  receivedConsultationsLoaded,TResult Function( _Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _MyConsultationsLoading() when myConsultationsLoading != null:
return myConsultationsLoading(_that);case _MyConsultationsLoaded() when myConsultationsLoaded != null:
return myConsultationsLoaded(_that);case _ReceivedConsultationsLoading() when receivedConsultationsLoading != null:
return receivedConsultationsLoading(_that);case _ReceivedConsultationsLoaded() when receivedConsultationsLoaded != null:
return receivedConsultationsLoaded(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _MyConsultationsLoading value)  myConsultationsLoading,required TResult Function( _MyConsultationsLoaded value)  myConsultationsLoaded,required TResult Function( _ReceivedConsultationsLoading value)  receivedConsultationsLoading,required TResult Function( _ReceivedConsultationsLoaded value)  receivedConsultationsLoaded,required TResult Function( _Error value)  error,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _MyConsultationsLoading():
return myConsultationsLoading(_that);case _MyConsultationsLoaded():
return myConsultationsLoaded(_that);case _ReceivedConsultationsLoading():
return receivedConsultationsLoading(_that);case _ReceivedConsultationsLoaded():
return receivedConsultationsLoaded(_that);case _Error():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _MyConsultationsLoading value)?  myConsultationsLoading,TResult? Function( _MyConsultationsLoaded value)?  myConsultationsLoaded,TResult? Function( _ReceivedConsultationsLoading value)?  receivedConsultationsLoading,TResult? Function( _ReceivedConsultationsLoaded value)?  receivedConsultationsLoaded,TResult? Function( _Error value)?  error,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _MyConsultationsLoading() when myConsultationsLoading != null:
return myConsultationsLoading(_that);case _MyConsultationsLoaded() when myConsultationsLoaded != null:
return myConsultationsLoaded(_that);case _ReceivedConsultationsLoading() when receivedConsultationsLoading != null:
return receivedConsultationsLoading(_that);case _ReceivedConsultationsLoaded() when receivedConsultationsLoaded != null:
return receivedConsultationsLoaded(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  myConsultationsLoading,TResult Function( List<GetCurrentDoctorConsultationModelResponse> allCurrentDoctorConsultation)?  myConsultationsLoaded,TResult Function()?  receivedConsultationsLoading,TResult Function( List<GetCurrentDoctorConsultationModelResponse> allReceivedConsultation)?  receivedConsultationsLoaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _MyConsultationsLoading() when myConsultationsLoading != null:
return myConsultationsLoading();case _MyConsultationsLoaded() when myConsultationsLoaded != null:
return myConsultationsLoaded(_that.allCurrentDoctorConsultation);case _ReceivedConsultationsLoading() when receivedConsultationsLoading != null:
return receivedConsultationsLoading();case _ReceivedConsultationsLoaded() when receivedConsultationsLoaded != null:
return receivedConsultationsLoaded(_that.allReceivedConsultation);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  myConsultationsLoading,required TResult Function( List<GetCurrentDoctorConsultationModelResponse> allCurrentDoctorConsultation)  myConsultationsLoaded,required TResult Function()  receivedConsultationsLoading,required TResult Function( List<GetCurrentDoctorConsultationModelResponse> allReceivedConsultation)  receivedConsultationsLoaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _MyConsultationsLoading():
return myConsultationsLoading();case _MyConsultationsLoaded():
return myConsultationsLoaded(_that.allCurrentDoctorConsultation);case _ReceivedConsultationsLoading():
return receivedConsultationsLoading();case _ReceivedConsultationsLoaded():
return receivedConsultationsLoaded(_that.allReceivedConsultation);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  myConsultationsLoading,TResult? Function( List<GetCurrentDoctorConsultationModelResponse> allCurrentDoctorConsultation)?  myConsultationsLoaded,TResult? Function()?  receivedConsultationsLoading,TResult? Function( List<GetCurrentDoctorConsultationModelResponse> allReceivedConsultation)?  receivedConsultationsLoaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _MyConsultationsLoading() when myConsultationsLoading != null:
return myConsultationsLoading();case _MyConsultationsLoaded() when myConsultationsLoaded != null:
return myConsultationsLoaded(_that.allCurrentDoctorConsultation);case _ReceivedConsultationsLoading() when receivedConsultationsLoading != null:
return receivedConsultationsLoading();case _ReceivedConsultationsLoaded() when receivedConsultationsLoaded != null:
return receivedConsultationsLoaded(_that.allReceivedConsultation);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements ConsultationState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConsultationState.initial()';
}


}




/// @nodoc


class _MyConsultationsLoading implements ConsultationState {
  const _MyConsultationsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyConsultationsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConsultationState.myConsultationsLoading()';
}


}




/// @nodoc


class _MyConsultationsLoaded implements ConsultationState {
  const _MyConsultationsLoaded( List<GetCurrentDoctorConsultationModelResponse> allCurrentDoctorConsultation): _allCurrentDoctorConsultation = allCurrentDoctorConsultation;
  

 final  List<GetCurrentDoctorConsultationModelResponse> _allCurrentDoctorConsultation;
 List<GetCurrentDoctorConsultationModelResponse> get allCurrentDoctorConsultation {
  if (_allCurrentDoctorConsultation is EqualUnmodifiableListView) return _allCurrentDoctorConsultation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_allCurrentDoctorConsultation);
}


/// Create a copy of ConsultationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyConsultationsLoadedCopyWith<_MyConsultationsLoaded> get copyWith => __$MyConsultationsLoadedCopyWithImpl<_MyConsultationsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyConsultationsLoaded&&const DeepCollectionEquality().equals(other.allCurrentDoctorConsultation, _allCurrentDoctorConsultation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_allCurrentDoctorConsultation));
}

@override
String toString() {
    return 'ConsultationState.myConsultationsLoaded(allCurrentDoctorConsultation: $allCurrentDoctorConsultation)';
}


}

/// @nodoc
abstract mixin class _$MyConsultationsLoadedCopyWith<$Res> implements $ConsultationStateCopyWith<$Res> {
  factory _$MyConsultationsLoadedCopyWith(_MyConsultationsLoaded value, $Res Function(_MyConsultationsLoaded) _then) = __$MyConsultationsLoadedCopyWithImpl;
@useResult
$Res call({
 List<GetCurrentDoctorConsultationModelResponse> allCurrentDoctorConsultation
});




}
/// @nodoc
class __$MyConsultationsLoadedCopyWithImpl<$Res>
    implements _$MyConsultationsLoadedCopyWith<$Res> {
  __$MyConsultationsLoadedCopyWithImpl(this._self, this._then);

  final _MyConsultationsLoaded _self;
  final $Res Function(_MyConsultationsLoaded) _then;

/// Create a copy of ConsultationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? allCurrentDoctorConsultation = null,}) {
  return _then(_MyConsultationsLoaded(
null == allCurrentDoctorConsultation ? _self._allCurrentDoctorConsultation : allCurrentDoctorConsultation // ignore: cast_nullable_to_non_nullable
as List<GetCurrentDoctorConsultationModelResponse>,
  ));
}


}

/// @nodoc


class _ReceivedConsultationsLoading implements ConsultationState {
  const _ReceivedConsultationsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReceivedConsultationsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ConsultationState.receivedConsultationsLoading()';
}


}




/// @nodoc


class _ReceivedConsultationsLoaded implements ConsultationState {
  const _ReceivedConsultationsLoaded( List<GetCurrentDoctorConsultationModelResponse> allReceivedConsultation): _allReceivedConsultation = allReceivedConsultation;
  

 final  List<GetCurrentDoctorConsultationModelResponse> _allReceivedConsultation;
 List<GetCurrentDoctorConsultationModelResponse> get allReceivedConsultation {
  if (_allReceivedConsultation is EqualUnmodifiableListView) return _allReceivedConsultation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_allReceivedConsultation);
}


/// Create a copy of ConsultationState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReceivedConsultationsLoadedCopyWith<_ReceivedConsultationsLoaded> get copyWith => __$ReceivedConsultationsLoadedCopyWithImpl<_ReceivedConsultationsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReceivedConsultationsLoaded&&const DeepCollectionEquality().equals(other.allReceivedConsultation, _allReceivedConsultation));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_allReceivedConsultation));
}

@override
String toString() {
    return 'ConsultationState.receivedConsultationsLoaded(allReceivedConsultation: $allReceivedConsultation)';
}


}

/// @nodoc
abstract mixin class _$ReceivedConsultationsLoadedCopyWith<$Res> implements $ConsultationStateCopyWith<$Res> {
  factory _$ReceivedConsultationsLoadedCopyWith(_ReceivedConsultationsLoaded value, $Res Function(_ReceivedConsultationsLoaded) _then) = __$ReceivedConsultationsLoadedCopyWithImpl;
@useResult
$Res call({
 List<GetCurrentDoctorConsultationModelResponse> allReceivedConsultation
});




}
/// @nodoc
class __$ReceivedConsultationsLoadedCopyWithImpl<$Res>
    implements _$ReceivedConsultationsLoadedCopyWith<$Res> {
  __$ReceivedConsultationsLoadedCopyWithImpl(this._self, this._then);

  final _ReceivedConsultationsLoaded _self;
  final $Res Function(_ReceivedConsultationsLoaded) _then;

/// Create a copy of ConsultationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? allReceivedConsultation = null,}) {
  return _then(_ReceivedConsultationsLoaded(
null == allReceivedConsultation ? _self._allReceivedConsultation : allReceivedConsultation // ignore: cast_nullable_to_non_nullable
as List<GetCurrentDoctorConsultationModelResponse>,
  ));
}


}

/// @nodoc


class _Error implements ConsultationState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of ConsultationState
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
    return 'ConsultationState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $ConsultationStateCopyWith<$Res> {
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

/// Create a copy of ConsultationState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
