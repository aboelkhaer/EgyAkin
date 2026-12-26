// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'make_unmark_patient_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MakeUnMarkPatientModelResponse {

 String? get message;
/// Create a copy of MakeUnMarkPatientModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MakeUnMarkPatientModelResponseCopyWith<MakeUnMarkPatientModelResponse> get copyWith => _$MakeUnMarkPatientModelResponseCopyWithImpl<MakeUnMarkPatientModelResponse>(this as MakeUnMarkPatientModelResponse, _$identity);

  /// Serializes this MakeUnMarkPatientModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MakeUnMarkPatientModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MakeUnMarkPatientModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MakeUnMarkPatientModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as MakeUnMarkPatientModelResponse;
  return 'MakeUnMarkPatientModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $MakeUnMarkPatientModelResponseCopyWith<$Res>  {
  factory $MakeUnMarkPatientModelResponseCopyWith(MakeUnMarkPatientModelResponse value, $Res Function(MakeUnMarkPatientModelResponse) _then) = _$MakeUnMarkPatientModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$MakeUnMarkPatientModelResponseCopyWithImpl<$Res>
    implements $MakeUnMarkPatientModelResponseCopyWith<$Res> {
  _$MakeUnMarkPatientModelResponseCopyWithImpl(this._self, this._then);

  final MakeUnMarkPatientModelResponse _self;
  final $Res Function(MakeUnMarkPatientModelResponse) _then;

/// Create a copy of MakeUnMarkPatientModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(MakeUnMarkPatientModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MakeUnMarkPatientModelResponse].
extension MakeUnMarkPatientModelResponsePatterns on MakeUnMarkPatientModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MakeUnMarkPatientModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MakeUnMarkPatientModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MakeUnMarkPatientModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _MakeUnMarkPatientModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MakeUnMarkPatientModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MakeUnMarkPatientModelResponse() when $default != null:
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
case _MakeUnMarkPatientModelResponse() when $default != null:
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
case _MakeUnMarkPatientModelResponse():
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
case _MakeUnMarkPatientModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MakeUnMarkPatientModelResponse implements MakeUnMarkPatientModelResponse {
  const _MakeUnMarkPatientModelResponse({this.message});
  factory _MakeUnMarkPatientModelResponse.fromJson(Map<String, dynamic> json) => _$MakeUnMarkPatientModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of MakeUnMarkPatientModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MakeUnMarkPatientModelResponseCopyWith<_MakeUnMarkPatientModelResponse> get copyWith => __$MakeUnMarkPatientModelResponseCopyWithImpl<_MakeUnMarkPatientModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MakeUnMarkPatientModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MakeUnMarkPatientModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'MakeUnMarkPatientModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$MakeUnMarkPatientModelResponseCopyWith<$Res> implements $MakeUnMarkPatientModelResponseCopyWith<$Res> {
  factory _$MakeUnMarkPatientModelResponseCopyWith(_MakeUnMarkPatientModelResponse value, $Res Function(_MakeUnMarkPatientModelResponse) _then) = __$MakeUnMarkPatientModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$MakeUnMarkPatientModelResponseCopyWithImpl<$Res>
    implements _$MakeUnMarkPatientModelResponseCopyWith<$Res> {
  __$MakeUnMarkPatientModelResponseCopyWithImpl(this._self, this._then);

  final _MakeUnMarkPatientModelResponse _self;
  final $Res Function(_MakeUnMarkPatientModelResponse) _then;

/// Create a copy of MakeUnMarkPatientModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_MakeUnMarkPatientModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
