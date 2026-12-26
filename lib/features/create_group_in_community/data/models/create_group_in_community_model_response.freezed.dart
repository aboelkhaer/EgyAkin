// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_group_in_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateGroupInCommunityModelResponse {

 String? get message;/// The new group.
 GroupModel? get data;
/// Create a copy of CreateGroupInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateGroupInCommunityModelResponseCopyWith<CreateGroupInCommunityModelResponse> get copyWith => _$CreateGroupInCommunityModelResponseCopyWithImpl<CreateGroupInCommunityModelResponse>(this as CreateGroupInCommunityModelResponse, _$identity);

  /// Serializes this CreateGroupInCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateGroupInCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateGroupInCommunityModelResponse&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateGroupInCommunityModelResponse;
  return Object.hash(runtimeType,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as CreateGroupInCommunityModelResponse;
  return 'CreateGroupInCommunityModelResponse(message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $CreateGroupInCommunityModelResponseCopyWith<$Res>  {
  factory $CreateGroupInCommunityModelResponseCopyWith(CreateGroupInCommunityModelResponse value, $Res Function(CreateGroupInCommunityModelResponse) _then) = _$CreateGroupInCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message, GroupModel? data
});


$GroupModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$CreateGroupInCommunityModelResponseCopyWithImpl<$Res>
    implements $CreateGroupInCommunityModelResponseCopyWith<$Res> {
  _$CreateGroupInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final CreateGroupInCommunityModelResponse _self;
  final $Res Function(CreateGroupInCommunityModelResponse) _then;

/// Create a copy of CreateGroupInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(CreateGroupInCommunityModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GroupModel?,
  ));
}
/// Create a copy of CreateGroupInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GroupModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [CreateGroupInCommunityModelResponse].
extension CreateGroupInCommunityModelResponsePatterns on CreateGroupInCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateGroupInCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateGroupInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateGroupInCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _CreateGroupInCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateGroupInCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CreateGroupInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  GroupModel? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateGroupInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  GroupModel? data)  $default,) {final _that = this;
switch (_that) {
case _CreateGroupInCommunityModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  GroupModel? data)?  $default,) {final _that = this;
switch (_that) {
case _CreateGroupInCommunityModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateGroupInCommunityModelResponse implements CreateGroupInCommunityModelResponse {
  const _CreateGroupInCommunityModelResponse({this.message, this.data});
  factory _CreateGroupInCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$CreateGroupInCommunityModelResponseFromJson(json);

@override final  String? message;
/// The new group.
@override final  GroupModel? data;

/// Create a copy of CreateGroupInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateGroupInCommunityModelResponseCopyWith<_CreateGroupInCommunityModelResponse> get copyWith => __$CreateGroupInCommunityModelResponseCopyWithImpl<_CreateGroupInCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateGroupInCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateGroupInCommunityModelResponse&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,data);
}

@override
String toString() {
    return 'CreateGroupInCommunityModelResponse(message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$CreateGroupInCommunityModelResponseCopyWith<$Res> implements $CreateGroupInCommunityModelResponseCopyWith<$Res> {
  factory _$CreateGroupInCommunityModelResponseCopyWith(_CreateGroupInCommunityModelResponse value, $Res Function(_CreateGroupInCommunityModelResponse) _then) = __$CreateGroupInCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message, GroupModel? data
});


@override $GroupModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$CreateGroupInCommunityModelResponseCopyWithImpl<$Res>
    implements _$CreateGroupInCommunityModelResponseCopyWith<$Res> {
  __$CreateGroupInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _CreateGroupInCommunityModelResponse _self;
  final $Res Function(_CreateGroupInCommunityModelResponse) _then;

/// Create a copy of CreateGroupInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(_CreateGroupInCommunityModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GroupModel?,
  ));
}

/// Create a copy of CreateGroupInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GroupModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
