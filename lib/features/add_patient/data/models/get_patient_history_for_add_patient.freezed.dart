// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_patient_history_for_add_patient.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPatientHistoryForAddPatientModelResponse {

 bool? get value;@JsonKey(name: 'ai_hint') String? get aiHint;@JsonKey(name: 'ai_voice_time') int? get aiVoiceTime; List<QuestionModel>? get data;
/// Create a copy of GetPatientHistoryForAddPatientModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPatientHistoryForAddPatientModelResponseCopyWith<GetPatientHistoryForAddPatientModelResponse> get copyWith => _$GetPatientHistoryForAddPatientModelResponseCopyWithImpl<GetPatientHistoryForAddPatientModelResponse>(this as GetPatientHistoryForAddPatientModelResponse, _$identity);

  /// Serializes this GetPatientHistoryForAddPatientModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPatientHistoryForAddPatientModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPatientHistoryForAddPatientModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.aiHint, _this.aiHint) || other.aiHint == _this.aiHint)&&(identical(other.aiVoiceTime, _this.aiVoiceTime) || other.aiVoiceTime == _this.aiVoiceTime)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPatientHistoryForAddPatientModelResponse;
  return Object.hash(runtimeType,_this.value,_this.aiHint,_this.aiVoiceTime,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as GetPatientHistoryForAddPatientModelResponse;
  return 'GetPatientHistoryForAddPatientModelResponse(value: ${_this.value}, aiHint: ${_this.aiHint}, aiVoiceTime: ${_this.aiVoiceTime}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetPatientHistoryForAddPatientModelResponseCopyWith<$Res>  {
  factory $GetPatientHistoryForAddPatientModelResponseCopyWith(GetPatientHistoryForAddPatientModelResponse value, $Res Function(GetPatientHistoryForAddPatientModelResponse) _then) = _$GetPatientHistoryForAddPatientModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value,@JsonKey(name: 'ai_hint') String? aiHint,@JsonKey(name: 'ai_voice_time') int? aiVoiceTime, List<QuestionModel>? data
});




}
/// @nodoc
class _$GetPatientHistoryForAddPatientModelResponseCopyWithImpl<$Res>
    implements $GetPatientHistoryForAddPatientModelResponseCopyWith<$Res> {
  _$GetPatientHistoryForAddPatientModelResponseCopyWithImpl(this._self, this._then);

  final GetPatientHistoryForAddPatientModelResponse _self;
  final $Res Function(GetPatientHistoryForAddPatientModelResponse) _then;

/// Create a copy of GetPatientHistoryForAddPatientModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? aiHint = freezed,Object? aiVoiceTime = freezed,Object? data = freezed,}) {
  return _then(GetPatientHistoryForAddPatientModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,aiHint: freezed == aiHint ? _self.aiHint : aiHint // ignore: cast_nullable_to_non_nullable
as String?,aiVoiceTime: freezed == aiVoiceTime ? _self.aiVoiceTime : aiVoiceTime // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetPatientHistoryForAddPatientModelResponse].
extension GetPatientHistoryForAddPatientModelResponsePatterns on GetPatientHistoryForAddPatientModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPatientHistoryForAddPatientModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPatientHistoryForAddPatientModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPatientHistoryForAddPatientModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPatientHistoryForAddPatientModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPatientHistoryForAddPatientModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPatientHistoryForAddPatientModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime,  List<QuestionModel>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPatientHistoryForAddPatientModelResponse() when $default != null:
return $default(_that.value,_that.aiHint,_that.aiVoiceTime,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime,  List<QuestionModel>? data)  $default,) {final _that = this;
switch (_that) {
case _GetPatientHistoryForAddPatientModelResponse():
return $default(_that.value,_that.aiHint,_that.aiVoiceTime,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime,  List<QuestionModel>? data)?  $default,) {final _that = this;
switch (_that) {
case _GetPatientHistoryForAddPatientModelResponse() when $default != null:
return $default(_that.value,_that.aiHint,_that.aiVoiceTime,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPatientHistoryForAddPatientModelResponse implements GetPatientHistoryForAddPatientModelResponse {
  const _GetPatientHistoryForAddPatientModelResponse({this.value, @JsonKey(name: 'ai_hint') this.aiHint, @JsonKey(name: 'ai_voice_time') this.aiVoiceTime,  List<QuestionModel>? data}): _data = data;
  factory _GetPatientHistoryForAddPatientModelResponse.fromJson(Map<String, dynamic> json) => _$GetPatientHistoryForAddPatientModelResponseFromJson(json);

@override final  bool? value;
@override@JsonKey(name: 'ai_hint') final  String? aiHint;
@override@JsonKey(name: 'ai_voice_time') final  int? aiVoiceTime;
 final  List<QuestionModel>? _data;
@override List<QuestionModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetPatientHistoryForAddPatientModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPatientHistoryForAddPatientModelResponseCopyWith<_GetPatientHistoryForAddPatientModelResponse> get copyWith => __$GetPatientHistoryForAddPatientModelResponseCopyWithImpl<_GetPatientHistoryForAddPatientModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPatientHistoryForAddPatientModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPatientHistoryForAddPatientModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.aiHint, aiHint) || other.aiHint == aiHint)&&(identical(other.aiVoiceTime, aiVoiceTime) || other.aiVoiceTime == aiVoiceTime)&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,aiHint,aiVoiceTime,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'GetPatientHistoryForAddPatientModelResponse(value: $value, aiHint: $aiHint, aiVoiceTime: $aiVoiceTime, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetPatientHistoryForAddPatientModelResponseCopyWith<$Res> implements $GetPatientHistoryForAddPatientModelResponseCopyWith<$Res> {
  factory _$GetPatientHistoryForAddPatientModelResponseCopyWith(_GetPatientHistoryForAddPatientModelResponse value, $Res Function(_GetPatientHistoryForAddPatientModelResponse) _then) = __$GetPatientHistoryForAddPatientModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value,@JsonKey(name: 'ai_hint') String? aiHint,@JsonKey(name: 'ai_voice_time') int? aiVoiceTime, List<QuestionModel>? data
});




}
/// @nodoc
class __$GetPatientHistoryForAddPatientModelResponseCopyWithImpl<$Res>
    implements _$GetPatientHistoryForAddPatientModelResponseCopyWith<$Res> {
  __$GetPatientHistoryForAddPatientModelResponseCopyWithImpl(this._self, this._then);

  final _GetPatientHistoryForAddPatientModelResponse _self;
  final $Res Function(_GetPatientHistoryForAddPatientModelResponse) _then;

/// Create a copy of GetPatientHistoryForAddPatientModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? aiHint = freezed,Object? aiVoiceTime = freezed,Object? data = freezed,}) {
  return _then(_GetPatientHistoryForAddPatientModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,aiHint: freezed == aiHint ? _self.aiHint : aiHint // ignore: cast_nullable_to_non_nullable
as String?,aiVoiceTime: freezed == aiVoiceTime ? _self.aiVoiceTime : aiVoiceTime // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,
  ));
}


}


