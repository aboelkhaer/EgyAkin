// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'patient_sections_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PatientSectionsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientSectionsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PatientSectionsState()';
}


}

/// @nodoc
class $PatientSectionsStateCopyWith<$Res>  {
$PatientSectionsStateCopyWith(PatientSectionsState _, $Res Function(PatientSectionsState) __);
}


/// Adds pattern-matching-related methods to [PatientSectionsState].
extension PatientSectionsStatePatterns on PatientSectionsState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( GetPatientSectionsModelResponse response,  bool isDelete,  bool isFinalSubmit,  String message,  bool isLoading,  double reportProgress,  String filePath,  bool isDownloadingReport,  bool isDownloadedReport,  int counterChanges)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.response,_that.isDelete,_that.isFinalSubmit,_that.message,_that.isLoading,_that.reportProgress,_that.filePath,_that.isDownloadingReport,_that.isDownloadedReport,_that.counterChanges);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( GetPatientSectionsModelResponse response,  bool isDelete,  bool isFinalSubmit,  String message,  bool isLoading,  double reportProgress,  String filePath,  bool isDownloadingReport,  bool isDownloadedReport,  int counterChanges)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.response,_that.isDelete,_that.isFinalSubmit,_that.message,_that.isLoading,_that.reportProgress,_that.filePath,_that.isDownloadingReport,_that.isDownloadedReport,_that.counterChanges);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( GetPatientSectionsModelResponse response,  bool isDelete,  bool isFinalSubmit,  String message,  bool isLoading,  double reportProgress,  String filePath,  bool isDownloadingReport,  bool isDownloadedReport,  int counterChanges)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.response,_that.isDelete,_that.isFinalSubmit,_that.message,_that.isLoading,_that.reportProgress,_that.filePath,_that.isDownloadingReport,_that.isDownloadedReport,_that.counterChanges);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements PatientSectionsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PatientSectionsState.initial()';
}


}




/// @nodoc


class _Loading implements PatientSectionsState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PatientSectionsState.loading()';
}


}




/// @nodoc


class _Loaded implements PatientSectionsState {
  const _Loaded(this.response, this.isDelete, this.isFinalSubmit, this.message, this.isLoading, this.reportProgress, this.filePath, this.isDownloadingReport, this.isDownloadedReport, this.counterChanges);
  

 final  GetPatientSectionsModelResponse response;
 final  bool isDelete;
 final  bool isFinalSubmit;
 final  String message;
 final  bool isLoading;
 final  double reportProgress;
 final  String filePath;
 final  bool isDownloadingReport;
 final  bool isDownloadedReport;
 final  int counterChanges;

/// Create a copy of PatientSectionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&(identical(other.response, response) || other.response == response)&&(identical(other.isDelete, isDelete) || other.isDelete == isDelete)&&(identical(other.isFinalSubmit, isFinalSubmit) || other.isFinalSubmit == isFinalSubmit)&&(identical(other.message, message) || other.message == message)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.reportProgress, reportProgress) || other.reportProgress == reportProgress)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.isDownloadingReport, isDownloadingReport) || other.isDownloadingReport == isDownloadingReport)&&(identical(other.isDownloadedReport, isDownloadedReport) || other.isDownloadedReport == isDownloadedReport)&&(identical(other.counterChanges, counterChanges) || other.counterChanges == counterChanges));
}


@override
int get hashCode {
    return Object.hash(runtimeType,response,isDelete,isFinalSubmit,message,isLoading,reportProgress,filePath,isDownloadingReport,isDownloadedReport,counterChanges);
}

@override
String toString() {
    return 'PatientSectionsState.loaded(response: $response, isDelete: $isDelete, isFinalSubmit: $isFinalSubmit, message: $message, isLoading: $isLoading, reportProgress: $reportProgress, filePath: $filePath, isDownloadingReport: $isDownloadingReport, isDownloadedReport: $isDownloadedReport, counterChanges: $counterChanges)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $PatientSectionsStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 GetPatientSectionsModelResponse response, bool isDelete, bool isFinalSubmit, String message, bool isLoading, double reportProgress, String filePath, bool isDownloadingReport, bool isDownloadedReport, int counterChanges
});


$GetPatientSectionsModelResponseCopyWith<$Res> get response;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of PatientSectionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? response = null,Object? isDelete = null,Object? isFinalSubmit = null,Object? message = null,Object? isLoading = null,Object? reportProgress = null,Object? filePath = null,Object? isDownloadingReport = null,Object? isDownloadedReport = null,Object? counterChanges = null,}) {
  return _then(_Loaded(
null == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as GetPatientSectionsModelResponse,null == isDelete ? _self.isDelete : isDelete // ignore: cast_nullable_to_non_nullable
as bool,null == isFinalSubmit ? _self.isFinalSubmit : isFinalSubmit // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,null == reportProgress ? _self.reportProgress : reportProgress // ignore: cast_nullable_to_non_nullable
as double,null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,null == isDownloadingReport ? _self.isDownloadingReport : isDownloadingReport // ignore: cast_nullable_to_non_nullable
as bool,null == isDownloadedReport ? _self.isDownloadedReport : isDownloadedReport // ignore: cast_nullable_to_non_nullable
as bool,null == counterChanges ? _self.counterChanges : counterChanges // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of PatientSectionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPatientSectionsModelResponseCopyWith<$Res> get response {
  
  return $GetPatientSectionsModelResponseCopyWith<$Res>(_self.response, (value) {
    return _then(_self.copyWith(response: value));
  });
}
}

/// @nodoc


class _Error implements PatientSectionsState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of PatientSectionsState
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
    return 'PatientSectionsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $PatientSectionsStateCopyWith<$Res> {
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

/// Create a copy of PatientSectionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
