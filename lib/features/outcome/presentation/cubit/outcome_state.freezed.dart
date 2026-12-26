// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outcome_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutcomeState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutcomeState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OutcomeState()';
}


}

/// @nodoc
class $OutcomeStateCopyWith<$Res>  {
$OutcomeStateCopyWith(OutcomeState _, $Res Function(OutcomeState) __);
}


/// Adds pattern-matching-related methods to [OutcomeState].
extension OutcomeStatePatterns on OutcomeState {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<QuestionModel> questionList,  bool isSubmitedOutcome,  String message,  int snackbarErrorCounter,  bool isSubmitedOutcomeLoading,  OutcomeSubmitterModel submitter)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.questionList,_that.isSubmitedOutcome,_that.message,_that.snackbarErrorCounter,_that.isSubmitedOutcomeLoading,_that.submitter);case _Error() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<QuestionModel> questionList,  bool isSubmitedOutcome,  String message,  int snackbarErrorCounter,  bool isSubmitedOutcomeLoading,  OutcomeSubmitterModel submitter)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case _Initial():
return initial();case _Loading():
return loading();case _Loaded():
return loaded(_that.questionList,_that.isSubmitedOutcome,_that.message,_that.snackbarErrorCounter,_that.isSubmitedOutcomeLoading,_that.submitter);case _Error():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<QuestionModel> questionList,  bool isSubmitedOutcome,  String message,  int snackbarErrorCounter,  bool isSubmitedOutcomeLoading,  OutcomeSubmitterModel submitter)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case _Initial() when initial != null:
return initial();case _Loading() when loading != null:
return loading();case _Loaded() when loaded != null:
return loaded(_that.questionList,_that.isSubmitedOutcome,_that.message,_that.snackbarErrorCounter,_that.isSubmitedOutcomeLoading,_that.submitter);case _Error() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _Initial implements OutcomeState {
  const _Initial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Initial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OutcomeState.initial()';
}


}




/// @nodoc


class _Loading implements OutcomeState {
  const _Loading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OutcomeState.loading()';
}


}




/// @nodoc


class _Loaded implements OutcomeState {
  const _Loaded( List<QuestionModel> questionList, this.isSubmitedOutcome, this.message, this.snackbarErrorCounter, this.isSubmitedOutcomeLoading, this.submitter): _questionList = questionList;
  

 final  List<QuestionModel> _questionList;
 List<QuestionModel> get questionList {
  if (_questionList is EqualUnmodifiableListView) return _questionList;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_questionList);
}

 final  bool isSubmitedOutcome;
 final  String message;
 final  int snackbarErrorCounter;
 final  bool isSubmitedOutcomeLoading;
 final  OutcomeSubmitterModel submitter;

/// Create a copy of OutcomeState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoadedCopyWith<_Loaded> get copyWith => __$LoadedCopyWithImpl<_Loaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Loaded&&const DeepCollectionEquality().equals(other.questionList, _questionList)&&(identical(other.isSubmitedOutcome, isSubmitedOutcome) || other.isSubmitedOutcome == isSubmitedOutcome)&&(identical(other.message, message) || other.message == message)&&(identical(other.snackbarErrorCounter, snackbarErrorCounter) || other.snackbarErrorCounter == snackbarErrorCounter)&&(identical(other.isSubmitedOutcomeLoading, isSubmitedOutcomeLoading) || other.isSubmitedOutcomeLoading == isSubmitedOutcomeLoading)&&(identical(other.submitter, submitter) || other.submitter == submitter));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_questionList),isSubmitedOutcome,message,snackbarErrorCounter,isSubmitedOutcomeLoading,submitter);
}

@override
String toString() {
    return 'OutcomeState.loaded(questionList: $questionList, isSubmitedOutcome: $isSubmitedOutcome, message: $message, snackbarErrorCounter: $snackbarErrorCounter, isSubmitedOutcomeLoading: $isSubmitedOutcomeLoading, submitter: $submitter)';
}


}

/// @nodoc
abstract mixin class _$LoadedCopyWith<$Res> implements $OutcomeStateCopyWith<$Res> {
  factory _$LoadedCopyWith(_Loaded value, $Res Function(_Loaded) _then) = __$LoadedCopyWithImpl;
@useResult
$Res call({
 List<QuestionModel> questionList, bool isSubmitedOutcome, String message, int snackbarErrorCounter, bool isSubmitedOutcomeLoading, OutcomeSubmitterModel submitter
});


$OutcomeSubmitterModelCopyWith<$Res> get submitter;

}
/// @nodoc
class __$LoadedCopyWithImpl<$Res>
    implements _$LoadedCopyWith<$Res> {
  __$LoadedCopyWithImpl(this._self, this._then);

  final _Loaded _self;
  final $Res Function(_Loaded) _then;

/// Create a copy of OutcomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? questionList = null,Object? isSubmitedOutcome = null,Object? message = null,Object? snackbarErrorCounter = null,Object? isSubmitedOutcomeLoading = null,Object? submitter = null,}) {
  return _then(_Loaded(
null == questionList ? _self._questionList : questionList // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>,null == isSubmitedOutcome ? _self.isSubmitedOutcome : isSubmitedOutcome // ignore: cast_nullable_to_non_nullable
as bool,null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,null == snackbarErrorCounter ? _self.snackbarErrorCounter : snackbarErrorCounter // ignore: cast_nullable_to_non_nullable
as int,null == isSubmitedOutcomeLoading ? _self.isSubmitedOutcomeLoading : isSubmitedOutcomeLoading // ignore: cast_nullable_to_non_nullable
as bool,null == submitter ? _self.submitter : submitter // ignore: cast_nullable_to_non_nullable
as OutcomeSubmitterModel,
  ));
}

/// Create a copy of OutcomeState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutcomeSubmitterModelCopyWith<$Res> get submitter {
  
  return $OutcomeSubmitterModelCopyWith<$Res>(_self.submitter, (value) {
    return _then(_self.copyWith(submitter: value));
  });
}
}

/// @nodoc


class _Error implements OutcomeState {
  const _Error(this.message);
  

 final  String message;

/// Create a copy of OutcomeState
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
    return 'OutcomeState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class _$ErrorCopyWith<$Res> implements $OutcomeStateCopyWith<$Res> {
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

/// Create a copy of OutcomeState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(_Error(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
