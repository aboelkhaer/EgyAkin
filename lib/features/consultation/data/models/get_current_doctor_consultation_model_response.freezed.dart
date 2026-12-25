// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_current_doctor_consultation_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

GetCurrentDoctorConsultationModelResponse
    _$GetCurrentDoctorConsultationModelResponseFromJson(
        Map<String, dynamic> json) {
  return _GetCurrentDoctorConsultationModelResponse.fromJson(json);
}

/// @nodoc
mixin _$GetCurrentDoctorConsultationModelResponse {
  String? get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'doctor_id')
  String? get doctorId => throw _privateConstructorUsedError;
  @JsonKey(name: 'patient_id')
  String? get patientId => throw _privateConstructorUsedError;
  @JsonKey(name: 'doctor_fname')
  String? get doctorFirstName => throw _privateConstructorUsedError;
  @JsonKey(name: 'doctor_lname')
  String? get doctorLastName => throw _privateConstructorUsedError;
  String? get image => throw _privateConstructorUsedError;
  String? get workingplace => throw _privateConstructorUsedError;
  @JsonKey(name: 'isSyndicateCard')
  String? get isSyndicateCard => throw _privateConstructorUsedError;
  @JsonKey(name: 'patient_name')
  String? get patientName => throw _privateConstructorUsedError;
  String? get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  String? get createdAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'updated_at')
  String? get updatedAt => throw _privateConstructorUsedError;
  @JsonKey(name: 'consult_message')
  String? get consultMessage => throw _privateConstructorUsedError;
  @JsonKey(name: 'is_open')
  bool? get isOpen => throw _privateConstructorUsedError;

  /// v4: every asked doctor once; null from an older server.
  @JsonKey(fromJson: AskedDoctor.listFromJson)
  List<AskedDoctor>? get asked => throw _privateConstructorUsedError;
  @JsonKey(name: 'answered_count')
  int? get answeredCount => throw _privateConstructorUsedError;

  /// Answers this doctor has not read yet.
  @JsonKey(name: 'new_answers')
  int? get newAnswers => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GetCurrentDoctorConsultationModelResponseCopyWith<
          GetCurrentDoctorConsultationModelResponse>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GetCurrentDoctorConsultationModelResponseCopyWith<$Res> {
  factory $GetCurrentDoctorConsultationModelResponseCopyWith(
          GetCurrentDoctorConsultationModelResponse value,
          $Res Function(GetCurrentDoctorConsultationModelResponse) then) =
      _$GetCurrentDoctorConsultationModelResponseCopyWithImpl<$Res,
          GetCurrentDoctorConsultationModelResponse>;
  @useResult
  $Res call(
      {String? id,
      @JsonKey(name: 'doctor_id') String? doctorId,
      @JsonKey(name: 'patient_id') String? patientId,
      @JsonKey(name: 'doctor_fname') String? doctorFirstName,
      @JsonKey(name: 'doctor_lname') String? doctorLastName,
      String? image,
      String? workingplace,
      @JsonKey(name: 'isSyndicateCard') String? isSyndicateCard,
      @JsonKey(name: 'patient_name') String? patientName,
      String? status,
      @JsonKey(name: 'created_at') String? createdAt,
      @JsonKey(name: 'updated_at') String? updatedAt,
      @JsonKey(name: 'consult_message') String? consultMessage,
      @JsonKey(name: 'is_open') bool? isOpen,
      @JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? asked,
      @JsonKey(name: 'answered_count') int? answeredCount,
      @JsonKey(name: 'new_answers') int? newAnswers});
}

