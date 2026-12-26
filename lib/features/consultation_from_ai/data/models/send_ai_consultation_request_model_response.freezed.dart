// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_ai_consultation_request_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SendAIConsultationRequestModelResponse {

 String? get message;
/// Create a copy of SendAIConsultationRequestModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SendAIConsultationRequestModelResponseCopyWith<SendAIConsultationRequestModelResponse> get copyWith => _$SendAIConsultationRequestModelResponseCopyWithImpl<SendAIConsultationRequestModelResponse>(this as SendAIConsultationRequestModelResponse, _$identity);

  /// Serializes this SendAIConsultationRequestModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SendAIConsultationRequestModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SendAIConsultationRequestModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SendAIConsultationRequestModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as SendAIConsultationRequestModelResponse;
  return 'SendAIConsultationRequestModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $SendAIConsultationRequestModelResponseCopyWith<$Res>  {
  factory $SendAIConsultationRequestModelResponseCopyWith(SendAIConsultationRequestModelResponse value, $Res Function(SendAIConsultationRequestModelResponse) _then) = _$SendAIConsultationRequestModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$SendAIConsultationRequestModelResponseCopyWithImpl<$Res>
    implements $SendAIConsultationRequestModelResponseCopyWith<$Res> {
  _$SendAIConsultationRequestModelResponseCopyWithImpl(this._self, this._then);

  final SendAIConsultationRequestModelResponse _self;
  final $Res Function(SendAIConsultationRequestModelResponse) _then;

/// Create a copy of SendAIConsultationRequestModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(SendAIConsultationRequestModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SendAIConsultationRequestModelResponse].
extension SendAIConsultationRequestModelResponsePatterns on SendAIConsultationRequestModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SendAIConsultationRequestModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SendAIConsultationRequestModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SendAIConsultationRequestModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SendAIConsultationRequestModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SendAIConsultationRequestModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SendAIConsultationRequestModelResponse() when $default != null:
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
case _SendAIConsultationRequestModelResponse() when $default != null:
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
case _SendAIConsultationRequestModelResponse():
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
case _SendAIConsultationRequestModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SendAIConsultationRequestModelResponse implements SendAIConsultationRequestModelResponse {
  const _SendAIConsultationRequestModelResponse({this.message});
  factory _SendAIConsultationRequestModelResponse.fromJson(Map<String, dynamic> json) => _$SendAIConsultationRequestModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of SendAIConsultationRequestModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SendAIConsultationRequestModelResponseCopyWith<_SendAIConsultationRequestModelResponse> get copyWith => __$SendAIConsultationRequestModelResponseCopyWithImpl<_SendAIConsultationRequestModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SendAIConsultationRequestModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SendAIConsultationRequestModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'SendAIConsultationRequestModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$SendAIConsultationRequestModelResponseCopyWith<$Res> implements $SendAIConsultationRequestModelResponseCopyWith<$Res> {
  factory _$SendAIConsultationRequestModelResponseCopyWith(_SendAIConsultationRequestModelResponse value, $Res Function(_SendAIConsultationRequestModelResponse) _then) = __$SendAIConsultationRequestModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$SendAIConsultationRequestModelResponseCopyWithImpl<$Res>
    implements _$SendAIConsultationRequestModelResponseCopyWith<$Res> {
  __$SendAIConsultationRequestModelResponseCopyWithImpl(this._self, this._then);

  final _SendAIConsultationRequestModelResponse _self;
  final $Res Function(_SendAIConsultationRequestModelResponse) _then;

/// Create a copy of SendAIConsultationRequestModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_SendAIConsultationRequestModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
