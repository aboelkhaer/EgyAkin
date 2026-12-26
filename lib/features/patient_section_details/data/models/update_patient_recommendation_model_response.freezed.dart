// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_patient_recommendation_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdatePatientRecommendationModelResponse {

 String? get message;
/// Create a copy of UpdatePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdatePatientRecommendationModelResponseCopyWith<UpdatePatientRecommendationModelResponse> get copyWith => _$UpdatePatientRecommendationModelResponseCopyWithImpl<UpdatePatientRecommendationModelResponse>(this as UpdatePatientRecommendationModelResponse, _$identity);

  /// Serializes this UpdatePatientRecommendationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdatePatientRecommendationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdatePatientRecommendationModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdatePatientRecommendationModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as UpdatePatientRecommendationModelResponse;
  return 'UpdatePatientRecommendationModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $UpdatePatientRecommendationModelResponseCopyWith<$Res>  {
  factory $UpdatePatientRecommendationModelResponseCopyWith(UpdatePatientRecommendationModelResponse value, $Res Function(UpdatePatientRecommendationModelResponse) _then) = _$UpdatePatientRecommendationModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$UpdatePatientRecommendationModelResponseCopyWithImpl<$Res>
    implements $UpdatePatientRecommendationModelResponseCopyWith<$Res> {
  _$UpdatePatientRecommendationModelResponseCopyWithImpl(this._self, this._then);

  final UpdatePatientRecommendationModelResponse _self;
  final $Res Function(UpdatePatientRecommendationModelResponse) _then;

/// Create a copy of UpdatePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(UpdatePatientRecommendationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdatePatientRecommendationModelResponse].
extension UpdatePatientRecommendationModelResponsePatterns on UpdatePatientRecommendationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdatePatientRecommendationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdatePatientRecommendationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdatePatientRecommendationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _UpdatePatientRecommendationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdatePatientRecommendationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UpdatePatientRecommendationModelResponse() when $default != null:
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
case _UpdatePatientRecommendationModelResponse() when $default != null:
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
case _UpdatePatientRecommendationModelResponse():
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
case _UpdatePatientRecommendationModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdatePatientRecommendationModelResponse implements UpdatePatientRecommendationModelResponse {
  const _UpdatePatientRecommendationModelResponse({this.message});
  factory _UpdatePatientRecommendationModelResponse.fromJson(Map<String, dynamic> json) => _$UpdatePatientRecommendationModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of UpdatePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdatePatientRecommendationModelResponseCopyWith<_UpdatePatientRecommendationModelResponse> get copyWith => __$UpdatePatientRecommendationModelResponseCopyWithImpl<_UpdatePatientRecommendationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdatePatientRecommendationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdatePatientRecommendationModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'UpdatePatientRecommendationModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$UpdatePatientRecommendationModelResponseCopyWith<$Res> implements $UpdatePatientRecommendationModelResponseCopyWith<$Res> {
  factory _$UpdatePatientRecommendationModelResponseCopyWith(_UpdatePatientRecommendationModelResponse value, $Res Function(_UpdatePatientRecommendationModelResponse) _then) = __$UpdatePatientRecommendationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$UpdatePatientRecommendationModelResponseCopyWithImpl<$Res>
    implements _$UpdatePatientRecommendationModelResponseCopyWith<$Res> {
  __$UpdatePatientRecommendationModelResponseCopyWithImpl(this._self, this._then);

  final _UpdatePatientRecommendationModelResponse _self;
  final $Res Function(_UpdatePatientRecommendationModelResponse) _then;

/// Create a copy of UpdatePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_UpdatePatientRecommendationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