/// @nodoc
class _$GetCurrentDoctorConsultationModelResponseCopyWithImpl<$Res,
        $Val extends GetCurrentDoctorConsultationModelResponse>
    implements $GetCurrentDoctorConsultationModelResponseCopyWith<$Res> {
  _$GetCurrentDoctorConsultationModelResponseCopyWithImpl(
      this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? doctorId = freezed,
    Object? patientId = freezed,
    Object? doctorFirstName = freezed,
    Object? doctorLastName = freezed,
    Object? image = freezed,
    Object? workingplace = freezed,
    Object? isSyndicateCard = freezed,
    Object? patientName = freezed,
    Object? status = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? consultMessage = freezed,
    Object? isOpen = freezed,
    Object? asked = freezed,
    Object? answeredCount = freezed,
    Object? newAnswers = freezed,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      doctorId: freezed == doctorId
          ? _value.doctorId
          : doctorId // ignore: cast_nullable_to_non_nullable
              as String?,
      patientId: freezed == patientId
          ? _value.patientId
          : patientId // ignore: cast_nullable_to_non_nullable
              as String?,
      doctorFirstName: freezed == doctorFirstName
          ? _value.doctorFirstName
          : doctorFirstName // ignore: cast_nullable_to_non_nullable
              as String?,
      doctorLastName: freezed == doctorLastName
          ? _value.doctorLastName
          : doctorLastName // ignore: cast_nullable_to_non_nullable
              as String?,
      image: freezed == image
          ? _value.image
          : image // ignore: cast_nullable_to_non_nullable
              as String?,
      workingplace: freezed == workingplace
          ? _value.workingplace
          : workingplace // ignore: cast_nullable_to_non_nullable
              as String?,
      isSyndicateCard: freezed == isSyndicateCard
          ? _value.isSyndicateCard
          : isSyndicateCard // ignore: cast_nullable_to_non_nullable
              as String?,
      patientName: freezed == patientName
          ? _value.patientName
          : patientName // ignore: cast_nullable_to_non_nullable
              as String?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      consultMessage: freezed == consultMessage
          ? _value.consultMessage
          : consultMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      isOpen: freezed == isOpen
          ? _value.isOpen
          : isOpen // ignore: cast_nullable_to_non_nullable
              as bool?,
      asked: freezed == asked
          ? _value.asked
          : asked // ignore: cast_nullable_to_non_nullable
              as List<AskedDoctor>?,
      answeredCount: freezed == answeredCount
          ? _value.answeredCount
          : answeredCount // ignore: cast_nullable_to_non_nullable
              as int?,
      newAnswers: freezed == newAnswers
          ? _value.newAnswers
          : newAnswers // ignore: cast_nullable_to_non_nullable
              as int?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GetCurrentDoctorConsultationModelResponseImplCopyWith<$Res>
    implements $GetCurrentDoctorConsultationModelResponseCopyWith<$Res> {
  factory _$$GetCurrentDoctorConsultationModelResponseImplCopyWith(
          _$GetCurrentDoctorConsultationModelResponseImpl value,
          $Res Function(_$GetCurrentDoctorConsultationModelResponseImpl) then) =
      __$$GetCurrentDoctorConsultationModelResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String? id,
      @JsonKey(name: 'doctor_id') String? doctorId,
      @JsonKey(name: 'patient_id') String? patientId,
      @JsonKey(name: 'doctor_fname') String? doctorFirstName,
      @JsonKey(name: 'doctor_lname') String? doctorLastName,
      String? image,
      String? workingplace,
      @JsonKey(name: 'isSyndicateCard') String? isSyndicateCard,
      @JsonKey(name: 'patient_name') String? patientName,
      String? status,
      @JsonKey(name: 'created_at') String? createdAt,
      @JsonKey(name: 'updated_at') String? updatedAt,
      @JsonKey(name: 'consult_message') String? consultMessage,
      @JsonKey(name: 'is_open') bool? isOpen,
      @JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? asked,
      @JsonKey(name: 'answered_count') int? answeredCount,
      @JsonKey(name: 'new_answers') int? newAnswers});
}

