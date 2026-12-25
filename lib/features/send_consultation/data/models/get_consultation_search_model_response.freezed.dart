// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_consultation_search_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

GetConsultationSearchModelResponse _$GetConsultationSearchModelResponseFromJson(
    Map<String, dynamic> json) {
  return _GetConsultationSearchModelResponse.fromJson(json);
}

/// @nodoc
mixin _$GetConsultationSearchModelResponse {
  bool? get value => throw _privateConstructorUsedError;
  List<DoctorModelInConsultationModelResponse>? get data =>
      throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GetConsultationSearchModelResponseCopyWith<
          GetConsultationSearchModelResponse>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GetConsultationSearchModelResponseCopyWith<$Res> {
  factory $GetConsultationSearchModelResponseCopyWith(
          GetConsultationSearchModelResponse value,
          $Res Function(GetConsultationSearchModelResponse) then) =
      _$GetConsultationSearchModelResponseCopyWithImpl<$Res,
          GetConsultationSearchModelResponse>;
  @useResult
  $Res call({bool? value, List<DoctorModelInConsultationModelResponse>? data});
}

/// @nodoc
class _$GetConsultationSearchModelResponseCopyWithImpl<$Res,
        $Val extends GetConsultationSearchModelResponse>
    implements $GetConsultationSearchModelResponseCopyWith<$Res> {
  _$GetConsultationSearchModelResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = freezed,
    Object? data = freezed,
  }) {
    return _then(_value.copyWith(
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as bool?,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as List<DoctorModelInConsultationModelResponse>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GetConsultationSearchModelResponseImplCopyWith<$Res>
    implements $GetConsultationSearchModelResponseCopyWith<$Res> {
  factory _$$GetConsultationSearchModelResponseImplCopyWith(
          _$GetConsultationSearchModelResponseImpl value,
          $Res Function(_$GetConsultationSearchModelResponseImpl) then) =
      __$$GetConsultationSearchModelResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({bool? value, List<DoctorModelInConsultationModelResponse>? data});
}

/// @nodoc
class __$$GetConsultationSearchModelResponseImplCopyWithImpl<$Res>
    extends _$GetConsultationSearchModelResponseCopyWithImpl<$Res,
        _$GetConsultationSearchModelResponseImpl>
    implements _$$GetConsultationSearchModelResponseImplCopyWith<$Res> {
  __$$GetConsultationSearchModelResponseImplCopyWithImpl(
      _$GetConsultationSearchModelResponseImpl _value,
      $Res Function(_$GetConsultationSearchModelResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = freezed,
    Object? data = freezed,
  }) {
    return _then(_$GetConsultationSearchModelResponseImpl(
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as bool?,
      data: freezed == data
          ? _value._data
          : data // ignore: cast_nullable_to_non_nullable
              as List<DoctorModelInConsultationModelResponse>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GetConsultationSearchModelResponseImpl
    implements _GetConsultationSearchModelResponse {
  const _$GetConsultationSearchModelResponseImpl(
      {this.value, final List<DoctorModelInConsultationModelResponse>? data})
      : _data = data;

  factory _$GetConsultationSearchModelResponseImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$GetConsultationSearchModelResponseImplFromJson(json);

  @override
  final bool? value;
  final List<DoctorModelInConsultationModelResponse>? _data;
  @override
  List<DoctorModelInConsultationModelResponse>? get data {
    final value = _data;
    if (value == null) return null;
    if (_data is EqualUnmodifiableListView) return _data;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'GetConsultationSearchModelResponse(value: $value, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GetConsultationSearchModelResponseImpl &&
            (identical(other.value, value) || other.value == value) &&
            const DeepCollectionEquality().equals(other._data, _data));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, value, const DeepCollectionEquality().hash(_data));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$GetConsultationSearchModelResponseImplCopyWith<
          _$GetConsultationSearchModelResponseImpl>
      get copyWith => __$$GetConsultationSearchModelResponseImplCopyWithImpl<
          _$GetConsultationSearchModelResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GetConsultationSearchModelResponseImplToJson(
      this,
    );
  }
}

abstract class _GetConsultationSearchModelResponse
    implements GetConsultationSearchModelResponse {
  const factory _GetConsultationSearchModelResponse(
          {final bool? value,
          final List<DoctorModelInConsultationModelResponse>? data}) =
      _$GetConsultationSearchModelResponseImpl;

  factory _GetConsultationSearchModelResponse.fromJson(
          Map<String, dynamic> json) =
      _$GetConsultationSearchModelResponseImpl.fromJson;

  @override
  bool? get value;
  @override
  List<DoctorModelInConsultationModelResponse>? get data;
  @override
  @JsonKey(ignore: true)
  _$$GetConsultationSearchModelResponseImplCopyWith<
          _$GetConsultationSearchModelResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}

DoctorModelInConsultationModelResponse
    _$DoctorModelInConsultationModelResponseFromJson(
        Map<String, dynamic> json) {
  return _DoctorModelInConsultationModelResponse.fromJson(json);
}

/// @nodoc
mixin _$DoctorModelInConsultationModelResponse {
  @JsonKey(fromJson: _parseId)
  int? get id => throw _privateConstructorUsedError;
  @JsonKey(name: 'name')
  String? get firstName => throw _privateConstructorUsedError;
  @JsonKey(name: 'lname')
  String? get lastName => throw _privateConstructorUsedError;
  String? get email => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String? get specialty => throw _privateConstructorUsedError;
  String? get workingplace => throw _privateConstructorUsedError;
  String? get governorate => throw _privateConstructorUsedError;
  String? get image => throw _privateConstructorUsedError;
  @JsonKey(name: 'syndicate_card')
  String? get syndicateCard => throw _privateConstructorUsedError;
  String? get isSyndicateCardRequired => throw _privateConstructorUsedError;
  @JsonKey(name: 'patients_count')
  String? get patientsCount => throw _privateConstructorUsedError;
  String? get score => throw _privateConstructorUsedError;
  String? get role => throw _privateConstructorUsedError;
  String? get status => throw _privateConstructorUsedError;
  String? get isVerified => throw _privateConstructorUsedError;

  /// Joined from an e-mail invitation; their card is not checked yet.
  @JsonKey(name: 'is_invited')
  bool? get isInvited => throw _privateConstructorUsedError;

  /// The open consultation this doctor already has about the patient.
  @JsonKey(name: 'open_consultation_id', fromJson: _parseId)
  int? get openConsultationId => throw _privateConstructorUsedError;
  @JsonKey(name: 'asked_at')
  String? get askedAt => throw _privateConstructorUsedError;

  /// One of us asked the other before (only in the list of colleagues).
  @JsonKey(name: 'consulted_before')
  bool? get consultedBefore => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DoctorModelInConsultationModelResponseCopyWith<
          DoctorModelInConsultationModelResponse>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DoctorModelInConsultationModelResponseCopyWith<$Res> {
  factory $DoctorModelInConsultationModelResponseCopyWith(
          DoctorModelInConsultationModelResponse value,
          $Res Function(DoctorModelInConsultationModelResponse) then) =
      _$DoctorModelInConsultationModelResponseCopyWithImpl<$Res,
          DoctorModelInConsultationModelResponse>;
  @useResult
  $Res call(
      {@JsonKey(fromJson: _parseId) int? id,
      @JsonKey(name: 'name') String? firstName,
      @JsonKey(name: 'lname') String? lastName,
      String? email,
      String? phone,
      String? specialty,
      String? workingplace,
      String? governorate,
      String? image,
      @JsonKey(name: 'syndicate_card') String? syndicateCard,
      String? isSyndicateCardRequired,
      @JsonKey(name: 'patients_count') String? patientsCount,
      String? score,
      String? role,
      String? status,
      String? isVerified,
      @JsonKey(name: 'is_invited') bool? isInvited,
      @JsonKey(name: 'open_consultation_id', fromJson: _parseId)
      int? openConsultationId,
      @JsonKey(name: 'asked_at') String? askedAt,
      @JsonKey(name: 'consulted_before') bool? consultedBefore});
}

/// @nodoc
class _$DoctorModelInConsultationModelResponseCopyWithImpl<$Res,
        $Val extends DoctorModelInConsultationModelResponse>
    implements $DoctorModelInConsultationModelResponseCopyWith<$Res> {
  _$DoctorModelInConsultationModelResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? firstName = freezed,
    Object? lastName = freezed,
    Object? email = freezed,
    Object? phone = freezed,
    Object? specialty = freezed,
    Object? workingplace = freezed,
    Object? governorate = freezed,
    Object? image = freezed,
    Object? syndicateCard = freezed,
    Object? isSyndicateCardRequired = freezed,
    Object? patientsCount = freezed,
    Object? score = freezed,
    Object? role = freezed,
    Object? status = freezed,
    Object? isVerified = freezed,
    Object? isInvited = freezed,
    Object? openConsultationId = freezed,
    Object? askedAt = freezed,
    Object? consultedBefore = freezed,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      firstName: freezed == firstName
          ? _value.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String?,
      lastName: freezed == lastName
          ? _value.lastName
          : lastName // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      specialty: freezed == specialty
          ? _value.specialty
          : specialty // ignore: cast_nullable_to_non_nullable
              as String?,
      workingplace: freezed == workingplace
          ? _value.workingplace
          : workingplace // ignore: cast_nullable_to_non_nullable
              as String?,
      governorate: freezed == governorate
          ? _value.governorate
          : governorate // ignore: cast_nullable_to_non_nullable
              as String?,
      image: freezed == image
          ? _value.image
          : image // ignore: cast_nullable_to_non_nullable
              as String?,
      syndicateCard: freezed == syndicateCard
          ? _value.syndicateCard
          : syndicateCard // ignore: cast_nullable_to_non_nullable
              as String?,
      isSyndicateCardRequired: freezed == isSyndicateCardRequired
          ? _value.isSyndicateCardRequired
          : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
              as String?,
      patientsCount: freezed == patientsCount
          ? _value.patientsCount
          : patientsCount // ignore: cast_nullable_to_non_nullable
              as String?,
      score: freezed == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as String?,
      role: freezed == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      isVerified: freezed == isVerified
          ? _value.isVerified
          : isVerified // ignore: cast_nullable_to_non_nullable
              as String?,
      isInvited: freezed == isInvited
          ? _value.isInvited
          : isInvited // ignore: cast_nullable_to_non_nullable
              as bool?,
      openConsultationId: freezed == openConsultationId
          ? _value.openConsultationId
          : openConsultationId // ignore: cast_nullable_to_non_nullable
              as int?,
      askedAt: freezed == askedAt
          ? _value.askedAt
          : askedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      consultedBefore: freezed == consultedBefore
          ? _value.consultedBefore
          : consultedBefore // ignore: cast_nullable_to_non_nullable
              as bool?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$DoctorModelInConsultationModelResponseImplCopyWith<$Res>
    implements $DoctorModelInConsultationModelResponseCopyWith<$Res> {
  factory _$$DoctorModelInConsultationModelResponseImplCopyWith(
          _$DoctorModelInConsultationModelResponseImpl value,
          $Res Function(_$DoctorModelInConsultationModelResponseImpl) then) =
      __$$DoctorModelInConsultationModelResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(fromJson: _parseId) int? id,
      @JsonKey(name: 'name') String? firstName,
      @JsonKey(name: 'lname') String? lastName,
      String? email,
      String? phone,
      String? specialty,
      String? workingplace,
      String? governorate,
      String? image,
      @JsonKey(name: 'syndicate_card') String? syndicateCard,
      String? isSyndicateCardRequired,
      @JsonKey(name: 'patients_count') String? patientsCount,
      String? score,
      String? role,
      String? status,
      String? isVerified,
      @JsonKey(name: 'is_invited') bool? isInvited,
      @JsonKey(name: 'open_consultation_id', fromJson: _parseId)
      int? openConsultationId,
      @JsonKey(name: 'asked_at') String? askedAt,
      @JsonKey(name: 'consulted_before') bool? consultedBefore});
}

/// @nodoc
class __$$DoctorModelInConsultationModelResponseImplCopyWithImpl<$Res>
    extends _$DoctorModelInConsultationModelResponseCopyWithImpl<$Res,
        _$DoctorModelInConsultationModelResponseImpl>
    implements _$$DoctorModelInConsultationModelResponseImplCopyWith<$Res> {
  __$$DoctorModelInConsultationModelResponseImplCopyWithImpl(
      _$DoctorModelInConsultationModelResponseImpl _value,
      $Res Function(_$DoctorModelInConsultationModelResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? firstName = freezed,
    Object? lastName = freezed,
    Object? email = freezed,
    Object? phone = freezed,
    Object? specialty = freezed,
    Object? workingplace = freezed,
    Object? governorate = freezed,
    Object? image = freezed,
    Object? syndicateCard = freezed,
    Object? isSyndicateCardRequired = freezed,
    Object? patientsCount = freezed,
    Object? score = freezed,
    Object? role = freezed,
    Object? status = freezed,
    Object? isVerified = freezed,
    Object? isInvited = freezed,
    Object? openConsultationId = freezed,
    Object? askedAt = freezed,
    Object? consultedBefore = freezed,
  }) {
    return _then(_$DoctorModelInConsultationModelResponseImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      firstName: freezed == firstName
          ? _value.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String?,
      lastName: freezed == lastName
          ? _value.lastName
          : lastName // ignore: cast_nullable_to_non_nullable
              as String?,
      email: freezed == email
          ? _value.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      specialty: freezed == specialty
          ? _value.specialty
          : specialty // ignore: cast_nullable_to_non_nullable
              as String?,
      workingplace: freezed == workingplace
          ? _value.workingplace
          : workingplace // ignore: cast_nullable_to_non_nullable
              as String?,
      governorate: freezed == governorate
          ? _value.governorate
          : governorate // ignore: cast_nullable_to_non_nullable
              as String?,
      image: freezed == image
          ? _value.image
          : image // ignore: cast_nullable_to_non_nullable
              as String?,
      syndicateCard: freezed == syndicateCard
          ? _value.syndicateCard
          : syndicateCard // ignore: cast_nullable_to_non_nullable
              as String?,
      isSyndicateCardRequired: freezed == isSyndicateCardRequired
          ? _value.isSyndicateCardRequired
          : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
              as String?,
      patientsCount: freezed == patientsCount
          ? _value.patientsCount
          : patientsCount // ignore: cast_nullable_to_non_nullable
              as String?,
      score: freezed == score
          ? _value.score
          : score // ignore: cast_nullable_to_non_nullable
              as String?,
      role: freezed == role
          ? _value.role
          : role // ignore: cast_nullable_to_non_nullable
              as String?,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      isVerified: freezed == isVerified
          ? _value.isVerified
          : isVerified // ignore: cast_nullable_to_non_nullable
              as String?,
      isInvited: freezed == isInvited
          ? _value.isInvited
          : isInvited // ignore: cast_nullable_to_non_nullable
              as bool?,
      openConsultationId: freezed == openConsultationId
          ? _value.openConsultationId
          : openConsultationId // ignore: cast_nullable_to_non_nullable
              as int?,
      askedAt: freezed == askedAt
          ? _value.askedAt
          : askedAt // ignore: cast_nullable_to_non_nullable
              as String?,
      consultedBefore: freezed == consultedBefore
          ? _value.consultedBefore
          : consultedBefore // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DoctorModelInConsultationModelResponseImpl
    implements _DoctorModelInConsultationModelResponse {
  const _$DoctorModelInConsultationModelResponseImpl(
      {@JsonKey(fromJson: _parseId) this.id,
      @JsonKey(name: 'name') this.firstName,
      @JsonKey(name: 'lname') this.lastName,
      this.email,
      this.phone,
      this.specialty,
      this.workingplace,
      this.governorate,
      this.image,
      @JsonKey(name: 'syndicate_card') this.syndicateCard,
      this.isSyndicateCardRequired,
      @JsonKey(name: 'patients_count') this.patientsCount,
      this.score,
      this.role,
      this.status,
      this.isVerified,
      @JsonKey(name: 'is_invited') this.isInvited,
      @JsonKey(name: 'open_consultation_id', fromJson: _parseId)
      this.openConsultationId,
      @JsonKey(name: 'asked_at') this.askedAt,
      @JsonKey(name: 'consulted_before') this.consultedBefore});

  factory _$DoctorModelInConsultationModelResponseImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$DoctorModelInConsultationModelResponseImplFromJson(json);

  @override
  @JsonKey(fromJson: _parseId)
  final int? id;
  @override
  @JsonKey(name: 'name')
  final String? firstName;
  @override
  @JsonKey(name: 'lname')
  final String? lastName;
  @override
  final String? email;
  @override
  final String? phone;
  @override
  final String? specialty;
  @override
  final String? workingplace;
  @override
  final String? governorate;
  @override
  final String? image;
  @override
  @JsonKey(name: 'syndicate_card')
  final String? syndicateCard;
  @override
  final String? isSyndicateCardRequired;
  @override
  @JsonKey(name: 'patients_count')
  final String? patientsCount;
  @override
  final String? score;
  @override
  final String? role;
  @override
  final String? status;
  @override
  final String? isVerified;

  /// Joined from an e-mail invitation; their card is not checked yet.
  @override
  @JsonKey(name: 'is_invited')
  final bool? isInvited;

  /// The open consultation this doctor already has about the patient.
  @override
  @JsonKey(name: 'open_consultation_id', fromJson: _parseId)
  final int? openConsultationId;
  @override
  @JsonKey(name: 'asked_at')
  final String? askedAt;

  /// One of us asked the other before (only in the list of colleagues).
  @override
  @JsonKey(name: 'consulted_before')
  final bool? consultedBefore;

  @override
  String toString() {
    return 'DoctorModelInConsultationModelResponse(id: $id, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, specialty: $specialty, workingplace: $workingplace, governorate: $governorate, image: $image, syndicateCard: $syndicateCard, isSyndicateCardRequired: $isSyndicateCardRequired, patientsCount: $patientsCount, score: $score, role: $role, status: $status, isVerified: $isVerified, isInvited: $isInvited, openConsultationId: $openConsultationId, askedAt: $askedAt, consultedBefore: $consultedBefore)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DoctorModelInConsultationModelResponseImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.firstName, firstName) ||
                other.firstName == firstName) &&
            (identical(other.lastName, lastName) ||
                other.lastName == lastName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.specialty, specialty) ||
                other.specialty == specialty) &&
            (identical(other.workingplace, workingplace) ||
                other.workingplace == workingplace) &&
            (identical(other.governorate, governorate) ||
                other.governorate == governorate) &&
            (identical(other.image, image) || other.image == image) &&
            (identical(other.syndicateCard, syndicateCard) ||
                other.syndicateCard == syndicateCard) &&
            (identical(
                    other.isSyndicateCardRequired, isSyndicateCardRequired) ||
                other.isSyndicateCardRequired == isSyndicateCardRequired) &&
            (identical(other.patientsCount, patientsCount) ||
                other.patientsCount == patientsCount) &&
            (identical(other.score, score) || other.score == score) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.isVerified, isVerified) ||
                other.isVerified == isVerified) &&
            (identical(other.isInvited, isInvited) ||
                other.isInvited == isInvited) &&
            (identical(other.openConsultationId, openConsultationId) ||
                other.openConsultationId == openConsultationId) &&
            (identical(other.askedAt, askedAt) || other.askedAt == askedAt) &&
            (identical(other.consultedBefore, consultedBefore) ||
                other.consultedBefore == consultedBefore));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        firstName,
        lastName,
        email,
        phone,
        specialty,
        workingplace,
        governorate,
        image,
        syndicateCard,
        isSyndicateCardRequired,
        patientsCount,
        score,
        role,
        status,
        isVerified,
        isInvited,
        openConsultationId,
        askedAt,
        consultedBefore
      ]);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DoctorModelInConsultationModelResponseImplCopyWith<
          _$DoctorModelInConsultationModelResponseImpl>
      get copyWith =>
          __$$DoctorModelInConsultationModelResponseImplCopyWithImpl<
              _$DoctorModelInConsultationModelResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DoctorModelInConsultationModelResponseImplToJson(
      this,
    );
  }
}

abstract class _DoctorModelInConsultationModelResponse
    implements DoctorModelInConsultationModelResponse {
  const factory _DoctorModelInConsultationModelResponse(
          {@JsonKey(fromJson: _parseId) final int? id,
          @JsonKey(name: 'name') final String? firstName,
          @JsonKey(name: 'lname') final String? lastName,
          final String? email,
          final String? phone,
          final String? specialty,
          final String? workingplace,
          final String? governorate,
          final String? image,
          @JsonKey(name: 'syndicate_card') final String? syndicateCard,
          final String? isSyndicateCardRequired,
          @JsonKey(name: 'patients_count') final String? patientsCount,
          final String? score,
          final String? role,
          final String? status,
          final String? isVerified,
          @JsonKey(name: 'is_invited') final bool? isInvited,
          @JsonKey(name: 'open_consultation_id', fromJson: _parseId)
          final int? openConsultationId,
          @JsonKey(name: 'asked_at') final String? askedAt,
          @JsonKey(name: 'consulted_before') final bool? consultedBefore}) =
      _$DoctorModelInConsultationModelResponseImpl;

  factory _DoctorModelInConsultationModelResponse.fromJson(
          Map<String, dynamic> json) =
      _$DoctorModelInConsultationModelResponseImpl.fromJson;

  @override
  @JsonKey(fromJson: _parseId)
  int? get id;
  @override
  @JsonKey(name: 'name')
  String? get firstName;
  @override
  @JsonKey(name: 'lname')
  String? get lastName;
  @override
  String? get email;
  @override
  String? get phone;
  @override
  String? get specialty;
  @override
  String? get workingplace;
  @override
  String? get governorate;
  @override
  String? get image;
  @override
  @JsonKey(name: 'syndicate_card')
  String? get syndicateCard;
  @override
  String? get isSyndicateCardRequired;
  @override
  @JsonKey(name: 'patients_count')
  String? get patientsCount;
  @override
  String? get score;
  @override
  String? get role;
  @override
  String? get status;
  @override
  String? get isVerified;
  @override

  /// Joined from an e-mail invitation; their card is not checked yet.
  @JsonKey(name: 'is_invited')
  bool? get isInvited;
  @override

  /// The open consultation this doctor already has about the patient.
  @JsonKey(name: 'open_consultation_id', fromJson: _parseId)
  int? get openConsultationId;
  @override
  @JsonKey(name: 'asked_at')
  String? get askedAt;
  @override

  /// One of us asked the other before (only in the list of colleagues).
  @JsonKey(name: 'consulted_before')
  bool? get consultedBefore;
  @override
  @JsonKey(ignore: true)
  _$$DoctorModelInConsultationModelResponseImplCopyWith<
          _$DoctorModelInConsultationModelResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}
