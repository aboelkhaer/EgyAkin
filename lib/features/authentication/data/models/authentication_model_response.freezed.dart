// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthenticationModelResponse {

 bool? get value; String? get token;@JsonKey(name: 'data') DoctorModel? get doctorModel; String? get provider; List<String>? get permissions;/// Present when registration redeemed an external consultation invite.
 RegisterInviteInfo? get invite;
/// Create a copy of AuthenticationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticationModelResponseCopyWith<AuthenticationModelResponse> get copyWith => _$AuthenticationModelResponseCopyWithImpl<AuthenticationModelResponse>(this as AuthenticationModelResponse, _$identity);

  /// Serializes this AuthenticationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthenticationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticationModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.token, _this.token) || other.token == _this.token)&&(identical(other.doctorModel, _this.doctorModel) || other.doctorModel == _this.doctorModel)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&const DeepCollectionEquality().equals(other.permissions, _this.permissions)&&(identical(other.invite, _this.invite) || other.invite == _this.invite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthenticationModelResponse;
  return Object.hash(runtimeType,_this.value,_this.token,_this.doctorModel,_this.provider,const DeepCollectionEquality().hash(_this.permissions),_this.invite);
}

@override
String toString() {
  final _this = this as AuthenticationModelResponse;
  return 'AuthenticationModelResponse(value: ${_this.value}, token: ${_this.token}, doctorModel: ${_this.doctorModel}, provider: ${_this.provider}, permissions: ${_this.permissions}, invite: ${_this.invite})';
}


}

/// @nodoc
abstract mixin class $AuthenticationModelResponseCopyWith<$Res>  {
  factory $AuthenticationModelResponseCopyWith(AuthenticationModelResponse value, $Res Function(AuthenticationModelResponse) _then) = _$AuthenticationModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? token,@JsonKey(name: 'data') DoctorModel? doctorModel, String? provider, List<String>? permissions, RegisterInviteInfo? invite
});


$DoctorModelCopyWith<$Res>? get doctorModel;$RegisterInviteInfoCopyWith<$Res>? get invite;

}
/// @nodoc
class _$AuthenticationModelResponseCopyWithImpl<$Res>
    implements $AuthenticationModelResponseCopyWith<$Res> {
  _$AuthenticationModelResponseCopyWithImpl(this._self, this._then);

  final AuthenticationModelResponse _self;
  final $Res Function(AuthenticationModelResponse) _then;

/// Create a copy of AuthenticationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? token = freezed,Object? doctorModel = freezed,Object? provider = freezed,Object? permissions = freezed,Object? invite = freezed,}) {
  return _then(AuthenticationModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,doctorModel: freezed == doctorModel ? _self.doctorModel : doctorModel // ignore: cast_nullable_to_non_nullable
as DoctorModel?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>?,invite: freezed == invite ? _self.invite : invite // ignore: cast_nullable_to_non_nullable
as RegisterInviteInfo?,
  ));
}
/// Create a copy of AuthenticationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get doctorModel {
    if (_self.doctorModel == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.doctorModel!, (value) {
    return _then(_self.copyWith(doctorModel: value));
  });
}/// Create a copy of AuthenticationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RegisterInviteInfoCopyWith<$Res>? get invite {
    if (_self.invite == null) {
    return null;
  }

  return $RegisterInviteInfoCopyWith<$Res>(_self.invite!, (value) {
    return _then(_self.copyWith(invite: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthenticationModelResponse].
extension AuthenticationModelResponsePatterns on AuthenticationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthenticationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthenticationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthenticationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AuthenticationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthenticationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AuthenticationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? token, @JsonKey(name: 'data')  DoctorModel? doctorModel,  String? provider,  List<String>? permissions,  RegisterInviteInfo? invite)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthenticationModelResponse() when $default != null:
return $default(_that.value,_that.token,_that.doctorModel,_that.provider,_that.permissions,_that.invite);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? token, @JsonKey(name: 'data')  DoctorModel? doctorModel,  String? provider,  List<String>? permissions,  RegisterInviteInfo? invite)  $default,) {final _that = this;
switch (_that) {
case _AuthenticationModelResponse():
return $default(_that.value,_that.token,_that.doctorModel,_that.provider,_that.permissions,_that.invite);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? token, @JsonKey(name: 'data')  DoctorModel? doctorModel,  String? provider,  List<String>? permissions,  RegisterInviteInfo? invite)?  $default,) {final _that = this;
switch (_that) {
case _AuthenticationModelResponse() when $default != null:
return $default(_that.value,_that.token,_that.doctorModel,_that.provider,_that.permissions,_that.invite);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthenticationModelResponse implements AuthenticationModelResponse {
  const _AuthenticationModelResponse({this.value, this.token, @JsonKey(name: 'data') this.doctorModel, this.provider,  List<String>? permissions, this.invite}): _permissions = permissions;
  factory _AuthenticationModelResponse.fromJson(Map<String, dynamic> json) => _$AuthenticationModelResponseFromJson(json);

@override final  bool? value;
@override final  String? token;
@override@JsonKey(name: 'data') final  DoctorModel? doctorModel;
@override final  String? provider;
 final  List<String>? _permissions;
@override List<String>? get permissions {
  final value = _permissions;
  if (value == null) return null;
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Present when registration redeemed an external consultation invite.
@override final  RegisterInviteInfo? invite;

/// Create a copy of AuthenticationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticationModelResponseCopyWith<_AuthenticationModelResponse> get copyWith => __$AuthenticationModelResponseCopyWithImpl<_AuthenticationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthenticationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthenticationModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.token, token) || other.token == token)&&(identical(other.doctorModel, doctorModel) || other.doctorModel == doctorModel)&&(identical(other.provider, provider) || other.provider == provider)&&const DeepCollectionEquality().equals(other.permissions, _permissions)&&(identical(other.invite, invite) || other.invite == invite));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,token,doctorModel,provider,const DeepCollectionEquality().hash(_permissions),invite);
}

@override
String toString() {
    return 'AuthenticationModelResponse(value: $value, token: $token, doctorModel: $doctorModel, provider: $provider, permissions: $permissions, invite: $invite)';
}


}

/// @nodoc
abstract mixin class _$AuthenticationModelResponseCopyWith<$Res> implements $AuthenticationModelResponseCopyWith<$Res> {
  factory _$AuthenticationModelResponseCopyWith(_AuthenticationModelResponse value, $Res Function(_AuthenticationModelResponse) _then) = __$AuthenticationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? token,@JsonKey(name: 'data') DoctorModel? doctorModel, String? provider, List<String>? permissions, RegisterInviteInfo? invite
});


@override $DoctorModelCopyWith<$Res>? get doctorModel;@override $RegisterInviteInfoCopyWith<$Res>? get invite;

}
/// @nodoc
class __$AuthenticationModelResponseCopyWithImpl<$Res>
    implements _$AuthenticationModelResponseCopyWith<$Res> {
  __$AuthenticationModelResponseCopyWithImpl(this._self, this._then);

  final _AuthenticationModelResponse _self;
  final $Res Function(_AuthenticationModelResponse) _then;

/// Create a copy of AuthenticationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? token = freezed,Object? doctorModel = freezed,Object? provider = freezed,Object? permissions = freezed,Object? invite = freezed,}) {
  return _then(_AuthenticationModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,doctorModel: freezed == doctorModel ? _self.doctorModel : doctorModel // ignore: cast_nullable_to_non_nullable
as DoctorModel?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>?,invite: freezed == invite ? _self.invite : invite // ignore: cast_nullable_to_non_nullable
as RegisterInviteInfo?,
  ));
}

