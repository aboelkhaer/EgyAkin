// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'patient_section_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PatientSectionDetailsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientSectionDetailsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PatientSectionDetailsState()';
}


}

/// @nodoc
class $PatientSectionDetailsStateCopyWith<$Res>  {
$PatientSectionDetailsStateCopyWith(PatientSectionDetailsState _, $Res Function(PatientSectionDetailsState) __);
}


/// Adds pattern-matching-related methods to [PatientSectionDetailsState].
extension PatientSectionDetailsStatePatterns on PatientSectionDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Initial value)?  initial,TResult Function( _Loading value)?  loading,TResult Function( Loaded value)?  loaded,TResult Function( MedicationSectionLoaded value)?  medicationSectionLoaded,TResult Function( _Error value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case Loaded() when loaded != null:
return loaded(_that);case MedicationSectionLoaded() when medicationSectionLoaded != null:
return medicationSectionLoaded(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Initial value)  initial,required TResult Function( _Loading value)  loading,required TResult Function( Loaded value)  loaded,required TResult Function( MedicationSectionLoaded value)  medicationSectionLoaded,required TResult Function( _Error value)  error,}){
final _that = this;
switch (_that) {
case _Initial():
return initial(_that);case _Loading():
return loading(_that);case Loaded():
return loaded(_that);case MedicationSectionLoaded():
return medicationSectionLoaded(_that);case _Error():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Initial value)?  initial,TResult? Function( _Loading value)?  loading,TResult? Function( Loaded value)?  loaded,TResult? Function( MedicationSectionLoaded value)?  medicationSectionLoaded,TResult? Function( _Error value)?  error,}){
final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial(_that);case _Loading() when loading != null:
return loading(_that);case Loaded() when loaded != null:
return loaded(_that);case MedicationSectionLoaded() when medicationSectionLoaded != null:
return medicationSectionLoaded(_that);case _Error() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<QuestionModel> questions,  bool isSubmitLoading,  bool isSubmitted,  String message,  int snackbarErrorCounter,  bool isChooseFilesLoading,  bool isChooseFilesLoaded,  double uploadFilesProgress,  bool isGetMedicationsLoading,  bool isGetMedicationsLoaded,  bool isSearchMedicationLoading,  int counterChanges,  bool isCreateMedicationLoading,  bool isCreateMedicationLoaded,  String dialogMessage)?  loaded,TResult Function( GetRecommendationsModelResponse response,  int changesCounter,  String snackBarMessage,  String dialogMessage,  bool isSubmitLoading,  bool isSubmitLoaded,  bool isSearchMedicationLoading,  SearchForDoseInMedicationSectionModelResponse? searchForDoseInMedicationSectionResponse,  bool isDeletePatientRecommendationLoading,  bool isSeeMore)?  medicationSectionLoaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case Loaded() when loaded != null:
return loaded(_that.questions,_that.isSubmitLoading,_that.isSubmitted,_that.message,_that.snackbarErrorCounter,_that.isChooseFilesLoading,_that.isChooseFilesLoaded,_that.uploadFilesProgress,_that.isGetMedicationsLoading,_that.isGetMedicationsLoaded,_that.isSearchMedicationLoading,_that.counterChanges,_that.isCreateMedicationLoading,_that.isCreateMedicationLoaded,_that.dialogMessage);case MedicationSectionLoaded() when medicationSectionLoaded != null:
return medicationSectionLoaded(_that.response,_that.changesCounter,_that.snackBarMessage,_that.dialogMessage,_that.isSubmitLoading,_that.isSubmitLoaded,_that.isSearchMedicationLoading,_that.searchForDoseInMedicationSectionResponse,_that.isDeletePatientRecommendationLoading,_that.isSeeMore);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<QuestionModel> questions,  bool isSubmitLoading,  bool isSubmitted,  String message,  int snackbarErrorCounter,  bool isChooseFilesLoading,  bool isChooseFilesLoaded,  double uploadFilesProgress,  bool isGetMedicationsLoading,  bool isGetMedicationsLoaded,  bool isSearchMedicationLoading,  int counterChanges,  bool isCreateMedicationLoading,  bool isCreateMedicationLoaded,  String dialogMessage)  loaded,required TResult Function( GetRecommendationsModelResponse response,  int changesCounter,  String snackBarMessage,  String dialogMessage,  bool isSubmitLoading,  bool isSubmitLoaded,  bool isSearchMedicationLoading,  SearchForDoseInMedicationSectionModelResponse? searchForDoseInMedicationSectionResponse,  bool isDeletePatientRecommendationLoading,  bool isSeeMore)  medicationSectionLoaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case Loaded():
return loaded(_that.questions,_that.isSubmitLoading,_that.isSubmitted,_that.message,_that.snackbarErrorCounter,_that.isChooseFilesLoading,_that.isChooseFilesLoaded,_that.uploadFilesProgress,_that.isGetMedicationsLoading,_that.isGetMedicationsLoaded,_that.isSearchMedicationLoading,_that.counterChanges,_that.isCreateMedicationLoading,_that.isCreateMedicationLoaded,_that.dialogMessage);case MedicationSectionLoaded():
return medicationSectionLoaded(_that.response,_that.changesCounter,_that.snackBarMessage,_that.dialogMessage,_that.isSubmitLoading,_that.isSubmitLoaded,_that.isSearchMedicationLoading,_that.searchForDoseInMedicationSectionResponse,_that.isDeletePatientRecommendationLoading,_that.isSeeMore);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<QuestionModel> questions,  bool isSubmitLoading,  bool isSubmitted,  String message,  int snackbarErrorCounter,  bool isChooseFilesLoading,  bool isChooseFilesLoaded,  double uploadFilesProgress,  bool isGetMedicationsLoading,  bool isGetMedicationsLoaded,  bool isSearchMedicationLoading,  int counterChanges,  bool isCreateMedicationLoading,  bool isCreateMedicationLoaded,  String dialogMessage)?  loaded,TResult? Function( GetRecommendationsModelResponse response,  int changesCounter,  String snackBarMessage,  String dialogMessage,  bool isSubmitLoading,  bool isSubmitLoaded,  bool isSearchMedicationLoading,  SearchForDoseInMedicationSectionModelResponse? searchForDoseInMedicationSectionResponse,  bool isDeletePatientRecommendationLoading,  bool isSeeMore)?  medicationSectionLoaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case Loaded() when loaded != null:
return loaded(_that.questions,_that.isSubmitLoading,_that.isSubmitted,_that.message,_that.snackbarErrorCounter,_that.isChooseFilesLoading,_that.isChooseFilesLoaded,_that.uploadFilesProgress,_that.isGetMedicationsLoading,_that.isGetMedicationsLoaded,_that.isSearchMedicationLoading,_that.counterChanges,_that.isCreateMedicationLoading,_that.isCreateMedicationLoaded,_that.dialogMessage);case MedicationSectionLoaded() when medicationSectionLoaded != null:
return medicationSectionLoaded(_that.response,_that.changesCounter,_that.snackBarMessage,_that.dialogMessage,_that.isSubmitLoading,_that.isSubmitLoaded,_that.isSearchMedicationLoading,_that.searchForDoseInMedicationSectionResponse,_that.isDeletePatientRecommendationLoading,_that.isSeeMore);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements PatientSectionDetailsState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PatientSectionDetailsState.initial()';
}


}




