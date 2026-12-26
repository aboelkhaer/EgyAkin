// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_post_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeletePostModelResponse {

 String? get message;
/// Create a copy of DeletePostModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeletePostModelResponseCopyWith<DeletePostModelResponse> get copyWith => _$DeletePostModelResponseCopyWithImpl<DeletePostModelResponse>(this as DeletePostModelResponse, _$identity);

  /// Serializes this DeletePostModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeletePostModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeletePostModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeletePostModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as DeletePostModelResponse;
  return 'DeletePostModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $DeletePostModelResponseCopyWith<$Res>  {
  factory $DeletePostModelResponseCopyWith(DeletePostModelResponse value, $Res Function(DeletePostModelResponse) _then) = _$DeletePostModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$DeletePostModelResponseCopyWithImpl<$Res>
    implements $DeletePostModelResponseCopyWith<$Res> {
  _$DeletePostModelResponseCopyWithImpl(this._self, this._then);

  final DeletePostModelResponse _self;
  final $Res Function(DeletePostModelResponse) _then;

/// Create a copy of DeletePostModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(DeletePostModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeletePostModelResponse].
extension DeletePostModelResponsePatterns on DeletePostModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeletePostModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeletePostModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeletePostModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _DeletePostModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeletePostModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DeletePostModelResponse() when $default != null:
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
case _DeletePostModelResponse() when $default != null:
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
case _DeletePostModelResponse():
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
case _DeletePostModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeletePostModelResponse implements DeletePostModelResponse {
  const _DeletePostModelResponse({this.message});
  factory _DeletePostModelResponse.fromJson(Map<String, dynamic> json) => _$DeletePostModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of DeletePostModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeletePostModelResponseCopyWith<_DeletePostModelResponse> get copyWith => __$DeletePostModelResponseCopyWithImpl<_DeletePostModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeletePostModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeletePostModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'DeletePostModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$DeletePostModelResponseCopyWith<$Res> implements $DeletePostModelResponseCopyWith<$Res> {
  factory _$DeletePostModelResponseCopyWith(_DeletePostModelResponse value, $Res Function(_DeletePostModelResponse) _then) = __$DeletePostModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$DeletePostModelResponseCopyWithImpl<$Res>
    implements _$DeletePostModelResponseCopyWith<$Res> {
  __$DeletePostModelResponseCopyWithImpl(this._self, this._then);

  final _DeletePostModelResponse _self;
  final $Res Function(_DeletePostModelResponse) _then;

/// Create a copy of DeletePostModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_DeletePostModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
