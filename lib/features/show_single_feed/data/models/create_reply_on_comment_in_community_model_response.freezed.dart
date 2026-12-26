// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_reply_on_comment_in_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateReplyOnCommentInCommunityModelResponse {

 String? get message; CreateCommentOnPostInCommunityDataModelResponse? get data;
/// Create a copy of CreateReplyOnCommentInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateReplyOnCommentInCommunityModelResponseCopyWith<CreateReplyOnCommentInCommunityModelResponse> get copyWith => _$CreateReplyOnCommentInCommunityModelResponseCopyWithImpl<CreateReplyOnCommentInCommunityModelResponse>(this as CreateReplyOnCommentInCommunityModelResponse, _$identity);

  /// Serializes this CreateReplyOnCommentInCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateReplyOnCommentInCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateReplyOnCommentInCommunityModelResponse&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateReplyOnCommentInCommunityModelResponse;
  return Object.hash(runtimeType,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as CreateReplyOnCommentInCommunityModelResponse;
  return 'CreateReplyOnCommentInCommunityModelResponse(message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $CreateReplyOnCommentInCommunityModelResponseCopyWith<$Res>  {
  factory $CreateReplyOnCommentInCommunityModelResponseCopyWith(CreateReplyOnCommentInCommunityModelResponse value, $Res Function(CreateReplyOnCommentInCommunityModelResponse) _then) = _$CreateReplyOnCommentInCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message, CreateCommentOnPostInCommunityDataModelResponse? data
});


$CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$CreateReplyOnCommentInCommunityModelResponseCopyWithImpl<$Res>
    implements $CreateReplyOnCommentInCommunityModelResponseCopyWith<$Res> {
  _$CreateReplyOnCommentInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final CreateReplyOnCommentInCommunityModelResponse _self;
  final $Res Function(CreateReplyOnCommentInCommunityModelResponse) _then;

/// Create a copy of CreateReplyOnCommentInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(CreateReplyOnCommentInCommunityModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as CreateCommentOnPostInCommunityDataModelResponse?,
  ));
}
/// Create a copy of CreateReplyOnCommentInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [CreateReplyOnCommentInCommunityModelResponse].
extension CreateReplyOnCommentInCommunityModelResponsePatterns on CreateReplyOnCommentInCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateReplyOnCommentInCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateReplyOnCommentInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateReplyOnCommentInCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _CreateReplyOnCommentInCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateReplyOnCommentInCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CreateReplyOnCommentInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  CreateCommentOnPostInCommunityDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateReplyOnCommentInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  CreateCommentOnPostInCommunityDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _CreateReplyOnCommentInCommunityModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  CreateCommentOnPostInCommunityDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _CreateReplyOnCommentInCommunityModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateReplyOnCommentInCommunityModelResponse implements CreateReplyOnCommentInCommunityModelResponse {
  const _CreateReplyOnCommentInCommunityModelResponse({this.message, this.data});
  factory _CreateReplyOnCommentInCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$CreateReplyOnCommentInCommunityModelResponseFromJson(json);

@override final  String? message;
@override final  CreateCommentOnPostInCommunityDataModelResponse? data;

/// Create a copy of CreateReplyOnCommentInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateReplyOnCommentInCommunityModelResponseCopyWith<_CreateReplyOnCommentInCommunityModelResponse> get copyWith => __$CreateReplyOnCommentInCommunityModelResponseCopyWithImpl<_CreateReplyOnCommentInCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateReplyOnCommentInCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateReplyOnCommentInCommunityModelResponse&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,data);
}

@override
String toString() {
    return 'CreateReplyOnCommentInCommunityModelResponse(message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$CreateReplyOnCommentInCommunityModelResponseCopyWith<$Res> implements $CreateReplyOnCommentInCommunityModelResponseCopyWith<$Res> {
  factory _$CreateReplyOnCommentInCommunityModelResponseCopyWith(_CreateReplyOnCommentInCommunityModelResponse value, $Res Function(_CreateReplyOnCommentInCommunityModelResponse) _then) = __$CreateReplyOnCommentInCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message, CreateCommentOnPostInCommunityDataModelResponse? data
});


@override $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$CreateReplyOnCommentInCommunityModelResponseCopyWithImpl<$Res>
    implements _$CreateReplyOnCommentInCommunityModelResponseCopyWith<$Res> {
  __$CreateReplyOnCommentInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _CreateReplyOnCommentInCommunityModelResponse _self;
  final $Res Function(_CreateReplyOnCommentInCommunityModelResponse) _then;

/// Create a copy of CreateReplyOnCommentInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(_CreateReplyOnCommentInCommunityModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as CreateCommentOnPostInCommunityDataModelResponse?,
  ));
}

/// Create a copy of CreateReplyOnCommentInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
