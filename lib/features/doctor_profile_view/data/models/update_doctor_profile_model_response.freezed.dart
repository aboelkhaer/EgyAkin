// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_doctor_profile_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateDoctorProfileModelResponse {

 bool? get value; DoctorModel? get data; String? get message;
/// Create a copy of UpdateDoctorProfileModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateDoctorProfileModelResponseCopyWith<UpdateDoctorProfileModelResponse> get copyWith => _$UpdateDoctorProfileModelResponseCopyWithImpl<UpdateDoctorProfileModelResponse>(this as UpdateDoctorProfileModelResponse, _$identity);

  /// Serializes this UpdateDoctorProfileModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateDoctorProfileModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateDoctorProfileModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateDoctorProfileModelResponse;
  return Object.hash(runtimeType,_this.value,_this.data,_this.message);
}

@override
String toString() {
  final _this = this as UpdateDoctorProfileModelResponse;
  return 'UpdateDoctorProfileModelResponse(value: ${_this.value}, data: ${_this.data}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $UpdateDoctorProfileModelResponseCopyWith<$Res>  {
  factory $UpdateDoctorProfileModelResponseCopyWith(UpdateDoctorProfileModelResponse value, $Res Function(UpdateDoctorProfileModelResponse) _then) = _$UpdateDoctorProfileModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, DoctorModel? data, String? message
});


$DoctorModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$UpdateDoctorProfileModelResponseCopyWithImpl<$Res>
    implements $UpdateDoctorProfileModelResponseCopyWith<$Res> {
  _$UpdateDoctorProfileModelResponseCopyWithImpl(this._self, this._then);

  final UpdateDoctorProfileModelResponse _self;
  final $Res Function(UpdateDoctorProfileModelResponse) _then;

/// Create a copy of UpdateDoctorProfileModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,Object? message = freezed,}) {
  return _then(UpdateDoctorProfileModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DoctorModel?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of UpdateDoctorProfileModelResponse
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


/// Adds pattern-matching-related methods to [UpdateDoctorProfileModelResponse].
extension UpdateDoctorProfileModelResponsePatterns on UpdateDoctorProfileModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateDoctorProfileModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateDoctorProfileModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateDoctorProfileModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpdateDoctorProfileModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateDoctorProfileModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateDoctorProfileModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  DoctorModel? data,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateDoctorProfileModelResponse() when $default != null:
return $default(_that.value,_that.data,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  DoctorModel? data,  String? message)  $default,) {final _that = this;
switch (_that) {
case _UpdateDoctorProfileModelResponse():
return $default(_that.value,_that.data,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  DoctorModel? data,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _UpdateDoctorProfileModelResponse() when $default != null:
return $default(_that.value,_that.data,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateDoctorProfileModelResponse implements UpdateDoctorProfileModelResponse {
  const _UpdateDoctorProfileModelResponse({this.value, this.data, this.message});
  factory _UpdateDoctorProfileModelResponse.fromJson(Map<String, dynamic> json) => _$UpdateDoctorProfileModelResponseFromJson(json);

@override final  bool? value;
@override final  DoctorModel? data;
@override final  String? message;

/// Create a copy of UpdateDoctorProfileModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateDoctorProfileModelResponseCopyWith<_UpdateDoctorProfileModelResponse> get copyWith => __$UpdateDoctorProfileModelResponseCopyWithImpl<_UpdateDoctorProfileModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateDoctorProfileModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateDoctorProfileModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.data, data) || other.data == data)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,data,message);
}

@override
String toString() {
    return 'UpdateDoctorProfileModelResponse(value: $value, data: $data, message: $message)';
}


}

/// @nodoc
abstract mixin class _$UpdateDoctorProfileModelResponseCopyWith<$Res> implements $UpdateDoctorProfileModelResponseCopyWith<$Res> {
  factory _$UpdateDoctorProfileModelResponseCopyWith(_UpdateDoctorProfileModelResponse value, $Res Function(_UpdateDoctorProfileModelResponse) _then) = __$UpdateDoctorProfileModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, DoctorModel? data, String? message
});


@override $DoctorModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$UpdateDoctorProfileModelResponseCopyWithImpl<$Res>
    implements _$UpdateDoctorProfileModelResponseCopyWith<$Res> {
  __$UpdateDoctorProfileModelResponseCopyWithImpl(this._self, this._then);

  final _UpdateDoctorProfileModelResponse _self;
  final $Res Function(_UpdateDoctorProfileModelResponse) _then;

/// Create a copy of UpdateDoctorProfileModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,Object? message = freezed,}) {
  return _then(_UpdateDoctorProfileModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as DoctorModel?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of UpdateDoctorProfileModelResponse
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
