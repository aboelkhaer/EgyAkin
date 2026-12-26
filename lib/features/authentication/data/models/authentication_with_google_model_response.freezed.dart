// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'authentication_with_google_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AuthenticationWithGoogleModelResponse {

 String? get message; AuthenticationWithGoogleDataModelResponse? get data;
/// Create a copy of AuthenticationWithGoogleModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticationWithGoogleModelResponseCopyWith<AuthenticationWithGoogleModelResponse> get copyWith => _$AuthenticationWithGoogleModelResponseCopyWithImpl<AuthenticationWithGoogleModelResponse>(this as AuthenticationWithGoogleModelResponse, _$identity);

  /// Serializes this AuthenticationWithGoogleModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthenticationWithGoogleModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticationWithGoogleModelResponse&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthenticationWithGoogleModelResponse;
  return Object.hash(runtimeType,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as AuthenticationWithGoogleModelResponse;
  return 'AuthenticationWithGoogleModelResponse(message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $AuthenticationWithGoogleModelResponseCopyWith<$Res>  {
  factory $AuthenticationWithGoogleModelResponseCopyWith(AuthenticationWithGoogleModelResponse value, $Res Function(AuthenticationWithGoogleModelResponse) _then) = _$AuthenticationWithGoogleModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message, AuthenticationWithGoogleDataModelResponse? data
});


$AuthenticationWithGoogleDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$AuthenticationWithGoogleModelResponseCopyWithImpl<$Res>
    implements $AuthenticationWithGoogleModelResponseCopyWith<$Res> {
  _$AuthenticationWithGoogleModelResponseCopyWithImpl(this._self, this._then);

  final AuthenticationWithGoogleModelResponse _self;
  final $Res Function(AuthenticationWithGoogleModelResponse) _then;

/// Create a copy of AuthenticationWithGoogleModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(AuthenticationWithGoogleModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AuthenticationWithGoogleDataModelResponse?,
  ));
}
/// Create a copy of AuthenticationWithGoogleModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthenticationWithGoogleDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $AuthenticationWithGoogleDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuthenticationWithGoogleModelResponse].
extension AuthenticationWithGoogleModelResponsePatterns on AuthenticationWithGoogleModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthenticationWithGoogleModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthenticationWithGoogleModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthenticationWithGoogleModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AuthenticationWithGoogleModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthenticationWithGoogleModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AuthenticationWithGoogleModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  AuthenticationWithGoogleDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthenticationWithGoogleModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  AuthenticationWithGoogleDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _AuthenticationWithGoogleModelResponse():
return $default(_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  AuthenticationWithGoogleDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _AuthenticationWithGoogleModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthenticationWithGoogleModelResponse implements AuthenticationWithGoogleModelResponse {
  const _AuthenticationWithGoogleModelResponse({this.message, this.data});
  factory _AuthenticationWithGoogleModelResponse.fromJson(Map<String, dynamic> json) => _$AuthenticationWithGoogleModelResponseFromJson(json);

@override final  String? message;
@override final  AuthenticationWithGoogleDataModelResponse? data;

/// Create a copy of AuthenticationWithGoogleModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticationWithGoogleModelResponseCopyWith<_AuthenticationWithGoogleModelResponse> get copyWith => __$AuthenticationWithGoogleModelResponseCopyWithImpl<_AuthenticationWithGoogleModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthenticationWithGoogleModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthenticationWithGoogleModelResponse&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,data);
}

@override
String toString() {
    return 'AuthenticationWithGoogleModelResponse(message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$AuthenticationWithGoogleModelResponseCopyWith<$Res> implements $AuthenticationWithGoogleModelResponseCopyWith<$Res> {
  factory _$AuthenticationWithGoogleModelResponseCopyWith(_AuthenticationWithGoogleModelResponse value, $Res Function(_AuthenticationWithGoogleModelResponse) _then) = __$AuthenticationWithGoogleModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message, AuthenticationWithGoogleDataModelResponse? data
});


@override $AuthenticationWithGoogleDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$AuthenticationWithGoogleModelResponseCopyWithImpl<$Res>
    implements _$AuthenticationWithGoogleModelResponseCopyWith<$Res> {
  __$AuthenticationWithGoogleModelResponseCopyWithImpl(this._self, this._then);

  final _AuthenticationWithGoogleModelResponse _self;
  final $Res Function(_AuthenticationWithGoogleModelResponse) _then;

/// Create a copy of AuthenticationWithGoogleModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(_AuthenticationWithGoogleModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AuthenticationWithGoogleDataModelResponse?,
  ));
}

/// Create a copy of AuthenticationWithGoogleModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuthenticationWithGoogleDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $AuthenticationWithGoogleDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$AuthenticationWithGoogleDataModelResponse {

@JsonKey(name: 'user') DoctorModel? get doctorModel; String? get token; String? get provider; List<String>? get permissions;
/// Create a copy of AuthenticationWithGoogleDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthenticationWithGoogleDataModelResponseCopyWith<AuthenticationWithGoogleDataModelResponse> get copyWith => _$AuthenticationWithGoogleDataModelResponseCopyWithImpl<AuthenticationWithGoogleDataModelResponse>(this as AuthenticationWithGoogleDataModelResponse, _$identity);

  /// Serializes this AuthenticationWithGoogleDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AuthenticationWithGoogleDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthenticationWithGoogleDataModelResponse&&(identical(other.doctorModel, _this.doctorModel) || other.doctorModel == _this.doctorModel)&&(identical(other.token, _this.token) || other.token == _this.token)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&const DeepCollectionEquality().equals(other.permissions, _this.permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AuthenticationWithGoogleDataModelResponse;
  return Object.hash(runtimeType,_this.doctorModel,_this.token,_this.provider,const DeepCollectionEquality().hash(_this.permissions));
}

@override
String toString() {
  final _this = this as AuthenticationWithGoogleDataModelResponse;
  return 'AuthenticationWithGoogleDataModelResponse(doctorModel: ${_this.doctorModel}, token: ${_this.token}, provider: ${_this.provider}, permissions: ${_this.permissions})';
}


}

/// @nodoc
abstract mixin class $AuthenticationWithGoogleDataModelResponseCopyWith<$Res>  {
  factory $AuthenticationWithGoogleDataModelResponseCopyWith(AuthenticationWithGoogleDataModelResponse value, $Res Function(AuthenticationWithGoogleDataModelResponse) _then) = _$AuthenticationWithGoogleDataModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user') DoctorModel? doctorModel, String? token, String? provider, List<String>? permissions
});


$DoctorModelCopyWith<$Res>? get doctorModel;

}
/// @nodoc
class _$AuthenticationWithGoogleDataModelResponseCopyWithImpl<$Res>
    implements $AuthenticationWithGoogleDataModelResponseCopyWith<$Res> {
  _$AuthenticationWithGoogleDataModelResponseCopyWithImpl(this._self, this._then);

  final AuthenticationWithGoogleDataModelResponse _self;
  final $Res Function(AuthenticationWithGoogleDataModelResponse) _then;

/// Create a copy of AuthenticationWithGoogleDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? doctorModel = freezed,Object? token = freezed,Object? provider = freezed,Object? permissions = freezed,}) {
  return _then(AuthenticationWithGoogleDataModelResponse(
doctorModel: freezed == doctorModel ? _self.doctorModel : doctorModel // ignore: cast_nullable_to_non_nullable
as DoctorModel?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}
/// Create a copy of AuthenticationWithGoogleDataModelResponse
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
}
}


