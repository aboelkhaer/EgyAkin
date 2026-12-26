// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_group_details_in_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetGroupDetailsInCommunityModelResponse {

 GetGroupDetailsInCommunityDataModelResponse? get data;
/// Create a copy of GetGroupDetailsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetGroupDetailsInCommunityModelResponseCopyWith<GetGroupDetailsInCommunityModelResponse> get copyWith => _$GetGroupDetailsInCommunityModelResponseCopyWithImpl<GetGroupDetailsInCommunityModelResponse>(this as GetGroupDetailsInCommunityModelResponse, _$identity);

  /// Serializes this GetGroupDetailsInCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetGroupDetailsInCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetGroupDetailsInCommunityModelResponse&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetGroupDetailsInCommunityModelResponse;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as GetGroupDetailsInCommunityModelResponse;
  return 'GetGroupDetailsInCommunityModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetGroupDetailsInCommunityModelResponseCopyWith<$Res>  {
  factory $GetGroupDetailsInCommunityModelResponseCopyWith(GetGroupDetailsInCommunityModelResponse value, $Res Function(GetGroupDetailsInCommunityModelResponse) _then) = _$GetGroupDetailsInCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 GetGroupDetailsInCommunityDataModelResponse? data
});


$GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetGroupDetailsInCommunityModelResponseCopyWithImpl<$Res>
    implements $GetGroupDetailsInCommunityModelResponseCopyWith<$Res> {
  _$GetGroupDetailsInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final GetGroupDetailsInCommunityModelResponse _self;
  final $Res Function(GetGroupDetailsInCommunityModelResponse) _then;

/// Create a copy of GetGroupDetailsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetGroupDetailsInCommunityModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetGroupDetailsInCommunityDataModelResponse?,
  ));
}
/// Create a copy of GetGroupDetailsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetGroupDetailsInCommunityModelResponse].
extension GetGroupDetailsInCommunityModelResponsePatterns on GetGroupDetailsInCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetGroupDetailsInCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetGroupDetailsInCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetGroupDetailsInCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GetGroupDetailsInCommunityDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GetGroupDetailsInCommunityDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GetGroupDetailsInCommunityDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetGroupDetailsInCommunityModelResponse implements GetGroupDetailsInCommunityModelResponse {
  const _GetGroupDetailsInCommunityModelResponse({this.data});
  factory _GetGroupDetailsInCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$GetGroupDetailsInCommunityModelResponseFromJson(json);

@override final  GetGroupDetailsInCommunityDataModelResponse? data;

/// Create a copy of GetGroupDetailsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetGroupDetailsInCommunityModelResponseCopyWith<_GetGroupDetailsInCommunityModelResponse> get copyWith => __$GetGroupDetailsInCommunityModelResponseCopyWithImpl<_GetGroupDetailsInCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetGroupDetailsInCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetGroupDetailsInCommunityModelResponse&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'GetGroupDetailsInCommunityModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetGroupDetailsInCommunityModelResponseCopyWith<$Res> implements $GetGroupDetailsInCommunityModelResponseCopyWith<$Res> {
  factory _$GetGroupDetailsInCommunityModelResponseCopyWith(_GetGroupDetailsInCommunityModelResponse value, $Res Function(_GetGroupDetailsInCommunityModelResponse) _then) = __$GetGroupDetailsInCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 GetGroupDetailsInCommunityDataModelResponse? data
});


@override $GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetGroupDetailsInCommunityModelResponseCopyWithImpl<$Res>
    implements _$GetGroupDetailsInCommunityModelResponseCopyWith<$Res> {
  __$GetGroupDetailsInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _GetGroupDetailsInCommunityModelResponse _self;
  final $Res Function(_GetGroupDetailsInCommunityModelResponse) _then;

/// Create a copy of GetGroupDetailsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetGroupDetailsInCommunityModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetGroupDetailsInCommunityDataModelResponse?,
  ));
}

/// Create a copy of GetGroupDetailsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$GetGroupDetailsInCommunityDataModelResponse {

 GroupModel? get group; GetPostsCommunityDataModelResponse? get posts;
/// Create a copy of GetGroupDetailsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetGroupDetailsInCommunityDataModelResponseCopyWith<GetGroupDetailsInCommunityDataModelResponse> get copyWith => _$GetGroupDetailsInCommunityDataModelResponseCopyWithImpl<GetGroupDetailsInCommunityDataModelResponse>(this as GetGroupDetailsInCommunityDataModelResponse, _$identity);

  /// Serializes this GetGroupDetailsInCommunityDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetGroupDetailsInCommunityDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetGroupDetailsInCommunityDataModelResponse&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.posts, _this.posts) || other.posts == _this.posts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetGroupDetailsInCommunityDataModelResponse;
  return Object.hash(runtimeType,_this.group,_this.posts);
}

@override
String toString() {
  final _this = this as GetGroupDetailsInCommunityDataModelResponse;
  return 'GetGroupDetailsInCommunityDataModelResponse(group: ${_this.group}, posts: ${_this.posts})';
}


}

