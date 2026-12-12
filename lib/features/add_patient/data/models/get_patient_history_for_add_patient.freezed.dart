// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_patient_history_for_add_patient.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

GetPatientHistoryForAddPatientModelResponse
    _$GetPatientHistoryForAddPatientModelResponseFromJson(
        Map<String, dynamic> json) {
  return _GetPatientHistoryForAddPatientModelResponse.fromJson(json);
}

/// @nodoc
mixin _$GetPatientHistoryForAddPatientModelResponse {
  bool? get value => throw _privateConstructorUsedError;
  @JsonKey(name: 'ai_hint')
  String? get aiHint => throw _privateConstructorUsedError;
  @JsonKey(name: 'ai_voice_time')
  int? get aiVoiceTime => throw _privateConstructorUsedError;
  List<QuestionModel>? get data => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GetPatientHistoryForAddPatientModelResponseCopyWith<
          GetPatientHistoryForAddPatientModelResponse>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GetPatientHistoryForAddPatientModelResponseCopyWith<$Res> {
  factory $GetPatientHistoryForAddPatientModelResponseCopyWith(
          GetPatientHistoryForAddPatientModelResponse value,
          $Res Function(GetPatientHistoryForAddPatientModelResponse) then) =
      _$GetPatientHistoryForAddPatientModelResponseCopyWithImpl<$Res,
          GetPatientHistoryForAddPatientModelResponse>;
  @useResult
  $Res call(
      {bool? value,
      @JsonKey(name: 'ai_hint') String? aiHint,
      @JsonKey(name: 'ai_voice_time') int? aiVoiceTime,
      List<QuestionModel>? data});
}

/// @nodoc
class _$GetPatientHistoryForAddPatientModelResponseCopyWithImpl<$Res,
        $Val extends GetPatientHistoryForAddPatientModelResponse>
    implements $GetPatientHistoryForAddPatientModelResponseCopyWith<$Res> {
  _$GetPatientHistoryForAddPatientModelResponseCopyWithImpl(
      this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = freezed,
    Object? aiHint = freezed,
    Object? aiVoiceTime = freezed,
    Object? data = freezed,
  }) {
    return _then(_value.copyWith(
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as bool?,
      aiHint: freezed == aiHint
          ? _value.aiHint
          : aiHint // ignore: cast_nullable_to_non_nullable
              as String?,
      aiVoiceTime: freezed == aiVoiceTime
          ? _value.aiVoiceTime
          : aiVoiceTime // ignore: cast_nullable_to_non_nullable
              as int?,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<QuestionModel>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GetPatientHistoryForAddPatientModelResponseImplCopyWith<$Res>
    implements $GetPatientHistoryForAddPatientModelResponseCopyWith<$Res> {
  factory _$$GetPatientHistoryForAddPatientModelResponseImplCopyWith(
          _$GetPatientHistoryForAddPatientModelResponseImpl value,
          $Res Function(_$GetPatientHistoryForAddPatientModelResponseImpl)
              then) =
      __$$GetPatientHistoryForAddPatientModelResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool? value,
      @JsonKey(name: 'ai_hint') String? aiHint,
      @JsonKey(name: 'ai_voice_time') int? aiVoiceTime,
      List<QuestionModel>? data});
}

/// @nodoc
class __$$GetPatientHistoryForAddPatientModelResponseImplCopyWithImpl<$Res>
    extends _$GetPatientHistoryForAddPatientModelResponseCopyWithImpl<$Res,
        _$GetPatientHistoryForAddPatientModelResponseImpl>
    implements
        _$$GetPatientHistoryForAddPatientModelResponseImplCopyWith<$Res> {
  __$$GetPatientHistoryForAddPatientModelResponseImplCopyWithImpl(
      _$GetPatientHistoryForAddPatientModelResponseImpl _value,
      $Res Function(_$GetPatientHistoryForAddPatientModelResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = freezed,
    Object? aiHint = freezed,
    Object? aiVoiceTime = freezed,
    Object? data = freezed,
  }) {
    return _then(_$GetPatientHistoryForAddPatientModelResponseImpl(
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as bool?,
      aiHint: freezed == aiHint
          ? _value.aiHint
          : aiHint // ignore: cast_nullable_to_non_nullable
              as String?,
      aiVoiceTime: freezed == aiVoiceTime
          ? _value.aiVoiceTime
          : aiVoiceTime // ignore: cast_nullable_to_non_nullable
              as int?,
      data: freezed == data
          ? _value._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<QuestionModel>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GetPatientHistoryForAddPatientModelResponseImpl
    implements _GetPatientHistoryForAddPatientModelResponse {
  const _$GetPatientHistoryForAddPatientModelResponseImpl(
      {this.value,
      @JsonKey(name: 'ai_hint') this.aiHint,
      @JsonKey(name: 'ai_voice_time') this.aiVoiceTime,
      final List<QuestionModel>? data})
      : _data = data;

  factory _$GetPatientHistoryForAddPatientModelResponseImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$GetPatientHistoryForAddPatientModelResponseImplFromJson(json);

  @override
  final bool? value;
  @override
  @JsonKey(name: 'ai_hint')
  final String? aiHint;
  @override
  @JsonKey(name: 'ai_voice_time')
  final int? aiVoiceTime;
  final List<QuestionModel>? _data;
  @override
  List<QuestionModel>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'GetPatientHistoryForAddPatientModelResponse(value: $value, aiHint: $aiHint, aiVoiceTime: $aiVoiceTime, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GetPatientHistoryForAddPatientModelResponseImpl &&
            (identical(other.value, value) || other.value == value) &&
            (identical(other.aiHint, aiHint) || other.aiHint == aiHint) &&
            (identical(other.aiVoiceTime, aiVoiceTime) ||
                other.aiVoiceTime == aiVoiceTime) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, value, aiHint, aiVoiceTime,
      const DeepCollectionEquality().hash(_data));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$GetPatientHistoryForAddPatientModelResponseImplCopyWith<
          _$GetPatientHistoryForAddPatientModelResponseImpl>
      get copyWith =>
          __$$GetPatientHistoryForAddPatientModelResponseImplCopyWithImpl<
                  _$GetPatientHistoryForAddPatientModelResponseImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GetPatientHistoryForAddPatientModelResponseImplToJson(
      this,
    );
  }
}

abstract class _GetPatientHistoryForAddPatientModelResponse
    implements GetPatientHistoryForAddPatientModelResponse {
  const factory _GetPatientHistoryForAddPatientModelResponse(
          {final bool? value,
          @JsonKey(name: 'ai_hint') final String? aiHint,
          @JsonKey(name: 'ai_voice_time') final int? aiVoiceTime,
          final List<QuestionModel>? data}) =
      _$GetPatientHistoryForAddPatientModelResponseImpl;

  factory _GetPatientHistoryForAddPatientModelResponse.fromJson(
          Map<String, dynamic> json) =
      _$GetPatientHistoryForAddPatientModelResponseImpl.fromJson;

  @override
  bool? get value;
  @override
  @JsonKey(name: 'ai_hint')
  String? get aiHint;
  @override
  @JsonKey(name: 'ai_voice_time')
  int? get aiVoiceTime;
  @override
  List<QuestionModel>? get data;
  @override
  @JsonKey(ignore: true)
  _$$GetPatientHistoryForAddPatientModelResponseImplCopyWith<
          _$GetPatientHistoryForAddPatientModelResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}

QuestionModel _$QuestionModelFromJson(Map<String, dynamic> json) {
  return _QuestionModel.fromJson(json);
}

/// @nodoc
mixin _$QuestionModel {
  int? get id => throw _privateConstructorUsedError;
  String? get question => throw _privateConstructorUsedError;
  List<dynamic>? get values => throw _privateConstructorUsedError;
  String? get type => throw _privateConstructorUsedError;
  @JsonKey(name: 'keyboard_type')
  String? get keyboardType => throw _privateConstructorUsedError;
  bool? get mandatory => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  String? get updatedAt => throw _privateConstructorUsedError;
  @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)
  dynamic get answer => throw _privateConstructorUsedError;
  @JsonKey(name: 'depends_on_question_id')
  int? get dependsOnQuestionId => throw _privateConstructorUsedError;
  @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)
  Map<String, List<String>>? get valuesByParent =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)
  Map<String, String>? get optionCodes => throw _privateConstructorUsedError;
  @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)
  Map<String, Map<String, String>>? get optionLabels =>
      throw _privateConstructorUsedError;
  @JsonKey(fromJson: _mapFromJson)
  Map<String, dynamic>? get validation => throw _privateConstructorUsedError;
  @JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson)
  Map<String, dynamic>? get validationByParent =>
      throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $QuestionModelCopyWith<QuestionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $QuestionModelCopyWith<$Res> {
  factory $QuestionModelCopyWith(
          QuestionModel value, $Res Function(QuestionModel) then) =
      _$QuestionModelCopyWithImpl<$Res, QuestionModel>;
  @useResult
  $Res call(
      {int? id,
      String? question,
      List<dynamic>? values,
      String? type,
      @JsonKey(name: 'keyboard_type') String? keyboardType,
      bool? mandatory,
      @JsonKey(name: 'updated_at') String? updatedAt,
      @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)
      dynamic answer,
      @JsonKey(name: 'depends_on_question_id') int? dependsOnQuestionId,
      @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)
      Map<String, List<String>>? valuesByParent,
      @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)
      Map<String, String>? optionCodes,
      @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)
      Map<String, Map<String, String>>? optionLabels,
      @JsonKey(fromJson: _mapFromJson) Map<String, dynamic>? validation,
      @JsonKey(
          name: 'validation_by_parent', fromJson: _validationByParentFromJson)
      Map<String, dynamic>? validationByParent});
}