/// Create a copy of AuthenticationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get doctorModel {
    if (_self.doctorModel == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.doctorModel!, (value) {
    return _then(_self.copyWith(doctorModel: value));
  });
}/// Create a copy of AuthenticationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RegisterInviteInfoCopyWith<$Res>? get invite {
    if (_self.invite == null) {
    return null;
  }

  return $RegisterInviteInfoCopyWith<$Res>(_self.invite!, (value) {
    return _then(_self.copyWith(invite: value));
  });
}
}


/// @nodoc
mixin _$RegisterInviteInfo {

 bool? get accepted; bool? get trusted;@JsonKey(name: 'syndicate_verified') bool? get syndicateVerified;@JsonKey(name: 'consultation_ids') List<int>? get consultationIds;/// Why the invitation could not be used, when it was not [accepted].
 String? get message;
/// Create a copy of RegisterInviteInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegisterInviteInfoCopyWith<RegisterInviteInfo> get copyWith => _$RegisterInviteInfoCopyWithImpl<RegisterInviteInfo>(this as RegisterInviteInfo, _$identity);

  /// Serializes this RegisterInviteInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RegisterInviteInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegisterInviteInfo&&(identical(other.accepted, _this.accepted) || other.accepted == _this.accepted)&&(identical(other.trusted, _this.trusted) || other.trusted == _this.trusted)&&(identical(other.syndicateVerified, _this.syndicateVerified) || other.syndicateVerified == _this.syndicateVerified)&&const DeepCollectionEquality().equals(other.consultationIds, _this.consultationIds)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RegisterInviteInfo;
  return Object.hash(runtimeType,_this.accepted,_this.trusted,_this.syndicateVerified,const DeepCollectionEquality().hash(_this.consultationIds),_this.message);
}