/// @nodoc
mixin _$QuestionModel {

 int? get id; String? get question; List<dynamic>? get values; String? get type;@JsonKey(name: 'keyboard_type') String? get keyboardType; bool? get mandatory;@JsonKey(name: 'updated_at') String? get updatedAt;@JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson) dynamic get answer;@JsonKey(name: 'depends_on_question_id') int? get dependsOnQuestionId;@JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson) Map<String, List<String>>? get valuesByParent;@JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson) Map<String, String>? get optionCodes;@JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson) Map<String, Map<String, String>>? get optionLabels;@JsonKey(fromJson: _mapFromJson) Map<String, dynamic>? get validation;@JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson) Map<String, dynamic>? get validationByParent;
/// Create a copy of QuestionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuestionModelCopyWith<QuestionModel> get copyWith => _$QuestionModelCopyWithImpl<QuestionModel>(this as QuestionModel, _$identity);

  /// Serializes this QuestionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuestionModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuestionModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.question, _this.question) || other.question == _this.question)&&const DeepCollectionEquality().equals(other.values, _this.values)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.keyboardType, _this.keyboardType) || other.keyboardType == _this.keyboardType)&&(identical(other.mandatory, _this.mandatory) || other.mandatory == _this.mandatory)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.answer, _this.answer)&&(identical(other.dependsOnQuestionId, _this.dependsOnQuestionId) || other.dependsOnQuestionId == _this.dependsOnQuestionId)&&const DeepCollectionEquality().equals(other.valuesByParent, _this.valuesByParent)&&const DeepCollectionEquality().equals(other.optionCodes, _this.optionCodes)&&const DeepCollectionEquality().equals(other.optionLabels, _this.optionLabels)&&const DeepCollectionEquality().equals(other.validation, _this.validation)&&const DeepCollectionEquality().equals(other.validationByParent, _this.validationByParent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuestionModel;
  return Object.hash(runtimeType,_this.id,_this.question,const DeepCollectionEquality().hash(_this.values),_this.type,_this.keyboardType,_this.mandatory,_this.updatedAt,const DeepCollectionEquality().hash(_this.answer),_this.dependsOnQuestionId,const DeepCollectionEquality().hash(_this.valuesByParent),const DeepCollectionEquality().hash(_this.optionCodes),const DeepCollectionEquality().hash(_this.optionLabels),const DeepCollectionEquality().hash(_this.validation),const DeepCollectionEquality().hash(_this.validationByParent));
}

