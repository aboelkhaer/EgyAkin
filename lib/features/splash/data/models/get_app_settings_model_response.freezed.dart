// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_app_settings_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetAppSettingsModelResponse {

@JsonKey(name: 'app_freeze') bool? get appFreeze;@JsonKey(name: 'force_update') bool? get forceUpdate;@JsonKey(name: 'registration_form_version') String? get registrationFormVersion;/// v4 only: which patient screens to open (3 old, 4 new). Absent → 3.
@JsonKey(name: 'patient_api_version') int? get patientApiVersion;/// v4 only: where doctors write to for help.
@JsonKey(name: 'support_email') String? get supportEmail;
/// Create a copy of GetAppSettingsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAppSettingsModelResponseCopyWith<GetAppSettingsModelResponse> get copyWith => _$GetAppSettingsModelResponseCopyWithImpl<GetAppSettingsModelResponse>(this as GetAppSettingsModelResponse, _$identity);

  /// Serializes this GetAppSettingsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAppSettingsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAppSettingsModelResponse&&(identical(other.appFreeze, _this.appFreeze) || other.appFreeze == _this.appFreeze)&&(identical(other.forceUpdate, _this.forceUpdate) || other.forceUpdate == _this.forceUpdate)&&(identical(other.registrationFormVersion, _this.registrationFormVersion) || other.registrationFormVersion == _this.registrationFormVersion)&&(identical(other.patientApiVersion, _this.patientApiVersion) || other.patientApiVersion == _this.patientApiVersion)&&(identical(other.supportEmail, _this.supportEmail) || other.supportEmail == _this.supportEmail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAppSettingsModelResponse;
  return Object.hash(runtimeType,_this.appFreeze,_this.forceUpdate,_this.registrationFormVersion,_this.patientApiVersion,_this.supportEmail);
}

@override
String toString() {
  final _this = this as GetAppSettingsModelResponse;
  return 'GetAppSettingsModelResponse(appFreeze: ${_this.appFreeze}, forceUpdate: ${_this.forceUpdate}, registrationFormVersion: ${_this.registrationFormVersion}, patientApiVersion: ${_this.patientApiVersion}, supportEmail: ${_this.supportEmail})';
}


}

