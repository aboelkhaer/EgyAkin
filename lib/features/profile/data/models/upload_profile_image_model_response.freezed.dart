// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upload_profile_image_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UploadProfileImageModelResponse {

 bool? get value; String? get message; String? get image;
/// Create a copy of UploadProfileImageModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadProfileImageModelResponseCopyWith<UploadProfileImageModelResponse> get copyWith => _$UploadProfileImageModelResponseCopyWithImpl<UploadProfileImageModelResponse>(this as UploadProfileImageModelResponse, _$identity);

  /// Serializes this UploadProfileImageModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UploadProfileImageModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadProfileImageModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.image, _this.image) || other.image == _this.image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UploadProfileImageModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,_this.image);
}

@override
String toString() {
  final _this = this as UploadProfileImageModelResponse;
  return 'UploadProfileImageModelResponse(value: ${_this.value}, message: ${_this.message}, image: ${_this.image})';
}


}

/// @nodoc
abstract mixin class $UploadProfileImageModelResponseCopyWith<$Res>  {
  factory $UploadProfileImageModelResponseCopyWith(UploadProfileImageModelResponse value, $Res Function(UploadProfileImageModelResponse) _then) = _$UploadProfileImageModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, String? image
});




}
/// @nodoc
class _$UploadProfileImageModelResponseCopyWithImpl<$Res>
    implements $UploadProfileImageModelResponseCopyWith<$Res> {
  _$UploadProfileImageModelResponseCopyWithImpl(this._self, this._then);

  final UploadProfileImageModelResponse _self;
  final $Res Function(UploadProfileImageModelResponse) _then;

/// Create a copy of UploadProfileImageModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? image = freezed,}) {
  return _then(UploadProfileImageModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadProfileImageModelResponse].
extension UploadProfileImageModelResponsePatterns on UploadProfileImageModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadProfileImageModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadProfileImageModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadProfileImageModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _UploadProfileImageModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadProfileImageModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UploadProfileImageModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  String? image)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadProfileImageModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.image);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  String? image)  $default,) {final _that = this;
switch (_that) {
case _UploadProfileImageModelResponse():
return $default(_that.value,_that.message,_that.image);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  String? image)?  $default,) {final _that = this;
switch (_that) {
case _UploadProfileImageModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.image);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UploadProfileImageModelResponse implements UploadProfileImageModelResponse {
  const _UploadProfileImageModelResponse({this.value, this.message, this.image});
  factory _UploadProfileImageModelResponse.fromJson(Map<String, dynamic> json) => _$UploadProfileImageModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
@override final  String? image;

/// Create a copy of UploadProfileImageModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadProfileImageModelResponseCopyWith<_UploadProfileImageModelResponse> get copyWith => __$UploadProfileImageModelResponseCopyWithImpl<_UploadProfileImageModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UploadProfileImageModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadProfileImageModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&(identical(other.image, image) || other.image == image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,image);
}

@override
String toString() {
    return 'UploadProfileImageModelResponse(value: $value, message: $message, image: $image)';
}


}

/// @nodoc
abstract mixin class _$UploadProfileImageModelResponseCopyWith<$Res> implements $UploadProfileImageModelResponseCopyWith<$Res> {
  factory _$UploadProfileImageModelResponseCopyWith(_UploadProfileImageModelResponse value, $Res Function(_UploadProfileImageModelResponse) _then) = __$UploadProfileImageModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, String? image
});




}
/// @nodoc
class __$UploadProfileImageModelResponseCopyWithImpl<$Res>
    implements _$UploadProfileImageModelResponseCopyWith<$Res> {
  __$UploadProfileImageModelResponseCopyWithImpl(this._self, this._then);

  final _UploadProfileImageModelResponse _self;
  final $Res Function(_UploadProfileImageModelResponse) _then;

/// Create a copy of UploadProfileImageModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? image = freezed,}) {
  return _then(_UploadProfileImageModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