@override
String toString() {
  final _this = this as QuestionModel;
  return 'QuestionModel(id: ${_this.id}, question: ${_this.question}, values: ${_this.values}, type: ${_this.type}, keyboardType: ${_this.keyboardType}, mandatory: ${_this.mandatory}, updatedAt: ${_this.updatedAt}, answer: ${_this.answer}, dependsOnQuestionId: ${_this.dependsOnQuestionId}, valuesByParent: ${_this.valuesByParent}, optionCodes: ${_this.optionCodes}, optionLabels: ${_this.optionLabels}, validation: ${_this.validation}, validationByParent: ${_this.validationByParent})';
}


}

/// @nodoc
abstract mixin class $QuestionModelCopyWith<$Res>  {
  factory $QuestionModelCopyWith(QuestionModel value, $Res Function(QuestionModel) _then) = _$QuestionModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? question, List<dynamic>? values, String? type,@JsonKey(name: 'keyboard_type') String? keyboardType, bool? mandatory,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson) dynamic answer,@JsonKey(name: 'depends_on_question_id') int? dependsOnQuestionId,@JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson) Map<String, List<String>>? valuesByParent,@JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson) Map<String, String>? optionCodes,@JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson) Map<String, Map<String, String>>? optionLabels,@JsonKey(fromJson: _mapFromJson) Map<String, dynamic>? validation,@JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson) Map<String, dynamic>? validationByParent
});




}
/// @nodoc
class _$QuestionModelCopyWithImpl<$Res>
    implements $QuestionModelCopyWith<$Res> {
  _$QuestionModelCopyWithImpl(this._self, this._then);

  final QuestionModel _self;
  final $Res Function(QuestionModel) _then;

/// Create a copy of QuestionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? question = freezed,Object? values = freezed,Object? type = freezed,Object? keyboardType = freezed,Object? mandatory = freezed,Object? updatedAt = freezed,Object? answer = freezed,Object? dependsOnQuestionId = freezed,Object? valuesByParent = freezed,Object? optionCodes = freezed,Object? optionLabels = freezed,Object? validation = freezed,Object? validationByParent = freezed,}) {
  return _then(QuestionModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String?,values: freezed == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as List<dynamic>?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,keyboardType: freezed == keyboardType ? _self.keyboardType : keyboardType // ignore: cast_nullable_to_non_nullable
as String?,mandatory: freezed == mandatory ? _self.mandatory : mandatory // ignore: cast_nullable_to_non_nullable
as bool?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as dynamic,dependsOnQuestionId: freezed == dependsOnQuestionId ? _self.dependsOnQuestionId : dependsOnQuestionId // ignore: cast_nullable_to_non_nullable
as int?,valuesByParent: freezed == valuesByParent ? _self.valuesByParent : valuesByParent // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>?,optionCodes: freezed == optionCodes ? _self.optionCodes : optionCodes // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,optionLabels: freezed == optionLabels ? _self.optionLabels : optionLabels // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>?,validation: freezed == validation ? _self.validation : validation // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,validationByParent: freezed == validationByParent ? _self.validationByParent : validationByParent // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [QuestionModel].
extension QuestionModelPatterns on QuestionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuestionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuestionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuestionModel value)  $default,){
final _that = this;
switch (_that) {
case _QuestionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuestionModel value)?  $default,){
final _that = this;
switch (_that) {
case _QuestionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? question,  List<dynamic>? values,  String? type, @JsonKey(name: 'keyboard_type')  String? keyboardType,  bool? mandatory, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)  dynamic answer, @JsonKey(name: 'depends_on_question_id')  int? dependsOnQuestionId, @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)  Map<String, List<String>>? valuesByParent, @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)  Map<String, String>? optionCodes, @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)  Map<String, Map<String, String>>? optionLabels, @JsonKey(fromJson: _mapFromJson)  Map<String, dynamic>? validation, @JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson)  Map<String, dynamic>? validationByParent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuestionModel() when $default != null:
return $default(_that.id,_that.question,_that.values,_that.type,_that.keyboardType,_that.mandatory,_that.updatedAt,_that.answer,_that.dependsOnQuestionId,_that.valuesByParent,_that.optionCodes,_that.optionLabels,_that.validation,_that.validationByParent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? question,  List<dynamic>? values,  String? type, @JsonKey(name: 'keyboard_type')  String? keyboardType,  bool? mandatory, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)  dynamic answer, @JsonKey(name: 'depends_on_question_id')  int? dependsOnQuestionId, @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)  Map<String, List<String>>? valuesByParent, @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)  Map<String, String>? optionCodes, @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)  Map<String, Map<String, String>>? optionLabels, @JsonKey(fromJson: _mapFromJson)  Map<String, dynamic>? validation, @JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson)  Map<String, dynamic>? validationByParent)  $default,) {final _that = this;
switch (_that) {
case _QuestionModel():
return $default(_that.id,_that.question,_that.values,_that.type,_that.keyboardType,_that.mandatory,_that.updatedAt,_that.answer,_that.dependsOnQuestionId,_that.valuesByParent,_that.optionCodes,_that.optionLabels,_that.validation,_that.validationByParent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? question,  List<dynamic>? values,  String? type, @JsonKey(name: 'keyboard_type')  String? keyboardType,  bool? mandatory, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)  dynamic answer, @JsonKey(name: 'depends_on_question_id')  int? dependsOnQuestionId, @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)  Map<String, List<String>>? valuesByParent, @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)  Map<String, String>? optionCodes, @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)  Map<String, Map<String, String>>? optionLabels, @JsonKey(fromJson: _mapFromJson)  Map<String, dynamic>? validation, @JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson)  Map<String, dynamic>? validationByParent)?  $default,) {final _that = this;
switch (_that) {
case _QuestionModel() when $default != null:
return $default(_that.id,_that.question,_that.values,_that.type,_that.keyboardType,_that.mandatory,_that.updatedAt,_that.answer,_that.dependsOnQuestionId,_that.valuesByParent,_that.optionCodes,_that.optionLabels,_that.validation,_that.validationByParent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuestionModel implements QuestionModel {
  const _QuestionModel({this.id, this.question,  List<dynamic>? values, this.type, @JsonKey(name: 'keyboard_type') this.keyboardType, this.mandatory, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson) this.answer, @JsonKey(name: 'depends_on_question_id') this.dependsOnQuestionId, @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)  Map<String, List<String>>? valuesByParent, @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)  Map<String, String>? optionCodes, @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)  Map<String, Map<String, String>>? optionLabels, @JsonKey(fromJson: _mapFromJson)  Map<String, dynamic>? validation, @JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson)  Map<String, dynamic>? validationByParent}): _values = values,_valuesByParent = valuesByParent,_optionCodes = optionCodes,_optionLabels = optionLabels,_validation = validation,_validationByParent = validationByParent;
  factory _QuestionModel.fromJson(Map<String, dynamic> json) => _$QuestionModelFromJson(json);

