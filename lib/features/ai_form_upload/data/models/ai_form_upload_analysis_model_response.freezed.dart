// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_form_upload_analysis_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AiFormUploadAnalysisModelResponse {

@JsonKey(name: 'extracted_text') String? get extractedText; List<QuestionModel>? get data;/// v4: what the doctor should look at before saving
/// ([{question_id, index, code}]; see AiSectionReport).
 List<Map<String, dynamic>>? get checks;/// v4: a photo or PDF was not read to its end.
@JsonKey(name: 'reading_incomplete') bool? get readingIncomplete;
/// Create a copy of AiFormUploadAnalysisModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiFormUploadAnalysisModelResponseCopyWith<AiFormUploadAnalysisModelResponse> get copyWith => _$AiFormUploadAnalysisModelResponseCopyWithImpl<AiFormUploadAnalysisModelResponse>(this as AiFormUploadAnalysisModelResponse, _$identity);

  /// Serializes this AiFormUploadAnalysisModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AiFormUploadAnalysisModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFormUploadAnalysisModelResponse&&(identical(other.extractedText, _this.extractedText) || other.extractedText == _this.extractedText)&&const DeepCollectionEquality().equals(other.data, _this.data)&&const DeepCollectionEquality().equals(other.checks, _this.checks)&&(identical(other.readingIncomplete, _this.readingIncomplete) || other.readingIncomplete == _this.readingIncomplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AiFormUploadAnalysisModelResponse;
  return Object.hash(runtimeType,_this.extractedText,const DeepCollectionEquality().hash(_this.data),const DeepCollectionEquality().hash(_this.checks),_this.readingIncomplete);
}

@override
String toString() {
  final _this = this as AiFormUploadAnalysisModelResponse;
  return 'AiFormUploadAnalysisModelResponse(extractedText: ${_this.extractedText}, data: ${_this.data}, checks: ${_this.checks}, readingIncomplete: ${_this.readingIncomplete})';
}


}