/// @nodoc
class _$QuestionModelCopyWithImpl<$Res, $Val extends QuestionModel>
    implements $QuestionModelCopyWith<$Res> {
  _$QuestionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? question = freezed,
    Object? values = freezed,
    Object? type = freezed,
    Object? keyboardType = freezed,
    Object? mandatory = freezed,
    Object? updatedAt = freezed,
    Object? answer = freezed,
    Object? dependsOnQuestionId = freezed,
    Object? valuesByParent = freezed,
    Object? optionCodes = freezed,
    Object? optionLabels = freezed,
    Object? validation = freezed,
    Object? validationByParent = freezed,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      question: freezed == question
          ? _value.question
          : question // ignore: cast_nullable_to_non_nullable
              as String?,
      values: freezed == values
          ? _value.values
          : values // ignore: cast_nullable_to_non_nullable
              as List<dynamic>?,
      type: freezed == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
      keyboardType: freezed == keyboardType
          ? _value.keyboardType
          : keyboardType // ignore: cast_nullable_to_non_nullable
              as String?,
      mandatory: freezed == mandatory
          ? _value.mandatory
          : mandatory // ignore: cast_nullable_to_non_nullable
              as bool?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      answer: freezed == answer
          ? _value.answer
          : answer // ignore: cast_nullable_to_non_nullable
              as dynamic,
      dependsOnQuestionId: freezed == dependsOnQuestionId
          ? _value.dependsOnQuestionId
          : dependsOnQuestionId // ignore: cast_nullable_to_non_nullable
              as int?,
      valuesByParent: freezed == valuesByParent
          ? _value.valuesByParent
          : valuesByParent // ignore: cast_nullable_to_non_nullable
              as Map<String, List<String>>?,
      optionCodes: freezed == optionCodes
          ? _value.optionCodes
          : optionCodes // ignore: cast_nullable_to_non_nullable
              as Map<String, String>?,
      optionLabels: freezed == optionLabels
          ? _value.optionLabels
          : optionLabels // ignore: cast_nullable_to_non_nullable
              as Map<String, Map<String, String>>?,
      validation: freezed == validation
          ? _value.validation
          : validation // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      validationByParent: freezed == validationByParent
          ? _value.validationByParent
          : validationByParent // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$QuestionModelImplCopyWith<$Res>
    implements $QuestionModelCopyWith<$Res> {
  factory _$$QuestionModelImplCopyWith(
          _$QuestionModelImpl value, $Res Function(_$QuestionModelImpl) then) =
      __$$QuestionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int? id,
      String? question,
      List<dynamic>? values,
      String? type,
      @JsonKey(name: 'keyboard_type') String? keyboardType,
      bool? mandatory,
      @JsonKey(name: 'updated_at') String? updatedAt,
      @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)
      dynamic answer,
      @JsonKey(name: 'depends_on_question_id') int? dependsOnQuestionId,
      @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)
      Map<String, List<String>>? valuesByParent,
      @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)
      Map<String, String>? optionCodes,
      @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)
      Map<String, Map<String, String>>? optionLabels,
      @JsonKey(fromJson: _mapFromJson) Map<String, dynamic>? validation,
      @JsonKey(
          name: 'validation_by_parent', fromJson: _validationByParentFromJson)
      Map<String, dynamic>? validationByParent});
}