/// @nodoc
abstract mixin class $GetAppSettingsModelResponseCopyWith<$Res>  {
  factory $GetAppSettingsModelResponseCopyWith(GetAppSettingsModelResponse value, $Res Function(GetAppSettingsModelResponse) _then) = _$GetAppSettingsModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'app_freeze') bool? appFreeze,@JsonKey(name: 'force_update') bool? forceUpdate,@JsonKey(name: 'registration_form_version') String? registrationFormVersion,@JsonKey(name: 'patient_api_version') int? patientApiVersion,@JsonKey(name: 'support_email') String? supportEmail
});




}
/// @nodoc
class _$GetAppSettingsModelResponseCopyWithImpl<$Res>
    implements $GetAppSettingsModelResponseCopyWith<$Res> {
  _$GetAppSettingsModelResponseCopyWithImpl(this._self, this._then);

  final GetAppSettingsModelResponse _self;
  final $Res Function(GetAppSettingsModelResponse) _then;

/// Create a copy of GetAppSettingsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appFreeze = freezed,Object? forceUpdate = freezed,Object? registrationFormVersion = freezed,Object? patientApiVersion = freezed,Object? supportEmail = freezed,}) {
  return _then(GetAppSettingsModelResponse(
appFreeze: freezed == appFreeze ? _self.appFreeze : appFreeze // ignore: cast_nullable_to_non_nullable
as bool?,forceUpdate: freezed == forceUpdate ? _self.forceUpdate : forceUpdate // ignore: cast_nullable_to_non_nullable
as bool?,registrationFormVersion: freezed == registrationFormVersion ? _self.registrationFormVersion : registrationFormVersion // ignore: cast_nullable_to_non_nullable
as String?,patientApiVersion: freezed == patientApiVersion ? _self.patientApiVersion : patientApiVersion // ignore: cast_nullable_to_non_nullable
as int?,supportEmail: freezed == supportEmail ? _self.supportEmail : supportEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetAppSettingsModelResponse].
extension GetAppSettingsModelResponsePatterns on GetAppSettingsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAppSettingsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAppSettingsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAppSettingsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAppSettingsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAppSettingsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAppSettingsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'app_freeze')  bool? appFreeze, @JsonKey(name: 'force_update')  bool? forceUpdate, @JsonKey(name: 'registration_form_version')  String? registrationFormVersion, @JsonKey(name: 'patient_api_version')  int? patientApiVersion, @JsonKey(name: 'support_email')  String? supportEmail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetAppSettingsModelResponse() when $default != null:
return $default(_that.appFreeze,_that.forceUpdate,_that.registrationFormVersion,_that.patientApiVersion,_that.supportEmail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'app_freeze')  bool? appFreeze, @JsonKey(name: 'force_update')  bool? forceUpdate, @JsonKey(name: 'registration_form_version')  String? registrationFormVersion, @JsonKey(name: 'patient_api_version')  int? patientApiVersion, @JsonKey(name: 'support_email')  String? supportEmail)  $default,) {final _that = this;
switch (_that) {
case _GetAppSettingsModelResponse():
return $default(_that.appFreeze,_that.forceUpdate,_that.registrationFormVersion,_that.patientApiVersion,_that.supportEmail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'app_freeze')  bool? appFreeze, @JsonKey(name: 'force_update')  bool? forceUpdate, @JsonKey(name: 'registration_form_version')  String? registrationFormVersion, @JsonKey(name: 'patient_api_version')  int? patientApiVersion, @JsonKey(name: 'support_email')  String? supportEmail)?  $default,) {final _that = this;
switch (_that) {
case _GetAppSettingsModelResponse() when $default != null:
return $default(_that.appFreeze,_that.forceUpdate,_that.registrationFormVersion,_that.patientApiVersion,_that.supportEmail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAppSettingsModelResponse implements GetAppSettingsModelResponse {
  const _GetAppSettingsModelResponse({@JsonKey(name: 'app_freeze') this.appFreeze, @JsonKey(name: 'force_update') this.forceUpdate, @JsonKey(name: 'registration_form_version') this.registrationFormVersion, @JsonKey(name: 'patient_api_version') this.patientApiVersion, @JsonKey(name: 'support_email') this.supportEmail});
  factory _GetAppSettingsModelResponse.fromJson(Map<String, dynamic> json) => _$GetAppSettingsModelResponseFromJson(json);

@override@JsonKey(name: 'app_freeze') final  bool? appFreeze;
@override@JsonKey(name: 'force_update') final  bool? forceUpdate;
@override@JsonKey(name: 'registration_form_version') final  String? registrationFormVersion;
/// v4 only: which patient screens to open (3 old, 4 new). Absent → 3.
@override@JsonKey(name: 'patient_api_version') final  int? patientApiVersion;
/// v4 only: where doctors write to for help.
@override@JsonKey(name: 'support_email') final  String? supportEmail;

/// Create a copy of GetAppSettingsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAppSettingsModelResponseCopyWith<_GetAppSettingsModelResponse> get copyWith => __$GetAppSettingsModelResponseCopyWithImpl<_GetAppSettingsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAppSettingsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAppSettingsModelResponse&&(identical(other.appFreeze, appFreeze) || other.appFreeze == appFreeze)&&(identical(other.forceUpdate, forceUpdate) || other.forceUpdate == forceUpdate)&&(identical(other.registrationFormVersion, registrationFormVersion) || other.registrationFormVersion == registrationFormVersion)&&(identical(other.patientApiVersion, patientApiVersion) || other.patientApiVersion == patientApiVersion)&&(identical(other.supportEmail, supportEmail) || other.supportEmail == supportEmail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,appFreeze,forceUpdate,registrationFormVersion,patientApiVersion,supportEmail);
}

@override
String toString() {
    return 'GetAppSettingsModelResponse(appFreeze: $appFreeze, forceUpdate: $forceUpdate, registrationFormVersion: $registrationFormVersion, patientApiVersion: $patientApiVersion, supportEmail: $supportEmail)';
}


}

/// @nodoc
abstract mixin class _$GetAppSettingsModelResponseCopyWith<$Res> implements $GetAppSettingsModelResponseCopyWith<$Res> {
  factory _$GetAppSettingsModelResponseCopyWith(_GetAppSettingsModelResponse value, $Res Function(_GetAppSettingsModelResponse) _then) = __$GetAppSettingsModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'app_freeze') bool? appFreeze,@JsonKey(name: 'force_update') bool? forceUpdate,@JsonKey(name: 'registration_form_version') String? registrationFormVersion,@JsonKey(name: 'patient_api_version') int? patientApiVersion,@JsonKey(name: 'support_email') String? supportEmail
});




}
/// @nodoc
class __$GetAppSettingsModelResponseCopyWithImpl<$Res>
    implements _$GetAppSettingsModelResponseCopyWith<$Res> {
  __$GetAppSettingsModelResponseCopyWithImpl(this._self, this._then);

  final _GetAppSettingsModelResponse _self;
  final $Res Function(_GetAppSettingsModelResponse) _then;

/// Create a copy of GetAppSettingsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appFreeze = freezed,Object? forceUpdate = freezed,Object? registrationFormVersion = freezed,Object? patientApiVersion = freezed,Object? supportEmail = freezed,}) {
  return _then(_GetAppSettingsModelResponse(
appFreeze: freezed == appFreeze ? _self.appFreeze : appFreeze // ignore: cast_nullable_to_non_nullable
as bool?,forceUpdate: freezed == forceUpdate ? _self.forceUpdate : forceUpdate // ignore: cast_nullable_to_non_nullable
as bool?,registrationFormVersion: freezed == registrationFormVersion ? _self.registrationFormVersion : registrationFormVersion // ignore: cast_nullable_to_non_nullable
as String?,patientApiVersion: freezed == patientApiVersion ? _self.patientApiVersion : patientApiVersion // ignore: cast_nullable_to_non_nullable
as int?,supportEmail: freezed == supportEmail ? _self.supportEmail : supportEmail // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
