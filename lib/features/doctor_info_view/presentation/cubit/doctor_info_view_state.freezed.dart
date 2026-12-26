// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'doctor_info_view_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DoctorInfoViewState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorInfoViewState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DoctorInfoViewState()';
}


}

/// @nodoc
class $DoctorInfoViewStateCopyWith<$Res>  {
$DoctorInfoViewStateCopyWith(DoctorInfoViewState _, $Res Function(DoctorInfoViewState) __);
}


/// Adds pattern-matching-related methods to [DoctorInfoViewState].
extension DoctorInfoViewStatePatterns on DoctorInfoViewState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( DoctorInfoViewModelResponse? doctorInfo,  bool isLoadingAchievements,  bool isLoadedAchievements,  String message,  List<GetAchievementsModelResponse>? achievements,  int changesCounter)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.doctorInfo,_that.isLoadingAchievements,_that.isLoadedAchievements,_that.message,_that.achievements,_that.changesCounter);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( DoctorInfoViewModelResponse? doctorInfo,  bool isLoadingAchievements,  bool isLoadedAchievements,  String message,  List<GetAchievementsModelResponse>? achievements,  int changesCounter)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.doctorInfo,_that.isLoadingAchievements,_that.isLoadedAchievements,_that.message,_that.achievements,_that.changesCounter);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( DoctorInfoViewModelResponse? doctorInfo,  bool isLoadingAchievements,  bool isLoadedAchievements,  String message,  List<GetAchievementsModelResponse>? achievements,  int changesCounter)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.doctorInfo,_that.isLoadingAchievements,_that.isLoadedAchievements,_that.message,_that.achievements,_that.changesCounter);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements DoctorInfoViewState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DoctorInfoViewState.initial()';
}


}




/// @nodoc


class _Loading implements DoctorInfoViewState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DoctorInfoViewState.loading()';
}


}




/// @nodoc


class _Loaded implements DoctorInfoViewState {
  const _Loaded(this.doctorInfo, this.isLoadingAchievements, this.isLoadedAchievements, this.message,  List<GetAchievementsModelResponse>? achievements, this.changesCounter): _achievements = achievements;
  

 final  DoctorInfoViewModelResponse? doctorInfo;
 final  bool isLoadingAchievements;
 final  bool isLoadedAchievements;
 final  String message;
 final  List<GetAchievementsModelResponse>? _achievements;
 List<GetAchievementsModelResponse>? get achievements {
  final value = _achievements;
  if (value == null) return null;
  if (_achievements is EqualUnmodifiableListView) return _achievements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  int changesCounter;

/// Create a copy of DoctorInfoViewState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.doctorInfo, doctorInfo) || other.doctorInfo == doctorInfo)&&(identical(other.isLoadingAchievements, isLoadingAchievements) || other.isLoadingAchievements == isLoadingAchievements)&&(identical(other.isLoadedAchievements, isLoadedAchievements) || other.isLoadedAchievements == isLoadedAchievements)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.achievements, _achievements)&&(identical(other.changesCounter, changesCounter) || other.changesCounter == changesCounter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,doctorInfo,isLoadingAchievements,isLoadedAchievements,message,const DeepCollectionEquality().hash(_achievements),changesCounter);
}

@override
String toString() {
    return 'DoctorInfoViewState.loaded(doctorInfo: $doctorInfo, isLoadingAchievements: $isLoadingAchievements, isLoadedAchievements: $isLoadedAchievements, message: $message, achievements: $achievements, changesCounter: $changesCounter)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $DoctorInfoViewStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 DoctorInfoViewModelResponse? doctorInfo, bool isLoadingAchievements, bool isLoadedAchievements, String message, List<GetAchievementsModelResponse>? achievements, int changesCounter
});


$DoctorInfoViewModelResponseCopyWith<$Res>? get doctorInfo;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of DoctorInfoViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? doctorInfo = freezed,Object? isLoadingAchievements = null,Object? isLoadedAchievements = null,Object? message = null,Object? achievements = freezed,Object? changesCounter = null,}) {
  return _then(_Loaded(
freezed == doctorInfo ? _self.doctorInfo : doctorInfo // ignore: cast_nullable_to_non_nullable
as DoctorInfoViewModelResponse?,null == isLoadingAchievements ? _self.isLoadingAchievements : isLoadingAchievements // ignore: cast_nullable_to_non_nullable
as bool,null == isLoadedAchievements ? _self.isLoadedAchievements : isLoadedAchievements // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,freezed == achievements ? _self._achievements : achievements // ignore: cast_nullable_to_non_nullable
as List<GetAchievementsModelResponse>?,null == changesCounter ? _self.changesCounter : changesCounter // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of DoctorInfoViewState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorInfoViewModelResponseCopyWith<$Res>? get doctorInfo {
    if (_self.doctorInfo == null) {
    return null;
  }

  return $DoctorInfoViewModelResponseCopyWith<$Res>(_self.doctorInfo!, (value) {
    return _then(_self.copyWith(doctorInfo: value));
  });
}
}

/// @nodoc


class _Error implements DoctorInfoViewState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of DoctorInfoViewState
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
    return 'DoctorInfoViewState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $DoctorInfoViewStateCopyWith<$Res> {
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

/// Create a copy of DoctorInfoViewState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
