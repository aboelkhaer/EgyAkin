// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_post_likes_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPostLikesModelResponse {

 MembersDataModelResponse? get data;
/// Create a copy of GetPostLikesModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPostLikesModelResponseCopyWith<GetPostLikesModelResponse> get copyWith => _$GetPostLikesModelResponseCopyWithImpl<GetPostLikesModelResponse>(this as GetPostLikesModelResponse, _$identity);

  /// Serializes this GetPostLikesModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPostLikesModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPostLikesModelResponse&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPostLikesModelResponse;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as GetPostLikesModelResponse;
  return 'GetPostLikesModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetPostLikesModelResponseCopyWith<$Res>  {
  factory $GetPostLikesModelResponseCopyWith(GetPostLikesModelResponse value, $Res Function(GetPostLikesModelResponse) _then) = _$GetPostLikesModelResponseCopyWithImpl;
@useResult
$Res call({
 MembersDataModelResponse? data
});


$MembersDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetPostLikesModelResponseCopyWithImpl<$Res>
    implements $GetPostLikesModelResponseCopyWith<$Res> {
  _$GetPostLikesModelResponseCopyWithImpl(this._self, this._then);

  final GetPostLikesModelResponse _self;
  final $Res Function(GetPostLikesModelResponse) _then;

/// Create a copy of GetPostLikesModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetPostLikesModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as MembersDataModelResponse?,
  ));
}
/// Create a copy of GetPostLikesModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MembersDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $MembersDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetPostLikesModelResponse].
extension GetPostLikesModelResponsePatterns on GetPostLikesModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPostLikesModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPostLikesModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPostLikesModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPostLikesModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPostLikesModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPostLikesModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MembersDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPostLikesModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MembersDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetPostLikesModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MembersDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetPostLikesModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPostLikesModelResponse implements GetPostLikesModelResponse {
  const _GetPostLikesModelResponse({this.data});
  factory _GetPostLikesModelResponse.fromJson(Map<String, dynamic> json) => _$GetPostLikesModelResponseFromJson(json);

@override final  MembersDataModelResponse? data;

/// Create a copy of GetPostLikesModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPostLikesModelResponseCopyWith<_GetPostLikesModelResponse> get copyWith => __$GetPostLikesModelResponseCopyWithImpl<_GetPostLikesModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPostLikesModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPostLikesModelResponse&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'GetPostLikesModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetPostLikesModelResponseCopyWith<$Res> implements $GetPostLikesModelResponseCopyWith<$Res> {
  factory _$GetPostLikesModelResponseCopyWith(_GetPostLikesModelResponse value, $Res Function(_GetPostLikesModelResponse) _then) = __$GetPostLikesModelResponseCopyWithImpl;
@override @useResult
$Res call({
 MembersDataModelResponse? data
});


@override $MembersDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetPostLikesModelResponseCopyWithImpl<$Res>
    implements _$GetPostLikesModelResponseCopyWith<$Res> {
  __$GetPostLikesModelResponseCopyWithImpl(this._self, this._then);

  final _GetPostLikesModelResponse _self;
  final $Res Function(_GetPostLikesModelResponse) _then;

/// Create a copy of GetPostLikesModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetPostLikesModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as MembersDataModelResponse?,
  ));
}

/// Create a copy of GetPostLikesModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MembersDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $MembersDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
