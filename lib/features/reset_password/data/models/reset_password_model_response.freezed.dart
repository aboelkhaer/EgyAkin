// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reset_password_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ResetPasswordModelResponse {

 bool? get success;/// Given with a right code; the new password is sent with it.
@JsonKey(name: 'reset_token') String? get resetToken;
/// Create a copy of ResetPasswordModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResetPasswordModelResponseCopyWith<ResetPasswordModelResponse> get copyWith => _$ResetPasswordModelResponseCopyWithImpl<ResetPasswordModelResponse>(this as ResetPasswordModelResponse, _$identity);

  /// Serializes this ResetPasswordModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ResetPasswordModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResetPasswordModelResponse&&(identical(other.success, _this.success) || other.success == _this.success)&&(identical(other.resetToken, _this.resetToken) || other.resetToken == _this.resetToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ResetPasswordModelResponse;
  return Object.hash(runtimeType,_this.success,_this.resetToken);
}

@override
String toString() {
  final _this = this as ResetPasswordModelResponse;
  return 'ResetPasswordModelResponse(success: ${_this.success}, resetToken: ${_this.resetToken})';
}


}

/// @nodoc
abstract mixin class $ResetPasswordModelResponseCopyWith<$Res>  {
  factory $ResetPasswordModelResponseCopyWith(ResetPasswordModelResponse value, $Res Function(ResetPasswordModelResponse) _then) = _$ResetPasswordModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? success,@JsonKey(name: 'reset_token') String? resetToken
});




}
/// @nodoc
class _$ResetPasswordModelResponseCopyWithImpl<$Res>
    implements $ResetPasswordModelResponseCopyWith<$Res> {
  _$ResetPasswordModelResponseCopyWithImpl(this._self, this._then);

  final ResetPasswordModelResponse _self;
  final $Res Function(ResetPasswordModelResponse) _then;

/// Create a copy of ResetPasswordModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? success = freezed,Object? resetToken = freezed,}) {
  return _then(ResetPasswordModelResponse(
success: freezed == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool?,resetToken: freezed == resetToken ? _self.resetToken : resetToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ResetPasswordModelResponse].
extension ResetPasswordModelResponsePatterns on ResetPasswordModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResetPasswordModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResetPasswordModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResetPasswordModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ResetPasswordModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResetPasswordModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ResetPasswordModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? success, @JsonKey(name: 'reset_token')  String? resetToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResetPasswordModelResponse() when $default != null:
return $default(_that.success,_that.resetToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? success, @JsonKey(name: 'reset_token')  String? resetToken)  $default,) {final _that = this;
switch (_that) {
case _ResetPasswordModelResponse():
return $default(_that.success,_that.resetToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? success, @JsonKey(name: 'reset_token')  String? resetToken)?  $default,) {final _that = this;
switch (_that) {
case _ResetPasswordModelResponse() when $default != null:
return $default(_that.success,_that.resetToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResetPasswordModelResponse implements ResetPasswordModelResponse {
  const _ResetPasswordModelResponse({this.success, @JsonKey(name: 'reset_token') this.resetToken});
  factory _ResetPasswordModelResponse.fromJson(Map<String, dynamic> json) => _$ResetPasswordModelResponseFromJson(json);

@override final  bool? success;
/// Given with a right code; the new password is sent with it.
@override@JsonKey(name: 'reset_token') final  String? resetToken;

/// Create a copy of ResetPasswordModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResetPasswordModelResponseCopyWith<_ResetPasswordModelResponse> get copyWith => __$ResetPasswordModelResponseCopyWithImpl<_ResetPasswordModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResetPasswordModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResetPasswordModelResponse&&(identical(other.success, success) || other.success == success)&&(identical(other.resetToken, resetToken) || other.resetToken == resetToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,success,resetToken);
}

@override
String toString() {
    return 'ResetPasswordModelResponse(success: $success, resetToken: $resetToken)';
}


}

/// @nodoc
abstract mixin class _$ResetPasswordModelResponseCopyWith<$Res> implements $ResetPasswordModelResponseCopyWith<$Res> {
  factory _$ResetPasswordModelResponseCopyWith(_ResetPasswordModelResponse value, $Res Function(_ResetPasswordModelResponse) _then) = __$ResetPasswordModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? success,@JsonKey(name: 'reset_token') String? resetToken
});




}
/// @nodoc
class __$ResetPasswordModelResponseCopyWithImpl<$Res>
    implements _$ResetPasswordModelResponseCopyWith<$Res> {
  __$ResetPasswordModelResponseCopyWithImpl(this._self, this._then);

  final _ResetPasswordModelResponse _self;
  final $Res Function(_ResetPasswordModelResponse) _then;

/// Create a copy of ResetPasswordModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? success = freezed,Object? resetToken = freezed,}) {
  return _then(_ResetPasswordModelResponse(
success: freezed == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool?,resetToken: freezed == resetToken ? _self.resetToken : resetToken // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
