// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_poll_voters_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPollVotersModelResponse {

 List<DoctorModel>? get data; String? get message;
/// Create a copy of GetPollVotersModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPollVotersModelResponseCopyWith<GetPollVotersModelResponse> get copyWith => _$GetPollVotersModelResponseCopyWithImpl<GetPollVotersModelResponse>(this as GetPollVotersModelResponse, _$identity);

  /// Serializes this GetPollVotersModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPollVotersModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPollVotersModelResponse&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPollVotersModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data),_this.message);
}

@override
String toString() {
  final _this = this as GetPollVotersModelResponse;
  return 'GetPollVotersModelResponse(data: ${_this.data}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $GetPollVotersModelResponseCopyWith<$Res>  {
  factory $GetPollVotersModelResponseCopyWith(GetPollVotersModelResponse value, $Res Function(GetPollVotersModelResponse) _then) = _$GetPollVotersModelResponseCopyWithImpl;
@useResult
$Res call({
 List<DoctorModel>? data, String? message
});




}
/// @nodoc
class _$GetPollVotersModelResponseCopyWithImpl<$Res>
    implements $GetPollVotersModelResponseCopyWith<$Res> {
  _$GetPollVotersModelResponseCopyWithImpl(this._self, this._then);

  final GetPollVotersModelResponse _self;
  final $Res Function(GetPollVotersModelResponse) _then;

/// Create a copy of GetPollVotersModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,Object? message = freezed,}) {
  return _then(GetPollVotersModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetPollVotersModelResponse].
extension GetPollVotersModelResponsePatterns on GetPollVotersModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPollVotersModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPollVotersModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPollVotersModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPollVotersModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPollVotersModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPollVotersModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DoctorModel>? data,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPollVotersModelResponse() when $default != null:
return $default(_that.data,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DoctorModel>? data,  String? message)  $default,) {final _that = this;
switch (_that) {
case _GetPollVotersModelResponse():
return $default(_that.data,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DoctorModel>? data,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _GetPollVotersModelResponse() when $default != null:
return $default(_that.data,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPollVotersModelResponse implements GetPollVotersModelResponse {
  const _GetPollVotersModelResponse({ List<DoctorModel>? data, this.message}): _data = data;
  factory _GetPollVotersModelResponse.fromJson(Map<String, dynamic> json) => _$GetPollVotersModelResponseFromJson(json);

 final  List<DoctorModel>? _data;
@override List<DoctorModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? message;

/// Create a copy of GetPollVotersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPollVotersModelResponseCopyWith<_GetPollVotersModelResponse> get copyWith => __$GetPollVotersModelResponseCopyWithImpl<_GetPollVotersModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPollVotersModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPollVotersModelResponse&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data),message);
}

@override
String toString() {
    return 'GetPollVotersModelResponse(data: $data, message: $message)';
}


}

/// @nodoc
abstract mixin class _$GetPollVotersModelResponseCopyWith<$Res> implements $GetPollVotersModelResponseCopyWith<$Res> {
  factory _$GetPollVotersModelResponseCopyWith(_GetPollVotersModelResponse value, $Res Function(_GetPollVotersModelResponse) _then) = __$GetPollVotersModelResponseCopyWithImpl;
@override @useResult
$Res call({
 List<DoctorModel>? data, String? message
});




}
/// @nodoc
class __$GetPollVotersModelResponseCopyWithImpl<$Res>
    implements _$GetPollVotersModelResponseCopyWith<$Res> {
  __$GetPollVotersModelResponseCopyWithImpl(this._self, this._then);

  final _GetPollVotersModelResponse _self;
  final $Res Function(_GetPollVotersModelResponse) _then;

/// Create a copy of GetPollVotersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,Object? message = freezed,}) {
  return _then(_GetPollVotersModelResponse(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
