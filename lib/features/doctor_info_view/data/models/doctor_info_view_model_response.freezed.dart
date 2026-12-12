// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'doctor_info_view_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

DoctorInfoViewModelResponse _$DoctorInfoViewModelResponseFromJson(
    Map<String, dynamic> json) {
  return _DoctorInfoViewModelResponse.fromJson(json);
}

/// @nodoc
mixin _$DoctorInfoViewModelResponse {
  @JsonKey(name: 'patient_count')
  String? get patientCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'score_value')
  String? get scoreValue => throw _privateConstructorUsedError;
  @JsonKey(name: 'posts_count')
  String? get postsCount => throw _privateConstructorUsedError;
  @JsonKey(name: 'saved_posts_count')
  String? get savedPostsCount => throw _privateConstructorUsedError;
  DoctorModel? get data => throw _privateConstructorUsedError;
  @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)
  List<RegistrationFieldModel>? get profileFields =>
      throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $DoctorInfoViewModelResponseCopyWith<DoctorInfoViewModelResponse>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DoctorInfoViewModelResponseCopyWith<$Res> {
  factory $DoctorInfoViewModelResponseCopyWith(
          DoctorInfoViewModelResponse value,
          $Res Function(DoctorInfoViewModelResponse) then) =
      _$DoctorInfoViewModelResponseCopyWithImpl<$Res,
          DoctorInfoViewModelResponse>;
  @useResult
  $Res call(
      {@JsonKey(name: 'patient_count') String? patientCount,
      @JsonKey(name: 'score_value') String? scoreValue,
      @JsonKey(name: 'posts_count') String? postsCount,
      @JsonKey(name: 'saved_posts_count') String? savedPostsCount,
      DoctorModel? data,
      @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)
      List<RegistrationFieldModel>? profileFields});

  $DoctorModelCopyWith<$Res>? get data;
}

