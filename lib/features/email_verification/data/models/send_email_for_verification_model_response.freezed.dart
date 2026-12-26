// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_email_for_verification_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SendEmailForVerificationModelResponse {

 bool? get success;
/// Create a copy of SendEmailForVerificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SendEmailForVerificationModelResponseCopyWith<SendEmailForVerificationModelResponse> get copyWith => _$SendEmailForVerificationModelResponseCopyWithImpl<SendEmailForVerificationModelResponse>(this as SendEmailForVerificationModelResponse, _$identity);

  /// Serializes this SendEmailForVerificationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SendEmailForVerificationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SendEmailForVerificationModelResponse&&(identical(other.success, _this.success) || other.success == _this.success));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SendEmailForVerificationModelResponse;
  return Object.hash(runtimeType,_this.success);
}

@override
String toString() {
  final _this = this as SendEmailForVerificationModelResponse;
  return 'SendEmailForVerificationModelResponse(success: ${_this.success})';
}


}

/// @nodoc
abstract mixin class $SendEmailForVerificationModelResponseCopyWith<$Res>  {
  factory $SendEmailForVerificationModelResponseCopyWith(SendEmailForVerificationModelResponse value, $Res Function(SendEmailForVerificationModelResponse) _then) = _$SendEmailForVerificationModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? success
});




}
/// @nodoc
class _$SendEmailForVerificationModelResponseCopyWithImpl<$Res>
    implements $SendEmailForVerificationModelResponseCopyWith<$Res> {
  _$SendEmailForVerificationModelResponseCopyWithImpl(this._self, this._then);

  final SendEmailForVerificationModelResponse _self;
  final $Res Function(SendEmailForVerificationModelResponse) _then;

/// Create a copy of SendEmailForVerificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? success = freezed,}) {
  return _then(SendEmailForVerificationModelResponse(
success: freezed == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [SendEmailForVerificationModelResponse].
extension SendEmailForVerificationModelResponsePatterns on SendEmailForVerificationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SendEmailForVerificationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SendEmailForVerificationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SendEmailForVerificationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SendEmailForVerificationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SendEmailForVerificationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SendEmailForVerificationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? success)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SendEmailForVerificationModelResponse() when $default != null:
return $default(_that.success);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? success)  $default,) {final _that = this;
switch (_that) {
case _SendEmailForVerificationModelResponse():
return $default(_that.success);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? success)?  $default,) {final _that = this;
switch (_that) {
case _SendEmailForVerificationModelResponse() when $default != null:
return $default(_that.success);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SendEmailForVerificationModelResponse implements SendEmailForVerificationModelResponse {
  const _SendEmailForVerificationModelResponse({this.success});
  factory _SendEmailForVerificationModelResponse.fromJson(Map<String, dynamic> json) => _$SendEmailForVerificationModelResponseFromJson(json);

@override final  bool? success;

/// Create a copy of SendEmailForVerificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SendEmailForVerificationModelResponseCopyWith<_SendEmailForVerificationModelResponse> get copyWith => __$SendEmailForVerificationModelResponseCopyWithImpl<_SendEmailForVerificationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SendEmailForVerificationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SendEmailForVerificationModelResponse&&(identical(other.success, success) || other.success == success));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,success);
}

@override
String toString() {
    return 'SendEmailForVerificationModelResponse(success: $success)';
}


}

/// @nodoc
abstract mixin class _$SendEmailForVerificationModelResponseCopyWith<$Res> implements $SendEmailForVerificationModelResponseCopyWith<$Res> {
  factory _$SendEmailForVerificationModelResponseCopyWith(_SendEmailForVerificationModelResponse value, $Res Function(_SendEmailForVerificationModelResponse) _then) = __$SendEmailForVerificationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? success
});




}
/// @nodoc
class __$SendEmailForVerificationModelResponseCopyWithImpl<$Res>
    implements _$SendEmailForVerificationModelResponseCopyWith<$Res> {
  __$SendEmailForVerificationModelResponseCopyWithImpl(this._self, this._then);

  final _SendEmailForVerificationModelResponse _self;
  final $Res Function(_SendEmailForVerificationModelResponse) _then;

/// Create a copy of SendEmailForVerificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? success = freezed,}) {
  return _then(_SendEmailForVerificationModelResponse(
success: freezed == success ? _self.success : success // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