/// @nodoc
class __$$QuestionModelImplCopyWithImpl<$Res>
    extends _$QuestionModelCopyWithImpl<$Res, _$QuestionModelImpl>
    implements _$$QuestionModelImplCopyWith<$Res> {
  __$$QuestionModelImplCopyWithImpl(
      _$QuestionModelImpl _value, $Res Function(_$QuestionModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? question = freezed,
    Object? values = freezed,
    Object? type = freezed,
    Object? keyboardType = freezed,
    Object? mandatory = freezed,
    Object? updatedAt = freezed,
    Object? answer = freezed,
    Object? dependsOnQuestionId = freezed,
    Object? valuesByParent = freezed,
    Object? optionCodes = freezed,
    Object? optionLabels = freezed,
    Object? validation = freezed,
    Object? validationByParent = freezed,
  }) {
    return _then(_$QuestionModelImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      question: freezed == question
          ? _value.question
          : question // ignore: cast_nullable_to_non_nullable
              as String?,
      values: freezed == values
          ? _value._values
          : values // ignore: cast_nullable_to_non_nullable
              as List<dynamic>?,
      type: freezed == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String?,
      keyboardType: freezed == keyboardType
          ? _value.keyboardType
          : keyboardType // ignore: cast_nullable_to_non_nullable
              as String?,
      mandatory: freezed == mandatory
          ? _value.mandatory
          : mandatory // ignore: cast_nullable_to_non_nullable
              as bool?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      answer: freezed == answer
          ? _value.answer
          : answer // ignore: cast_nullable_to_non_nullable
              as dynamic,
      dependsOnQuestionId: freezed == dependsOnQuestionId
          ? _value.dependsOnQuestionId
          : dependsOnQuestionId // ignore: cast_nullable_to_non_nullable
              as int?,
      valuesByParent: freezed == valuesByParent
          ? _value._valuesByParent
          : valuesByParent // ignore: cast_nullable_to_non_nullable
              as Map<String, List<String>>?,
      optionCodes: freezed == optionCodes
          ? _value._optionCodes
          : optionCodes // ignore: cast_nullable_to_non_nullable
              as Map<String, String>?,
      optionLabels: freezed == optionLabels
          ? _value._optionLabels
          : optionLabels // ignore: cast_nullable_to_non_nullable
              as Map<String, Map<String, String>>?,
      validation: freezed == validation
          ? _value._validation
          : validation // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
      validationByParent: freezed == validationByParent
          ? _value._validationByParent
          : validationByParent // ignore: cast_nullable_to_non_nullable
              as Map<String, dynamic>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$QuestionModelImpl implements _QuestionModel {
  const _$QuestionModelImpl(
      {this.id,
      this.question,
      final List<dynamic>? values,
      this.type,
      @JsonKey(name: 'keyboard_type') this.keyboardType,
      this.mandatory,
      @JsonKey(name: 'updated_at') this.updatedAt,
      @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)
      this.answer,
      @JsonKey(name: 'depends_on_question_id') this.dependsOnQuestionId,
      @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)
      final Map<String, List<String>>? valuesByParent,
      @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)
      final Map<String, String>? optionCodes,
      @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)
      final Map<String, Map<String, String>>? optionLabels,
      @JsonKey(fromJson: _mapFromJson) final Map<String, dynamic>? validation,
      @JsonKey(
          name: 'validation_by_parent', fromJson: _validationByParentFromJson)
      final Map<String, dynamic>? validationByParent})
      : _values = values,
        _valuesByParent = valuesByParent,
        _optionCodes = optionCodes,
        _optionLabels = optionLabels,
        _validation = validation,
        _validationByParent = validationByParent;

  factory _$QuestionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$QuestionModelImplFromJson(json);

  @override
  final int? id;
  @override
  final String? question;
  final List<dynamic>? _values;
  @override
  List<dynamic>? get values {
    final value = _values;
    if (value == null) return null;
    if (_values is EqualUnmodifiableListView) return _values;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String? type;
  @override
  @JsonKey(name: 'keyboard_type')
  final String? keyboardType;
  @override
  final bool? mandatory;
  @override
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  @override
  @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)
  final dynamic answer;
  @override
  @JsonKey(name: 'depends_on_question_id')
  final int? dependsOnQuestionId;
  final Map<String, List<String>>? _valuesByParent;
  @override
  @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)
  Map<String, List<String>>? get valuesByParent {
    final value = _valuesByParent;
    if (value == null) return null;
    if (_valuesByParent is EqualUnmodifiableMapView) return _valuesByParent;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  final Map<String, String>? _optionCodes;
  @override
  @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)
  Map<String, String>? get optionCodes {
    final value = _optionCodes;
    if (value == null) return null;
    if (_optionCodes is EqualUnmodifiableMapView) return _optionCodes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  final Map<String, Map<String, String>>? _optionLabels;
  @override
  @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)
  Map<String, Map<String, String>>? get optionLabels {
    final value = _optionLabels;
    if (value == null) return null;
    if (_optionLabels is EqualUnmodifiableMapView) return _optionLabels;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  final Map<String, dynamic>? _validation;
  @override
  @JsonKey(fromJson: _mapFromJson)
  Map<String, dynamic>? get validation {
    final value = _validation;
    if (value == null) return null;
    if (_validation is EqualUnmodifiableMapView) return _validation;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  final Map<String, dynamic>? _validationByParent;
  @override
  @JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson)
  Map<String, dynamic>? get validationByParent {
    final value = _validationByParent;
    if (value == null) return null;
    if (_validationByParent is EqualUnmodifiableMapView)
      return _validationByParent;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'QuestionModel(id: $id, question: $question, values: $values, type: $type, keyboardType: $keyboardType, mandatory: $mandatory, updatedAt: $updatedAt, answer: $answer, dependsOnQuestionId: $dependsOnQuestionId, valuesByParent: $valuesByParent, optionCodes: $optionCodes, optionLabels: $optionLabels, validation: $validation, validationByParent: $validationByParent)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$QuestionModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.question, question) ||
                other.question == question) &&
            const DeepCollectionEquality().equals(other._values, _values) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.keyboardType, keyboardType) ||
                other.keyboardType == keyboardType) &&
            (identical(other.mandatory, mandatory) ||
                other.mandatory == mandatory) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            const DeepCollectionEquality().equals(other.answer, answer) &&
            (identical(other.dependsOnQuestionId, dependsOnQuestionId) ||
                other.dependsOnQuestionId == dependsOnQuestionId) &&
            const DeepCollectionEquality()
                .equals(other._valuesByParent, _valuesByParent) &&
            const DeepCollectionEquality()
                .equals(other._optionCodes, _optionCodes) &&
            const DeepCollectionEquality()
                .equals(other._optionLabels, _optionLabels) &&
            const DeepCollectionEquality()
                .equals(other._validation, _validation) &&
            const DeepCollectionEquality()
                .equals(other._validationByParent, _validationByParent));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      question,
      const DeepCollectionEquality().hash(_values),
      type,
      keyboardType,
      mandatory,
      updatedAt,
      const DeepCollectionEquality().hash(answer),
      dependsOnQuestionId,
      const DeepCollectionEquality().hash(_valuesByParent),
      const DeepCollectionEquality().hash(_optionCodes),
      const DeepCollectionEquality().hash(_optionLabels),
      const DeepCollectionEquality().hash(_validation),
      const DeepCollectionEquality().hash(_validationByParent));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$QuestionModelImplCopyWith<_$QuestionModelImpl> get copyWith =>
      __$$QuestionModelImplCopyWithImpl<_$QuestionModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$QuestionModelImplToJson(
      this,
    );
  }
}

