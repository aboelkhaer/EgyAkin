// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_like_on_post_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddLikeOnPostModelResponse {

 String? get message;
/// Create a copy of AddLikeOnPostModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddLikeOnPostModelResponseCopyWith<AddLikeOnPostModelResponse> get copyWith => _$AddLikeOnPostModelResponseCopyWithImpl<AddLikeOnPostModelResponse>(this as AddLikeOnPostModelResponse, _$identity);

  /// Serializes this AddLikeOnPostModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddLikeOnPostModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddLikeOnPostModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddLikeOnPostModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as AddLikeOnPostModelResponse;
  return 'AddLikeOnPostModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AddLikeOnPostModelResponseCopyWith<$Res>  {
  factory $AddLikeOnPostModelResponseCopyWith(AddLikeOnPostModelResponse value, $Res Function(AddLikeOnPostModelResponse) _then) = _$AddLikeOnPostModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$AddLikeOnPostModelResponseCopyWithImpl<$Res>
    implements $AddLikeOnPostModelResponseCopyWith<$Res> {
  _$AddLikeOnPostModelResponseCopyWithImpl(this._self, this._then);

  final AddLikeOnPostModelResponse _self;
  final $Res Function(AddLikeOnPostModelResponse) _then;

/// Create a copy of AddLikeOnPostModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(AddLikeOnPostModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddLikeOnPostModelResponse].
extension AddLikeOnPostModelResponsePatterns on AddLikeOnPostModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddLikeOnPostModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddLikeOnPostModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddLikeOnPostModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AddLikeOnPostModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddLikeOnPostModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AddLikeOnPostModelResponse() when $default != null:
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
case _AddLikeOnPostModelResponse() when $default != null:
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
case _AddLikeOnPostModelResponse():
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
case _AddLikeOnPostModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddLikeOnPostModelResponse implements AddLikeOnPostModelResponse {
  const _AddLikeOnPostModelResponse({this.message});
  factory _AddLikeOnPostModelResponse.fromJson(Map<String, dynamic> json) => _$AddLikeOnPostModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of AddLikeOnPostModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddLikeOnPostModelResponseCopyWith<_AddLikeOnPostModelResponse> get copyWith => __$AddLikeOnPostModelResponseCopyWithImpl<_AddLikeOnPostModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddLikeOnPostModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddLikeOnPostModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'AddLikeOnPostModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$AddLikeOnPostModelResponseCopyWith<$Res> implements $AddLikeOnPostModelResponseCopyWith<$Res> {
  factory _$AddLikeOnPostModelResponseCopyWith(_AddLikeOnPostModelResponse value, $Res Function(_AddLikeOnPostModelResponse) _then) = __$AddLikeOnPostModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$AddLikeOnPostModelResponseCopyWithImpl<$Res>
    implements _$AddLikeOnPostModelResponseCopyWith<$Res> {
  __$AddLikeOnPostModelResponseCopyWithImpl(this._self, this._then);

  final _AddLikeOnPostModelResponse _self;
  final $Res Function(_AddLikeOnPostModelResponse) _then;

/// Create a copy of AddLikeOnPostModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_AddLikeOnPostModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
