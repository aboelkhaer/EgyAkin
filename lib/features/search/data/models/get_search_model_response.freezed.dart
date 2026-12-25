// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_search_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

GetSearchModelResponse _$GetSearchModelResponseFromJson(
    Map<String, dynamic> json) {
  return _GetSearchModelResponse.fromJson(json);
}

/// @nodoc
mixin _$GetSearchModelResponse {
  bool? get value => throw _privateConstructorUsedError;
  @JsonKey(name: 'sort_options')
  List<SortOptionModelResponse>? get sortOptions =>
      throw _privateConstructorUsedError;
  @JsonKey(name: 'sort')
  AppliedSortModelResponse? get sort => throw _privateConstructorUsedError;
  GetSearchDataModelResponse? get data => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GetSearchModelResponseCopyWith<GetSearchModelResponse> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GetSearchModelResponseCopyWith<$Res> {
  factory $GetSearchModelResponseCopyWith(GetSearchModelResponse value,
          $Res Function(GetSearchModelResponse) then) =
      _$GetSearchModelResponseCopyWithImpl<$Res, GetSearchModelResponse>;
  @useResult
  $Res call(
      {bool? value,
      @JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,
      @JsonKey(name: 'sort') AppliedSortModelResponse? sort,
      GetSearchDataModelResponse? data});

  $AppliedSortModelResponseCopyWith<$Res>? get sort;
  $GetSearchDataModelResponseCopyWith<$Res>? get data;
}

/// @nodoc
class _$GetSearchModelResponseCopyWithImpl<$Res,
        $Val extends GetSearchModelResponse>
    implements $GetSearchModelResponseCopyWith<$Res> {
  _$GetSearchModelResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = freezed,
    Object? sortOptions = freezed,
    Object? sort = freezed,
    Object? data = freezed,
  }) {
    return _then(_value.copyWith(
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as bool?,
      sortOptions: freezed == sortOptions
          ? _value.sortOptions
          : sortOptions // ignore: cast_nullable_to_non_nullable
              as List<SortOptionModelResponse>?,
      sort: freezed == sort
          ? _value.sort
          : sort // ignore: cast_nullable_to_non_nullable
              as AppliedSortModelResponse?,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as GetSearchDataModelResponse?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $AppliedSortModelResponseCopyWith<$Res>? get sort {
    if (_value.sort == null) {
      return null;
    }

    return $AppliedSortModelResponseCopyWith<$Res>(_value.sort!, (value) {
      return _then(_value.copyWith(sort: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $GetSearchDataModelResponseCopyWith<$Res>? get data {
    if (_value.data == null) {
      return null;
    }

    return $GetSearchDataModelResponseCopyWith<$Res>(_value.data!, (value) {
      return _then(_value.copyWith(data: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$GetSearchModelResponseImplCopyWith<$Res>
    implements $GetSearchModelResponseCopyWith<$Res> {
  factory _$$GetSearchModelResponseImplCopyWith(
          _$GetSearchModelResponseImpl value,
          $Res Function(_$GetSearchModelResponseImpl) then) =
      __$$GetSearchModelResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool? value,
      @JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,
      @JsonKey(name: 'sort') AppliedSortModelResponse? sort,
      GetSearchDataModelResponse? data});

  @override
  $AppliedSortModelResponseCopyWith<$Res>? get sort;
  @override
  $GetSearchDataModelResponseCopyWith<$Res>? get data;
}

/// @nodoc
class __$$GetSearchModelResponseImplCopyWithImpl<$Res>
    extends _$GetSearchModelResponseCopyWithImpl<$Res,
        _$GetSearchModelResponseImpl>
    implements _$$GetSearchModelResponseImplCopyWith<$Res> {
  __$$GetSearchModelResponseImplCopyWithImpl(
      _$GetSearchModelResponseImpl _value,
      $Res Function(_$GetSearchModelResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? value = freezed,
    Object? sortOptions = freezed,
    Object? sort = freezed,
    Object? data = freezed,
  }) {
    return _then(_$GetSearchModelResponseImpl(
      value: freezed == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as bool?,
      sortOptions: freezed == sortOptions
          ? _value._sortOptions
          : sortOptions // ignore: cast_nullable_to_non_nullable
              as List<SortOptionModelResponse>?,
      sort: freezed == sort
          ? _value.sort
          : sort // ignore: cast_nullable_to_non_nullable
              as AppliedSortModelResponse?,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as GetSearchDataModelResponse?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GetSearchModelResponseImpl implements _GetSearchModelResponse {
  const _$GetSearchModelResponseImpl(
      {this.value,
      @JsonKey(name: 'sort_options')
      final List<SortOptionModelResponse>? sortOptions,
      @JsonKey(name: 'sort') this.sort,
      this.data})
      : _sortOptions = sortOptions;

  factory _$GetSearchModelResponseImpl.fromJson(Map<String, dynamic> json) =>
      _$$GetSearchModelResponseImplFromJson(json);

  @override
  final bool? value;
  final List<SortOptionModelResponse>? _sortOptions;
  @override
  @JsonKey(name: 'sort_options')
  List<SortOptionModelResponse>? get sortOptions {
    final value = _sortOptions;
    if (value == null) return null;
    if (_sortOptions is EqualUnmodifiableListView) return _sortOptions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  @JsonKey(name: 'sort')
  final AppliedSortModelResponse? sort;
  @override
  final GetSearchDataModelResponse? data;

  @override
  String toString() {
    return 'GetSearchModelResponse(value: $value, sortOptions: $sortOptions, sort: $sort, data: $data)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GetSearchModelResponseImpl &&
            (identical(other.value, value) || other.value == value) &&
            const DeepCollectionEquality()
                .equals(other._sortOptions, _sortOptions) &&
            (identical(other.sort, sort) || other.sort == sort) &&
            (identical(other.data, data) || other.data == data));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, value,
      const DeepCollectionEquality().hash(_sortOptions), sort, data);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$GetSearchModelResponseImplCopyWith<_$GetSearchModelResponseImpl>
      get copyWith => __$$GetSearchModelResponseImplCopyWithImpl<
          _$GetSearchModelResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GetSearchModelResponseImplToJson(
      this,
    );
  }
}

abstract class _GetSearchModelResponse implements GetSearchModelResponse {
  const factory _GetSearchModelResponse(
      {final bool? value,
      @JsonKey(name: 'sort_options')
      final List<SortOptionModelResponse>? sortOptions,
      @JsonKey(name: 'sort') final AppliedSortModelResponse? sort,
      final GetSearchDataModelResponse? data}) = _$GetSearchModelResponseImpl;

  factory _GetSearchModelResponse.fromJson(Map<String, dynamic> json) =
      _$GetSearchModelResponseImpl.fromJson;

  @override
  bool? get value;
  @override
  @JsonKey(name: 'sort_options')
  List<SortOptionModelResponse>? get sortOptions;
  @override
  @JsonKey(name: 'sort')
  AppliedSortModelResponse? get sort;
  @override
  GetSearchDataModelResponse? get data;
  @override
  @JsonKey(ignore: true)
  _$$GetSearchModelResponseImplCopyWith<_$GetSearchModelResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}

GetSearchDataModelResponse _$GetSearchDataModelResponseFromJson(
    Map<String, dynamic> json) {
  return _GetSearchDataModelResponse.fromJson(json);
}

/// @nodoc
mixin _$GetSearchDataModelResponse {
  List<PatientHomeDataModel>? get patients =>
      throw _privateConstructorUsedError;
  List<SearchDataForDosesModelResponse>? get doses =>
      throw _privateConstructorUsedError;

  /// Colleagues whose name matches; only the v4 search sends them.
  List<DoctorModel>? get doctors => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $GetSearchDataModelResponseCopyWith<GetSearchDataModelResponse>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GetSearchDataModelResponseCopyWith<$Res> {
  factory $GetSearchDataModelResponseCopyWith(GetSearchDataModelResponse value,
          $Res Function(GetSearchDataModelResponse) then) =
      _$GetSearchDataModelResponseCopyWithImpl<$Res,
          GetSearchDataModelResponse>;
  @useResult
  $Res call(
      {List<PatientHomeDataModel>? patients,
      List<SearchDataForDosesModelResponse>? doses,
      List<DoctorModel>? doctors});
}

/// @nodoc
class _$GetSearchDataModelResponseCopyWithImpl<$Res,
        $Val extends GetSearchDataModelResponse>
    implements $GetSearchDataModelResponseCopyWith<$Res> {
  _$GetSearchDataModelResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? patients = freezed,
    Object? doses = freezed,
    Object? doctors = freezed,
  }) {
    return _then(_value.copyWith(
      patients: freezed == patients
          ? _value.patients
          : patients // ignore: cast_nullable_to_non_nullable
              as List<PatientHomeDataModel>?,
      doses: freezed == doses
          ? _value.doses
          : doses // ignore: cast_nullable_to_non_nullable
              as List<SearchDataForDosesModelResponse>?,
      doctors: freezed == doctors
          ? _value.doctors
          : doctors // ignore: cast_nullable_to_non_nullable
              as List<DoctorModel>?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$GetSearchDataModelResponseImplCopyWith<$Res>
    implements $GetSearchDataModelResponseCopyWith<$Res> {
  factory _$$GetSearchDataModelResponseImplCopyWith(
          _$GetSearchDataModelResponseImpl value,
          $Res Function(_$GetSearchDataModelResponseImpl) then) =
      __$$GetSearchDataModelResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<PatientHomeDataModel>? patients,
      List<SearchDataForDosesModelResponse>? doses,
      List<DoctorModel>? doctors});
}

/// @nodoc
class __$$GetSearchDataModelResponseImplCopyWithImpl<$Res>
    extends _$GetSearchDataModelResponseCopyWithImpl<$Res,
        _$GetSearchDataModelResponseImpl>
    implements _$$GetSearchDataModelResponseImplCopyWith<$Res> {
  __$$GetSearchDataModelResponseImplCopyWithImpl(
      _$GetSearchDataModelResponseImpl _value,
      $Res Function(_$GetSearchDataModelResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? patients = freezed,
    Object? doses = freezed,
    Object? doctors = freezed,
  }) {
    return _then(_$GetSearchDataModelResponseImpl(
      patients: freezed == patients
          ? _value._patients
          : patients // ignore: cast_nullable_to_non_nullable
              as List<PatientHomeDataModel>?,
      doses: freezed == doses
          ? _value._doses
          : doses // ignore: cast_nullable_to_non_nullable
              as List<SearchDataForDosesModelResponse>?,
      doctors: freezed == doctors
          ? _value._doctors
          : doctors // ignore: cast_nullable_to_non_nullable
              as List<DoctorModel>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$GetSearchDataModelResponseImpl implements _GetSearchDataModelResponse {
  const _$GetSearchDataModelResponseImpl(
      {final List<PatientHomeDataModel>? patients,
      final List<SearchDataForDosesModelResponse>? doses,
      final List<DoctorModel>? doctors})
      : _patients = patients,
        _doses = doses,
        _doctors = doctors;

  factory _$GetSearchDataModelResponseImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$GetSearchDataModelResponseImplFromJson(json);

  final List<PatientHomeDataModel>? _patients;
  @override
  List<PatientHomeDataModel>? get patients {
    final value = _patients;
    if (value == null) return null;
    if (_patients is EqualUnmodifiableListView) return _patients;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<SearchDataForDosesModelResponse>? _doses;
  @override
  List<SearchDataForDosesModelResponse>? get doses {
    final value = _doses;
    if (value == null) return null;
    if (_doses is EqualUnmodifiableListView) return _doses;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Colleagues whose name matches; only the v4 search sends them.
  final List<DoctorModel>? _doctors;

  /// Colleagues whose name matches; only the v4 search sends them.
  @override
  List<DoctorModel>? get doctors {
    final value = _doctors;
    if (value == null) return null;
    if (_doctors is EqualUnmodifiableListView) return _doctors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'GetSearchDataModelResponse(patients: $patients, doses: $doses, doctors: $doctors)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GetSearchDataModelResponseImpl &&
            const DeepCollectionEquality().equals(other._patients, _patients) &&
            const DeepCollectionEquality().equals(other._doses, _doses) &&
            const DeepCollectionEquality().equals(other._doctors, _doctors));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_patients),
      const DeepCollectionEquality().hash(_doses),
      const DeepCollectionEquality().hash(_doctors));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$GetSearchDataModelResponseImplCopyWith<_$GetSearchDataModelResponseImpl>
      get copyWith => __$$GetSearchDataModelResponseImplCopyWithImpl<
          _$GetSearchDataModelResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$GetSearchDataModelResponseImplToJson(
      this,
    );
  }
}

abstract class _GetSearchDataModelResponse
    implements GetSearchDataModelResponse {
  const factory _GetSearchDataModelResponse(
      {final List<PatientHomeDataModel>? patients,
      final List<SearchDataForDosesModelResponse>? doses,
      final List<DoctorModel>? doctors}) = _$GetSearchDataModelResponseImpl;

  factory _GetSearchDataModelResponse.fromJson(Map<String, dynamic> json) =
      _$GetSearchDataModelResponseImpl.fromJson;

  @override
  List<PatientHomeDataModel>? get patients;
  @override
  List<SearchDataForDosesModelResponse>? get doses;
  @override

  /// Colleagues whose name matches; only the v4 search sends them.
  List<DoctorModel>? get doctors;
  @override
  @JsonKey(ignore: true)
  _$$GetSearchDataModelResponseImplCopyWith<_$GetSearchDataModelResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}

SearchDataForDosesModelResponse _$SearchDataForDosesModelResponseFromJson(
    Map<String, dynamic> json) {
  return _SearchDataForDosesModelResponse.fromJson(json);
}

/// @nodoc
mixin _$SearchDataForDosesModelResponse {
  int? get id => throw _privateConstructorUsedError;
  String? get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get dose => throw _privateConstructorUsedError;
  @JsonKey(name: 'created_at')
  String? get createdAt => throw _privateConstructorUsedError;

  /// The doctor's own dose (v4): only they see it. The shared ones say
  /// nothing here.
  bool get mine => throw _privateConstructorUsedError;

  /// Where the doctor's suggestion stands: own, suggested, added, sent_back.
  String? get status => throw _privateConstructorUsedError;
  @JsonKey(name: 'review_note')
  String? get reviewNote => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $SearchDataForDosesModelResponseCopyWith<SearchDataForDosesModelResponse>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $SearchDataForDosesModelResponseCopyWith<$Res> {
  factory $SearchDataForDosesModelResponseCopyWith(
          SearchDataForDosesModelResponse value,
          $Res Function(SearchDataForDosesModelResponse) then) =
      _$SearchDataForDosesModelResponseCopyWithImpl<$Res,
          SearchDataForDosesModelResponse>;
  @useResult
  $Res call(
      {int? id,
      String? title,
      String? description,
      String? dose,
      @JsonKey(name: 'created_at') String? createdAt,
      bool mine,
      String? status,
      @JsonKey(name: 'review_note') String? reviewNote});
}

/// @nodoc
class _$SearchDataForDosesModelResponseCopyWithImpl<$Res,
        $Val extends SearchDataForDosesModelResponse>
    implements $SearchDataForDosesModelResponseCopyWith<$Res> {
  _$SearchDataForDosesModelResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? title = freezed,
    Object? description = freezed,
    Object? dose = freezed,
    Object? createdAt = freezed,
    Object? mine = null,
    Object? status = freezed,
    Object? reviewNote = freezed,
  }) {
    return _then(_value.copyWith(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      title: freezed == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      dose: freezed == dose
          ? _value.dose
          : dose // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      mine: null == mine
          ? _value.mine
          : mine // ignore: cast_nullable_to_non_nullable
              as bool,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      reviewNote: freezed == reviewNote
          ? _value.reviewNote
          : reviewNote // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$SearchDataForDosesModelResponseImplCopyWith<$Res>
    implements $SearchDataForDosesModelResponseCopyWith<$Res> {
  factory _$$SearchDataForDosesModelResponseImplCopyWith(
          _$SearchDataForDosesModelResponseImpl value,
          $Res Function(_$SearchDataForDosesModelResponseImpl) then) =
      __$$SearchDataForDosesModelResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int? id,
      String? title,
      String? description,
      String? dose,
      @JsonKey(name: 'created_at') String? createdAt,
      bool mine,
      String? status,
      @JsonKey(name: 'review_note') String? reviewNote});
}

/// @nodoc
class __$$SearchDataForDosesModelResponseImplCopyWithImpl<$Res>
    extends _$SearchDataForDosesModelResponseCopyWithImpl<$Res,
        _$SearchDataForDosesModelResponseImpl>
    implements _$$SearchDataForDosesModelResponseImplCopyWith<$Res> {
  __$$SearchDataForDosesModelResponseImplCopyWithImpl(
      _$SearchDataForDosesModelResponseImpl _value,
      $Res Function(_$SearchDataForDosesModelResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = freezed,
    Object? title = freezed,
    Object? description = freezed,
    Object? dose = freezed,
    Object? createdAt = freezed,
    Object? mine = null,
    Object? status = freezed,
    Object? reviewNote = freezed,
  }) {
    return _then(_$SearchDataForDosesModelResponseImpl(
      id: freezed == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int?,
      title: freezed == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String?,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      dose: freezed == dose
          ? _value.dose
          : dose // ignore: cast_nullable_to_non_nullable
              as String?,
      createdAt: freezed == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as String?,
      mine: null == mine
          ? _value.mine
          : mine // ignore: cast_nullable_to_non_nullable
              as bool,
      status: freezed == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String?,
      reviewNote: freezed == reviewNote
          ? _value.reviewNote
          : reviewNote // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$SearchDataForDosesModelResponseImpl
    implements _SearchDataForDosesModelResponse {
  const _$SearchDataForDosesModelResponseImpl(
      {this.id,
      this.title,
      this.description,
      this.dose,
      @JsonKey(name: 'created_at') this.createdAt,
      this.mine = false,
      this.status,
      @JsonKey(name: 'review_note') this.reviewNote});

  factory _$SearchDataForDosesModelResponseImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$SearchDataForDosesModelResponseImplFromJson(json);

  @override
  final int? id;
  @override
  final String? title;
  @override
  final String? description;
  @override
  final String? dose;
  @override
  @JsonKey(name: 'created_at')
  final String? createdAt;

  /// The doctor's own dose (v4): only they see it. The shared ones say
  /// nothing here.
  @override
  @JsonKey()
  final bool mine;

  /// Where the doctor's suggestion stands: own, suggested, added, sent_back.
  @override
  final String? status;
  @override
  @JsonKey(name: 'review_note')
  final String? reviewNote;

  @override
  String toString() {
    return 'SearchDataForDosesModelResponse(id: $id, title: $title, description: $description, dose: $dose, createdAt: $createdAt, mine: $mine, status: $status, reviewNote: $reviewNote)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SearchDataForDosesModelResponseImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.dose, dose) || other.dose == dose) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.mine, mine) || other.mine == mine) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.reviewNote, reviewNote) ||
                other.reviewNote == reviewNote));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, title, description, dose,
      createdAt, mine, status, reviewNote);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SearchDataForDosesModelResponseImplCopyWith<
          _$SearchDataForDosesModelResponseImpl>
      get copyWith => __$$SearchDataForDosesModelResponseImplCopyWithImpl<
          _$SearchDataForDosesModelResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$SearchDataForDosesModelResponseImplToJson(
      this,
    );
  }
}

abstract class _SearchDataForDosesModelResponse
    implements SearchDataForDosesModelResponse {
  const factory _SearchDataForDosesModelResponse(
          {final int? id,
          final String? title,
          final String? description,
          final String? dose,
          @JsonKey(name: 'created_at') final String? createdAt,
          final bool mine,
          final String? status,
          @JsonKey(name: 'review_note') final String? reviewNote}) =
      _$SearchDataForDosesModelResponseImpl;

  factory _SearchDataForDosesModelResponse.fromJson(Map<String, dynamic> json) =
      _$SearchDataForDosesModelResponseImpl.fromJson;

  @override
  int? get id;
  @override
  String? get title;
  @override
  String? get description;
  @override
  String? get dose;
  @override
  @JsonKey(name: 'created_at')
  String? get createdAt;
  @override

  /// The doctor's own dose (v4): only they see it. The shared ones say
  /// nothing here.
  bool get mine;
  @override

  /// Where the doctor's suggestion stands: own, suggested, added, sent_back.
  String? get status;
  @override
  @JsonKey(name: 'review_note')
  String? get reviewNote;
  @override
  @JsonKey(ignore: true)
  _$$SearchDataForDosesModelResponseImplCopyWith<
          _$SearchDataForDosesModelResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}
