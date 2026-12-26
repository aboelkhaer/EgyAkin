// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_doctors_for_consultation_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddDoctorsForConsultationModelResponse {

 String? get message;
/// Create a copy of AddDoctorsForConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddDoctorsForConsultationModelResponseCopyWith<AddDoctorsForConsultationModelResponse> get copyWith => _$AddDoctorsForConsultationModelResponseCopyWithImpl<AddDoctorsForConsultationModelResponse>(this as AddDoctorsForConsultationModelResponse, _$identity);

  /// Serializes this AddDoctorsForConsultationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddDoctorsForConsultationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddDoctorsForConsultationModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddDoctorsForConsultationModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as AddDoctorsForConsultationModelResponse;
  return 'AddDoctorsForConsultationModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AddDoctorsForConsultationModelResponseCopyWith<$Res>  {
  factory $AddDoctorsForConsultationModelResponseCopyWith(AddDoctorsForConsultationModelResponse value, $Res Function(AddDoctorsForConsultationModelResponse) _then) = _$AddDoctorsForConsultationModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$AddDoctorsForConsultationModelResponseCopyWithImpl<$Res>
    implements $AddDoctorsForConsultationModelResponseCopyWith<$Res> {
  _$AddDoctorsForConsultationModelResponseCopyWithImpl(this._self, this._then);

  final AddDoctorsForConsultationModelResponse _self;
  final $Res Function(AddDoctorsForConsultationModelResponse) _then;

/// Create a copy of AddDoctorsForConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(AddDoctorsForConsultationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddDoctorsForConsultationModelResponse].
extension AddDoctorsForConsultationModelResponsePatterns on AddDoctorsForConsultationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddDoctorsForConsultationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddDoctorsForConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddDoctorsForConsultationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AddDoctorsForConsultationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddDoctorsForConsultationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AddDoctorsForConsultationModelResponse() when $default != null:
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
case _AddDoctorsForConsultationModelResponse() when $default != null:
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
case _AddDoctorsForConsultationModelResponse():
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
case _AddDoctorsForConsultationModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddDoctorsForConsultationModelResponse implements AddDoctorsForConsultationModelResponse {
  const _AddDoctorsForConsultationModelResponse({this.message});
  factory _AddDoctorsForConsultationModelResponse.fromJson(Map<String, dynamic> json) => _$AddDoctorsForConsultationModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of AddDoctorsForConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddDoctorsForConsultationModelResponseCopyWith<_AddDoctorsForConsultationModelResponse> get copyWith => __$AddDoctorsForConsultationModelResponseCopyWithImpl<_AddDoctorsForConsultationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddDoctorsForConsultationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddDoctorsForConsultationModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'AddDoctorsForConsultationModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$AddDoctorsForConsultationModelResponseCopyWith<$Res> implements $AddDoctorsForConsultationModelResponseCopyWith<$Res> {
  factory _$AddDoctorsForConsultationModelResponseCopyWith(_AddDoctorsForConsultationModelResponse value, $Res Function(_AddDoctorsForConsultationModelResponse) _then) = __$AddDoctorsForConsultationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$AddDoctorsForConsultationModelResponseCopyWithImpl<$Res>
    implements _$AddDoctorsForConsultationModelResponseCopyWith<$Res> {
  __$AddDoctorsForConsultationModelResponseCopyWithImpl(this._self, this._then);

  final _AddDoctorsForConsultationModelResponse _self;
  final $Res Function(_AddDoctorsForConsultationModelResponse) _then;

/// Create a copy of AddDoctorsForConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_AddDoctorsForConsultationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
