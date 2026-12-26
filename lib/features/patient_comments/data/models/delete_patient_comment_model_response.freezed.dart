// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_patient_comment_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DeletePatientCommentsModelResponse {

 String? get message;
/// Create a copy of DeletePatientCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeletePatientCommentsModelResponseCopyWith<DeletePatientCommentsModelResponse> get copyWith => _$DeletePatientCommentsModelResponseCopyWithImpl<DeletePatientCommentsModelResponse>(this as DeletePatientCommentsModelResponse, _$identity);

  /// Serializes this DeletePatientCommentsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DeletePatientCommentsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeletePatientCommentsModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DeletePatientCommentsModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as DeletePatientCommentsModelResponse;
  return 'DeletePatientCommentsModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $DeletePatientCommentsModelResponseCopyWith<$Res>  {
  factory $DeletePatientCommentsModelResponseCopyWith(DeletePatientCommentsModelResponse value, $Res Function(DeletePatientCommentsModelResponse) _then) = _$DeletePatientCommentsModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$DeletePatientCommentsModelResponseCopyWithImpl<$Res>
    implements $DeletePatientCommentsModelResponseCopyWith<$Res> {
  _$DeletePatientCommentsModelResponseCopyWithImpl(this._self, this._then);

  final DeletePatientCommentsModelResponse _self;
  final $Res Function(DeletePatientCommentsModelResponse) _then;

/// Create a copy of DeletePatientCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(DeletePatientCommentsModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeletePatientCommentsModelResponse].
extension DeletePatientCommentsModelResponsePatterns on DeletePatientCommentsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeletePatientCommentsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeletePatientCommentsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeletePatientCommentsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _DeletePatientCommentsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeletePatientCommentsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DeletePatientCommentsModelResponse() when $default != null:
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
case _DeletePatientCommentsModelResponse() when $default != null:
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
case _DeletePatientCommentsModelResponse():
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
case _DeletePatientCommentsModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DeletePatientCommentsModelResponse implements DeletePatientCommentsModelResponse {
  const _DeletePatientCommentsModelResponse({this.message});
  factory _DeletePatientCommentsModelResponse.fromJson(Map<String, dynamic> json) => _$DeletePatientCommentsModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of DeletePatientCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeletePatientCommentsModelResponseCopyWith<_DeletePatientCommentsModelResponse> get copyWith => __$DeletePatientCommentsModelResponseCopyWithImpl<_DeletePatientCommentsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DeletePatientCommentsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeletePatientCommentsModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'DeletePatientCommentsModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$DeletePatientCommentsModelResponseCopyWith<$Res> implements $DeletePatientCommentsModelResponseCopyWith<$Res> {
  factory _$DeletePatientCommentsModelResponseCopyWith(_DeletePatientCommentsModelResponse value, $Res Function(_DeletePatientCommentsModelResponse) _then) = __$DeletePatientCommentsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$DeletePatientCommentsModelResponseCopyWithImpl<$Res>
    implements _$DeletePatientCommentsModelResponseCopyWith<$Res> {
  __$DeletePatientCommentsModelResponseCopyWithImpl(this._self, this._then);

  final _DeletePatientCommentsModelResponse _self;
  final $Res Function(_DeletePatientCommentsModelResponse) _then;

/// Create a copy of DeletePatientCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_DeletePatientCommentsModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
