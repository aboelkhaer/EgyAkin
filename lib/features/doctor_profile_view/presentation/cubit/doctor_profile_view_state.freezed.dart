// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'doctor_profile_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DoctorProfileViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorProfileViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DoctorProfileViewState()';
}


}

/// @nodoc
class $DoctorProfileViewStateCopyWith<$Res>  {
$DoctorProfileViewStateCopyWith(DoctorProfileViewState _, $Res Function(DoctorProfileViewState) __);
}


/// Adds pattern-matching-related methods to [DoctorProfileViewState].
extension DoctorProfileViewStatePatterns on DoctorProfileViewState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( DoctorModel currentDoctorModel,  bool isProfileHasChanged,  String message,  bool isUpdateing,  bool isSubmit,  bool isMedicalStatistics)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.currentDoctorModel,_that.isProfileHasChanged,_that.message,_that.isUpdateing,_that.isSubmit,_that.isMedicalStatistics);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( DoctorModel currentDoctorModel,  bool isProfileHasChanged,  String message,  bool isUpdateing,  bool isSubmit,  bool isMedicalStatistics)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.currentDoctorModel,_that.isProfileHasChanged,_that.message,_that.isUpdateing,_that.isSubmit,_that.isMedicalStatistics);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( DoctorModel currentDoctorModel,  bool isProfileHasChanged,  String message,  bool isUpdateing,  bool isSubmit,  bool isMedicalStatistics)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.currentDoctorModel,_that.isProfileHasChanged,_that.message,_that.isUpdateing,_that.isSubmit,_that.isMedicalStatistics);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements DoctorProfileViewState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DoctorProfileViewState.initial()';
}


}




/// @nodoc


class _Loading implements DoctorProfileViewState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DoctorProfileViewState.loading()';
}


}




/// @nodoc


class _Loaded implements DoctorProfileViewState {
  const _Loaded(this.currentDoctorModel, this.isProfileHasChanged, this.message, this.isUpdateing, this.isSubmit, this.isMedicalStatistics);
  

 final  DoctorModel currentDoctorModel;
 final  bool isProfileHasChanged;
 final  String message;
 final  bool isUpdateing;
 final  bool isSubmit;
 final  bool isMedicalStatistics;

/// Create a copy of DoctorProfileViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.currentDoctorModel, currentDoctorModel) || other.currentDoctorModel == currentDoctorModel)&&(identical(other.isProfileHasChanged, isProfileHasChanged) || other.isProfileHasChanged == isProfileHasChanged)&&(identical(other.message, message) || other.message == message)&&(identical(other.isUpdateing, isUpdateing) || other.isUpdateing == isUpdateing)&&(identical(other.isSubmit, isSubmit) || other.isSubmit == isSubmit)&&(identical(other.isMedicalStatistics, isMedicalStatistics) || other.isMedicalStatistics == isMedicalStatistics));
}


@override
int get hashCode {
    return Object.hash(runtimeType,currentDoctorModel,isProfileHasChanged,message,isUpdateing,isSubmit,isMedicalStatistics);
}

@override
String toString() {
    return 'DoctorProfileViewState.loaded(currentDoctorModel: $currentDoctorModel, isProfileHasChanged: $isProfileHasChanged, message: $message, isUpdateing: $isUpdateing, isSubmit: $isSubmit, isMedicalStatistics: $isMedicalStatistics)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $DoctorProfileViewStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 DoctorModel currentDoctorModel, bool isProfileHasChanged, String message, bool isUpdateing, bool isSubmit, bool isMedicalStatistics
});


$DoctorModelCopyWith<$Res> get currentDoctorModel;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of DoctorProfileViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? currentDoctorModel = null,Object? isProfileHasChanged = null,Object? message = null,Object? isUpdateing = null,Object? isSubmit = null,Object? isMedicalStatistics = null,}) {
  return _then(_Loaded(
null == currentDoctorModel ? _self.currentDoctorModel : currentDoctorModel // ignore: cast_nullable_to_non_nullable
as DoctorModel,null == isProfileHasChanged ? _self.isProfileHasChanged : isProfileHasChanged // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,null == isUpdateing ? _self.isUpdateing : isUpdateing // ignore: cast_nullable_to_non_nullable
as bool,null == isSubmit ? _self.isSubmit : isSubmit // ignore: cast_nullable_to_non_nullable
as bool,null == isMedicalStatistics ? _self.isMedicalStatistics : isMedicalStatistics // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of DoctorProfileViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res> get currentDoctorModel {
  
  return $DoctorModelCopyWith<$Res>(_self.currentDoctorModel, (value) {
    return _then(_self.copyWith(currentDoctorModel: value));
  });
}
}

/// @nodoc


class _Error implements DoctorProfileViewState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of DoctorProfileViewState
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
    return 'DoctorProfileViewState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $DoctorProfileViewStateCopyWith<$Res> {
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

/// Create a copy of DoctorProfileViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
