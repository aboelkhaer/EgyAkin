// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_patient_recommendation_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreatePatientRecommendationModelResponse {

 String? get message; List<GetRecommendationsDataModelResponse>? get data;
/// Create a copy of CreatePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreatePatientRecommendationModelResponseCopyWith<CreatePatientRecommendationModelResponse> get copyWith => _$CreatePatientRecommendationModelResponseCopyWithImpl<CreatePatientRecommendationModelResponse>(this as CreatePatientRecommendationModelResponse, _$identity);

  /// Serializes this CreatePatientRecommendationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreatePatientRecommendationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreatePatientRecommendationModelResponse&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreatePatientRecommendationModelResponse;
  return Object.hash(runtimeType,_this.message,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as CreatePatientRecommendationModelResponse;
  return 'CreatePatientRecommendationModelResponse(message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $CreatePatientRecommendationModelResponseCopyWith<$Res>  {
  factory $CreatePatientRecommendationModelResponseCopyWith(CreatePatientRecommendationModelResponse value, $Res Function(CreatePatientRecommendationModelResponse) _then) = _$CreatePatientRecommendationModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message, List<GetRecommendationsDataModelResponse>? data
});




}
/// @nodoc
class _$CreatePatientRecommendationModelResponseCopyWithImpl<$Res>
    implements $CreatePatientRecommendationModelResponseCopyWith<$Res> {
  _$CreatePatientRecommendationModelResponseCopyWithImpl(this._self, this._then);

  final CreatePatientRecommendationModelResponse _self;
  final $Res Function(CreatePatientRecommendationModelResponse) _then;

/// Create a copy of CreatePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(CreatePatientRecommendationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<GetRecommendationsDataModelResponse>?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreatePatientRecommendationModelResponse].
extension CreatePatientRecommendationModelResponsePatterns on CreatePatientRecommendationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreatePatientRecommendationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreatePatientRecommendationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreatePatientRecommendationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _CreatePatientRecommendationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreatePatientRecommendationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CreatePatientRecommendationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  List<GetRecommendationsDataModelResponse>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreatePatientRecommendationModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  List<GetRecommendationsDataModelResponse>? data)  $default,) {final _that = this;
switch (_that) {
case _CreatePatientRecommendationModelResponse():
return $default(_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  List<GetRecommendationsDataModelResponse>? data)?  $default,) {final _that = this;
switch (_that) {
case _CreatePatientRecommendationModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreatePatientRecommendationModelResponse implements CreatePatientRecommendationModelResponse {
  const _CreatePatientRecommendationModelResponse({this.message,  List<GetRecommendationsDataModelResponse>? data}): _data = data;
  factory _CreatePatientRecommendationModelResponse.fromJson(Map<String, dynamic> json) => _$CreatePatientRecommendationModelResponseFromJson(json);

@override final  String? message;
 final  List<GetRecommendationsDataModelResponse>? _data;
@override List<GetRecommendationsDataModelResponse>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of CreatePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreatePatientRecommendationModelResponseCopyWith<_CreatePatientRecommendationModelResponse> get copyWith => __$CreatePatientRecommendationModelResponseCopyWithImpl<_CreatePatientRecommendationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreatePatientRecommendationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreatePatientRecommendationModelResponse&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'CreatePatientRecommendationModelResponse(message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$CreatePatientRecommendationModelResponseCopyWith<$Res> implements $CreatePatientRecommendationModelResponseCopyWith<$Res> {
  factory _$CreatePatientRecommendationModelResponseCopyWith(_CreatePatientRecommendationModelResponse value, $Res Function(_CreatePatientRecommendationModelResponse) _then) = __$CreatePatientRecommendationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message, List<GetRecommendationsDataModelResponse>? data
});




}
/// @nodoc
class __$CreatePatientRecommendationModelResponseCopyWithImpl<$Res>
    implements _$CreatePatientRecommendationModelResponseCopyWith<$Res> {
  __$CreatePatientRecommendationModelResponseCopyWithImpl(this._self, this._then);

  final _CreatePatientRecommendationModelResponse _self;
  final $Res Function(_CreatePatientRecommendationModelResponse) _then;

/// Create a copy of CreatePatientRecommendationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(_CreatePatientRecommendationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<GetRecommendationsDataModelResponse>?,
  ));
}


}

// dart format on