/// @nodoc
class _$DoctorInfoViewModelResponseCopyWithImpl<$Res,
        $Val extends DoctorInfoViewModelResponse>
    implements $DoctorInfoViewModelResponseCopyWith<$Res> {
  _$DoctorInfoViewModelResponseCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? patientCount = freezed,
    Object? scoreValue = freezed,
    Object? postsCount = freezed,
    Object? savedPostsCount = freezed,
    Object? data = freezed,
    Object? profileFields = freezed,
  }) {
    return _then(_value.copyWith(
      patientCount: freezed == patientCount
          ? _value.patientCount
          : patientCount // ignore: cast_nullable_to_non_nullable
              as String?,
      scoreValue: freezed == scoreValue
          ? _value.scoreValue
          : scoreValue // ignore: cast_nullable_to_non_nullable
              as String?,
      postsCount: freezed == postsCount
          ? _value.postsCount
          : postsCount // ignore: cast_nullable_to_non_nullable
              as String?,
      savedPostsCount: freezed == savedPostsCount
          ? _value.savedPostsCount
          : savedPostsCount // ignore: cast_nullable_to_non_nullable
              as String?,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as DoctorModel?,
      profileFields: freezed == profileFields
          ? _value.profileFields
          : profileFields // ignore: cast_nullable_to_non_nullable
              as List<RegistrationFieldModel>?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $DoctorModelCopyWith<$Res>? get data {
    if (_value.data == null) {
      return null;
    }

    return $DoctorModelCopyWith<$Res>(_value.data!, (value) {
      return _then(_value.copyWith(data: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$DoctorInfoViewModelResponseImplCopyWith<$Res>
    implements $DoctorInfoViewModelResponseCopyWith<$Res> {
  factory _$$DoctorInfoViewModelResponseImplCopyWith(
          _$DoctorInfoViewModelResponseImpl value,
          $Res Function(_$DoctorInfoViewModelResponseImpl) then) =
      __$$DoctorInfoViewModelResponseImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@JsonKey(name: 'patient_count') String? patientCount,
      @JsonKey(name: 'score_value') String? scoreValue,
      @JsonKey(name: 'posts_count') String? postsCount,
      @JsonKey(name: 'saved_posts_count') String? savedPostsCount,
      DoctorModel? data,
      @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)
      List<RegistrationFieldModel>? profileFields});

  @override
  $DoctorModelCopyWith<$Res>? get data;
}

/// @nodoc
class __$$DoctorInfoViewModelResponseImplCopyWithImpl<$Res>
    extends _$DoctorInfoViewModelResponseCopyWithImpl<$Res,
        _$DoctorInfoViewModelResponseImpl>
    implements _$$DoctorInfoViewModelResponseImplCopyWith<$Res> {
  __$$DoctorInfoViewModelResponseImplCopyWithImpl(
      _$DoctorInfoViewModelResponseImpl _value,
      $Res Function(_$DoctorInfoViewModelResponseImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? patientCount = freezed,
    Object? scoreValue = freezed,
    Object? postsCount = freezed,
    Object? savedPostsCount = freezed,
    Object? data = freezed,
    Object? profileFields = freezed,
  }) {
    return _then(_$DoctorInfoViewModelResponseImpl(
      patientCount: freezed == patientCount
          ? _value.patientCount
          : patientCount // ignore: cast_nullable_to_non_nullable
              as String?,
      scoreValue: freezed == scoreValue
          ? _value.scoreValue
          : scoreValue // ignore: cast_nullable_to_non_nullable
              as String?,
      postsCount: freezed == postsCount
          ? _value.postsCount
          : postsCount // ignore: cast_nullable_to_non_nullable
              as String?,
      savedPostsCount: freezed == savedPostsCount
          ? _value.savedPostsCount
          : savedPostsCount // ignore: cast_nullable_to_non_nullable
              as String?,
      data: freezed == data
          ? _value.data
          : data // ignore: cast_nullable_to_non_nullable
              as DoctorModel?,
      profileFields: freezed == profileFields
          ? _value._profileFields
          : profileFields // ignore: cast_nullable_to_non_nullable
              as List<RegistrationFieldModel>?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$DoctorInfoViewModelResponseImpl
    implements _DoctorInfoViewModelResponse {
  const _$DoctorInfoViewModelResponseImpl(
      {@JsonKey(name: 'patient_count') this.patientCount,
      @JsonKey(name: 'score_value') this.scoreValue,
      @JsonKey(name: 'posts_count') this.postsCount,
      @JsonKey(name: 'saved_posts_count') this.savedPostsCount,
      this.data,
      @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)
      final List<RegistrationFieldModel>? profileFields})
      : _profileFields = profileFields;

  factory _$DoctorInfoViewModelResponseImpl.fromJson(
          Map<String, dynamic> json) =>
      _$$DoctorInfoViewModelResponseImplFromJson(json);

  @override
  @JsonKey(name: 'patient_count')
  final String? patientCount;
  @override
  @JsonKey(name: 'score_value')
  final String? scoreValue;
  @override
  @JsonKey(name: 'posts_count')
  final String? postsCount;
  @override
  @JsonKey(name: 'saved_posts_count')
  final String? savedPostsCount;
  @override
  final DoctorModel? data;
  final List<RegistrationFieldModel>? _profileFields;
  @override
  @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)
  List<RegistrationFieldModel>? get profileFields {
    final value = _profileFields;
    if (value == null) return null;
    if (_profileFields is EqualUnmodifiableListView) return _profileFields;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  String toString() {
    return 'DoctorInfoViewModelResponse(patientCount: $patientCount, scoreValue: $scoreValue, postsCount: $postsCount, savedPostsCount: $savedPostsCount, data: $data, profileFields: $profileFields)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DoctorInfoViewModelResponseImpl &&
            (identical(other.patientCount, patientCount) ||
                other.patientCount == patientCount) &&
            (identical(other.scoreValue, scoreValue) ||
                other.scoreValue == scoreValue) &&
            (identical(other.postsCount, postsCount) ||
                other.postsCount == postsCount) &&
            (identical(other.savedPostsCount, savedPostsCount) ||
                other.savedPostsCount == savedPostsCount) &&
            (identical(other.data, data) || other.data == data) &&
            const DeepCollectionEquality()
                .equals(other._profileFields, _profileFields));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      patientCount,
      scoreValue,
      postsCount,
      savedPostsCount,
      data,
      const DeepCollectionEquality().hash(_profileFields));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$DoctorInfoViewModelResponseImplCopyWith<_$DoctorInfoViewModelResponseImpl>
      get copyWith => __$$DoctorInfoViewModelResponseImplCopyWithImpl<
          _$DoctorInfoViewModelResponseImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$DoctorInfoViewModelResponseImplToJson(
      this,
    );
  }
}

abstract class _DoctorInfoViewModelResponse
    implements DoctorInfoViewModelResponse {
  const factory _DoctorInfoViewModelResponse(
          {@JsonKey(name: 'patient_count') final String? patientCount,
          @JsonKey(name: 'score_value') final String? scoreValue,
          @JsonKey(name: 'posts_count') final String? postsCount,
          @JsonKey(name: 'saved_posts_count') final String? savedPostsCount,
          final DoctorModel? data,
          @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)
          final List<RegistrationFieldModel>? profileFields}) =
      _$DoctorInfoViewModelResponseImpl;

  factory _DoctorInfoViewModelResponse.fromJson(Map<String, dynamic> json) =
      _$DoctorInfoViewModelResponseImpl.fromJson;

  @override
  @JsonKey(name: 'patient_count')
  String? get patientCount;
  @override
  @JsonKey(name: 'score_value')
  String? get scoreValue;
  @override
  @JsonKey(name: 'posts_count')
  String? get postsCount;
  @override
  @JsonKey(name: 'saved_posts_count')
  String? get savedPostsCount;
  @override
  DoctorModel? get data;
  @override
  @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)
  List<RegistrationFieldModel>? get profileFields;
  @override
  @JsonKey(ignore: true)
  _$$DoctorInfoViewModelResponseImplCopyWith<_$DoctorInfoViewModelResponseImpl>
      get copyWith => throw _privateConstructorUsedError;
}
