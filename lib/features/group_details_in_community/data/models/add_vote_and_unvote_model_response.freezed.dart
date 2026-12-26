// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_vote_and_unvote_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddVoteAndUnvoteModelResponse {

 String? get message;
/// Create a copy of AddVoteAndUnvoteModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddVoteAndUnvoteModelResponseCopyWith<AddVoteAndUnvoteModelResponse> get copyWith => _$AddVoteAndUnvoteModelResponseCopyWithImpl<AddVoteAndUnvoteModelResponse>(this as AddVoteAndUnvoteModelResponse, _$identity);

  /// Serializes this AddVoteAndUnvoteModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddVoteAndUnvoteModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddVoteAndUnvoteModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddVoteAndUnvoteModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as AddVoteAndUnvoteModelResponse;
  return 'AddVoteAndUnvoteModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AddVoteAndUnvoteModelResponseCopyWith<$Res>  {
  factory $AddVoteAndUnvoteModelResponseCopyWith(AddVoteAndUnvoteModelResponse value, $Res Function(AddVoteAndUnvoteModelResponse) _then) = _$AddVoteAndUnvoteModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$AddVoteAndUnvoteModelResponseCopyWithImpl<$Res>
    implements $AddVoteAndUnvoteModelResponseCopyWith<$Res> {
  _$AddVoteAndUnvoteModelResponseCopyWithImpl(this._self, this._then);

  final AddVoteAndUnvoteModelResponse _self;
  final $Res Function(AddVoteAndUnvoteModelResponse) _then;

/// Create a copy of AddVoteAndUnvoteModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(AddVoteAndUnvoteModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddVoteAndUnvoteModelResponse].
extension AddVoteAndUnvoteModelResponsePatterns on AddVoteAndUnvoteModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddVoteAndUnvoteModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddVoteAndUnvoteModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddVoteAndUnvoteModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AddVoteAndUnvoteModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddVoteAndUnvoteModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AddVoteAndUnvoteModelResponse() when $default != null:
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
case _AddVoteAndUnvoteModelResponse() when $default != null:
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
case _AddVoteAndUnvoteModelResponse():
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
case _AddVoteAndUnvoteModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddVoteAndUnvoteModelResponse implements AddVoteAndUnvoteModelResponse {
  const _AddVoteAndUnvoteModelResponse({this.message});
  factory _AddVoteAndUnvoteModelResponse.fromJson(Map<String, dynamic> json) => _$AddVoteAndUnvoteModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of AddVoteAndUnvoteModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddVoteAndUnvoteModelResponseCopyWith<_AddVoteAndUnvoteModelResponse> get copyWith => __$AddVoteAndUnvoteModelResponseCopyWithImpl<_AddVoteAndUnvoteModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddVoteAndUnvoteModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddVoteAndUnvoteModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'AddVoteAndUnvoteModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$AddVoteAndUnvoteModelResponseCopyWith<$Res> implements $AddVoteAndUnvoteModelResponseCopyWith<$Res> {
  factory _$AddVoteAndUnvoteModelResponseCopyWith(_AddVoteAndUnvoteModelResponse value, $Res Function(_AddVoteAndUnvoteModelResponse) _then) = __$AddVoteAndUnvoteModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$AddVoteAndUnvoteModelResponseCopyWithImpl<$Res>
    implements _$AddVoteAndUnvoteModelResponseCopyWith<$Res> {
  __$AddVoteAndUnvoteModelResponseCopyWithImpl(this._self, this._then);

  final _AddVoteAndUnvoteModelResponse _self;
  final $Res Function(_AddVoteAndUnvoteModelResponse) _then;

/// Create a copy of AddVoteAndUnvoteModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_AddVoteAndUnvoteModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
