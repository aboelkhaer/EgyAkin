// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HomeState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HomeState()';
}


}

/// @nodoc
class $HomeStateCopyWith<$Res>  {
$HomeStateCopyWith(HomeState _, $Res Function(HomeState) __);
}


/// Adds pattern-matching-related methods to [HomeState].
extension HomeStatePatterns on HomeState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function( int tabIndex)?  loading,TResult Function( HomeModelResponse homeData,  DoctorModel currentDoctorModel,  int dotsPosition,  int homeIndex,  bool isUploadingSyndicateCard,  bool isUploadedSyndicateCard,  String message,  int checkUpdateMessageCounter,  bool isUserBlocked,  int changesCounter)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading(_that.tabIndex);case _Loaded() when loaded != null:
return loaded(_that.homeData,_that.currentDoctorModel,_that.dotsPosition,_that.homeIndex,_that.isUploadingSyndicateCard,_that.isUploadedSyndicateCard,_that.message,_that.checkUpdateMessageCounter,_that.isUserBlocked,_that.changesCounter);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function( int tabIndex)  loading,required TResult Function( HomeModelResponse homeData,  DoctorModel currentDoctorModel,  int dotsPosition,  int homeIndex,  bool isUploadingSyndicateCard,  bool isUploadedSyndicateCard,  String message,  int checkUpdateMessageCounter,  bool isUserBlocked,  int changesCounter)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading(_that.tabIndex);case _Loaded():
return loaded(_that.homeData,_that.currentDoctorModel,_that.dotsPosition,_that.homeIndex,_that.isUploadingSyndicateCard,_that.isUploadedSyndicateCard,_that.message,_that.checkUpdateMessageCounter,_that.isUserBlocked,_that.changesCounter);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function( int tabIndex)?  loading,TResult? Function( HomeModelResponse homeData,  DoctorModel currentDoctorModel,  int dotsPosition,  int homeIndex,  bool isUploadingSyndicateCard,  bool isUploadedSyndicateCard,  String message,  int checkUpdateMessageCounter,  bool isUserBlocked,  int changesCounter)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading(_that.tabIndex);case _Loaded() when loaded != null:
return loaded(_that.homeData,_that.currentDoctorModel,_that.dotsPosition,_that.homeIndex,_that.isUploadingSyndicateCard,_that.isUploadedSyndicateCard,_that.message,_that.checkUpdateMessageCounter,_that.isUserBlocked,_that.changesCounter);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements HomeState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'HomeState.initial()';
}


}




/// @nodoc


class _Loading implements HomeState {
  const _Loading(this.tabIndex);
  

 final  int tabIndex;

/// Create a copy of HomeState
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
    return 'HomeState.loading(tabIndex: $tabIndex)';
}


}

/// @nodoc
abstract mixin class _$LoadingCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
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

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tabIndex = null,}) {
  return _then(_Loading(
null == tabIndex ? _self.tabIndex : tabIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Loaded implements HomeState {
  const _Loaded(this.homeData, this.currentDoctorModel, this.dotsPosition, this.homeIndex, this.isUploadingSyndicateCard, this.isUploadedSyndicateCard, this.message, this.checkUpdateMessageCounter, this.isUserBlocked, this.changesCounter);
  

 final  HomeModelResponse homeData;
 final  DoctorModel currentDoctorModel;
 final  int dotsPosition;
 final  int homeIndex;
 final  bool isUploadingSyndicateCard;
 final  bool isUploadedSyndicateCard;
 final  String message;
 final  int checkUpdateMessageCounter;
 final  bool isUserBlocked;
 final  int changesCounter;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.homeData, homeData) || other.homeData == homeData)&&(identical(other.currentDoctorModel, currentDoctorModel) || other.currentDoctorModel == currentDoctorModel)&&(identical(other.dotsPosition, dotsPosition) || other.dotsPosition == dotsPosition)&&(identical(other.homeIndex, homeIndex) || other.homeIndex == homeIndex)&&(identical(other.isUploadingSyndicateCard, isUploadingSyndicateCard) || other.isUploadingSyndicateCard == isUploadingSyndicateCard)&&(identical(other.isUploadedSyndicateCard, isUploadedSyndicateCard) || other.isUploadedSyndicateCard == isUploadedSyndicateCard)&&(identical(other.message, message) || other.message == message)&&(identical(other.checkUpdateMessageCounter, checkUpdateMessageCounter) || other.checkUpdateMessageCounter == checkUpdateMessageCounter)&&(identical(other.isUserBlocked, isUserBlocked) || other.isUserBlocked == isUserBlocked)&&(identical(other.changesCounter, changesCounter) || other.changesCounter == changesCounter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,homeData,currentDoctorModel,dotsPosition,homeIndex,isUploadingSyndicateCard,isUploadedSyndicateCard,message,checkUpdateMessageCounter,isUserBlocked,changesCounter);
}

@override
String toString() {
    return 'HomeState.loaded(homeData: $homeData, currentDoctorModel: $currentDoctorModel, dotsPosition: $dotsPosition, homeIndex: $homeIndex, isUploadingSyndicateCard: $isUploadingSyndicateCard, isUploadedSyndicateCard: $isUploadedSyndicateCard, message: $message, checkUpdateMessageCounter: $checkUpdateMessageCounter, isUserBlocked: $isUserBlocked, changesCounter: $changesCounter)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 HomeModelResponse homeData, DoctorModel currentDoctorModel, int dotsPosition, int homeIndex, bool isUploadingSyndicateCard, bool isUploadedSyndicateCard, String message, int checkUpdateMessageCounter, bool isUserBlocked, int changesCounter
});


$HomeModelResponseCopyWith<$Res> get homeData;$DoctorModelCopyWith<$Res> get currentDoctorModel;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? homeData = null,Object? currentDoctorModel = null,Object? dotsPosition = null,Object? homeIndex = null,Object? isUploadingSyndicateCard = null,Object? isUploadedSyndicateCard = null,Object? message = null,Object? checkUpdateMessageCounter = null,Object? isUserBlocked = null,Object? changesCounter = null,}) {
  return _then(_Loaded(
null == homeData ? _self.homeData : homeData // ignore: cast_nullable_to_non_nullable
as HomeModelResponse,null == currentDoctorModel ? _self.currentDoctorModel : currentDoctorModel // ignore: cast_nullable_to_non_nullable
as DoctorModel,null == dotsPosition ? _self.dotsPosition : dotsPosition // ignore: cast_nullable_to_non_nullable
as int,null == homeIndex ? _self.homeIndex : homeIndex // ignore: cast_nullable_to_non_nullable
as int,null == isUploadingSyndicateCard ? _self.isUploadingSyndicateCard : isUploadingSyndicateCard // ignore: cast_nullable_to_non_nullable
as bool,null == isUploadedSyndicateCard ? _self.isUploadedSyndicateCard : isUploadedSyndicateCard // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,null == checkUpdateMessageCounter ? _self.checkUpdateMessageCounter : checkUpdateMessageCounter // ignore: cast_nullable_to_non_nullable
as int,null == isUserBlocked ? _self.isUserBlocked : isUserBlocked // ignore: cast_nullable_to_non_nullable
as bool,null == changesCounter ? _self.changesCounter : changesCounter // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeModelResponseCopyWith<$Res> get homeData {
  
  return $HomeModelResponseCopyWith<$Res>(_self.homeData, (value) {
    return _then(_self.copyWith(homeData: value));
  });
}/// Create a copy of HomeState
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


class _Error implements HomeState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of HomeState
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
    return 'HomeState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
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

/// Create a copy of HomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
