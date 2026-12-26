// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_achievements_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetAchievementsModelResponse {

 int? get id; String? get name; String? get description; String? get score; String? get image;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of GetAchievementsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAchievementsModelResponseCopyWith<GetAchievementsModelResponse> get copyWith => _$GetAchievementsModelResponseCopyWithImpl<GetAchievementsModelResponse>(this as GetAchievementsModelResponse, _$identity);

  /// Serializes this GetAchievementsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAchievementsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAchievementsModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAchievementsModelResponse;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.score,_this.image,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as GetAchievementsModelResponse;
  return 'GetAchievementsModelResponse(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, score: ${_this.score}, image: ${_this.image}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $GetAchievementsModelResponseCopyWith<$Res>  {
  factory $GetAchievementsModelResponseCopyWith(GetAchievementsModelResponse value, $Res Function(GetAchievementsModelResponse) _then) = _$GetAchievementsModelResponseCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, String? description, String? score, String? image,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class _$GetAchievementsModelResponseCopyWithImpl<$Res>
    implements $GetAchievementsModelResponseCopyWith<$Res> {
  _$GetAchievementsModelResponseCopyWithImpl(this._self, this._then);

  final GetAchievementsModelResponse _self;
  final $Res Function(GetAchievementsModelResponse) _then;

/// Create a copy of GetAchievementsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? description = freezed,Object? score = freezed,Object? image = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(GetAchievementsModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetAchievementsModelResponse].
extension GetAchievementsModelResponsePatterns on GetAchievementsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAchievementsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAchievementsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAchievementsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAchievementsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAchievementsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAchievementsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  String? description,  String? score,  String? image, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetAchievementsModelResponse() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.score,_that.image,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  String? description,  String? score,  String? image, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _GetAchievementsModelResponse():
return $default(_that.id,_that.name,_that.description,_that.score,_that.image,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  String? description,  String? score,  String? image, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _GetAchievementsModelResponse() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.score,_that.image,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAchievementsModelResponse implements GetAchievementsModelResponse {
  const _GetAchievementsModelResponse({this.id, this.name, this.description, this.score, this.image, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _GetAchievementsModelResponse.fromJson(Map<String, dynamic> json) => _$GetAchievementsModelResponseFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  String? description;
@override final  String? score;
@override final  String? image;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of GetAchievementsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAchievementsModelResponseCopyWith<_GetAchievementsModelResponse> get copyWith => __$GetAchievementsModelResponseCopyWithImpl<_GetAchievementsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAchievementsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAchievementsModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.score, score) || other.score == score)&&(identical(other.image, image) || other.image == image)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,score,image,createdAt,updatedAt);
}

@override
String toString() {
    return 'GetAchievementsModelResponse(id: $id, name: $name, description: $description, score: $score, image: $image, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$GetAchievementsModelResponseCopyWith<$Res> implements $GetAchievementsModelResponseCopyWith<$Res> {
  factory _$GetAchievementsModelResponseCopyWith(_GetAchievementsModelResponse value, $Res Function(_GetAchievementsModelResponse) _then) = __$GetAchievementsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, String? description, String? score, String? image,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class __$GetAchievementsModelResponseCopyWithImpl<$Res>
    implements _$GetAchievementsModelResponseCopyWith<$Res> {
  __$GetAchievementsModelResponseCopyWithImpl(this._self, this._then);

  final _GetAchievementsModelResponse _self;
  final $Res Function(_GetAchievementsModelResponse) _then;

/// Create a copy of GetAchievementsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? description = freezed,Object? score = freezed,Object? image = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_GetAchievementsModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PivotAchievementsModelResponse {

@JsonKey(name: 'user_id') String? get userId;@JsonKey(name: 'achievement_id') String? get achievementId; String? get achieved;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of PivotAchievementsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PivotAchievementsModelResponseCopyWith<PivotAchievementsModelResponse> get copyWith => _$PivotAchievementsModelResponseCopyWithImpl<PivotAchievementsModelResponse>(this as PivotAchievementsModelResponse, _$identity);

  /// Serializes this PivotAchievementsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PivotAchievementsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PivotAchievementsModelResponse&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.achievementId, _this.achievementId) || other.achievementId == _this.achievementId)&&(identical(other.achieved, _this.achieved) || other.achieved == _this.achieved)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PivotAchievementsModelResponse;
  return Object.hash(runtimeType,_this.userId,_this.achievementId,_this.achieved,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as PivotAchievementsModelResponse;
  return 'PivotAchievementsModelResponse(userId: ${_this.userId}, achievementId: ${_this.achievementId}, achieved: ${_this.achieved}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PivotAchievementsModelResponseCopyWith<$Res>  {
  factory $PivotAchievementsModelResponseCopyWith(PivotAchievementsModelResponse value, $Res Function(PivotAchievementsModelResponse) _then) = _$PivotAchievementsModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'user_id') String? userId,@JsonKey(name: 'achievement_id') String? achievementId, String? achieved,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class _$PivotAchievementsModelResponseCopyWithImpl<$Res>
    implements $PivotAchievementsModelResponseCopyWith<$Res> {
  _$PivotAchievementsModelResponseCopyWithImpl(this._self, this._then);

  final PivotAchievementsModelResponse _self;
  final $Res Function(PivotAchievementsModelResponse) _then;

/// Create a copy of PivotAchievementsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = freezed,Object? achievementId = freezed,Object? achieved = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(PivotAchievementsModelResponse(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,achievementId: freezed == achievementId ? _self.achievementId : achievementId // ignore: cast_nullable_to_non_nullable
as String?,achieved: freezed == achieved ? _self.achieved : achieved // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PivotAchievementsModelResponse].
extension PivotAchievementsModelResponsePatterns on PivotAchievementsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PivotAchievementsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PivotAchievementsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PivotAchievementsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _PivotAchievementsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PivotAchievementsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PivotAchievementsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'achievement_id')  String? achievementId,  String? achieved, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PivotAchievementsModelResponse() when $default != null:
return $default(_that.userId,_that.achievementId,_that.achieved,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'achievement_id')  String? achievementId,  String? achieved, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PivotAchievementsModelResponse():
return $default(_that.userId,_that.achievementId,_that.achieved,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'user_id')  String? userId, @JsonKey(name: 'achievement_id')  String? achievementId,  String? achieved, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PivotAchievementsModelResponse() when $default != null:
return $default(_that.userId,_that.achievementId,_that.achieved,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PivotAchievementsModelResponse implements PivotAchievementsModelResponse {
  const _PivotAchievementsModelResponse({@JsonKey(name: 'user_id') this.userId, @JsonKey(name: 'achievement_id') this.achievementId, this.achieved, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _PivotAchievementsModelResponse.fromJson(Map<String, dynamic> json) => _$PivotAchievementsModelResponseFromJson(json);

@override@JsonKey(name: 'user_id') final  String? userId;
@override@JsonKey(name: 'achievement_id') final  String? achievementId;
@override final  String? achieved;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of PivotAchievementsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PivotAchievementsModelResponseCopyWith<_PivotAchievementsModelResponse> get copyWith => __$PivotAchievementsModelResponseCopyWithImpl<_PivotAchievementsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PivotAchievementsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PivotAchievementsModelResponse&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.achievementId, achievementId) || other.achievementId == achievementId)&&(identical(other.achieved, achieved) || other.achieved == achieved)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,userId,achievementId,achieved,createdAt,updatedAt);
}

@override
String toString() {
    return 'PivotAchievementsModelResponse(userId: $userId, achievementId: $achievementId, achieved: $achieved, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PivotAchievementsModelResponseCopyWith<$Res> implements $PivotAchievementsModelResponseCopyWith<$Res> {
  factory _$PivotAchievementsModelResponseCopyWith(_PivotAchievementsModelResponse value, $Res Function(_PivotAchievementsModelResponse) _then) = __$PivotAchievementsModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'user_id') String? userId,@JsonKey(name: 'achievement_id') String? achievementId, String? achieved,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class __$PivotAchievementsModelResponseCopyWithImpl<$Res>
    implements _$PivotAchievementsModelResponseCopyWith<$Res> {
  __$PivotAchievementsModelResponseCopyWithImpl(this._self, this._then);

  final _PivotAchievementsModelResponse _self;
  final $Res Function(_PivotAchievementsModelResponse) _then;

/// Create a copy of PivotAchievementsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = freezed,Object? achievementId = freezed,Object? achieved = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_PivotAchievementsModelResponse(
userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,achievementId: freezed == achievementId ? _self.achievementId : achievementId // ignore: cast_nullable_to_non_nullable
as String?,achieved: freezed == achieved ? _self.achieved : achieved // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
