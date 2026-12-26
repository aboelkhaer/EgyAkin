// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_post_in_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EditPostInCommunityModelResponse {

 String? get message;
/// Create a copy of EditPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EditPostInCommunityModelResponseCopyWith<EditPostInCommunityModelResponse> get copyWith => _$EditPostInCommunityModelResponseCopyWithImpl<EditPostInCommunityModelResponse>(this as EditPostInCommunityModelResponse, _$identity);

  /// Serializes this EditPostInCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EditPostInCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EditPostInCommunityModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EditPostInCommunityModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as EditPostInCommunityModelResponse;
  return 'EditPostInCommunityModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $EditPostInCommunityModelResponseCopyWith<$Res>  {
  factory $EditPostInCommunityModelResponseCopyWith(EditPostInCommunityModelResponse value, $Res Function(EditPostInCommunityModelResponse) _then) = _$EditPostInCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$EditPostInCommunityModelResponseCopyWithImpl<$Res>
    implements $EditPostInCommunityModelResponseCopyWith<$Res> {
  _$EditPostInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final EditPostInCommunityModelResponse _self;
  final $Res Function(EditPostInCommunityModelResponse) _then;

/// Create a copy of EditPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(EditPostInCommunityModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EditPostInCommunityModelResponse].
extension EditPostInCommunityModelResponsePatterns on EditPostInCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EditPostInCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EditPostInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EditPostInCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _EditPostInCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EditPostInCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _EditPostInCommunityModelResponse() when $default != null:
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
case _EditPostInCommunityModelResponse() when $default != null:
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
case _EditPostInCommunityModelResponse():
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
case _EditPostInCommunityModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EditPostInCommunityModelResponse implements EditPostInCommunityModelResponse {
  const _EditPostInCommunityModelResponse({this.message});
  factory _EditPostInCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$EditPostInCommunityModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of EditPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EditPostInCommunityModelResponseCopyWith<_EditPostInCommunityModelResponse> get copyWith => __$EditPostInCommunityModelResponseCopyWithImpl<_EditPostInCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EditPostInCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EditPostInCommunityModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'EditPostInCommunityModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$EditPostInCommunityModelResponseCopyWith<$Res> implements $EditPostInCommunityModelResponseCopyWith<$Res> {
  factory _$EditPostInCommunityModelResponseCopyWith(_EditPostInCommunityModelResponse value, $Res Function(_EditPostInCommunityModelResponse) _then) = __$EditPostInCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$EditPostInCommunityModelResponseCopyWithImpl<$Res>
    implements _$EditPostInCommunityModelResponseCopyWith<$Res> {
  __$EditPostInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _EditPostInCommunityModelResponse _self;
  final $Res Function(_EditPostInCommunityModelResponse) _then;

/// Create a copy of EditPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_EditPostInCommunityModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