/// @nodoc
class __$$GetCurrentDoctorConsultationModelResponseImplCopyWithImpl<$Res>
    extends _$GetCurrentDoctorConsultationModelResponseCopyWithImpl<$Res,
        _$GetCurrentDoctorConsultationModelResponseImpl>
    implements _$$GetCurrentDoctorConsultationModelResponseImplCopyWith<$Res> {
  __$$GetCurrentDoctorConsultationModelResponseImplCopyWithImpl(
      _$GetCurrentDoctorConsultationModelResponseImpl _value,
      $Res Function(_$GetCurrentDoctorConsultationModelResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? doctorId = freezed,
    Object? patientId = freezed,
    Object? doctorFirstName = freezed,
    Object? doctorLastName = freezed,
    Object? image = freezed,
    Object? workingplace = freezed,
    Object? isSyndicateCard = freezed,
    Object? patientName = freezed,
    Object? status = freezed,
    Object? createdAt = freezed,
    Object? updatedAt = freezed,
    Object? consultMessage = freezed,
    Object? isOpen = freezed,
    Object? asked = freezed,
    Object? answeredCount = freezed,
    Object? newAnswers = freezed,
  }) {
    return _then(_$GetCurrentDoctorConsultationModelResponseImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String?,
      doctorId: freezed == doctorId
          ? _value.doctorId
          : doctorId // ignore: cast_nullable_to_non_nullable
              as String?,
      patientId: freezed == patientId
          ? _value.patientId
          : patientId // ignore: cast_nullable_to_non_nullable
              as String?,
      doctorFirstName: freezed == doctorFirstName
          ? _value.doctorFirstName
          : doctorFirstName // ignore: cast_nullable_to_non_nullable
              as String?,
      doctorLastName: freezed == doctorLastName
          ? _value.doctorLastName
          : doctorLastName // ignore: cast_nullable_to_non_nullable
              as String?,
      image: freezed == image
          ? _value.image
          : image // ignore: cast_nullable_to_non_nullable
              as String?,
      workingplace: freezed == workingplace
          ? _value.workingplace
          : workingplace // ignore: cast_nullable_to_non_nullable
              as String?,
      isSyndicateCard: freezed == isSyndicateCard
          ? _value.isSyndicateCard
          : isSyndicateCard // ignore: cast_nullable_to_non_nullable
              as String?,
      patientName: freezed == patientName
          ? _value.patientName
          : patientName // ignore: cast_nullable_to_non_nullable
              as String?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      updatedAt: freezed == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      consultMessage: freezed == consultMessage
          ? _value.consultMessage
          : consultMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      isOpen: freezed == isOpen
          ? _value.isOpen
          : isOpen // ignore: cast_nullable_to_non_nullable
              as bool?,
      asked: freezed == asked
          ? _value._asked
          : asked // ignore: cast_nullable_to_non_nullable
              as List<AskedDoctor>?,
      answeredCount: freezed == answeredCount
          ? _value.answeredCount
          : answeredCount // ignore: cast_nullable_to_non_nullable
              as int?,
      newAnswers: freezed == newAnswers
          ? _value.newAnswers
          : newAnswers // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GetCurrentDoctorConsultationModelResponseImpl
    implements _GetCurrentDoctorConsultationModelResponse {
  const _$GetCurrentDoctorConsultationModelResponseImpl(
      {this.id,
      @JsonKey(name: 'doctor_id') this.doctorId,
      @JsonKey(name: 'patient_id') this.patientId,
      @JsonKey(name: 'doctor_fname') this.doctorFirstName,
      @JsonKey(name: 'doctor_lname') this.doctorLastName,
      this.image,
      this.workingplace,
      @JsonKey(name: 'isSyndicateCard') this.isSyndicateCard,
      @JsonKey(name: 'patient_name') this.patientName,
      this.status,
      @JsonKey(name: 'created_at') this.createdAt,
      @JsonKey(name: 'updated_at') this.updatedAt,
      @JsonKey(name: 'consult_message') this.consultMessage,
      @JsonKey(name: 'is_open') this.isOpen,
      @JsonKey(fromJson: AskedDoctor.listFromJson)
      final List<AskedDoctor>? asked,
      @JsonKey(name: 'answered_count') this.answeredCount,
      @JsonKey(name: 'new_answers') this.newAnswers})
      : _asked = asked;

  factory _$GetCurrentDoctorConsultationModelResponseImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$GetCurrentDoctorConsultationModelResponseImplFromJson(json);

  @override
  final String? id;
  @override
  @JsonKey(name: 'doctor_id')
  final String? doctorId;
  @override
  @JsonKey(name: 'patient_id')
  final String? patientId;
  @override
  @JsonKey(name: 'doctor_fname')
  final String? doctorFirstName;
  @override
  @JsonKey(name: 'doctor_lname')
  final String? doctorLastName;
  @override
  final String? image;
  @override
  final String? workingplace;
  @override
  @JsonKey(name: 'isSyndicateCard')
  final String? isSyndicateCard;
  @override
  @JsonKey(name: 'patient_name')
  final String? patientName;
  @override
  final String? status;
  @override
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @override
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  @override
  @JsonKey(name: 'consult_message')
  final String? consultMessage;
  @override
  @JsonKey(name: 'is_open')
  final bool? isOpen;

  /// v4: every asked doctor once; null from an older server.
  final List<AskedDoctor>? _asked;

  /// v4: every asked doctor once; null from an older server.
  @override
  @JsonKey(fromJson: AskedDoctor.listFromJson)
  List<AskedDoctor>? get asked {
    final value = _asked;
    if (value == null) return null;
    if (_asked is EqualUnmodifiableListView) return _asked;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  @JsonKey(name: 'answered_count')
  final int? answeredCount;

  /// Answers this doctor has not read yet.
  @override
  @JsonKey(name: 'new_answers')
  final int? newAnswers;

  @override
  String toString() {
    return 'GetCurrentDoctorConsultationModelResponse(id: $id, doctorId: $doctorId, patientId: $patientId, doctorFirstName: $doctorFirstName, doctorLastName: $doctorLastName, image: $image, workingplace: $workingplace, isSyndicateCard: $isSyndicateCard, patientName: $patientName, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, consultMessage: $consultMessage, isOpen: $isOpen, asked: $asked, answeredCount: $answeredCount, newAnswers: $newAnswers)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GetCurrentDoctorConsultationModelResponseImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.doctorId, doctorId) ||
                other.doctorId == doctorId) &&
            (identical(other.patientId, patientId) ||
                other.patientId == patientId) &&
            (identical(other.doctorFirstName, doctorFirstName) ||
                other.doctorFirstName == doctorFirstName) &&
            (identical(other.doctorLastName, doctorLastName) ||
                other.doctorLastName == doctorLastName) &&
            (identical(other.image, image) || other.image == image) &&
            (identical(other.workingplace, workingplace) ||
                other.workingplace == workingplace) &&
            (identical(other.isSyndicateCard, isSyndicateCard) ||
                other.isSyndicateCard == isSyndicateCard) &&
            (identical(other.patientName, patientName) ||
                other.patientName == patientName) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.consultMessage, consultMessage) ||
                other.consultMessage == consultMessage) &&
            (identical(other.isOpen, isOpen) || other.isOpen == isOpen) &&
            const DeepCollectionEquality().equals(other._asked, _asked) &&
            (identical(other.answeredCount, answeredCount) ||
                other.answeredCount == answeredCount) &&
            (identical(other.newAnswers, newAnswers) ||
                other.newAnswers == newAnswers));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      doctorId,
      patientId,
      doctorFirstName,
      doctorLastName,
      image,
      workingplace,
      isSyndicateCard,
      patientName,
      status,
      createdAt,
      updatedAt,
      consultMessage,
      isOpen,
      const DeepCollectionEquality().hash(_asked),
      answeredCount,
      newAnswers);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$GetCurrentDoctorConsultationModelResponseImplCopyWith<
          _$GetCurrentDoctorConsultationModelResponseImpl>
      get copyWith =>
          __$$GetCurrentDoctorConsultationModelResponseImplCopyWithImpl<
                  _$GetCurrentDoctorConsultationModelResponseImpl>(
              this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GetCurrentDoctorConsultationModelResponseImplToJson(
      this,
    );
  }
}

