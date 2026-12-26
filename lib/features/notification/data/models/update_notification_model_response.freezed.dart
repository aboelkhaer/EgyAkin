// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_notification_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateNotificationModelResponse {

 bool? get value; String? get message;
/// Create a copy of UpdateNotificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateNotificationModelResponseCopyWith<UpdateNotificationModelResponse> get copyWith => _$UpdateNotificationModelResponseCopyWithImpl<UpdateNotificationModelResponse>(this as UpdateNotificationModelResponse, _$identity);

  /// Serializes this UpdateNotificationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateNotificationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateNotificationModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateNotificationModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message);
}

@override
String toString() {
  final _this = this as UpdateNotificationModelResponse;
  return 'UpdateNotificationModelResponse(value: ${_this.value}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $UpdateNotificationModelResponseCopyWith<$Res>  {
  factory $UpdateNotificationModelResponseCopyWith(UpdateNotificationModelResponse value, $Res Function(UpdateNotificationModelResponse) _then) = _$UpdateNotificationModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message
});




}
/// @nodoc
class _$UpdateNotificationModelResponseCopyWithImpl<$Res>
    implements $UpdateNotificationModelResponseCopyWith<$Res> {
  _$UpdateNotificationModelResponseCopyWithImpl(this._self, this._then);

  final UpdateNotificationModelResponse _self;
  final $Res Function(UpdateNotificationModelResponse) _then;

/// Create a copy of UpdateNotificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,}) {
  return _then(UpdateNotificationModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateNotificationModelResponse].
extension UpdateNotificationModelResponsePatterns on UpdateNotificationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateNotificationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateNotificationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateNotificationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpdateNotificationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateNotificationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateNotificationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateNotificationModelResponse() when $default != null:
return $default(_that.value,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message)  $default,) {final _that = this;
switch (_that) {
case _UpdateNotificationModelResponse():
return $default(_that.value,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _UpdateNotificationModelResponse() when $default != null:
return $default(_that.value,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateNotificationModelResponse implements UpdateNotificationModelResponse {
  const _UpdateNotificationModelResponse({this.value, this.message});
  factory _UpdateNotificationModelResponse.fromJson(Map<String, dynamic> json) => _$UpdateNotificationModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;

/// Create a copy of UpdateNotificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateNotificationModelResponseCopyWith<_UpdateNotificationModelResponse> get copyWith => __$UpdateNotificationModelResponseCopyWithImpl<_UpdateNotificationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateNotificationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateNotificationModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message);
}

@override
String toString() {
    return 'UpdateNotificationModelResponse(value: $value, message: $message)';
}


}

/// @nodoc
abstract mixin class _$UpdateNotificationModelResponseCopyWith<$Res> implements $UpdateNotificationModelResponseCopyWith<$Res> {
  factory _$UpdateNotificationModelResponseCopyWith(_UpdateNotificationModelResponse value, $Res Function(_UpdateNotificationModelResponse) _then) = __$UpdateNotificationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message
});




}
/// @nodoc
class __$UpdateNotificationModelResponseCopyWithImpl<$Res>
    implements _$UpdateNotificationModelResponseCopyWith<$Res> {
  __$UpdateNotificationModelResponseCopyWithImpl(this._self, this._then);

  final _UpdateNotificationModelResponse _self;
  final $Res Function(_UpdateNotificationModelResponse) _then;

/// Create a copy of UpdateNotificationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,}) {
  return _then(_UpdateNotificationModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