/// @nodoc
abstract mixin class $GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res>  {
  factory $GetGroupDetailsInCommunityDataModelResponseCopyWith(GetGroupDetailsInCommunityDataModelResponse value, $Res Function(GetGroupDetailsInCommunityDataModelResponse) _then) = _$GetGroupDetailsInCommunityDataModelResponseCopyWithImpl;
@useResult
$Res call({
 GroupModel? group, GetPostsCommunityDataModelResponse? posts
});


$GroupModelCopyWith<$Res>? get group;$GetPostsCommunityDataModelResponseCopyWith<$Res>? get posts;

}
/// @nodoc
class _$GetGroupDetailsInCommunityDataModelResponseCopyWithImpl<$Res>
    implements $GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res> {
  _$GetGroupDetailsInCommunityDataModelResponseCopyWithImpl(this._self, this._then);

  final GetGroupDetailsInCommunityDataModelResponse _self;
  final $Res Function(GetGroupDetailsInCommunityDataModelResponse) _then;

/// Create a copy of GetGroupDetailsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? group = freezed,Object? posts = freezed,}) {
  return _then(GetGroupDetailsInCommunityDataModelResponse(
group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as GroupModel?,posts: freezed == posts ? _self.posts : posts // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}
/// Create a copy of GetGroupDetailsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupModelCopyWith<$Res>? get group {
    if (_self.group == null) {
    return null;
  }

  return $GroupModelCopyWith<$Res>(_self.group!, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of GetGroupDetailsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<$Res>? get posts {
    if (_self.posts == null) {
    return null;
  }

  return $GetPostsCommunityDataModelResponseCopyWith<$Res>(_self.posts!, (value) {
    return _then(_self.copyWith(posts: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetGroupDetailsInCommunityDataModelResponse].
extension GetGroupDetailsInCommunityDataModelResponsePatterns on GetGroupDetailsInCommunityDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetGroupDetailsInCommunityDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetGroupDetailsInCommunityDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetGroupDetailsInCommunityDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GroupModel? group,  GetPostsCommunityDataModelResponse? posts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityDataModelResponse() when $default != null:
return $default(_that.group,_that.posts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GroupModel? group,  GetPostsCommunityDataModelResponse? posts)  $default,) {final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityDataModelResponse():
return $default(_that.group,_that.posts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GroupModel? group,  GetPostsCommunityDataModelResponse? posts)?  $default,) {final _that = this;
switch (_that) {
case _GetGroupDetailsInCommunityDataModelResponse() when $default != null:
return $default(_that.group,_that.posts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetGroupDetailsInCommunityDataModelResponse implements GetGroupDetailsInCommunityDataModelResponse {
  const _GetGroupDetailsInCommunityDataModelResponse({this.group, this.posts});
  factory _GetGroupDetailsInCommunityDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetGroupDetailsInCommunityDataModelResponseFromJson(json);

@override final  GroupModel? group;
@override final  GetPostsCommunityDataModelResponse? posts;

/// Create a copy of GetGroupDetailsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetGroupDetailsInCommunityDataModelResponseCopyWith<_GetGroupDetailsInCommunityDataModelResponse> get copyWith => __$GetGroupDetailsInCommunityDataModelResponseCopyWithImpl<_GetGroupDetailsInCommunityDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetGroupDetailsInCommunityDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetGroupDetailsInCommunityDataModelResponse&&(identical(other.group, group) || other.group == group)&&(identical(other.posts, posts) || other.posts == posts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,group,posts);
}

@override
String toString() {
    return 'GetGroupDetailsInCommunityDataModelResponse(group: $group, posts: $posts)';
}


}

/// @nodoc
abstract mixin class _$GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res> implements $GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res> {
  factory _$GetGroupDetailsInCommunityDataModelResponseCopyWith(_GetGroupDetailsInCommunityDataModelResponse value, $Res Function(_GetGroupDetailsInCommunityDataModelResponse) _then) = __$GetGroupDetailsInCommunityDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 GroupModel? group, GetPostsCommunityDataModelResponse? posts
});


@override $GroupModelCopyWith<$Res>? get group;@override $GetPostsCommunityDataModelResponseCopyWith<$Res>? get posts;

}
/// @nodoc
class __$GetGroupDetailsInCommunityDataModelResponseCopyWithImpl<$Res>
    implements _$GetGroupDetailsInCommunityDataModelResponseCopyWith<$Res> {
  __$GetGroupDetailsInCommunityDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetGroupDetailsInCommunityDataModelResponse _self;
  final $Res Function(_GetGroupDetailsInCommunityDataModelResponse) _then;

/// Create a copy of GetGroupDetailsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? group = freezed,Object? posts = freezed,}) {
  return _then(_GetGroupDetailsInCommunityDataModelResponse(
group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as GroupModel?,posts: freezed == posts ? _self.posts : posts // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}

/// Create a copy of GetGroupDetailsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupModelCopyWith<$Res>? get group {
    if (_self.group == null) {
    return null;
  }

  return $GroupModelCopyWith<$Res>(_self.group!, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of GetGroupDetailsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<$Res>? get posts {
    if (_self.posts == null) {
    return null;
  }

  return $GetPostsCommunityDataModelResponseCopyWith<$Res>(_self.posts!, (value) {
    return _then(_self.copyWith(posts: value));
  });
}
}

// dart format on
