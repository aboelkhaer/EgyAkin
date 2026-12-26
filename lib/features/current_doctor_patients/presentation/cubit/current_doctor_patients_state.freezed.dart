// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'current_doctor_patients_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CurrentDoctorPatientsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CurrentDoctorPatientsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CurrentDoctorPatientsState()';
}


}

/// @nodoc
class $CurrentDoctorPatientsStateCopyWith<$Res>  {
$CurrentDoctorPatientsStateCopyWith(CurrentDoctorPatientsState _, $Res Function(CurrentDoctorPatientsState) __);
}


/// Adds pattern-matching-related methods to [CurrentDoctorPatientsState].
extension CurrentDoctorPatientsStatePatterns on CurrentDoctorPatientsState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( GetDoctorPatientsModelResponse response,  bool isSeeMore,  String message,  bool isApplyFilterLoading,  bool isApplyFilterLoaded,  bool isExportLoading,  bool isExportLoaded,  String? fileUrl,  List<GetFiltersOptionsDataModelResponse>? filters,  int totalPatientInFilter)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.response,_that.isSeeMore,_that.message,_that.isApplyFilterLoading,_that.isApplyFilterLoaded,_that.isExportLoading,_that.isExportLoaded,_that.fileUrl,_that.filters,_that.totalPatientInFilter);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( GetDoctorPatientsModelResponse response,  bool isSeeMore,  String message,  bool isApplyFilterLoading,  bool isApplyFilterLoaded,  bool isExportLoading,  bool isExportLoaded,  String? fileUrl,  List<GetFiltersOptionsDataModelResponse>? filters,  int totalPatientInFilter)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.response,_that.isSeeMore,_that.message,_that.isApplyFilterLoading,_that.isApplyFilterLoaded,_that.isExportLoading,_that.isExportLoaded,_that.fileUrl,_that.filters,_that.totalPatientInFilter);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( GetDoctorPatientsModelResponse response,  bool isSeeMore,  String message,  bool isApplyFilterLoading,  bool isApplyFilterLoaded,  bool isExportLoading,  bool isExportLoaded,  String? fileUrl,  List<GetFiltersOptionsDataModelResponse>? filters,  int totalPatientInFilter)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.response,_that.isSeeMore,_that.message,_that.isApplyFilterLoading,_that.isApplyFilterLoaded,_that.isExportLoading,_that.isExportLoaded,_that.fileUrl,_that.filters,_that.totalPatientInFilter);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements CurrentDoctorPatientsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CurrentDoctorPatientsState.initial()';
}


}




/// @nodoc


class _Loading implements CurrentDoctorPatientsState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CurrentDoctorPatientsState.loading()';
}


}




/// @nodoc


class _Loaded implements CurrentDoctorPatientsState {
  const _Loaded(this.response, this.isSeeMore, this.message, this.isApplyFilterLoading, this.isApplyFilterLoaded, this.isExportLoading, this.isExportLoaded, this.fileUrl,  List<GetFiltersOptionsDataModelResponse>? filters, this.totalPatientInFilter): _filters = filters;
  

 final  GetDoctorPatientsModelResponse response;
 final  bool isSeeMore;
 final  String message;
 final  bool isApplyFilterLoading;
 final  bool isApplyFilterLoaded;
 final  bool isExportLoading;
 final  bool isExportLoaded;
 final  String? fileUrl;
 final  List<GetFiltersOptionsDataModelResponse>? _filters;
 List<GetFiltersOptionsDataModelResponse>? get filters {
  final value = _filters;
  if (value == null) return null;
  if (_filters is EqualUnmodifiableListView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  int totalPatientInFilter;

/// Create a copy of CurrentDoctorPatientsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.response, response) || other.response == response)&&(identical(other.isSeeMore, isSeeMore) || other.isSeeMore == isSeeMore)&&(identical(other.message, message) || other.message == message)&&(identical(other.isApplyFilterLoading, isApplyFilterLoading) || other.isApplyFilterLoading == isApplyFilterLoading)&&(identical(other.isApplyFilterLoaded, isApplyFilterLoaded) || other.isApplyFilterLoaded == isApplyFilterLoaded)&&(identical(other.isExportLoading, isExportLoading) || other.isExportLoading == isExportLoading)&&(identical(other.isExportLoaded, isExportLoaded) || other.isExportLoaded == isExportLoaded)&&(identical(other.fileUrl, fileUrl) || other.fileUrl == fileUrl)&&const DeepCollectionEquality().equals(other.filters, _filters)&&(identical(other.totalPatientInFilter, totalPatientInFilter) || other.totalPatientInFilter == totalPatientInFilter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,response,isSeeMore,message,isApplyFilterLoading,isApplyFilterLoaded,isExportLoading,isExportLoaded,fileUrl,const DeepCollectionEquality().hash(_filters),totalPatientInFilter);
}

@override
String toString() {
    return 'CurrentDoctorPatientsState.loaded(response: $response, isSeeMore: $isSeeMore, message: $message, isApplyFilterLoading: $isApplyFilterLoading, isApplyFilterLoaded: $isApplyFilterLoaded, isExportLoading: $isExportLoading, isExportLoaded: $isExportLoaded, fileUrl: $fileUrl, filters: $filters, totalPatientInFilter: $totalPatientInFilter)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $CurrentDoctorPatientsStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 GetDoctorPatientsModelResponse response, bool isSeeMore, String message, bool isApplyFilterLoading, bool isApplyFilterLoaded, bool isExportLoading, bool isExportLoaded, String? fileUrl, List<GetFiltersOptionsDataModelResponse>? filters, int totalPatientInFilter
});


$GetDoctorPatientsModelResponseCopyWith<$Res> get response;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of CurrentDoctorPatientsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? response = null,Object? isSeeMore = null,Object? message = null,Object? isApplyFilterLoading = null,Object? isApplyFilterLoaded = null,Object? isExportLoading = null,Object? isExportLoaded = null,Object? fileUrl = freezed,Object? filters = freezed,Object? totalPatientInFilter = null,}) {
  return _then(_Loaded(
null == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as GetDoctorPatientsModelResponse,null == isSeeMore ? _self.isSeeMore : isSeeMore // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,null == isApplyFilterLoading ? _self.isApplyFilterLoading : isApplyFilterLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isApplyFilterLoaded ? _self.isApplyFilterLoaded : isApplyFilterLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == isExportLoading ? _self.isExportLoading : isExportLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isExportLoaded ? _self.isExportLoaded : isExportLoaded // ignore: cast_nullable_to_non_nullable
as bool,freezed == fileUrl ? _self.fileUrl : fileUrl // ignore: cast_nullable_to_non_nullable
as String?,freezed == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as List<GetFiltersOptionsDataModelResponse>?,null == totalPatientInFilter ? _self.totalPatientInFilter : totalPatientInFilter // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of CurrentDoctorPatientsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetDoctorPatientsModelResponseCopyWith<$Res> get response {
  
  return $GetDoctorPatientsModelResponseCopyWith<$Res>(_self.response, (value) {
    return _then(_self.copyWith(response: value));
  });
}
}

/// @nodoc


class _Error implements CurrentDoctorPatientsState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of CurrentDoctorPatientsState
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
    return 'CurrentDoctorPatientsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $CurrentDoctorPatientsStateCopyWith<$Res> {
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

/// Create a copy of CurrentDoctorPatientsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