@override
String toString() {
  final _this = this as RegisterInviteInfo;
  return 'RegisterInviteInfo(accepted: ${_this.accepted}, trusted: ${_this.trusted}, syndicateVerified: ${_this.syndicateVerified}, consultationIds: ${_this.consultationIds}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $RegisterInviteInfoCopyWith<$Res>  {
  factory $RegisterInviteInfoCopyWith(RegisterInviteInfo value, $Res Function(RegisterInviteInfo) _then) = _$RegisterInviteInfoCopyWithImpl;
@useResult
$Res call({
 bool? accepted, bool? trusted,@JsonKey(name: 'syndicate_verified') bool? syndicateVerified,@JsonKey(name: 'consultation_ids') List<int>? consultationIds, String? message
});




}
/// @nodoc
class _$RegisterInviteInfoCopyWithImpl<$Res>
    implements $RegisterInviteInfoCopyWith<$Res> {
  _$RegisterInviteInfoCopyWithImpl(this._self, this._then);

  final RegisterInviteInfo _self;
  final $Res Function(RegisterInviteInfo) _then;

/// Create a copy of RegisterInviteInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accepted = freezed,Object? trusted = freezed,Object? syndicateVerified = freezed,Object? consultationIds = freezed,Object? message = freezed,}) {
  return _then(RegisterInviteInfo(
accepted: freezed == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool?,trusted: freezed == trusted ? _self.trusted : trusted // ignore: cast_nullable_to_non_nullable
as bool?,syndicateVerified: freezed == syndicateVerified ? _self.syndicateVerified : syndicateVerified // ignore: cast_nullable_to_non_nullable
as bool?,consultationIds: freezed == consultationIds ? _self.consultationIds : consultationIds // ignore: cast_nullable_to_non_nullable
as List<int>?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RegisterInviteInfo].
extension RegisterInviteInfoPatterns on RegisterInviteInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegisterInviteInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegisterInviteInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegisterInviteInfo value)  $default,){
final _that = this;
switch (_that) {
case _RegisterInviteInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegisterInviteInfo value)?  $default,){
final _that = this;
switch (_that) {
case _RegisterInviteInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? accepted,  bool? trusted, @JsonKey(name: 'syndicate_verified')  bool? syndicateVerified, @JsonKey(name: 'consultation_ids')  List<int>? consultationIds,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegisterInviteInfo() when $default != null:
return $default(_that.accepted,_that.trusted,_that.syndicateVerified,_that.consultationIds,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? accepted,  bool? trusted, @JsonKey(name: 'syndicate_verified')  bool? syndicateVerified, @JsonKey(name: 'consultation_ids')  List<int>? consultationIds,  String? message)  $default,) {final _that = this;
switch (_that) {
case _RegisterInviteInfo():
return $default(_that.accepted,_that.trusted,_that.syndicateVerified,_that.consultationIds,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? accepted,  bool? trusted, @JsonKey(name: 'syndicate_verified')  bool? syndicateVerified, @JsonKey(name: 'consultation_ids')  List<int>? consultationIds,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _RegisterInviteInfo() when $default != null:
return $default(_that.accepted,_that.trusted,_that.syndicateVerified,_that.consultationIds,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RegisterInviteInfo implements RegisterInviteInfo {
  const _RegisterInviteInfo({this.accepted, this.trusted, @JsonKey(name: 'syndicate_verified') this.syndicateVerified, @JsonKey(name: 'consultation_ids')  List<int>? consultationIds, this.message}): _consultationIds = consultationIds;
  factory _RegisterInviteInfo.fromJson(Map<String, dynamic> json) => _$RegisterInviteInfoFromJson(json);

@override final  bool? accepted;
@override final  bool? trusted;
@override@JsonKey(name: 'syndicate_verified') final  bool? syndicateVerified;
 final  List<int>? _consultationIds;
@override@JsonKey(name: 'consultation_ids') List<int>? get consultationIds {
  final value = _consultationIds;
  if (value == null) return null;
  if (_consultationIds is EqualUnmodifiableListView) return _consultationIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Why the invitation could not be used, when it was not [accepted].
@override final  String? message;

/// Create a copy of RegisterInviteInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegisterInviteInfoCopyWith<_RegisterInviteInfo> get copyWith => __$RegisterInviteInfoCopyWithImpl<_RegisterInviteInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegisterInviteInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegisterInviteInfo&&(identical(other.accepted, accepted) || other.accepted == accepted)&&(identical(other.trusted, trusted) || other.trusted == trusted)&&(identical(other.syndicateVerified, syndicateVerified) || other.syndicateVerified == syndicateVerified)&&const DeepCollectionEquality().equals(other.consultationIds, _consultationIds)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accepted,trusted,syndicateVerified,const DeepCollectionEquality().hash(_consultationIds),message);
}

@override
String toString() {
    return 'RegisterInviteInfo(accepted: $accepted, trusted: $trusted, syndicateVerified: $syndicateVerified, consultationIds: $consultationIds, message: $message)';
}


}

/// @nodoc
abstract mixin class _$RegisterInviteInfoCopyWith<$Res> implements $RegisterInviteInfoCopyWith<$Res> {
  factory _$RegisterInviteInfoCopyWith(_RegisterInviteInfo value, $Res Function(_RegisterInviteInfo) _then) = __$RegisterInviteInfoCopyWithImpl;
@override @useResult
$Res call({
 bool? accepted, bool? trusted,@JsonKey(name: 'syndicate_verified') bool? syndicateVerified,@JsonKey(name: 'consultation_ids') List<int>? consultationIds, String? message
});




}
/// @nodoc
class __$RegisterInviteInfoCopyWithImpl<$Res>
    implements _$RegisterInviteInfoCopyWith<$Res> {
  __$RegisterInviteInfoCopyWithImpl(this._self, this._then);

  final _RegisterInviteInfo _self;
  final $Res Function(_RegisterInviteInfo) _then;

/// Create a copy of RegisterInviteInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accepted = freezed,Object? trusted = freezed,Object? syndicateVerified = freezed,Object? consultationIds = freezed,Object? message = freezed,}) {
  return _then(_RegisterInviteInfo(
accepted: freezed == accepted ? _self.accepted : accepted // ignore: cast_nullable_to_non_nullable
as bool?,trusted: freezed == trusted ? _self.trusted : trusted // ignore: cast_nullable_to_non_nullable
as bool?,syndicateVerified: freezed == syndicateVerified ? _self.syndicateVerified : syndicateVerified // ignore: cast_nullable_to_non_nullable
as bool?,consultationIds: freezed == consultationIds ? _self._consultationIds : consultationIds // ignore: cast_nullable_to_non_nullable
as List<int>?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$DoctorModel {

 int? get id;@JsonKey(name: 'name', readValue: _readDoctorFirstName) String? get firstName;@JsonKey(name: 'lname', readValue: _readDoctorLastName) String? get lastName; String? get email; String? get age; String? get fcmToken; String? get specialty; String? get token; String? get password; String? get workingplace; String? get isSyndicateCardRequired; String? get phone; String? get job; String? get gender;@JsonKey(name: 'image', readValue: _readDoctorImage) String? get image;@JsonKey(name: 'password_confirmation') String? get passwordConfirmation;@JsonKey(name: 'syndicate_card') String? get syndicateCard;@JsonKey(name: 'patients_count') String? get patientsCount; String? get highestdegree;@JsonKey(name: 'registration_number') String? get registrationNumber;@JsonKey(name: 'email_verified_at') String? get emailVerifiedAt;@JsonKey(name: 'phone_verified_at') String? get phoneVerifiedAt;@JsonKey(name: 'invitation_id') int? get invitationId;@JsonKey(name: 'deviceId') String? get deviceId; bool? get blocked; bool? get limited; List<PatientHomeDataModel>? get patients;@JsonKey(name: 'user_type') String? get userType;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of DoctorModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<DoctorModel> get copyWith => _$DoctorModelCopyWithImpl<DoctorModel>(this as DoctorModel, _$identity);

  /// Serializes this DoctorModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoctorModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.fcmToken, _this.fcmToken) || other.fcmToken == _this.fcmToken)&&(identical(other.specialty, _this.specialty) || other.specialty == _this.specialty)&&(identical(other.token, _this.token) || other.token == _this.token)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace)&&(identical(other.isSyndicateCardRequired, _this.isSyndicateCardRequired) || other.isSyndicateCardRequired == _this.isSyndicateCardRequired)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.job, _this.job) || other.job == _this.job)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.passwordConfirmation, _this.passwordConfirmation) || other.passwordConfirmation == _this.passwordConfirmation)&&(identical(other.syndicateCard, _this.syndicateCard) || other.syndicateCard == _this.syndicateCard)&&(identical(other.patientsCount, _this.patientsCount) || other.patientsCount == _this.patientsCount)&&(identical(other.highestdegree, _this.highestdegree) || other.highestdegree == _this.highestdegree)&&(identical(other.registrationNumber, _this.registrationNumber) || other.registrationNumber == _this.registrationNumber)&&(identical(other.emailVerifiedAt, _this.emailVerifiedAt) || other.emailVerifiedAt == _this.emailVerifiedAt)&&(identical(other.phoneVerifiedAt, _this.phoneVerifiedAt) || other.phoneVerifiedAt == _this.phoneVerifiedAt)&&(identical(other.invitationId, _this.invitationId) || other.invitationId == _this.invitationId)&&(identical(other.deviceId, _this.deviceId) || other.deviceId == _this.deviceId)&&(identical(other.blocked, _this.blocked) || other.blocked == _this.blocked)&&(identical(other.limited, _this.limited) || other.limited == _this.limited)&&const DeepCollectionEquality().equals(other.patients, _this.patients)&&(identical(other.userType, _this.userType) || other.userType == _this.userType)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoctorModel;
  return Object.hashAll([runtimeType,_this.id,_this.firstName,_this.lastName,_this.email,_this.age,_this.fcmToken,_this.specialty,_this.token,_this.password,_this.workingplace,_this.isSyndicateCardRequired,_this.phone,_this.job,_this.gender,_this.image,_this.passwordConfirmation,_this.syndicateCard,_this.patientsCount,_this.highestdegree,_this.registrationNumber,_this.emailVerifiedAt,_this.phoneVerifiedAt,_this.invitationId,_this.deviceId,_this.blocked,_this.limited,const DeepCollectionEquality().hash(_this.patients),_this.userType,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as DoctorModel;
  return 'DoctorModel(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, age: ${_this.age}, fcmToken: ${_this.fcmToken}, specialty: ${_this.specialty}, token: ${_this.token}, password: ${_this.password}, workingplace: ${_this.workingplace}, isSyndicateCardRequired: ${_this.isSyndicateCardRequired}, phone: ${_this.phone}, job: ${_this.job}, gender: ${_this.gender}, image: ${_this.image}, passwordConfirmation: ${_this.passwordConfirmation}, syndicateCard: ${_this.syndicateCard}, patientsCount: ${_this.patientsCount}, highestdegree: ${_this.highestdegree}, registrationNumber: ${_this.registrationNumber}, emailVerifiedAt: ${_this.emailVerifiedAt}, phoneVerifiedAt: ${_this.phoneVerifiedAt}, invitationId: ${_this.invitationId}, deviceId: ${_this.deviceId}, blocked: ${_this.blocked}, limited: ${_this.limited}, patients: ${_this.patients}, userType: ${_this.userType}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DoctorModelCopyWith<$Res>  {
  factory $DoctorModelCopyWith(DoctorModel value, $Res Function(DoctorModel) _then) = _$DoctorModelCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'name', readValue: _readDoctorFirstName) String? firstName,@JsonKey(name: 'lname', readValue: _readDoctorLastName) String? lastName, String? email, String? age, String? fcmToken, String? specialty, String? token, String? password, String? workingplace, String? isSyndicateCardRequired, String? phone, String? job, String? gender,@JsonKey(name: 'image', readValue: _readDoctorImage) String? image,@JsonKey(name: 'password_confirmation') String? passwordConfirmation,@JsonKey(name: 'syndicate_card') String? syndicateCard,@JsonKey(name: 'patients_count') String? patientsCount, String? highestdegree,@JsonKey(name: 'registration_number') String? registrationNumber,@JsonKey(name: 'email_verified_at') String? emailVerifiedAt,@JsonKey(name: 'phone_verified_at') String? phoneVerifiedAt,@JsonKey(name: 'invitation_id') int? invitationId,@JsonKey(name: 'deviceId') String? deviceId, bool? blocked, bool? limited, List<PatientHomeDataModel>? patients,@JsonKey(name: 'user_type') String? userType,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class _$DoctorModelCopyWithImpl<$Res>
    implements $DoctorModelCopyWith<$Res> {
  _$DoctorModelCopyWithImpl(this._self, this._then);

  final DoctorModel _self;
  final $Res Function(DoctorModel) _then;

/// Create a copy of DoctorModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? email = freezed,Object? age = freezed,Object? fcmToken = freezed,Object? specialty = freezed,Object? token = freezed,Object? password = freezed,Object? workingplace = freezed,Object? isSyndicateCardRequired = freezed,Object? phone = freezed,Object? job = freezed,Object? gender = freezed,Object? image = freezed,Object? passwordConfirmation = freezed,Object? syndicateCard = freezed,Object? patientsCount = freezed,Object? highestdegree = freezed,Object? registrationNumber = freezed,Object? emailVerifiedAt = freezed,Object? phoneVerifiedAt = freezed,Object? invitationId = freezed,Object? deviceId = freezed,Object? blocked = freezed,Object? limited = freezed,Object? patients = freezed,Object? userType = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(DoctorModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,fcmToken: freezed == fcmToken ? _self.fcmToken : fcmToken // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,passwordConfirmation: freezed == passwordConfirmation ? _self.passwordConfirmation : passwordConfirmation // ignore: cast_nullable_to_non_nullable
as String?,syndicateCard: freezed == syndicateCard ? _self.syndicateCard : syndicateCard // ignore: cast_nullable_to_non_nullable
as String?,patientsCount: freezed == patientsCount ? _self.patientsCount : patientsCount // ignore: cast_nullable_to_non_nullable
as String?,highestdegree: freezed == highestdegree ? _self.highestdegree : highestdegree // ignore: cast_nullable_to_non_nullable
as String?,registrationNumber: freezed == registrationNumber ? _self.registrationNumber : registrationNumber // ignore: cast_nullable_to_non_nullable
as String?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,phoneVerifiedAt: freezed == phoneVerifiedAt ? _self.phoneVerifiedAt : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,invitationId: freezed == invitationId ? _self.invitationId : invitationId // ignore: cast_nullable_to_non_nullable
as int?,deviceId: freezed == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,blocked: freezed == blocked ? _self.blocked : blocked // ignore: cast_nullable_to_non_nullable
as bool?,limited: freezed == limited ? _self.limited : limited // ignore: cast_nullable_to_non_nullable
as bool?,patients: freezed == patients ? _self.patients : patients // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,userType: freezed == userType ? _self.userType : userType // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DoctorModel].
extension DoctorModelPatterns on DoctorModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoctorModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoctorModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoctorModel value)  $default,){
final _that = this;
switch (_that) {
case _DoctorModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoctorModel value)?  $default,){
final _that = this;
switch (_that) {
case _DoctorModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'name', readValue: _readDoctorFirstName)  String? firstName, @JsonKey(name: 'lname', readValue: _readDoctorLastName)  String? lastName,  String? email,  String? age,  String? fcmToken,  String? specialty,  String? token,  String? password,  String? workingplace,  String? isSyndicateCardRequired,  String? phone,  String? job,  String? gender, @JsonKey(name: 'image', readValue: _readDoctorImage)  String? image, @JsonKey(name: 'password_confirmation')  String? passwordConfirmation, @JsonKey(name: 'syndicate_card')  String? syndicateCard, @JsonKey(name: 'patients_count')  String? patientsCount,  String? highestdegree, @JsonKey(name: 'registration_number')  String? registrationNumber, @JsonKey(name: 'email_verified_at')  String? emailVerifiedAt, @JsonKey(name: 'phone_verified_at')  String? phoneVerifiedAt, @JsonKey(name: 'invitation_id')  int? invitationId, @JsonKey(name: 'deviceId')  String? deviceId,  bool? blocked,  bool? limited,  List<PatientHomeDataModel>? patients, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoctorModel() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.age,_that.fcmToken,_that.specialty,_that.token,_that.password,_that.workingplace,_that.isSyndicateCardRequired,_that.phone,_that.job,_that.gender,_that.image,_that.passwordConfirmation,_that.syndicateCard,_that.patientsCount,_that.highestdegree,_that.registrationNumber,_that.emailVerifiedAt,_that.phoneVerifiedAt,_that.invitationId,_that.deviceId,_that.blocked,_that.limited,_that.patients,_that.userType,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'name', readValue: _readDoctorFirstName)  String? firstName, @JsonKey(name: 'lname', readValue: _readDoctorLastName)  String? lastName,  String? email,  String? age,  String? fcmToken,  String? specialty,  String? token,  String? password,  String? workingplace,  String? isSyndicateCardRequired,  String? phone,  String? job,  String? gender, @JsonKey(name: 'image', readValue: _readDoctorImage)  String? image, @JsonKey(name: 'password_confirmation')  String? passwordConfirmation, @JsonKey(name: 'syndicate_card')  String? syndicateCard, @JsonKey(name: 'patients_count')  String? patientsCount,  String? highestdegree, @JsonKey(name: 'registration_number')  String? registrationNumber, @JsonKey(name: 'email_verified_at')  String? emailVerifiedAt, @JsonKey(name: 'phone_verified_at')  String? phoneVerifiedAt, @JsonKey(name: 'invitation_id')  int? invitationId, @JsonKey(name: 'deviceId')  String? deviceId,  bool? blocked,  bool? limited,  List<PatientHomeDataModel>? patients, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _DoctorModel():
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.age,_that.fcmToken,_that.specialty,_that.token,_that.password,_that.workingplace,_that.isSyndicateCardRequired,_that.phone,_that.job,_that.gender,_that.image,_that.passwordConfirmation,_that.syndicateCard,_that.patientsCount,_that.highestdegree,_that.registrationNumber,_that.emailVerifiedAt,_that.phoneVerifiedAt,_that.invitationId,_that.deviceId,_that.blocked,_that.limited,_that.patients,_that.userType,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'name', readValue: _readDoctorFirstName)  String? firstName, @JsonKey(name: 'lname', readValue: _readDoctorLastName)  String? lastName,  String? email,  String? age,  String? fcmToken,  String? specialty,  String? token,  String? password,  String? workingplace,  String? isSyndicateCardRequired,  String? phone,  String? job,  String? gender, @JsonKey(name: 'image', readValue: _readDoctorImage)  String? image, @JsonKey(name: 'password_confirmation')  String? passwordConfirmation, @JsonKey(name: 'syndicate_card')  String? syndicateCard, @JsonKey(name: 'patients_count')  String? patientsCount,  String? highestdegree, @JsonKey(name: 'registration_number')  String? registrationNumber, @JsonKey(name: 'email_verified_at')  String? emailVerifiedAt, @JsonKey(name: 'phone_verified_at')  String? phoneVerifiedAt, @JsonKey(name: 'invitation_id')  int? invitationId, @JsonKey(name: 'deviceId')  String? deviceId,  bool? blocked,  bool? limited,  List<PatientHomeDataModel>? patients, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _DoctorModel() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.age,_that.fcmToken,_that.specialty,_that.token,_that.password,_that.workingplace,_that.isSyndicateCardRequired,_that.phone,_that.job,_that.gender,_that.image,_that.passwordConfirmation,_that.syndicateCard,_that.patientsCount,_that.highestdegree,_that.registrationNumber,_that.emailVerifiedAt,_that.phoneVerifiedAt,_that.invitationId,_that.deviceId,_that.blocked,_that.limited,_that.patients,_that.userType,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoctorModel implements DoctorModel {
  const _DoctorModel({this.id, @JsonKey(name: 'name', readValue: _readDoctorFirstName) this.firstName, @JsonKey(name: 'lname', readValue: _readDoctorLastName) this.lastName, this.email, this.age, this.fcmToken, this.specialty, this.token, this.password, this.workingplace, this.isSyndicateCardRequired, this.phone, this.job, this.gender, @JsonKey(name: 'image', readValue: _readDoctorImage) this.image, @JsonKey(name: 'password_confirmation') this.passwordConfirmation, @JsonKey(name: 'syndicate_card') this.syndicateCard, @JsonKey(name: 'patients_count') this.patientsCount, this.highestdegree, @JsonKey(name: 'registration_number') this.registrationNumber, @JsonKey(name: 'email_verified_at') this.emailVerifiedAt, @JsonKey(name: 'phone_verified_at') this.phoneVerifiedAt, @JsonKey(name: 'invitation_id') this.invitationId, @JsonKey(name: 'deviceId') this.deviceId, this.blocked, this.limited,  List<PatientHomeDataModel>? patients, @JsonKey(name: 'user_type') this.userType, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _patients = patients;
  factory _DoctorModel.fromJson(Map<String, dynamic> json) => _$DoctorModelFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'name', readValue: _readDoctorFirstName) final  String? firstName;
@override@JsonKey(name: 'lname', readValue: _readDoctorLastName) final  String? lastName;
@override final  String? email;
@override final  String? age;
@override final  String? fcmToken;
@override final  String? specialty;
@override final  String? token;
@override final  String? password;
@override final  String? workingplace;
@override final  String? isSyndicateCardRequired;
@override final  String? phone;
@override final  String? job;
@override final  String? gender;
@override@JsonKey(name: 'image', readValue: _readDoctorImage) final  String? image;
@override@JsonKey(name: 'password_confirmation') final  String? passwordConfirmation;
@override@JsonKey(name: 'syndicate_card') final  String? syndicateCard;
@override@JsonKey(name: 'patients_count') final  String? patientsCount;
@override final  String? highestdegree;
@override@JsonKey(name: 'registration_number') final  String? registrationNumber;
@override@JsonKey(name: 'email_verified_at') final  String? emailVerifiedAt;
@override@JsonKey(name: 'phone_verified_at') final  String? phoneVerifiedAt;
@override@JsonKey(name: 'invitation_id') final  int? invitationId;
@override@JsonKey(name: 'deviceId') final  String? deviceId;
@override final  bool? blocked;
@override final  bool? limited;
 final  List<PatientHomeDataModel>? _patients;
@override List<PatientHomeDataModel>? get patients {
  final value = _patients;
  if (value == null) return null;
  if (_patients is EqualUnmodifiableListView) return _patients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'user_type') final  String? userType;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of DoctorModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoctorModelCopyWith<_DoctorModel> get copyWith => __$DoctorModelCopyWithImpl<_DoctorModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoctorModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoctorModel&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.age, age) || other.age == age)&&(identical(other.fcmToken, fcmToken) || other.fcmToken == fcmToken)&&(identical(other.specialty, specialty) || other.specialty == specialty)&&(identical(other.token, token) || other.token == token)&&(identical(other.password, password) || other.password == password)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace)&&(identical(other.isSyndicateCardRequired, isSyndicateCardRequired) || other.isSyndicateCardRequired == isSyndicateCardRequired)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.job, job) || other.job == job)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.image, image) || other.image == image)&&(identical(other.passwordConfirmation, passwordConfirmation) || other.passwordConfirmation == passwordConfirmation)&&(identical(other.syndicateCard, syndicateCard) || other.syndicateCard == syndicateCard)&&(identical(other.patientsCount, patientsCount) || other.patientsCount == patientsCount)&&(identical(other.highestdegree, highestdegree) || other.highestdegree == highestdegree)&&(identical(other.registrationNumber, registrationNumber) || other.registrationNumber == registrationNumber)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt)&&(identical(other.phoneVerifiedAt, phoneVerifiedAt) || other.phoneVerifiedAt == phoneVerifiedAt)&&(identical(other.invitationId, invitationId) || other.invitationId == invitationId)&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.blocked, blocked) || other.blocked == blocked)&&(identical(other.limited, limited) || other.limited == limited)&&const DeepCollectionEquality().equals(other.patients, _patients)&&(identical(other.userType, userType) || other.userType == userType)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,firstName,lastName,email,age,fcmToken,specialty,token,password,workingplace,isSyndicateCardRequired,phone,job,gender,image,passwordConfirmation,syndicateCard,patientsCount,highestdegree,registrationNumber,emailVerifiedAt,phoneVerifiedAt,invitationId,deviceId,blocked,limited,const DeepCollectionEquality().hash(_patients),userType,createdAt,updatedAt]);
}

