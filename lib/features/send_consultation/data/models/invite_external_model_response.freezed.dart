// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invite_external_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InviteExternalModelResponse {

 bool? get value; String? get message; InviteExternalData? get data;
/// Create a copy of InviteExternalModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteExternalModelResponseCopyWith<InviteExternalModelResponse> get copyWith => _$InviteExternalModelResponseCopyWithImpl<InviteExternalModelResponse>(this as InviteExternalModelResponse, _$identity);

  /// Serializes this InviteExternalModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InviteExternalModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteExternalModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InviteExternalModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as InviteExternalModelResponse;
  return 'InviteExternalModelResponse(value: ${_this.value}, message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $InviteExternalModelResponseCopyWith<$Res>  {
  factory $InviteExternalModelResponseCopyWith(InviteExternalModelResponse value, $Res Function(InviteExternalModelResponse) _then) = _$InviteExternalModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, InviteExternalData? data
});


$InviteExternalDataCopyWith<$Res>? get data;

}
/// @nodoc
class _$InviteExternalModelResponseCopyWithImpl<$Res>
    implements $InviteExternalModelResponseCopyWith<$Res> {
  _$InviteExternalModelResponseCopyWithImpl(this._self, this._then);

  final InviteExternalModelResponse _self;
  final $Res Function(InviteExternalModelResponse) _then;

/// Create a copy of InviteExternalModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(InviteExternalModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as InviteExternalData?,
  ));
}
/// Create a copy of InviteExternalModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InviteExternalDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $InviteExternalDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [InviteExternalModelResponse].
extension InviteExternalModelResponsePatterns on InviteExternalModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InviteExternalModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InviteExternalModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InviteExternalModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _InviteExternalModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InviteExternalModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _InviteExternalModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  InviteExternalData? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InviteExternalModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  InviteExternalData? data)  $default,) {final _that = this;
switch (_that) {
case _InviteExternalModelResponse():
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  InviteExternalData? data)?  $default,) {final _that = this;
switch (_that) {
case _InviteExternalModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InviteExternalModelResponse implements InviteExternalModelResponse {
  const _InviteExternalModelResponse({this.value, this.message, this.data});
  factory _InviteExternalModelResponse.fromJson(Map<String, dynamic> json) => _$InviteExternalModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
@override final  InviteExternalData? data;

/// Create a copy of InviteExternalModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteExternalModelResponseCopyWith<_InviteExternalModelResponse> get copyWith => __$InviteExternalModelResponseCopyWithImpl<_InviteExternalModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InviteExternalModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InviteExternalModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,data);
}

@override
String toString() {
    return 'InviteExternalModelResponse(value: $value, message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$InviteExternalModelResponseCopyWith<$Res> implements $InviteExternalModelResponseCopyWith<$Res> {
  factory _$InviteExternalModelResponseCopyWith(_InviteExternalModelResponse value, $Res Function(_InviteExternalModelResponse) _then) = __$InviteExternalModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, InviteExternalData? data
});


@override $InviteExternalDataCopyWith<$Res>? get data;

}
/// @nodoc
class __$InviteExternalModelResponseCopyWithImpl<$Res>
    implements _$InviteExternalModelResponseCopyWith<$Res> {
  __$InviteExternalModelResponseCopyWithImpl(this._self, this._then);

  final _InviteExternalModelResponse _self;
  final $Res Function(_InviteExternalModelResponse) _then;

/// Create a copy of InviteExternalModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(_InviteExternalModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as InviteExternalData?,
  ));
}

/// Create a copy of InviteExternalModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InviteExternalDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $InviteExternalDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$InviteExternalData {

@JsonKey(name: 'invite_id') int? get inviteId;@JsonKey(name: 'consultation_id') int? get consultationId; String? get email;@JsonKey(name: 'expires_at') String? get expiresAt;/// Present on 409 when the email already has an account.
@JsonKey(name: 'existing_user_id') int? get existingUserId;
/// Create a copy of InviteExternalData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteExternalDataCopyWith<InviteExternalData> get copyWith => _$InviteExternalDataCopyWithImpl<InviteExternalData>(this as InviteExternalData, _$identity);

  /// Serializes this InviteExternalData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InviteExternalData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteExternalData&&(identical(other.inviteId, _this.inviteId) || other.inviteId == _this.inviteId)&&(identical(other.consultationId, _this.consultationId) || other.consultationId == _this.consultationId)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.existingUserId, _this.existingUserId) || other.existingUserId == _this.existingUserId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InviteExternalData;
  return Object.hash(runtimeType,_this.inviteId,_this.consultationId,_this.email,_this.expiresAt,_this.existingUserId);
}

@override
String toString() {
  final _this = this as InviteExternalData;
  return 'InviteExternalData(inviteId: ${_this.inviteId}, consultationId: ${_this.consultationId}, email: ${_this.email}, expiresAt: ${_this.expiresAt}, existingUserId: ${_this.existingUserId})';
}


}

