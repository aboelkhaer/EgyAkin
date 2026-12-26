// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sumbit_outcome_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SubmitOutcomeModelResponse {

 bool? get value; String? get message;
/// Create a copy of SubmitOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubmitOutcomeModelResponseCopyWith<SubmitOutcomeModelResponse> get copyWith => _$SubmitOutcomeModelResponseCopyWithImpl<SubmitOutcomeModelResponse>(this as SubmitOutcomeModelResponse, _$identity);

  /// Serializes this SubmitOutcomeModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SubmitOutcomeModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubmitOutcomeModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SubmitOutcomeModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message);
}

@override
String toString() {
  final _this = this as SubmitOutcomeModelResponse;
  return 'SubmitOutcomeModelResponse(value: ${_this.value}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $SubmitOutcomeModelResponseCopyWith<$Res>  {
  factory $SubmitOutcomeModelResponseCopyWith(SubmitOutcomeModelResponse value, $Res Function(SubmitOutcomeModelResponse) _then) = _$SubmitOutcomeModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message
});




}
/// @nodoc
class _$SubmitOutcomeModelResponseCopyWithImpl<$Res>
    implements $SubmitOutcomeModelResponseCopyWith<$Res> {
  _$SubmitOutcomeModelResponseCopyWithImpl(this._self, this._then);

  final SubmitOutcomeModelResponse _self;
  final $Res Function(SubmitOutcomeModelResponse) _then;

/// Create a copy of SubmitOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,}) {
  return _then(SubmitOutcomeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SubmitOutcomeModelResponse].
extension SubmitOutcomeModelResponsePatterns on SubmitOutcomeModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubmitOutcomeModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubmitOutcomeModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubmitOutcomeModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SubmitOutcomeModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubmitOutcomeModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SubmitOutcomeModelResponse() when $default != null:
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
case _SubmitOutcomeModelResponse() when $default != null:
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
case _SubmitOutcomeModelResponse():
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
case _SubmitOutcomeModelResponse() when $default != null:
return $default(_that.value,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SubmitOutcomeModelResponse implements SubmitOutcomeModelResponse {
  const _SubmitOutcomeModelResponse({this.value, this.message});
  factory _SubmitOutcomeModelResponse.fromJson(Map<String, dynamic> json) => _$SubmitOutcomeModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;

/// Create a copy of SubmitOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubmitOutcomeModelResponseCopyWith<_SubmitOutcomeModelResponse> get copyWith => __$SubmitOutcomeModelResponseCopyWithImpl<_SubmitOutcomeModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SubmitOutcomeModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubmitOutcomeModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message);
}

@override
String toString() {
    return 'SubmitOutcomeModelResponse(value: $value, message: $message)';
}


}

/// @nodoc
abstract mixin class _$SubmitOutcomeModelResponseCopyWith<$Res> implements $SubmitOutcomeModelResponseCopyWith<$Res> {
  factory _$SubmitOutcomeModelResponseCopyWith(_SubmitOutcomeModelResponse value, $Res Function(_SubmitOutcomeModelResponse) _then) = __$SubmitOutcomeModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message
});




}
/// @nodoc
class __$SubmitOutcomeModelResponseCopyWithImpl<$Res>
    implements _$SubmitOutcomeModelResponseCopyWith<$Res> {
  __$SubmitOutcomeModelResponseCopyWithImpl(this._self, this._then);

  final _SubmitOutcomeModelResponse _self;
  final $Res Function(_SubmitOutcomeModelResponse) _then;

/// Create a copy of SubmitOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,}) {
  return _then(_SubmitOutcomeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