/// @nodoc
abstract mixin class $AiFormUploadAnalysisModelResponseCopyWith<$Res>  {
  factory $AiFormUploadAnalysisModelResponseCopyWith(AiFormUploadAnalysisModelResponse value, $Res Function(AiFormUploadAnalysisModelResponse) _then) = _$AiFormUploadAnalysisModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'extracted_text') String? extractedText, List<QuestionModel>? data, List<Map<String, dynamic>>? checks,@JsonKey(name: 'reading_incomplete') bool? readingIncomplete
});




}
/// @nodoc
class _$AiFormUploadAnalysisModelResponseCopyWithImpl<$Res>
    implements $AiFormUploadAnalysisModelResponseCopyWith<$Res> {
  _$AiFormUploadAnalysisModelResponseCopyWithImpl(this._self, this._then);

  final AiFormUploadAnalysisModelResponse _self;
  final $Res Function(AiFormUploadAnalysisModelResponse) _then;

/// Create a copy of AiFormUploadAnalysisModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? extractedText = freezed,Object? data = freezed,Object? checks = freezed,Object? readingIncomplete = freezed,}) {
  return _then(AiFormUploadAnalysisModelResponse(
extractedText: freezed == extractedText ? _self.extractedText : extractedText // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,checks: freezed == checks ? _self.checks : checks // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,readingIncomplete: freezed == readingIncomplete ? _self.readingIncomplete : readingIncomplete // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [AiFormUploadAnalysisModelResponse].
extension AiFormUploadAnalysisModelResponsePatterns on AiFormUploadAnalysisModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiFormUploadAnalysisModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiFormUploadAnalysisModelResponse() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiFormUploadAnalysisModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AiFormUploadAnalysisModelResponse():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiFormUploadAnalysisModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AiFormUploadAnalysisModelResponse() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'extracted_text')  String? extractedText,  List<QuestionModel>? data,  List<Map<String, dynamic>>? checks, @JsonKey(name: 'reading_incomplete')  bool? readingIncomplete)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiFormUploadAnalysisModelResponse() when $default != null:
return $default(_that.extractedText,_that.data,_that.checks,_that.readingIncomplete);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'extracted_text')  String? extractedText,  List<QuestionModel>? data,  List<Map<String, dynamic>>? checks, @JsonKey(name: 'reading_incomplete')  bool? readingIncomplete)  $default,) {final _that = this;
switch (_that) {
case _AiFormUploadAnalysisModelResponse():
return $default(_that.extractedText,_that.data,_that.checks,_that.readingIncomplete);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'extracted_text')  String? extractedText,  List<QuestionModel>? data,  List<Map<String, dynamic>>? checks, @JsonKey(name: 'reading_incomplete')  bool? readingIncomplete)?  $default,) {final _that = this;
switch (_that) {
case _AiFormUploadAnalysisModelResponse() when $default != null:
return $default(_that.extractedText,_that.data,_that.checks,_that.readingIncomplete);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AiFormUploadAnalysisModelResponse implements AiFormUploadAnalysisModelResponse {
  const _AiFormUploadAnalysisModelResponse({@JsonKey(name: 'extracted_text') this.extractedText,  List<QuestionModel>? data,  List<Map<String, dynamic>>? checks, @JsonKey(name: 'reading_incomplete') this.readingIncomplete}): _data = data,_checks = checks;
  factory _AiFormUploadAnalysisModelResponse.fromJson(Map<String, dynamic> json) => _$AiFormUploadAnalysisModelResponseFromJson(json);

@override@JsonKey(name: 'extracted_text') final  String? extractedText;
 final  List<QuestionModel>? _data;
@override List<QuestionModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// v4: what the doctor should look at before saving
/// ([{question_id, index, code}]; see AiSectionReport).
 final  List<Map<String, dynamic>>? _checks;
/// v4: what the doctor should look at before saving
/// ([{question_id, index, code}]; see AiSectionReport).
@override List<Map<String, dynamic>>? get checks {
  final value = _checks;
  if (value == null) return null;
  if (_checks is EqualUnmodifiableListView) return _checks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// v4: a photo or PDF was not read to its end.
@override@JsonKey(name: 'reading_incomplete') final  bool? readingIncomplete;

/// Create a copy of AiFormUploadAnalysisModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiFormUploadAnalysisModelResponseCopyWith<_AiFormUploadAnalysisModelResponse> get copyWith => __$AiFormUploadAnalysisModelResponseCopyWithImpl<_AiFormUploadAnalysisModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AiFormUploadAnalysisModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiFormUploadAnalysisModelResponse&&(identical(other.extractedText, extractedText) || other.extractedText == extractedText)&&const DeepCollectionEquality().equals(other.data, _data)&&const DeepCollectionEquality().equals(other.checks, _checks)&&(identical(other.readingIncomplete, readingIncomplete) || other.readingIncomplete == readingIncomplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,extractedText,const DeepCollectionEquality().hash(_data),const DeepCollectionEquality().hash(_checks),readingIncomplete);
}

@override
String toString() {
    return 'AiFormUploadAnalysisModelResponse(extractedText: $extractedText, data: $data, checks: $checks, readingIncomplete: $readingIncomplete)';
}


}

/// @nodoc
abstract mixin class _$AiFormUploadAnalysisModelResponseCopyWith<$Res> implements $AiFormUploadAnalysisModelResponseCopyWith<$Res> {
  factory _$AiFormUploadAnalysisModelResponseCopyWith(_AiFormUploadAnalysisModelResponse value, $Res Function(_AiFormUploadAnalysisModelResponse) _then) = __$AiFormUploadAnalysisModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'extracted_text') String? extractedText, List<QuestionModel>? data, List<Map<String, dynamic>>? checks,@JsonKey(name: 'reading_incomplete') bool? readingIncomplete
});




}
/// @nodoc
class __$AiFormUploadAnalysisModelResponseCopyWithImpl<$Res>
    implements _$AiFormUploadAnalysisModelResponseCopyWith<$Res> {
  __$AiFormUploadAnalysisModelResponseCopyWithImpl(this._self, this._then);

  final _AiFormUploadAnalysisModelResponse _self;
  final $Res Function(_AiFormUploadAnalysisModelResponse) _then;

/// Create a copy of AiFormUploadAnalysisModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? extractedText = freezed,Object? data = freezed,Object? checks = freezed,Object? readingIncomplete = freezed,}) {
  return _then(_AiFormUploadAnalysisModelResponse(
extractedText: freezed == extractedText ? _self.extractedText : extractedText // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,checks: freezed == checks ? _self._checks : checks // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,readingIncomplete: freezed == readingIncomplete ? _self.readingIncomplete : readingIncomplete // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
