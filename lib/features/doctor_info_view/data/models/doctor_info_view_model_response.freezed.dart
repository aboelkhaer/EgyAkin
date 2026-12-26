// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'doctor_info_view_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DoctorInfoViewModelResponse {

@JsonKey(name: 'patient_count') String? get patientCount;@JsonKey(name: 'score_value') String? get scoreValue;@JsonKey(name: 'posts_count') String? get postsCount;@JsonKey(name: 'saved_posts_count') String? get savedPostsCount; DoctorModel? get data;@JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson) List<RegistrationFieldModel>? get profileFields;
/// Create a copy of DoctorInfoViewModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoctorInfoViewModelResponseCopyWith<DoctorInfoViewModelResponse> get copyWith => _$DoctorInfoViewModelResponseCopyWithImpl<DoctorInfoViewModelResponse>(this as DoctorInfoViewModelResponse, _$identity);

  /// Serializes this DoctorInfoViewModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoctorInfoViewModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorInfoViewModelResponse&&(identical(other.patientCount, _this.patientCount) || other.patientCount == _this.patientCount)&&(identical(other.scoreValue, _this.scoreValue) || other.scoreValue == _this.scoreValue)&&(identical(other.postsCount, _this.postsCount) || other.postsCount == _this.postsCount)&&(identical(other.savedPostsCount, _this.savedPostsCount) || other.savedPostsCount == _this.savedPostsCount)&&(identical(other.data, _this.data) || other.data == _this.data)&&const DeepCollectionEquality().equals(other.profileFields, _this.profileFields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoctorInfoViewModelResponse;
  return Object.hash(runtimeType,_this.patientCount,_this.scoreValue,_this.postsCount,_this.savedPostsCount,_this.data,const DeepCollectionEquality().hash(_this.profileFields));
}

@override
String toString() {
  final _this = this as DoctorInfoViewModelResponse;
  return 'DoctorInfoViewModelResponse(patientCount: ${_this.patientCount}, scoreValue: ${_this.scoreValue}, postsCount: ${_this.postsCount}, savedPostsCount: ${_this.savedPostsCount}, data: ${_this.data}, profileFields: ${_this.profileFields})';
}


}

/// @nodoc
abstract mixin class $DoctorInfoViewModelResponseCopyWith<$Res>  {
  factory $DoctorInfoViewModelResponseCopyWith(DoctorInfoViewModelResponse value, $Res Function(DoctorInfoViewModelResponse) _then) = _$DoctorInfoViewModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'patient_count') String? patientCount,@JsonKey(name: 'score_value') String? scoreValue,@JsonKey(name: 'posts_count') String? postsCount,@JsonKey(name: 'saved_posts_count') String? savedPostsCount, DoctorModel? data,@JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson) List<RegistrationFieldModel>? profileFields
});


$DoctorModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$DoctorInfoViewModelResponseCopyWithImpl<$Res>
    implements $DoctorInfoViewModelResponseCopyWith<$Res> {
  _$DoctorInfoViewModelResponseCopyWithImpl(this._self, this._then);

  final DoctorInfoViewModelResponse _self;
  final $Res Function(DoctorInfoViewModelResponse) _then;

/// Create a copy of DoctorInfoViewModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientCount = freezed,Object? scoreValue = freezed,Object? postsCount = freezed,Object? savedPostsCount = freezed,Object? data = freezed,Object? profileFields = freezed,}) {
  return _then(DoctorInfoViewModelResponse(
patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as String?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,postsCount: freezed == postsCount ? _self.postsCount : postsCount // ignore: cast_nullable_to_non_nullable
as String?,savedPostsCount: freezed == savedPostsCount ? _self.savedPostsCount : savedPostsCount // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DoctorModel?,profileFields: freezed == profileFields ? _self.profileFields : profileFields // ignore: cast_nullable_to_non_nullable
as List<RegistrationFieldModel>?,
  ));
}
/// Create a copy of DoctorInfoViewModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [DoctorInfoViewModelResponse].
extension DoctorInfoViewModelResponsePatterns on DoctorInfoViewModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoctorInfoViewModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoctorInfoViewModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoctorInfoViewModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _DoctorInfoViewModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoctorInfoViewModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DoctorInfoViewModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_count')  String? patientCount, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'posts_count')  String? postsCount, @JsonKey(name: 'saved_posts_count')  String? savedPostsCount,  DoctorModel? data, @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)  List<RegistrationFieldModel>? profileFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoctorInfoViewModelResponse() when $default != null:
return $default(_that.patientCount,_that.scoreValue,_that.postsCount,_that.savedPostsCount,_that.data,_that.profileFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_count')  String? patientCount, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'posts_count')  String? postsCount, @JsonKey(name: 'saved_posts_count')  String? savedPostsCount,  DoctorModel? data, @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)  List<RegistrationFieldModel>? profileFields)  $default,) {final _that = this;
switch (_that) {
case _DoctorInfoViewModelResponse():
return $default(_that.patientCount,_that.scoreValue,_that.postsCount,_that.savedPostsCount,_that.data,_that.profileFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'patient_count')  String? patientCount, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'posts_count')  String? postsCount, @JsonKey(name: 'saved_posts_count')  String? savedPostsCount,  DoctorModel? data, @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)  List<RegistrationFieldModel>? profileFields)?  $default,) {final _that = this;
switch (_that) {
case _DoctorInfoViewModelResponse() when $default != null:
return $default(_that.patientCount,_that.scoreValue,_that.postsCount,_that.savedPostsCount,_that.data,_that.profileFields);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoctorInfoViewModelResponse implements DoctorInfoViewModelResponse {
  const _DoctorInfoViewModelResponse({@JsonKey(name: 'patient_count') this.patientCount, @JsonKey(name: 'score_value') this.scoreValue, @JsonKey(name: 'posts_count') this.postsCount, @JsonKey(name: 'saved_posts_count') this.savedPostsCount, this.data, @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)  List<RegistrationFieldModel>? profileFields}): _profileFields = profileFields;
  factory _DoctorInfoViewModelResponse.fromJson(Map<String, dynamic> json) => _$DoctorInfoViewModelResponseFromJson(json);

@override@JsonKey(name: 'patient_count') final  String? patientCount;
@override@JsonKey(name: 'score_value') final  String? scoreValue;
@override@JsonKey(name: 'posts_count') final  String? postsCount;
@override@JsonKey(name: 'saved_posts_count') final  String? savedPostsCount;
@override final  DoctorModel? data;
 final  List<RegistrationFieldModel>? _profileFields;
@override@JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson) List<RegistrationFieldModel>? get profileFields {
  final value = _profileFields;
  if (value == null) return null;
  if (_profileFields is EqualUnmodifiableListView) return _profileFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of DoctorInfoViewModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoctorInfoViewModelResponseCopyWith<_DoctorInfoViewModelResponse> get copyWith => __$DoctorInfoViewModelResponseCopyWithImpl<_DoctorInfoViewModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoctorInfoViewModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoctorInfoViewModelResponse&&(identical(other.patientCount, patientCount) || other.patientCount == patientCount)&&(identical(other.scoreValue, scoreValue) || other.scoreValue == scoreValue)&&(identical(other.postsCount, postsCount) || other.postsCount == postsCount)&&(identical(other.savedPostsCount, savedPostsCount) || other.savedPostsCount == savedPostsCount)&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.profileFields, _profileFields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,patientCount,scoreValue,postsCount,savedPostsCount,data,const DeepCollectionEquality().hash(_profileFields));
}

@override
String toString() {
    return 'DoctorInfoViewModelResponse(patientCount: $patientCount, scoreValue: $scoreValue, postsCount: $postsCount, savedPostsCount: $savedPostsCount, data: $data, profileFields: $profileFields)';
}


}

/// @nodoc
abstract mixin class _$DoctorInfoViewModelResponseCopyWith<$Res> implements $DoctorInfoViewModelResponseCopyWith<$Res> {
  factory _$DoctorInfoViewModelResponseCopyWith(_DoctorInfoViewModelResponse value, $Res Function(_DoctorInfoViewModelResponse) _then) = __$DoctorInfoViewModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'patient_count') String? patientCount,@JsonKey(name: 'score_value') String? scoreValue,@JsonKey(name: 'posts_count') String? postsCount,@JsonKey(name: 'saved_posts_count') String? savedPostsCount, DoctorModel? data,@JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson) List<RegistrationFieldModel>? profileFields
});


@override $DoctorModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$DoctorInfoViewModelResponseCopyWithImpl<$Res>
    implements _$DoctorInfoViewModelResponseCopyWith<$Res> {
  __$DoctorInfoViewModelResponseCopyWithImpl(this._self, this._then);

  final _DoctorInfoViewModelResponse _self;
  final $Res Function(_DoctorInfoViewModelResponse) _then;

/// Create a copy of DoctorInfoViewModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientCount = freezed,Object? scoreValue = freezed,Object? postsCount = freezed,Object? savedPostsCount = freezed,Object? data = freezed,Object? profileFields = freezed,}) {
  return _then(_DoctorInfoViewModelResponse(
patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as String?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,postsCount: freezed == postsCount ? _self.postsCount : postsCount // ignore: cast_nullable_to_non_nullable
as String?,savedPostsCount: freezed == savedPostsCount ? _self.savedPostsCount : savedPostsCount // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DoctorModel?,profileFields: freezed == profileFields ? _self._profileFields : profileFields // ignore: cast_nullable_to_non_nullable
as List<RegistrationFieldModel>?,
  ));
}

/// Create a copy of DoctorInfoViewModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
