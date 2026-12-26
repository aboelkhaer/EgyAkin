// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_group_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinGroupModelResponse {

 String? get message;
/// Create a copy of JoinGroupModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinGroupModelResponseCopyWith<JoinGroupModelResponse> get copyWith => _$JoinGroupModelResponseCopyWithImpl<JoinGroupModelResponse>(this as JoinGroupModelResponse, _$identity);

  /// Serializes this JoinGroupModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JoinGroupModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinGroupModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JoinGroupModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as JoinGroupModelResponse;
  return 'JoinGroupModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $JoinGroupModelResponseCopyWith<$Res>  {
  factory $JoinGroupModelResponseCopyWith(JoinGroupModelResponse value, $Res Function(JoinGroupModelResponse) _then) = _$JoinGroupModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$JoinGroupModelResponseCopyWithImpl<$Res>
    implements $JoinGroupModelResponseCopyWith<$Res> {
  _$JoinGroupModelResponseCopyWithImpl(this._self, this._then);

  final JoinGroupModelResponse _self;
  final $Res Function(JoinGroupModelResponse) _then;

/// Create a copy of JoinGroupModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(JoinGroupModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [JoinGroupModelResponse].
extension JoinGroupModelResponsePatterns on JoinGroupModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinGroupModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinGroupModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinGroupModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _JoinGroupModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinGroupModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _JoinGroupModelResponse() when $default != null:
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
case _JoinGroupModelResponse() when $default != null:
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
case _JoinGroupModelResponse():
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
case _JoinGroupModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JoinGroupModelResponse implements JoinGroupModelResponse {
  const _JoinGroupModelResponse({this.message});
  factory _JoinGroupModelResponse.fromJson(Map<String, dynamic> json) => _$JoinGroupModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of JoinGroupModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinGroupModelResponseCopyWith<_JoinGroupModelResponse> get copyWith => __$JoinGroupModelResponseCopyWithImpl<_JoinGroupModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JoinGroupModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinGroupModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'JoinGroupModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$JoinGroupModelResponseCopyWith<$Res> implements $JoinGroupModelResponseCopyWith<$Res> {
  factory _$JoinGroupModelResponseCopyWith(_JoinGroupModelResponse value, $Res Function(_JoinGroupModelResponse) _then) = __$JoinGroupModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$JoinGroupModelResponseCopyWithImpl<$Res>
    implements _$JoinGroupModelResponseCopyWith<$Res> {
  __$JoinGroupModelResponseCopyWithImpl(this._self, this._then);

  final _JoinGroupModelResponse _self;
  final $Res Function(_JoinGroupModelResponse) _then;

/// Create a copy of JoinGroupModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_JoinGroupModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
