// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_comment_on_post_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddCommentOnPostModelResponse {

 bool? get value; String? get message;
/// Create a copy of AddCommentOnPostModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddCommentOnPostModelResponseCopyWith<AddCommentOnPostModelResponse> get copyWith => _$AddCommentOnPostModelResponseCopyWithImpl<AddCommentOnPostModelResponse>(this as AddCommentOnPostModelResponse, _$identity);

  /// Serializes this AddCommentOnPostModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddCommentOnPostModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddCommentOnPostModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddCommentOnPostModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message);
}

@override
String toString() {
  final _this = this as AddCommentOnPostModelResponse;
  return 'AddCommentOnPostModelResponse(value: ${_this.value}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AddCommentOnPostModelResponseCopyWith<$Res>  {
  factory $AddCommentOnPostModelResponseCopyWith(AddCommentOnPostModelResponse value, $Res Function(AddCommentOnPostModelResponse) _then) = _$AddCommentOnPostModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message
});




}
/// @nodoc
class _$AddCommentOnPostModelResponseCopyWithImpl<$Res>
    implements $AddCommentOnPostModelResponseCopyWith<$Res> {
  _$AddCommentOnPostModelResponseCopyWithImpl(this._self, this._then);

  final AddCommentOnPostModelResponse _self;
  final $Res Function(AddCommentOnPostModelResponse) _then;

/// Create a copy of AddCommentOnPostModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,}) {
  return _then(AddCommentOnPostModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddCommentOnPostModelResponse].
extension AddCommentOnPostModelResponsePatterns on AddCommentOnPostModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddCommentOnPostModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddCommentOnPostModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddCommentOnPostModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AddCommentOnPostModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddCommentOnPostModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AddCommentOnPostModelResponse() when $default != null:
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
case _AddCommentOnPostModelResponse() when $default != null:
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
case _AddCommentOnPostModelResponse():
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
case _AddCommentOnPostModelResponse() when $default != null:
return $default(_that.value,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddCommentOnPostModelResponse implements AddCommentOnPostModelResponse {
  const _AddCommentOnPostModelResponse({this.value, this.message});
  factory _AddCommentOnPostModelResponse.fromJson(Map<String, dynamic> json) => _$AddCommentOnPostModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;

/// Create a copy of AddCommentOnPostModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddCommentOnPostModelResponseCopyWith<_AddCommentOnPostModelResponse> get copyWith => __$AddCommentOnPostModelResponseCopyWithImpl<_AddCommentOnPostModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddCommentOnPostModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddCommentOnPostModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message);
}

@override
String toString() {
    return 'AddCommentOnPostModelResponse(value: $value, message: $message)';
}


}

/// @nodoc
abstract mixin class _$AddCommentOnPostModelResponseCopyWith<$Res> implements $AddCommentOnPostModelResponseCopyWith<$Res> {
  factory _$AddCommentOnPostModelResponseCopyWith(_AddCommentOnPostModelResponse value, $Res Function(_AddCommentOnPostModelResponse) _then) = __$AddCommentOnPostModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message
});




}
/// @nodoc
class __$AddCommentOnPostModelResponseCopyWithImpl<$Res>
    implements _$AddCommentOnPostModelResponseCopyWith<$Res> {
  __$AddCommentOnPostModelResponseCopyWithImpl(this._self, this._then);

  final _AddCommentOnPostModelResponse _self;
  final $Res Function(_AddCommentOnPostModelResponse) _then;

/// Create a copy of AddCommentOnPostModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,}) {
  return _then(_AddCommentOnPostModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
