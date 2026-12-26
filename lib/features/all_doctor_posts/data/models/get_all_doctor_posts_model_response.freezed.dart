// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_all_doctor_posts_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetAllDoctorPostsModelResponse {

 GetPostsCommunityDataModelResponse? get data;
/// Create a copy of GetAllDoctorPostsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAllDoctorPostsModelResponseCopyWith<GetAllDoctorPostsModelResponse> get copyWith => _$GetAllDoctorPostsModelResponseCopyWithImpl<GetAllDoctorPostsModelResponse>(this as GetAllDoctorPostsModelResponse, _$identity);

  /// Serializes this GetAllDoctorPostsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAllDoctorPostsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAllDoctorPostsModelResponse&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAllDoctorPostsModelResponse;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as GetAllDoctorPostsModelResponse;
  return 'GetAllDoctorPostsModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetAllDoctorPostsModelResponseCopyWith<$Res>  {
  factory $GetAllDoctorPostsModelResponseCopyWith(GetAllDoctorPostsModelResponse value, $Res Function(GetAllDoctorPostsModelResponse) _then) = _$GetAllDoctorPostsModelResponseCopyWithImpl;
@useResult
$Res call({
 GetPostsCommunityDataModelResponse? data
});


$GetPostsCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetAllDoctorPostsModelResponseCopyWithImpl<$Res>
    implements $GetAllDoctorPostsModelResponseCopyWith<$Res> {
  _$GetAllDoctorPostsModelResponseCopyWithImpl(this._self, this._then);

  final GetAllDoctorPostsModelResponse _self;
  final $Res Function(GetAllDoctorPostsModelResponse) _then;

/// Create a copy of GetAllDoctorPostsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetAllDoctorPostsModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}
/// Create a copy of GetAllDoctorPostsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetPostsCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetAllDoctorPostsModelResponse].
extension GetAllDoctorPostsModelResponsePatterns on GetAllDoctorPostsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAllDoctorPostsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAllDoctorPostsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAllDoctorPostsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAllDoctorPostsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAllDoctorPostsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAllDoctorPostsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GetPostsCommunityDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetAllDoctorPostsModelResponse() when $default != null:
return $default(_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GetPostsCommunityDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetAllDoctorPostsModelResponse():
return $default(_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GetPostsCommunityDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetAllDoctorPostsModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAllDoctorPostsModelResponse implements GetAllDoctorPostsModelResponse {
  const _GetAllDoctorPostsModelResponse({this.data});
  factory _GetAllDoctorPostsModelResponse.fromJson(Map<String, dynamic> json) => _$GetAllDoctorPostsModelResponseFromJson(json);

@override final  GetPostsCommunityDataModelResponse? data;

/// Create a copy of GetAllDoctorPostsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAllDoctorPostsModelResponseCopyWith<_GetAllDoctorPostsModelResponse> get copyWith => __$GetAllDoctorPostsModelResponseCopyWithImpl<_GetAllDoctorPostsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAllDoctorPostsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAllDoctorPostsModelResponse&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'GetAllDoctorPostsModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetAllDoctorPostsModelResponseCopyWith<$Res> implements $GetAllDoctorPostsModelResponseCopyWith<$Res> {
  factory _$GetAllDoctorPostsModelResponseCopyWith(_GetAllDoctorPostsModelResponse value, $Res Function(_GetAllDoctorPostsModelResponse) _then) = __$GetAllDoctorPostsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 GetPostsCommunityDataModelResponse? data
});


@override $GetPostsCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetAllDoctorPostsModelResponseCopyWithImpl<$Res>
    implements _$GetAllDoctorPostsModelResponseCopyWith<$Res> {
  __$GetAllDoctorPostsModelResponseCopyWithImpl(this._self, this._then);

  final _GetAllDoctorPostsModelResponse _self;
  final $Res Function(_GetAllDoctorPostsModelResponse) _then;

/// Create a copy of GetAllDoctorPostsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetAllDoctorPostsModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}

/// Create a copy of GetAllDoctorPostsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetPostsCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