@override final  int? id;
@override final  String? question;
 final  List<dynamic>? _values;
@override List<dynamic>? get values {
  final value = _values;
  if (value == null) return null;
  if (_values is EqualUnmodifiableListView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? type;
@override@JsonKey(name: 'keyboard_type') final  String? keyboardType;
@override final  bool? mandatory;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override@JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson) final  dynamic answer;
@override@JsonKey(name: 'depends_on_question_id') final  int? dependsOnQuestionId;
 final  Map<String, List<String>>? _valuesByParent;
@override@JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson) Map<String, List<String>>? get valuesByParent {
  final value = _valuesByParent;
  if (value == null) return null;
  if (_valuesByParent is EqualUnmodifiableMapView) return _valuesByParent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, String>? _optionCodes;
@override@JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson) Map<String, String>? get optionCodes {
  final value = _optionCodes;
  if (value == null) return null;
  if (_optionCodes is EqualUnmodifiableMapView) return _optionCodes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, Map<String, String>>? _optionLabels;
@override@JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson) Map<String, Map<String, String>>? get optionLabels {
  final value = _optionLabels;
  if (value == null) return null;
  if (_optionLabels is EqualUnmodifiableMapView) return _optionLabels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _validation;
@override@JsonKey(fromJson: _mapFromJson) Map<String, dynamic>? get validation {
  final value = _validation;
  if (value == null) return null;
  if (_validation is EqualUnmodifiableMapView) return _validation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

 final  Map<String, dynamic>? _validationByParent;
@override@JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson) Map<String, dynamic>? get validationByParent {
  final value = _validationByParent;
  if (value == null) return null;
  if (_validationByParent is EqualUnmodifiableMapView) return _validationByParent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of QuestionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuestionModelCopyWith<_QuestionModel> get copyWith => __$QuestionModelCopyWithImpl<_QuestionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuestionModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuestionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.question, question) || other.question == question)&&const DeepCollectionEquality().equals(other.values, _values)&&(identical(other.type, type) || other.type == type)&&(identical(other.keyboardType, keyboardType) || other.keyboardType == keyboardType)&&(identical(other.mandatory, mandatory) || other.mandatory == mandatory)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.answer, answer)&&(identical(other.dependsOnQuestionId, dependsOnQuestionId) || other.dependsOnQuestionId == dependsOnQuestionId)&&const DeepCollectionEquality().equals(other.valuesByParent, _valuesByParent)&&const DeepCollectionEquality().equals(other.optionCodes, _optionCodes)&&const DeepCollectionEquality().equals(other.optionLabels, _optionLabels)&&const DeepCollectionEquality().equals(other.validation, _validation)&&const DeepCollectionEquality().equals(other.validationByParent, _validationByParent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,question,const DeepCollectionEquality().hash(_values),type,keyboardType,mandatory,updatedAt,const DeepCollectionEquality().hash(answer),dependsOnQuestionId,const DeepCollectionEquality().hash(_valuesByParent),const DeepCollectionEquality().hash(_optionCodes),const DeepCollectionEquality().hash(_optionLabels),const DeepCollectionEquality().hash(_validation),const DeepCollectionEquality().hash(_validationByParent));
}