abstract class _GetCurrentDoctorConsultationModelResponse
    implements GetCurrentDoctorConsultationModelResponse {
  const factory _GetCurrentDoctorConsultationModelResponse(
          {final String? id,
          @JsonKey(name: 'doctor_id') final String? doctorId,
          @JsonKey(name: 'patient_id') final String? patientId,
          @JsonKey(name: 'doctor_fname') final String? doctorFirstName,
          @JsonKey(name: 'doctor_lname') final String? doctorLastName,
          final String? image,
          final String? workingplace,
          @JsonKey(name: 'isSyndicateCard') final String? isSyndicateCard,
          @JsonKey(name: 'patient_name') final String? patientName,
          final String? status,
          @JsonKey(name: 'created_at') final String? createdAt,
          @JsonKey(name: 'updated_at') final String? updatedAt,
          @JsonKey(name: 'consult_message') final String? consultMessage,
          @JsonKey(name: 'is_open') final bool? isOpen,
          @JsonKey(fromJson: AskedDoctor.listFromJson)
          final List<AskedDoctor>? asked,
          @JsonKey(name: 'answered_count') final int? answeredCount,
          @JsonKey(name: 'new_answers') final int? newAnswers}) =
      _$GetCurrentDoctorConsultationModelResponseImpl;

  factory _GetCurrentDoctorConsultationModelResponse.fromJson(
          Map<String, dynamic> json) =
      _$GetCurrentDoctorConsultationModelResponseImpl.fromJson;

  @override
  String? get id;
  @override
  @JsonKey(name: 'doctor_id')
  String? get doctorId;
  @override
  @JsonKey(name: 'patient_id')
  String? get patientId;
  @override
  @JsonKey(name: 'doctor_fname')
  String? get doctorFirstName;
  @override
  @JsonKey(name: 'doctor_lname')
  String? get doctorLastName;
  @override
  String? get image;
  @override
  String? get workingplace;
  @override
  @JsonKey(name: 'isSyndicateCard')
  String? get isSyndicateCard;
  @override
  @JsonKey(name: 'patient_name')
  String? get patientName;
  @override
  String? get status;
  @override
  @JsonKey(name: 'created_at')
  String? get createdAt;
  @override
  @JsonKey(name: 'updated_at')
  String? get updatedAt;
  @override
  @JsonKey(name: 'consult_message')
  String? get consultMessage;
  @override
  @JsonKey(name: 'is_open')
  bool? get isOpen;
  @override

  /// v4: every asked doctor once; null from an older server.
  @JsonKey(fromJson: AskedDoctor.listFromJson)
  List<AskedDoctor>? get asked;
  @override
  @JsonKey(name: 'answered_count')
  int? get answeredCount;
  @override

  /// Answers this doctor has not read yet.
  @JsonKey(name: 'new_answers')
  int? get newAnswers;
  @override
  @JsonKey(ignore: true)
  _$$GetCurrentDoctorConsultationModelResponseImplCopyWith<
          _$GetCurrentDoctorConsultationModelResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}