/// @nodoc


class _Loading implements PatientSectionDetailsState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PatientSectionDetailsState.loading()';
}


}




/// @nodoc


class Loaded implements PatientSectionDetailsState {
  const Loaded( List<QuestionModel> questions, this.isSubmitLoading, this.isSubmitted, this.message, this.snackbarErrorCounter, this.isChooseFilesLoading, this.isChooseFilesLoaded, this.uploadFilesProgress, this.isGetMedicationsLoading, this.isGetMedicationsLoaded, this.isSearchMedicationLoading, this.counterChanges, this.isCreateMedicationLoading, this.isCreateMedicationLoaded, this.dialogMessage): _questions = questions;
  

 final  List<QuestionModel> _questions;
 List<QuestionModel> get questions {
  if (_questions is EqualUnmodifiableListView) return _questions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_questions);
}

 final  bool isSubmitLoading;
 final  bool isSubmitted;
 final  String message;
 final  int snackbarErrorCounter;
 final  bool isChooseFilesLoading;
 final  bool isChooseFilesLoaded;
 final  double uploadFilesProgress;
 final  bool isGetMedicationsLoading;
 final  bool isGetMedicationsLoaded;
 final  bool isSearchMedicationLoading;
 final  int counterChanges;
 final  bool isCreateMedicationLoading;
 final  bool isCreateMedicationLoaded;
 final  String dialogMessage;