@override
String toString() {
    return 'QuestionModel(id: $id, question: $question, values: $values, type: $type, keyboardType: $keyboardType, mandatory: $mandatory, updatedAt: $updatedAt, answer: $answer, dependsOnQuestionId: $dependsOnQuestionId, valuesByParent: $valuesByParent, optionCodes: $optionCodes, optionLabels: $optionLabels, validation: $validation, validationByParent: $validationByParent)';
}


}

/// @nodoc
abstract mixin class _$QuestionModelCopyWith<$Res> implements $QuestionModelCopyWith<$Res> {
  factory _$QuestionModelCopyWith(_QuestionModel value, $Res Function(_QuestionModel) _then) = __$QuestionModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? question, List<dynamic>? values, String? type,@JsonKey(name: 'keyboard_type') String? keyboardType, bool? mandatory,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson) dynamic answer,@JsonKey(name: 'depends_on_question_id') int? dependsOnQuestionId,@JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson) Map<String, List<String>>? valuesByParent,@JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson) Map<String, String>? optionCodes,@JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson) Map<String, Map<String, String>>? optionLabels,@JsonKey(fromJson: _mapFromJson) Map<String, dynamic>? validation,@JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson) Map<String, dynamic>? validationByParent
});




}
/// @nodoc
class __$QuestionModelCopyWithImpl<$Res>
    implements _$QuestionModelCopyWith<$Res> {
  __$QuestionModelCopyWithImpl(this._self, this._then);

  final _QuestionModel _self;
  final $Res Function(_QuestionModel) _then;

/// Create a copy of QuestionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? question = freezed,Object? values = freezed,Object? type = freezed,Object? keyboardType = freezed,Object? mandatory = freezed,Object? updatedAt = freezed,Object? answer = freezed,Object? dependsOnQuestionId = freezed,Object? valuesByParent = freezed,Object? optionCodes = freezed,Object? optionLabels = freezed,Object? validation = freezed,Object? validationByParent = freezed,}) {
  return _then(_QuestionModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String?,values: freezed == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as List<dynamic>?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,keyboardType: freezed == keyboardType ? _self.keyboardType : keyboardType // ignore: cast_nullable_to_non_nullable
as String?,mandatory: freezed == mandatory ? _self.mandatory : mandatory // ignore: cast_nullable_to_non_nullable
as bool?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as dynamic,dependsOnQuestionId: freezed == dependsOnQuestionId ? _self.dependsOnQuestionId : dependsOnQuestionId // ignore: cast_nullable_to_non_nullable
as int?,valuesByParent: freezed == valuesByParent ? _self._valuesByParent : valuesByParent // ignore: cast_nullable_to_non_nullable
as Map<String, List<String>>?,optionCodes: freezed == optionCodes ? _self._optionCodes : optionCodes // ignore: cast_nullable_to_non_nullable
as Map<String, String>?,optionLabels: freezed == optionLabels ? _self._optionLabels : optionLabels // ignore: cast_nullable_to_non_nullable
as Map<String, Map<String, String>>?,validation: freezed == validation ? _self._validation : validation // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,validationByParent: freezed == validationByParent ? _self._validationByParent : validationByParent // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