@override
String toString() {
    return 'DoctorModel(id: $id, firstName: $firstName, lastName: $lastName, email: $email, age: $age, fcmToken: $fcmToken, specialty: $specialty, token: $token, password: $password, workingplace: $workingplace, isSyndicateCardRequired: $isSyndicateCardRequired, phone: $phone, job: $job, gender: $gender, image: $image, passwordConfirmation: $passwordConfirmation, syndicateCard: $syndicateCard, patientsCount: $patientsCount, highestdegree: $highestdegree, registrationNumber: $registrationNumber, emailVerifiedAt: $emailVerifiedAt, phoneVerifiedAt: $phoneVerifiedAt, invitationId: $invitationId, deviceId: $deviceId, blocked: $blocked, limited: $limited, patients: $patients, userType: $userType, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DoctorModelCopyWith<$Res> implements $DoctorModelCopyWith<$Res> {
  factory _$DoctorModelCopyWith(_DoctorModel value, $Res Function(_DoctorModel) _then) = __$DoctorModelCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'name', readValue: _readDoctorFirstName) String? firstName,@JsonKey(name: 'lname', readValue: _readDoctorLastName) String? lastName, String? email, String? age, String? fcmToken, String? specialty, String? token, String? password, String? workingplace, String? isSyndicateCardRequired, String? phone, String? job, String? gender,@JsonKey(name: 'image', readValue: _readDoctorImage) String? image,@JsonKey(name: 'password_confirmation') String? passwordConfirmation,@JsonKey(name: 'syndicate_card') String? syndicateCard,@JsonKey(name: 'patients_count') String? patientsCount, String? highestdegree,@JsonKey(name: 'registration_number') String? registrationNumber,@JsonKey(name: 'email_verified_at') String? emailVerifiedAt,@JsonKey(name: 'phone_verified_at') String? phoneVerifiedAt,@JsonKey(name: 'invitation_id') int? invitationId,@JsonKey(name: 'deviceId') String? deviceId, bool? blocked, bool? limited, List<PatientHomeDataModel>? patients,@JsonKey(name: 'user_type') String? userType,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class __$DoctorModelCopyWithImpl<$Res>
    implements _$DoctorModelCopyWith<$Res> {
  __$DoctorModelCopyWithImpl(this._self, this._then);

  final _DoctorModel _self;
  final $Res Function(_DoctorModel) _then;

/// Create a copy of DoctorModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? email = freezed,Object? age = freezed,Object? fcmToken = freezed,Object? specialty = freezed,Object? token = freezed,Object? password = freezed,Object? workingplace = freezed,Object? isSyndicateCardRequired = freezed,Object? phone = freezed,Object? job = freezed,Object? gender = freezed,Object? image = freezed,Object? passwordConfirmation = freezed,Object? syndicateCard = freezed,Object? patientsCount = freezed,Object? highestdegree = freezed,Object? registrationNumber = freezed,Object? emailVerifiedAt = freezed,Object? phoneVerifiedAt = freezed,Object? invitationId = freezed,Object? deviceId = freezed,Object? blocked = freezed,Object? limited = freezed,Object? patients = freezed,Object? userType = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_DoctorModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,fcmToken: freezed == fcmToken ? _self.fcmToken : fcmToken // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,password: freezed == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,passwordConfirmation: freezed == passwordConfirmation ? _self.passwordConfirmation : passwordConfirmation // ignore: cast_nullable_to_non_nullable
as String?,syndicateCard: freezed == syndicateCard ? _self.syndicateCard : syndicateCard // ignore: cast_nullable_to_non_nullable
as String?,patientsCount: freezed == patientsCount ? _self.patientsCount : patientsCount // ignore: cast_nullable_to_non_nullable
as String?,highestdegree: freezed == highestdegree ? _self.highestdegree : highestdegree // ignore: cast_nullable_to_non_nullable
as String?,registrationNumber: freezed == registrationNumber ? _self.registrationNumber : registrationNumber // ignore: cast_nullable_to_non_nullable
as String?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,phoneVerifiedAt: freezed == phoneVerifiedAt ? _self.phoneVerifiedAt : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,invitationId: freezed == invitationId ? _self.invitationId : invitationId // ignore: cast_nullable_to_non_nullable
as int?,deviceId: freezed == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String?,blocked: freezed == blocked ? _self.blocked : blocked // ignore: cast_nullable_to_non_nullable
as bool?,limited: freezed == limited ? _self.limited : limited // ignore: cast_nullable_to_non_nullable
as bool?,patients: freezed == patients ? _self._patients : patients // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,userType: freezed == userType ? _self.userType : userType // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
