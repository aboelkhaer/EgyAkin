// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_post_by_id_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPostByIdModelResponse {

 bool? get value; PostCommunityModel? get data;
/// Create a copy of GetPostByIdModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPostByIdModelResponseCopyWith<GetPostByIdModelResponse> get copyWith => _$GetPostByIdModelResponseCopyWithImpl<GetPostByIdModelResponse>(this as GetPostByIdModelResponse, _$identity);

  /// Serializes this GetPostByIdModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPostByIdModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPostByIdModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPostByIdModelResponse;
  return Object.hash(runtimeType,_this.value,_this.data);
}

@override
String toString() {
  final _this = this as GetPostByIdModelResponse;
  return 'GetPostByIdModelResponse(value: ${_this.value}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetPostByIdModelResponseCopyWith<$Res>  {
  factory $GetPostByIdModelResponseCopyWith(GetPostByIdModelResponse value, $Res Function(GetPostByIdModelResponse) _then) = _$GetPostByIdModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, PostCommunityModel? data
});


$PostCommunityModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetPostByIdModelResponseCopyWithImpl<$Res>
    implements $GetPostByIdModelResponseCopyWith<$Res> {
  _$GetPostByIdModelResponseCopyWithImpl(this._self, this._then);

  final GetPostByIdModelResponse _self;
  final $Res Function(GetPostByIdModelResponse) _then;

/// Create a copy of GetPostByIdModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(GetPostByIdModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as PostCommunityModel?,
  ));
}
/// Create a copy of GetPostByIdModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PostCommunityModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $PostCommunityModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetPostByIdModelResponse].
extension GetPostByIdModelResponsePatterns on GetPostByIdModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPostByIdModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPostByIdModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPostByIdModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPostByIdModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPostByIdModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPostByIdModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  PostCommunityModel? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPostByIdModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  PostCommunityModel? data)  $default,) {final _that = this;
switch (_that) {
case _GetPostByIdModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  PostCommunityModel? data)?  $default,) {final _that = this;
switch (_that) {
case _GetPostByIdModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPostByIdModelResponse implements GetPostByIdModelResponse {
  const _GetPostByIdModelResponse({this.value, this.data});
  factory _GetPostByIdModelResponse.fromJson(Map<String, dynamic> json) => _$GetPostByIdModelResponseFromJson(json);

@override final  bool? value;
@override final  PostCommunityModel? data;

/// Create a copy of GetPostByIdModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPostByIdModelResponseCopyWith<_GetPostByIdModelResponse> get copyWith => __$GetPostByIdModelResponseCopyWithImpl<_GetPostByIdModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPostByIdModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPostByIdModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,data);
}

@override
String toString() {
    return 'GetPostByIdModelResponse(value: $value, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetPostByIdModelResponseCopyWith<$Res> implements $GetPostByIdModelResponseCopyWith<$Res> {
  factory _$GetPostByIdModelResponseCopyWith(_GetPostByIdModelResponse value, $Res Function(_GetPostByIdModelResponse) _then) = __$GetPostByIdModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, PostCommunityModel? data
});


@override $PostCommunityModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetPostByIdModelResponseCopyWithImpl<$Res>
    implements _$GetPostByIdModelResponseCopyWith<$Res> {
  __$GetPostByIdModelResponseCopyWithImpl(this._self, this._then);

  final _GetPostByIdModelResponse _self;
  final $Res Function(_GetPostByIdModelResponse) _then;

/// Create a copy of GetPostByIdModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(_GetPostByIdModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as PostCommunityModel?,
  ));
}

/// Create a copy of GetPostByIdModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PostCommunityModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $PostCommunityModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