abstract class _QuestionModel implements QuestionModel {
  const factory _QuestionModel(
      {final int? id,
      final String? question,
      final List<dynamic>? values,
      final String? type,
      @JsonKey(name: 'keyboard_type') final String? keyboardType,
      final bool? mandatory,
      @JsonKey(name: 'updated_at') final String? updatedAt,
      @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)
      final dynamic answer,
      @JsonKey(name: 'depends_on_question_id') final int? dependsOnQuestionId,
      @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)
      final Map<String, List<String>>? valuesByParent,
      @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)
      final Map<String, String>? optionCodes,
      @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)
      final Map<String, Map<String, String>>? optionLabels,
      @JsonKey(fromJson: _mapFromJson) final Map<String, dynamic>? validation,
      @JsonKey(
          name: 'validation_by_parent', fromJson: _validationByParentFromJson)
      final Map<String, dynamic>? validationByParent}) = _$QuestionModelImpl;

  factory _QuestionModel.fromJson(Map<String, dynamic> json) =
      _$QuestionModelImpl.fromJson;

  @override
  int? get id;
  @override
  String? get question;
  @override
  List<dynamic>? get values;
  @override
  String? get type;
  @override
  @JsonKey(name: 'keyboard_type')
  String? get keyboardType;
  @override
  bool? get mandatory;
  @override
  @JsonKey(name: 'updated_at')
  String? get updatedAt;
  @override
  @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)
  dynamic get answer;
  @override
  @JsonKey(name: 'depends_on_question_id')
  int? get dependsOnQuestionId;
  @override
  @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)
  Map<String, List<String>>? get valuesByParent;
  @override
  @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)
  Map<String, String>? get optionCodes;
  @override
  @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)
  Map<String, Map<String, String>>? get optionLabels;
  @override
  @JsonKey(fromJson: _mapFromJson)
  Map<String, dynamic>? get validation;
  @override
  @JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson)
  Map<String, dynamic>? get validationByParent;
  @override
  @JsonKey(ignore: true)
  _$$QuestionModelImplCopyWith<_$QuestionModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
