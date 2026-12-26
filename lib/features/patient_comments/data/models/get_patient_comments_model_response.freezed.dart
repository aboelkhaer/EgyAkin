// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_patient_comments_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPatientCommentsModelResponse {

 bool? get value; List<CommentModel>? get data;
/// Create a copy of GetPatientCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPatientCommentsModelResponseCopyWith<GetPatientCommentsModelResponse> get copyWith => _$GetPatientCommentsModelResponseCopyWithImpl<GetPatientCommentsModelResponse>(this as GetPatientCommentsModelResponse, _$identity);

  /// Serializes this GetPatientCommentsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPatientCommentsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPatientCommentsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPatientCommentsModelResponse;
  return Object.hash(runtimeType,_this.value,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as GetPatientCommentsModelResponse;
  return 'GetPatientCommentsModelResponse(value: ${_this.value}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetPatientCommentsModelResponseCopyWith<$Res>  {
  factory $GetPatientCommentsModelResponseCopyWith(GetPatientCommentsModelResponse value, $Res Function(GetPatientCommentsModelResponse) _then) = _$GetPatientCommentsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, List<CommentModel>? data
});




}
/// @nodoc
class _$GetPatientCommentsModelResponseCopyWithImpl<$Res>
    implements $GetPatientCommentsModelResponseCopyWith<$Res> {
  _$GetPatientCommentsModelResponseCopyWithImpl(this._self, this._then);

  final GetPatientCommentsModelResponse _self;
  final $Res Function(GetPatientCommentsModelResponse) _then;

/// Create a copy of GetPatientCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(GetPatientCommentsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<CommentModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetPatientCommentsModelResponse].
extension GetPatientCommentsModelResponsePatterns on GetPatientCommentsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPatientCommentsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPatientCommentsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPatientCommentsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPatientCommentsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPatientCommentsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPatientCommentsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  List<CommentModel>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPatientCommentsModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  List<CommentModel>? data)  $default,) {final _that = this;
switch (_that) {
case _GetPatientCommentsModelResponse():
return $default(_that.value,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  List<CommentModel>? data)?  $default,) {final _that = this;
switch (_that) {
case _GetPatientCommentsModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPatientCommentsModelResponse implements GetPatientCommentsModelResponse {
  const _GetPatientCommentsModelResponse({this.value,  List<CommentModel>? data}): _data = data;
  factory _GetPatientCommentsModelResponse.fromJson(Map<String, dynamic> json) => _$GetPatientCommentsModelResponseFromJson(json);

@override final  bool? value;
 final  List<CommentModel>? _data;
@override List<CommentModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetPatientCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPatientCommentsModelResponseCopyWith<_GetPatientCommentsModelResponse> get copyWith => __$GetPatientCommentsModelResponseCopyWithImpl<_GetPatientCommentsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPatientCommentsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPatientCommentsModelResponse&&(identical(other.value, value) || other.value == value)&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'GetPatientCommentsModelResponse(value: $value, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetPatientCommentsModelResponseCopyWith<$Res> implements $GetPatientCommentsModelResponseCopyWith<$Res> {
  factory _$GetPatientCommentsModelResponseCopyWith(_GetPatientCommentsModelResponse value, $Res Function(_GetPatientCommentsModelResponse) _then) = __$GetPatientCommentsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, List<CommentModel>? data
});




}
/// @nodoc
class __$GetPatientCommentsModelResponseCopyWithImpl<$Res>
    implements _$GetPatientCommentsModelResponseCopyWith<$Res> {
  __$GetPatientCommentsModelResponseCopyWithImpl(this._self, this._then);

  final _GetPatientCommentsModelResponse _self;
  final $Res Function(_GetPatientCommentsModelResponse) _then;

/// Create a copy of GetPatientCommentsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(_GetPatientCommentsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<CommentModel>?,
  ));
}


}

// dart format on
