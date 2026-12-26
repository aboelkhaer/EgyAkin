// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_new_medicine_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateNewMedicineModelResponse {

 String? get message;
/// Create a copy of CreateNewMedicineModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateNewMedicineModelResponseCopyWith<CreateNewMedicineModelResponse> get copyWith => _$CreateNewMedicineModelResponseCopyWithImpl<CreateNewMedicineModelResponse>(this as CreateNewMedicineModelResponse, _$identity);

  /// Serializes this CreateNewMedicineModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateNewMedicineModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateNewMedicineModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateNewMedicineModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as CreateNewMedicineModelResponse;
  return 'CreateNewMedicineModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $CreateNewMedicineModelResponseCopyWith<$Res>  {
  factory $CreateNewMedicineModelResponseCopyWith(CreateNewMedicineModelResponse value, $Res Function(CreateNewMedicineModelResponse) _then) = _$CreateNewMedicineModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$CreateNewMedicineModelResponseCopyWithImpl<$Res>
    implements $CreateNewMedicineModelResponseCopyWith<$Res> {
  _$CreateNewMedicineModelResponseCopyWithImpl(this._self, this._then);

  final CreateNewMedicineModelResponse _self;
  final $Res Function(CreateNewMedicineModelResponse) _then;

/// Create a copy of CreateNewMedicineModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(CreateNewMedicineModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateNewMedicineModelResponse].
extension CreateNewMedicineModelResponsePatterns on CreateNewMedicineModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateNewMedicineModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateNewMedicineModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateNewMedicineModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _CreateNewMedicineModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateNewMedicineModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CreateNewMedicineModelResponse() when $default != null:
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
case _CreateNewMedicineModelResponse() when $default != null:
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
case _CreateNewMedicineModelResponse():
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
case _CreateNewMedicineModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateNewMedicineModelResponse implements CreateNewMedicineModelResponse {
  const _CreateNewMedicineModelResponse({this.message});
  factory _CreateNewMedicineModelResponse.fromJson(Map<String, dynamic> json) => _$CreateNewMedicineModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of CreateNewMedicineModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateNewMedicineModelResponseCopyWith<_CreateNewMedicineModelResponse> get copyWith => __$CreateNewMedicineModelResponseCopyWithImpl<_CreateNewMedicineModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateNewMedicineModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateNewMedicineModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'CreateNewMedicineModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$CreateNewMedicineModelResponseCopyWith<$Res> implements $CreateNewMedicineModelResponseCopyWith<$Res> {
  factory _$CreateNewMedicineModelResponseCopyWith(_CreateNewMedicineModelResponse value, $Res Function(_CreateNewMedicineModelResponse) _then) = __$CreateNewMedicineModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$CreateNewMedicineModelResponseCopyWithImpl<$Res>
    implements _$CreateNewMedicineModelResponseCopyWith<$Res> {
  __$CreateNewMedicineModelResponseCopyWithImpl(this._self, this._then);

  final _CreateNewMedicineModelResponse _self;
  final $Res Function(_CreateNewMedicineModelResponse) _then;

/// Create a copy of CreateNewMedicineModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_CreateNewMedicineModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
