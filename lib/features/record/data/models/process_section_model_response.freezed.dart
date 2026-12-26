// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'process_section_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProcessSectionModelResponse {

@JsonKey(name: 'extracted_text') String? get extractedText; List<QuestionModel>? get data;/// v4: what the doctor should look at before saving
/// ([{question_id, index, code}]; see AiSectionReport).
 List<Map<String, dynamic>>? get checks;/// v4: a photo or PDF was not read to its end.
@JsonKey(name: 'reading_incomplete') bool? get readingIncomplete;
/// Create a copy of ProcessSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProcessSectionModelResponseCopyWith<ProcessSectionModelResponse> get copyWith => _$ProcessSectionModelResponseCopyWithImpl<ProcessSectionModelResponse>(this as ProcessSectionModelResponse, _$identity);

  /// Serializes this ProcessSectionModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProcessSectionModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProcessSectionModelResponse&&(identical(other.extractedText, _this.extractedText) || other.extractedText == _this.extractedText)&&const DeepCollectionEquality().equals(other.data, _this.data)&&const DeepCollectionEquality().equals(other.checks, _this.checks)&&(identical(other.readingIncomplete, _this.readingIncomplete) || other.readingIncomplete == _this.readingIncomplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProcessSectionModelResponse;
  return Object.hash(runtimeType,_this.extractedText,const DeepCollectionEquality().hash(_this.data),const DeepCollectionEquality().hash(_this.checks),_this.readingIncomplete);
}

@override
String toString() {
  final _this = this as ProcessSectionModelResponse;
  return 'ProcessSectionModelResponse(extractedText: ${_this.extractedText}, data: ${_this.data}, checks: ${_this.checks}, readingIncomplete: ${_this.readingIncomplete})';
}


}

/// @nodoc
abstract mixin class $ProcessSectionModelResponseCopyWith<$Res>  {
  factory $ProcessSectionModelResponseCopyWith(ProcessSectionModelResponse value, $Res Function(ProcessSectionModelResponse) _then) = _$ProcessSectionModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'extracted_text') String? extractedText, List<QuestionModel>? data, List<Map<String, dynamic>>? checks,@JsonKey(name: 'reading_incomplete') bool? readingIncomplete
});




}
/// @nodoc
class _$ProcessSectionModelResponseCopyWithImpl<$Res>
    implements $ProcessSectionModelResponseCopyWith<$Res> {
  _$ProcessSectionModelResponseCopyWithImpl(this._self, this._then);

  final ProcessSectionModelResponse _self;
  final $Res Function(ProcessSectionModelResponse) _then;

/// Create a copy of ProcessSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? extractedText = freezed,Object? data = freezed,Object? checks = freezed,Object? readingIncomplete = freezed,}) {
  return _then(ProcessSectionModelResponse(
extractedText: freezed == extractedText ? _self.extractedText : extractedText // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,checks: freezed == checks ? _self.checks : checks // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,readingIncomplete: freezed == readingIncomplete ? _self.readingIncomplete : readingIncomplete // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProcessSectionModelResponse].
extension ProcessSectionModelResponsePatterns on ProcessSectionModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProcessSectionModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProcessSectionModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProcessSectionModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ProcessSectionModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProcessSectionModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ProcessSectionModelResponse() when $default != null:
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
case _ProcessSectionModelResponse() when $default != null:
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
case _ProcessSectionModelResponse():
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
case _ProcessSectionModelResponse() when $default != null:
return $default(_that.extractedText,_that.data,_that.checks,_that.readingIncomplete);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProcessSectionModelResponse implements ProcessSectionModelResponse {
  const _ProcessSectionModelResponse({@JsonKey(name: 'extracted_text') this.extractedText,  List<QuestionModel>? data,  List<Map<String, dynamic>>? checks, @JsonKey(name: 'reading_incomplete') this.readingIncomplete}): _data = data,_checks = checks;
  factory _ProcessSectionModelResponse.fromJson(Map<String, dynamic> json) => _$ProcessSectionModelResponseFromJson(json);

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

/// Create a copy of ProcessSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProcessSectionModelResponseCopyWith<_ProcessSectionModelResponse> get copyWith => __$ProcessSectionModelResponseCopyWithImpl<_ProcessSectionModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProcessSectionModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProcessSectionModelResponse&&(identical(other.extractedText, extractedText) || other.extractedText == extractedText)&&const DeepCollectionEquality().equals(other.data, _data)&&const DeepCollectionEquality().equals(other.checks, _checks)&&(identical(other.readingIncomplete, readingIncomplete) || other.readingIncomplete == readingIncomplete));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,extractedText,const DeepCollectionEquality().hash(_data),const DeepCollectionEquality().hash(_checks),readingIncomplete);
}

@override
String toString() {
    return 'ProcessSectionModelResponse(extractedText: $extractedText, data: $data, checks: $checks, readingIncomplete: $readingIncomplete)';
}


}

/// @nodoc
abstract mixin class _$ProcessSectionModelResponseCopyWith<$Res> implements $ProcessSectionModelResponseCopyWith<$Res> {
  factory _$ProcessSectionModelResponseCopyWith(_ProcessSectionModelResponse value, $Res Function(_ProcessSectionModelResponse) _then) = __$ProcessSectionModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'extracted_text') String? extractedText, List<QuestionModel>? data, List<Map<String, dynamic>>? checks,@JsonKey(name: 'reading_incomplete') bool? readingIncomplete
});




}
/// @nodoc
class __$ProcessSectionModelResponseCopyWithImpl<$Res>
    implements _$ProcessSectionModelResponseCopyWith<$Res> {
  __$ProcessSectionModelResponseCopyWithImpl(this._self, this._then);

  final _ProcessSectionModelResponse _self;
  final $Res Function(_ProcessSectionModelResponse) _then;

/// Create a copy of ProcessSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? extractedText = freezed,Object? data = freezed,Object? checks = freezed,Object? readingIncomplete = freezed,}) {
  return _then(_ProcessSectionModelResponse(
extractedText: freezed == extractedText ? _self.extractedText : extractedText // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,checks: freezed == checks ? _self._checks : checks // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,readingIncomplete: freezed == readingIncomplete ? _self.readingIncomplete : readingIncomplete // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
