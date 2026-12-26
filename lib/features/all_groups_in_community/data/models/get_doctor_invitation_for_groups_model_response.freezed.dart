// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_doctor_invitation_for_groups_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetDoctorInvitationForGroupsModelResponse {

 GetAllGroupsInCommunityDataModelResponse? get data;
/// Create a copy of GetDoctorInvitationForGroupsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetDoctorInvitationForGroupsModelResponseCopyWith<GetDoctorInvitationForGroupsModelResponse> get copyWith => _$GetDoctorInvitationForGroupsModelResponseCopyWithImpl<GetDoctorInvitationForGroupsModelResponse>(this as GetDoctorInvitationForGroupsModelResponse, _$identity);

  /// Serializes this GetDoctorInvitationForGroupsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetDoctorInvitationForGroupsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetDoctorInvitationForGroupsModelResponse&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetDoctorInvitationForGroupsModelResponse;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as GetDoctorInvitationForGroupsModelResponse;
  return 'GetDoctorInvitationForGroupsModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetDoctorInvitationForGroupsModelResponseCopyWith<$Res>  {
  factory $GetDoctorInvitationForGroupsModelResponseCopyWith(GetDoctorInvitationForGroupsModelResponse value, $Res Function(GetDoctorInvitationForGroupsModelResponse) _then) = _$GetDoctorInvitationForGroupsModelResponseCopyWithImpl;
@useResult
$Res call({
 GetAllGroupsInCommunityDataModelResponse? data
});


$GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetDoctorInvitationForGroupsModelResponseCopyWithImpl<$Res>
    implements $GetDoctorInvitationForGroupsModelResponseCopyWith<$Res> {
  _$GetDoctorInvitationForGroupsModelResponseCopyWithImpl(this._self, this._then);

  final GetDoctorInvitationForGroupsModelResponse _self;
  final $Res Function(GetDoctorInvitationForGroupsModelResponse) _then;

/// Create a copy of GetDoctorInvitationForGroupsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetDoctorInvitationForGroupsModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetAllGroupsInCommunityDataModelResponse?,
  ));
}
/// Create a copy of GetDoctorInvitationForGroupsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetDoctorInvitationForGroupsModelResponse].
extension GetDoctorInvitationForGroupsModelResponsePatterns on GetDoctorInvitationForGroupsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetDoctorInvitationForGroupsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetDoctorInvitationForGroupsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetDoctorInvitationForGroupsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetDoctorInvitationForGroupsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetDoctorInvitationForGroupsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetDoctorInvitationForGroupsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GetAllGroupsInCommunityDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetDoctorInvitationForGroupsModelResponse() when $default != null:
return $default(_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GetAllGroupsInCommunityDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetDoctorInvitationForGroupsModelResponse():
return $default(_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GetAllGroupsInCommunityDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetDoctorInvitationForGroupsModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetDoctorInvitationForGroupsModelResponse implements GetDoctorInvitationForGroupsModelResponse {
  const _GetDoctorInvitationForGroupsModelResponse({this.data});
  factory _GetDoctorInvitationForGroupsModelResponse.fromJson(Map<String, dynamic> json) => _$GetDoctorInvitationForGroupsModelResponseFromJson(json);

@override final  GetAllGroupsInCommunityDataModelResponse? data;

/// Create a copy of GetDoctorInvitationForGroupsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetDoctorInvitationForGroupsModelResponseCopyWith<_GetDoctorInvitationForGroupsModelResponse> get copyWith => __$GetDoctorInvitationForGroupsModelResponseCopyWithImpl<_GetDoctorInvitationForGroupsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetDoctorInvitationForGroupsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetDoctorInvitationForGroupsModelResponse&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'GetDoctorInvitationForGroupsModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetDoctorInvitationForGroupsModelResponseCopyWith<$Res> implements $GetDoctorInvitationForGroupsModelResponseCopyWith<$Res> {
  factory _$GetDoctorInvitationForGroupsModelResponseCopyWith(_GetDoctorInvitationForGroupsModelResponse value, $Res Function(_GetDoctorInvitationForGroupsModelResponse) _then) = __$GetDoctorInvitationForGroupsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 GetAllGroupsInCommunityDataModelResponse? data
});


@override $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetDoctorInvitationForGroupsModelResponseCopyWithImpl<$Res>
    implements _$GetDoctorInvitationForGroupsModelResponseCopyWith<$Res> {
  __$GetDoctorInvitationForGroupsModelResponseCopyWithImpl(this._self, this._then);

  final _GetDoctorInvitationForGroupsModelResponse _self;
  final $Res Function(_GetDoctorInvitationForGroupsModelResponse) _then;

/// Create a copy of GetDoctorInvitationForGroupsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetDoctorInvitationForGroupsModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetAllGroupsInCommunityDataModelResponse?,
  ));
}

/// Create a copy of GetDoctorInvitationForGroupsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