/// Create a copy of PatientSectionDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoadedCopyWith<Loaded> get copyWith => _$LoadedCopyWithImpl<Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Loaded&&const DeepCollectionEquality().equals(other.questions, _questions)&&(identical(other.isSubmitLoading, isSubmitLoading) || other.isSubmitLoading == isSubmitLoading)&&(identical(other.isSubmitted, isSubmitted) || other.isSubmitted == isSubmitted)&&(identical(other.message, message) || other.message == message)&&(identical(other.snackbarErrorCounter, snackbarErrorCounter) || other.snackbarErrorCounter == snackbarErrorCounter)&&(identical(other.isChooseFilesLoading, isChooseFilesLoading) || other.isChooseFilesLoading == isChooseFilesLoading)&&(identical(other.isChooseFilesLoaded, isChooseFilesLoaded) || other.isChooseFilesLoaded == isChooseFilesLoaded)&&(identical(other.uploadFilesProgress, uploadFilesProgress) || other.uploadFilesProgress == uploadFilesProgress)&&(identical(other.isGetMedicationsLoading, isGetMedicationsLoading) || other.isGetMedicationsLoading == isGetMedicationsLoading)&&(identical(other.isGetMedicationsLoaded, isGetMedicationsLoaded) || other.isGetMedicationsLoaded == isGetMedicationsLoaded)&&(identical(other.isSearchMedicationLoading, isSearchMedicationLoading) || other.isSearchMedicationLoading == isSearchMedicationLoading)&&(identical(other.counterChanges, counterChanges) || other.counterChanges == counterChanges)&&(identical(other.isCreateMedicationLoading, isCreateMedicationLoading) || other.isCreateMedicationLoading == isCreateMedicationLoading)&&(identical(other.isCreateMedicationLoaded, isCreateMedicationLoaded) || other.isCreateMedicationLoaded == isCreateMedicationLoaded)&&(identical(other.dialogMessage, dialogMessage) || other.dialogMessage == dialogMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_questions),isSubmitLoading,isSubmitted,message,snackbarErrorCounter,isChooseFilesLoading,isChooseFilesLoaded,uploadFilesProgress,isGetMedicationsLoading,isGetMedicationsLoaded,isSearchMedicationLoading,counterChanges,isCreateMedicationLoading,isCreateMedicationLoaded,dialogMessage);
}

@override
String toString() {
    return 'PatientSectionDetailsState.loaded(questions: $questions, isSubmitLoading: $isSubmitLoading, isSubmitted: $isSubmitted, message: $message, snackbarErrorCounter: $snackbarErrorCounter, isChooseFilesLoading: $isChooseFilesLoading, isChooseFilesLoaded: $isChooseFilesLoaded, uploadFilesProgress: $uploadFilesProgress, isGetMedicationsLoading: $isGetMedicationsLoading, isGetMedicationsLoaded: $isGetMedicationsLoaded, isSearchMedicationLoading: $isSearchMedicationLoading, counterChanges: $counterChanges, isCreateMedicationLoading: $isCreateMedicationLoading, isCreateMedicationLoaded: $isCreateMedicationLoaded, dialogMessage: $dialogMessage)';
}


}

