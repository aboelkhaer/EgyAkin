// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'verify_user_email_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VerifyUserEmailModelResponse {

 String? get message;
/// Create a copy of VerifyUserEmailModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerifyUserEmailModelResponseCopyWith<VerifyUserEmailModelResponse> get copyWith => _$VerifyUserEmailModelResponseCopyWithImpl<VerifyUserEmailModelResponse>(this as VerifyUserEmailModelResponse, _$identity);

  /// Serializes this VerifyUserEmailModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VerifyUserEmailModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyUserEmailModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VerifyUserEmailModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as VerifyUserEmailModelResponse;
  return 'VerifyUserEmailModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $VerifyUserEmailModelResponseCopyWith<$Res>  {
  factory $VerifyUserEmailModelResponseCopyWith(VerifyUserEmailModelResponse value, $Res Function(VerifyUserEmailModelResponse) _then) = _$VerifyUserEmailModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$VerifyUserEmailModelResponseCopyWithImpl<$Res>
    implements $VerifyUserEmailModelResponseCopyWith<$Res> {
  _$VerifyUserEmailModelResponseCopyWithImpl(this._self, this._then);

  final VerifyUserEmailModelResponse _self;
  final $Res Function(VerifyUserEmailModelResponse) _then;

/// Create a copy of VerifyUserEmailModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(VerifyUserEmailModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [VerifyUserEmailModelResponse].
extension VerifyUserEmailModelResponsePatterns on VerifyUserEmailModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerifyUserEmailModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerifyUserEmailModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerifyUserEmailModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _VerifyUserEmailModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerifyUserEmailModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _VerifyUserEmailModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerifyUserEmailModelResponse() when $default != null:
return $default(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message)  $default,) {final _that = this;
switch (_that) {
case _VerifyUserEmailModelResponse():
return $default(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message)?  $default,) {final _that = this;
switch (_that) {
case _VerifyUserEmailModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VerifyUserEmailModelResponse implements VerifyUserEmailModelResponse {
  const _VerifyUserEmailModelResponse({this.message});
  factory _VerifyUserEmailModelResponse.fromJson(Map<String, dynamic> json) => _$VerifyUserEmailModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of VerifyUserEmailModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerifyUserEmailModelResponseCopyWith<_VerifyUserEmailModelResponse> get copyWith => __$VerifyUserEmailModelResponseCopyWithImpl<_VerifyUserEmailModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerifyUserEmailModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerifyUserEmailModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'VerifyUserEmailModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$VerifyUserEmailModelResponseCopyWith<$Res> implements $VerifyUserEmailModelResponseCopyWith<$Res> {
  factory _$VerifyUserEmailModelResponseCopyWith(_VerifyUserEmailModelResponse value, $Res Function(_VerifyUserEmailModelResponse) _then) = __$VerifyUserEmailModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$VerifyUserEmailModelResponseCopyWithImpl<$Res>
    implements _$VerifyUserEmailModelResponseCopyWith<$Res> {
  __$VerifyUserEmailModelResponseCopyWithImpl(this._self, this._then);

  final _VerifyUserEmailModelResponse _self;
  final $Res Function(_VerifyUserEmailModelResponse) _then;

/// Create a copy of VerifyUserEmailModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_VerifyUserEmailModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
