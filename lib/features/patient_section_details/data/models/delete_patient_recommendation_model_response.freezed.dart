// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_patient_recommendation_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeletePatientRecommendationModelResponse {

 String? get message;
/// Create a copy of DeletePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeletePatientRecommendationModelResponseCopyWith<DeletePatientRecommendationModelResponse> get copyWith => _$DeletePatientRecommendationModelResponseCopyWithImpl<DeletePatientRecommendationModelResponse>(this as DeletePatientRecommendationModelResponse, _$identity);

  /// Serializes this DeletePatientRecommendationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeletePatientRecommendationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeletePatientRecommendationModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeletePatientRecommendationModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as DeletePatientRecommendationModelResponse;
  return 'DeletePatientRecommendationModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $DeletePatientRecommendationModelResponseCopyWith<$Res>  {
  factory $DeletePatientRecommendationModelResponseCopyWith(DeletePatientRecommendationModelResponse value, $Res Function(DeletePatientRecommendationModelResponse) _then) = _$DeletePatientRecommendationModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$DeletePatientRecommendationModelResponseCopyWithImpl<$Res>
    implements $DeletePatientRecommendationModelResponseCopyWith<$Res> {
  _$DeletePatientRecommendationModelResponseCopyWithImpl(this._self, this._then);

  final DeletePatientRecommendationModelResponse _self;
  final $Res Function(DeletePatientRecommendationModelResponse) _then;

/// Create a copy of DeletePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(DeletePatientRecommendationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeletePatientRecommendationModelResponse].
extension DeletePatientRecommendationModelResponsePatterns on DeletePatientRecommendationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeletePatientRecommendationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeletePatientRecommendationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeletePatientRecommendationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _DeletePatientRecommendationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeletePatientRecommendationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DeletePatientRecommendationModelResponse() when $default != null:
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
case _DeletePatientRecommendationModelResponse() when $default != null:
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
case _DeletePatientRecommendationModelResponse():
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
case _DeletePatientRecommendationModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeletePatientRecommendationModelResponse implements DeletePatientRecommendationModelResponse {
  const _DeletePatientRecommendationModelResponse({this.message});
  factory _DeletePatientRecommendationModelResponse.fromJson(Map<String, dynamic> json) => _$DeletePatientRecommendationModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of DeletePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeletePatientRecommendationModelResponseCopyWith<_DeletePatientRecommendationModelResponse> get copyWith => __$DeletePatientRecommendationModelResponseCopyWithImpl<_DeletePatientRecommendationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeletePatientRecommendationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeletePatientRecommendationModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'DeletePatientRecommendationModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$DeletePatientRecommendationModelResponseCopyWith<$Res> implements $DeletePatientRecommendationModelResponseCopyWith<$Res> {
  factory _$DeletePatientRecommendationModelResponseCopyWith(_DeletePatientRecommendationModelResponse value, $Res Function(_DeletePatientRecommendationModelResponse) _then) = __$DeletePatientRecommendationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$DeletePatientRecommendationModelResponseCopyWithImpl<$Res>
    implements _$DeletePatientRecommendationModelResponseCopyWith<$Res> {
  __$DeletePatientRecommendationModelResponseCopyWithImpl(this._self, this._then);

  final _DeletePatientRecommendationModelResponse _self;
  final $Res Function(_DeletePatientRecommendationModelResponse) _then;

/// Create a copy of DeletePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_DeletePatientRecommendationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