/// @nodoc
abstract mixin class $LoadedCopyWith<$Res> implements $PatientSectionDetailsStateCopyWith<$Res> {
  factory $LoadedCopyWith(Loaded value, $Res Function(Loaded) _then) = _$LoadedCopyWithImpl;
@useResult
$Res call({
 List<QuestionModel> questions, bool isSubmitLoading, bool isSubmitted, String message, int snackbarErrorCounter, bool isChooseFilesLoading, bool isChooseFilesLoaded, double uploadFilesProgress, bool isGetMedicationsLoading, bool isGetMedicationsLoaded, bool isSearchMedicationLoading, int counterChanges, bool isCreateMedicationLoading, bool isCreateMedicationLoaded, String dialogMessage
});




}
/// @nodoc
class _$LoadedCopyWithImpl<$Res>
    implements $LoadedCopyWith<$Res> {
  _$LoadedCopyWithImpl(this._self, this._then);

  final Loaded _self;
  final $Res Function(Loaded) _then;

/// Create a copy of PatientSectionDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? questions = null,Object? isSubmitLoading = null,Object? isSubmitted = null,Object? message = null,Object? snackbarErrorCounter = null,Object? isChooseFilesLoading = null,Object? isChooseFilesLoaded = null,Object? uploadFilesProgress = null,Object? isGetMedicationsLoading = null,Object? isGetMedicationsLoaded = null,Object? isSearchMedicationLoading = null,Object? counterChanges = null,Object? isCreateMedicationLoading = null,Object? isCreateMedicationLoaded = null,Object? dialogMessage = null,}) {
  return _then(Loaded(
null == questions ? _self._questions : questions // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>,null == isSubmitLoading ? _self.isSubmitLoading : isSubmitLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isSubmitted ? _self.isSubmitted : isSubmitted // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,null == snackbarErrorCounter ? _self.snackbarErrorCounter : snackbarErrorCounter // ignore: cast_nullable_to_non_nullable
as int,null == isChooseFilesLoading ? _self.isChooseFilesLoading : isChooseFilesLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isChooseFilesLoaded ? _self.isChooseFilesLoaded : isChooseFilesLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == uploadFilesProgress ? _self.uploadFilesProgress : uploadFilesProgress // ignore: cast_nullable_to_non_nullable
as double,null == isGetMedicationsLoading ? _self.isGetMedicationsLoading : isGetMedicationsLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isGetMedicationsLoaded ? _self.isGetMedicationsLoaded : isGetMedicationsLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == isSearchMedicationLoading ? _self.isSearchMedicationLoading : isSearchMedicationLoading // ignore: cast_nullable_to_non_nullable
as bool,null == counterChanges ? _self.counterChanges : counterChanges // ignore: cast_nullable_to_non_nullable
as int,null == isCreateMedicationLoading ? _self.isCreateMedicationLoading : isCreateMedicationLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isCreateMedicationLoaded ? _self.isCreateMedicationLoaded : isCreateMedicationLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == dialogMessage ? _self.dialogMessage : dialogMessage // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class MedicationSectionLoaded implements PatientSectionDetailsState {
  const MedicationSectionLoaded(this.response, this.changesCounter, this.snackBarMessage, this.dialogMessage, this.isSubmitLoading, this.isSubmitLoaded, this.isSearchMedicationLoading, this.searchForDoseInMedicationSectionResponse, this.isDeletePatientRecommendationLoading, this.isSeeMore);
  

 final  GetRecommendationsModelResponse response;
 final  int changesCounter;
 final  String snackBarMessage;
 final  String dialogMessage;
 final  bool isSubmitLoading;
 final  bool isSubmitLoaded;
 final  bool isSearchMedicationLoading;
 final  SearchForDoseInMedicationSectionModelResponse? searchForDoseInMedicationSectionResponse;
 final  bool isDeletePatientRecommendationLoading;
 final  bool isSeeMore;

/// Create a copy of PatientSectionDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedicationSectionLoadedCopyWith<MedicationSectionLoaded> get copyWith => _$MedicationSectionLoadedCopyWithImpl<MedicationSectionLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MedicationSectionLoaded&&(identical(other.response, response) || other.response == response)&&(identical(other.changesCounter, changesCounter) || other.changesCounter == changesCounter)&&(identical(other.snackBarMessage, snackBarMessage) || other.snackBarMessage == snackBarMessage)&&(identical(other.dialogMessage, dialogMessage) || other.dialogMessage == dialogMessage)&&(identical(other.isSubmitLoading, isSubmitLoading) || other.isSubmitLoading == isSubmitLoading)&&(identical(other.isSubmitLoaded, isSubmitLoaded) || other.isSubmitLoaded == isSubmitLoaded)&&(identical(other.isSearchMedicationLoading, isSearchMedicationLoading) || other.isSearchMedicationLoading == isSearchMedicationLoading)&&(identical(other.searchForDoseInMedicationSectionResponse, searchForDoseInMedicationSectionResponse) || other.searchForDoseInMedicationSectionResponse == searchForDoseInMedicationSectionResponse)&&(identical(other.isDeletePatientRecommendationLoading, isDeletePatientRecommendationLoading) || other.isDeletePatientRecommendationLoading == isDeletePatientRecommendationLoading)&&(identical(other.isSeeMore, isSeeMore) || other.isSeeMore == isSeeMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,response,changesCounter,snackBarMessage,dialogMessage,isSubmitLoading,isSubmitLoaded,isSearchMedicationLoading,searchForDoseInMedicationSectionResponse,isDeletePatientRecommendationLoading,isSeeMore);
}

@override
String toString() {
    return 'PatientSectionDetailsState.medicationSectionLoaded(response: $response, changesCounter: $changesCounter, snackBarMessage: $snackBarMessage, dialogMessage: $dialogMessage, isSubmitLoading: $isSubmitLoading, isSubmitLoaded: $isSubmitLoaded, isSearchMedicationLoading: $isSearchMedicationLoading, searchForDoseInMedicationSectionResponse: $searchForDoseInMedicationSectionResponse, isDeletePatientRecommendationLoading: $isDeletePatientRecommendationLoading, isSeeMore: $isSeeMore)';
}


}

/// @nodoc
abstract mixin class $MedicationSectionLoadedCopyWith<$Res> implements $PatientSectionDetailsStateCopyWith<$Res> {
  factory $MedicationSectionLoadedCopyWith(MedicationSectionLoaded value, $Res Function(MedicationSectionLoaded) _then) = _$MedicationSectionLoadedCopyWithImpl;
@useResult
$Res call({
 GetRecommendationsModelResponse response, int changesCounter, String snackBarMessage, String dialogMessage, bool isSubmitLoading, bool isSubmitLoaded, bool isSearchMedicationLoading, SearchForDoseInMedicationSectionModelResponse? searchForDoseInMedicationSectionResponse, bool isDeletePatientRecommendationLoading, bool isSeeMore
});


$GetRecommendationsModelResponseCopyWith<$Res> get response;$SearchForDoseInMedicationSectionModelResponseCopyWith<$Res>? get searchForDoseInMedicationSectionResponse;

}
/// @nodoc
class _$MedicationSectionLoadedCopyWithImpl<$Res>
    implements $MedicationSectionLoadedCopyWith<$Res> {
  _$MedicationSectionLoadedCopyWithImpl(this._self, this._then);

  final MedicationSectionLoaded _self;
  final $Res Function(MedicationSectionLoaded) _then;

/// Create a copy of PatientSectionDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? response = null,Object? changesCounter = null,Object? snackBarMessage = null,Object? dialogMessage = null,Object? isSubmitLoading = null,Object? isSubmitLoaded = null,Object? isSearchMedicationLoading = null,Object? searchForDoseInMedicationSectionResponse = freezed,Object? isDeletePatientRecommendationLoading = null,Object? isSeeMore = null,}) {
  return _then(MedicationSectionLoaded(
null == response ? _self.response : response // ignore: cast_nullable_to_non_nullable
as GetRecommendationsModelResponse,null == changesCounter ? _self.changesCounter : changesCounter // ignore: cast_nullable_to_non_nullable
as int,null == snackBarMessage ? _self.snackBarMessage : snackBarMessage // ignore: cast_nullable_to_non_nullable
as String,null == dialogMessage ? _self.dialogMessage : dialogMessage // ignore: cast_nullable_to_non_nullable
as String,null == isSubmitLoading ? _self.isSubmitLoading : isSubmitLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isSubmitLoaded ? _self.isSubmitLoaded : isSubmitLoaded // ignore: cast_nullable_to_non_nullable
as bool,null == isSearchMedicationLoading ? _self.isSearchMedicationLoading : isSearchMedicationLoading // ignore: cast_nullable_to_non_nullable
as bool,freezed == searchForDoseInMedicationSectionResponse ? _self.searchForDoseInMedicationSectionResponse : searchForDoseInMedicationSectionResponse // ignore: cast_nullable_to_non_nullable
as SearchForDoseInMedicationSectionModelResponse?,null == isDeletePatientRecommendationLoading ? _self.isDeletePatientRecommendationLoading : isDeletePatientRecommendationLoading // ignore: cast_nullable_to_non_nullable
as bool,null == isSeeMore ? _self.isSeeMore : isSeeMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PatientSectionDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetRecommendationsModelResponseCopyWith<$Res> get response {
  
  return $GetRecommendationsModelResponseCopyWith<$Res>(_self.response, (value) {
    return _then(_self.copyWith(response: value));
  });
}/// Create a copy of PatientSectionDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchForDoseInMedicationSectionModelResponseCopyWith<$Res>? get searchForDoseInMedicationSectionResponse {
    if (_self.searchForDoseInMedicationSectionResponse == null) {
    return null;
  }

  return $SearchForDoseInMedicationSectionModelResponseCopyWith<$Res>(_self.searchForDoseInMedicationSectionResponse!, (value) {
    return _then(_self.copyWith(searchForDoseInMedicationSectionResponse: value));
  });
}
}

/// @nodoc


class _Error implements PatientSectionDetailsState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of PatientSectionDetailsState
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
    return 'PatientSectionDetailsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $PatientSectionDetailsStateCopyWith<$Res> {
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

/// Create a copy of PatientSectionDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