/// @nodoc
abstract mixin class $InviteExternalDataCopyWith<$Res>  {
  factory $InviteExternalDataCopyWith(InviteExternalData value, $Res Function(InviteExternalData) _then) = _$InviteExternalDataCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'invite_id') int? inviteId,@JsonKey(name: 'consultation_id') int? consultationId, String? email,@JsonKey(name: 'expires_at') String? expiresAt,@JsonKey(name: 'existing_user_id') int? existingUserId
});




}
/// @nodoc
class _$InviteExternalDataCopyWithImpl<$Res>
    implements $InviteExternalDataCopyWith<$Res> {
  _$InviteExternalDataCopyWithImpl(this._self, this._then);

  final InviteExternalData _self;
  final $Res Function(InviteExternalData) _then;

/// Create a copy of InviteExternalData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inviteId = freezed,Object? consultationId = freezed,Object? email = freezed,Object? expiresAt = freezed,Object? existingUserId = freezed,}) {
  return _then(InviteExternalData(
inviteId: freezed == inviteId ? _self.inviteId : inviteId // ignore: cast_nullable_to_non_nullable
as int?,consultationId: freezed == consultationId ? _self.consultationId : consultationId // ignore: cast_nullable_to_non_nullable
as int?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,existingUserId: freezed == existingUserId ? _self.existingUserId : existingUserId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [InviteExternalData].
extension InviteExternalDataPatterns on InviteExternalData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InviteExternalData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InviteExternalData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InviteExternalData value)  $default,){
final _that = this;
switch (_that) {
case _InviteExternalData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InviteExternalData value)?  $default,){
final _that = this;
switch (_that) {
case _InviteExternalData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'invite_id')  int? inviteId, @JsonKey(name: 'consultation_id')  int? consultationId,  String? email, @JsonKey(name: 'expires_at')  String? expiresAt, @JsonKey(name: 'existing_user_id')  int? existingUserId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InviteExternalData() when $default != null:
return $default(_that.inviteId,_that.consultationId,_that.email,_that.expiresAt,_that.existingUserId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'invite_id')  int? inviteId, @JsonKey(name: 'consultation_id')  int? consultationId,  String? email, @JsonKey(name: 'expires_at')  String? expiresAt, @JsonKey(name: 'existing_user_id')  int? existingUserId)  $default,) {final _that = this;
switch (_that) {
case _InviteExternalData():
return $default(_that.inviteId,_that.consultationId,_that.email,_that.expiresAt,_that.existingUserId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'invite_id')  int? inviteId, @JsonKey(name: 'consultation_id')  int? consultationId,  String? email, @JsonKey(name: 'expires_at')  String? expiresAt, @JsonKey(name: 'existing_user_id')  int? existingUserId)?  $default,) {final _that = this;
switch (_that) {
case _InviteExternalData() when $default != null:
return $default(_that.inviteId,_that.consultationId,_that.email,_that.expiresAt,_that.existingUserId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InviteExternalData implements InviteExternalData {
  const _InviteExternalData({@JsonKey(name: 'invite_id') this.inviteId, @JsonKey(name: 'consultation_id') this.consultationId, this.email, @JsonKey(name: 'expires_at') this.expiresAt, @JsonKey(name: 'existing_user_id') this.existingUserId});
  factory _InviteExternalData.fromJson(Map<String, dynamic> json) => _$InviteExternalDataFromJson(json);

@override@JsonKey(name: 'invite_id') final  int? inviteId;
@override@JsonKey(name: 'consultation_id') final  int? consultationId;
@override final  String? email;
@override@JsonKey(name: 'expires_at') final  String? expiresAt;
/// Present on 409 when the email already has an account.
@override@JsonKey(name: 'existing_user_id') final  int? existingUserId;

/// Create a copy of InviteExternalData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteExternalDataCopyWith<_InviteExternalData> get copyWith => __$InviteExternalDataCopyWithImpl<_InviteExternalData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InviteExternalDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InviteExternalData&&(identical(other.inviteId, inviteId) || other.inviteId == inviteId)&&(identical(other.consultationId, consultationId) || other.consultationId == consultationId)&&(identical(other.email, email) || other.email == email)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.existingUserId, existingUserId) || other.existingUserId == existingUserId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,inviteId,consultationId,email,expiresAt,existingUserId);
}

@override
String toString() {
    return 'InviteExternalData(inviteId: $inviteId, consultationId: $consultationId, email: $email, expiresAt: $expiresAt, existingUserId: $existingUserId)';
}


}

/// @nodoc
abstract mixin class _$InviteExternalDataCopyWith<$Res> implements $InviteExternalDataCopyWith<$Res> {
  factory _$InviteExternalDataCopyWith(_InviteExternalData value, $Res Function(_InviteExternalData) _then) = __$InviteExternalDataCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'invite_id') int? inviteId,@JsonKey(name: 'consultation_id') int? consultationId, String? email,@JsonKey(name: 'expires_at') String? expiresAt,@JsonKey(name: 'existing_user_id') int? existingUserId
});




}
/// @nodoc
class __$InviteExternalDataCopyWithImpl<$Res>
    implements _$InviteExternalDataCopyWith<$Res> {
  __$InviteExternalDataCopyWithImpl(this._self, this._then);

  final _InviteExternalData _self;
  final $Res Function(_InviteExternalData) _then;

/// Create a copy of InviteExternalData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inviteId = freezed,Object? consultationId = freezed,Object? email = freezed,Object? expiresAt = freezed,Object? existingUserId = freezed,}) {
  return _then(_InviteExternalData(
inviteId: freezed == inviteId ? _self.inviteId : inviteId // ignore: cast_nullable_to_non_nullable
as int?,consultationId: freezed == consultationId ? _self.consultationId : consultationId // ignore: cast_nullable_to_non_nullable
as int?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,existingUserId: freezed == existingUserId ? _self.existingUserId : existingUserId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