/// Adds pattern-matching-related methods to [AuthenticationWithGoogleDataModelResponse].
extension AuthenticationWithGoogleDataModelResponsePatterns on AuthenticationWithGoogleDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuthenticationWithGoogleDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuthenticationWithGoogleDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuthenticationWithGoogleDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AuthenticationWithGoogleDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuthenticationWithGoogleDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AuthenticationWithGoogleDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user')  DoctorModel? doctorModel,  String? token,  String? provider,  List<String>? permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuthenticationWithGoogleDataModelResponse() when $default != null:
return $default(_that.doctorModel,_that.token,_that.provider,_that.permissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user')  DoctorModel? doctorModel,  String? token,  String? provider,  List<String>? permissions)  $default,) {final _that = this;
switch (_that) {
case _AuthenticationWithGoogleDataModelResponse():
return $default(_that.doctorModel,_that.token,_that.provider,_that.permissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user')  DoctorModel? doctorModel,  String? token,  String? provider,  List<String>? permissions)?  $default,) {final _that = this;
switch (_that) {
case _AuthenticationWithGoogleDataModelResponse() when $default != null:
return $default(_that.doctorModel,_that.token,_that.provider,_that.permissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AuthenticationWithGoogleDataModelResponse implements AuthenticationWithGoogleDataModelResponse {
  const _AuthenticationWithGoogleDataModelResponse({@JsonKey(name: 'user') this.doctorModel, this.token, this.provider,  List<String>? permissions}): _permissions = permissions;
  factory _AuthenticationWithGoogleDataModelResponse.fromJson(Map<String, dynamic> json) => _$AuthenticationWithGoogleDataModelResponseFromJson(json);

@override@JsonKey(name: 'user') final  DoctorModel? doctorModel;
@override final  String? token;
@override final  String? provider;
 final  List<String>? _permissions;
@override List<String>? get permissions {
  final value = _permissions;
  if (value == null) return null;
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of AuthenticationWithGoogleDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuthenticationWithGoogleDataModelResponseCopyWith<_AuthenticationWithGoogleDataModelResponse> get copyWith => __$AuthenticationWithGoogleDataModelResponseCopyWithImpl<_AuthenticationWithGoogleDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AuthenticationWithGoogleDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuthenticationWithGoogleDataModelResponse&&(identical(other.doctorModel, doctorModel) || other.doctorModel == doctorModel)&&(identical(other.token, token) || other.token == token)&&(identical(other.provider, provider) || other.provider == provider)&&const DeepCollectionEquality().equals(other.permissions, _permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,doctorModel,token,provider,const DeepCollectionEquality().hash(_permissions));
}

@override
String toString() {
    return 'AuthenticationWithGoogleDataModelResponse(doctorModel: $doctorModel, token: $token, provider: $provider, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$AuthenticationWithGoogleDataModelResponseCopyWith<$Res> implements $AuthenticationWithGoogleDataModelResponseCopyWith<$Res> {
  factory _$AuthenticationWithGoogleDataModelResponseCopyWith(_AuthenticationWithGoogleDataModelResponse value, $Res Function(_AuthenticationWithGoogleDataModelResponse) _then) = __$AuthenticationWithGoogleDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user') DoctorModel? doctorModel, String? token, String? provider, List<String>? permissions
});


@override $DoctorModelCopyWith<$Res>? get doctorModel;

}
/// @nodoc
class __$AuthenticationWithGoogleDataModelResponseCopyWithImpl<$Res>
    implements _$AuthenticationWithGoogleDataModelResponseCopyWith<$Res> {
  __$AuthenticationWithGoogleDataModelResponseCopyWithImpl(this._self, this._then);

  final _AuthenticationWithGoogleDataModelResponse _self;
  final $Res Function(_AuthenticationWithGoogleDataModelResponse) _then;

/// Create a copy of AuthenticationWithGoogleDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? doctorModel = freezed,Object? token = freezed,Object? provider = freezed,Object? permissions = freezed,}) {
  return _then(_AuthenticationWithGoogleDataModelResponse(
doctorModel: freezed == doctorModel ? _self.doctorModel : doctorModel // ignore: cast_nullable_to_non_nullable
as DoctorModel?,token: freezed == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String?,provider: freezed == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

/// Create a copy of AuthenticationWithGoogleDataModelResponse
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
}
}

// dart format on
