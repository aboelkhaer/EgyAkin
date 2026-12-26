// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_otp_for_email_verification_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SendOTPForEmailVerificationModelResponse {

 bool? get success; String? get message;
/// Create a copy of SendOTPForEmailVerificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SendOTPForEmailVerificationModelResponseCopyWith<SendOTPForEmailVerificationModelResponse> get copyWith => _$SendOTPForEmailVerificationModelResponseCopyWithImpl<SendOTPForEmailVerificationModelResponse>(this as SendOTPForEmailVerificationModelResponse, _$identity);

  /// Serializes this SendOTPForEmailVerificationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SendOTPForEmailVerificationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SendOTPForEmailVerificationModelResponse&&(identical(other.success, _this.success) || other.success == _this.success)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SendOTPForEmailVerificationModelResponse;
  return Object.hash(runtimeType,_this.success,_this.message);
}

@override
String toString() {
  final _this = this as SendOTPForEmailVerificationModelResponse;
  return 'SendOTPForEmailVerificationModelResponse(success: ${_this.success}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $SendOTPForEmailVerificationModelResponseCopyWith<$Res>  {
  factory $SendOTPForEmailVerificationModelResponseCopyWith(SendOTPForEmailVerificationModelResponse value, $Res Function(SendOTPForEmailVerificationModelResponse) _then) = _$SendOTPForEmailVerificationModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? success, String? message
});




}
/// @nodoc
class _$SendOTPForEmailVerificationModelResponseCopyWithImpl<$Res>
    implements $SendOTPForEmailVerificationModelResponseCopyWith<$Res> {
  _$SendOTPForEmailVerificationModelResponseCopyWithImpl(this._self, this._then);

  final SendOTPForEmailVerificationModelResponse _self;
  final $Res Function(SendOTPForEmailVerificationModelResponse) _then;

/// Create a copy of SendOTPForEmailVerificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? success = freezed,Object? message = freezed,}) {
  return _then(SendOTPForEmailVerificationModelResponse(
success: freezed == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SendOTPForEmailVerificationModelResponse].
extension SendOTPForEmailVerificationModelResponsePatterns on SendOTPForEmailVerificationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SendOTPForEmailVerificationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SendOTPForEmailVerificationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SendOTPForEmailVerificationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SendOTPForEmailVerificationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SendOTPForEmailVerificationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SendOTPForEmailVerificationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? success,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SendOTPForEmailVerificationModelResponse() when $default != null:
return $default(_that.success,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? success,  String? message)  $default,) {final _that = this;
switch (_that) {
case _SendOTPForEmailVerificationModelResponse():
return $default(_that.success,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? success,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _SendOTPForEmailVerificationModelResponse() when $default != null:
return $default(_that.success,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SendOTPForEmailVerificationModelResponse implements SendOTPForEmailVerificationModelResponse {
  const _SendOTPForEmailVerificationModelResponse({this.success, this.message});
  factory _SendOTPForEmailVerificationModelResponse.fromJson(Map<String, dynamic> json) => _$SendOTPForEmailVerificationModelResponseFromJson(json);

@override final  bool? success;
@override final  String? message;

/// Create a copy of SendOTPForEmailVerificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SendOTPForEmailVerificationModelResponseCopyWith<_SendOTPForEmailVerificationModelResponse> get copyWith => __$SendOTPForEmailVerificationModelResponseCopyWithImpl<_SendOTPForEmailVerificationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SendOTPForEmailVerificationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SendOTPForEmailVerificationModelResponse&&(identical(other.success, success) || other.success == success)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,success,message);
}

@override
String toString() {
    return 'SendOTPForEmailVerificationModelResponse(success: $success, message: $message)';
}


}

/// @nodoc
abstract mixin class _$SendOTPForEmailVerificationModelResponseCopyWith<$Res> implements $SendOTPForEmailVerificationModelResponseCopyWith<$Res> {
  factory _$SendOTPForEmailVerificationModelResponseCopyWith(_SendOTPForEmailVerificationModelResponse value, $Res Function(_SendOTPForEmailVerificationModelResponse) _then) = __$SendOTPForEmailVerificationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? success, String? message
});




}
/// @nodoc
class __$SendOTPForEmailVerificationModelResponseCopyWithImpl<$Res>
    implements _$SendOTPForEmailVerificationModelResponseCopyWith<$Res> {
  __$SendOTPForEmailVerificationModelResponseCopyWithImpl(this._self, this._then);

  final _SendOTPForEmailVerificationModelResponse _self;
  final $Res Function(_SendOTPForEmailVerificationModelResponse) _then;

/// Create a copy of SendOTPForEmailVerificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? success = freezed,Object? message = freezed,}) {
  return _then(_SendOTPForEmailVerificationModelResponse(
success: freezed == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
