// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_groups_tab_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetGroupsTabModelResponse {

 LatestGroupsData? get data; String? get message;
/// Create a copy of GetGroupsTabModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetGroupsTabModelResponseCopyWith<GetGroupsTabModelResponse> get copyWith => _$GetGroupsTabModelResponseCopyWithImpl<GetGroupsTabModelResponse>(this as GetGroupsTabModelResponse, _$identity);

  /// Serializes this GetGroupsTabModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetGroupsTabModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetGroupsTabModelResponse&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetGroupsTabModelResponse;
  return Object.hash(runtimeType,_this.data,_this.message);
}

@override
String toString() {
  final _this = this as GetGroupsTabModelResponse;
  return 'GetGroupsTabModelResponse(data: ${_this.data}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $GetGroupsTabModelResponseCopyWith<$Res>  {
  factory $GetGroupsTabModelResponseCopyWith(GetGroupsTabModelResponse value, $Res Function(GetGroupsTabModelResponse) _then) = _$GetGroupsTabModelResponseCopyWithImpl;
@useResult
$Res call({
 LatestGroupsData? data, String? message
});


$LatestGroupsDataCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetGroupsTabModelResponseCopyWithImpl<$Res>
    implements $GetGroupsTabModelResponseCopyWith<$Res> {
  _$GetGroupsTabModelResponseCopyWithImpl(this._self, this._then);

  final GetGroupsTabModelResponse _self;
  final $Res Function(GetGroupsTabModelResponse) _then;

/// Create a copy of GetGroupsTabModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,Object? message = freezed,}) {
  return _then(GetGroupsTabModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LatestGroupsData?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GetGroupsTabModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LatestGroupsDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $LatestGroupsDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetGroupsTabModelResponse].
extension GetGroupsTabModelResponsePatterns on GetGroupsTabModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetGroupsTabModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetGroupsTabModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetGroupsTabModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetGroupsTabModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetGroupsTabModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetGroupsTabModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LatestGroupsData? data,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetGroupsTabModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LatestGroupsData? data,  String? message)  $default,) {final _that = this;
switch (_that) {
case _GetGroupsTabModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LatestGroupsData? data,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _GetGroupsTabModelResponse() when $default != null:
return $default(_that.data,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetGroupsTabModelResponse implements GetGroupsTabModelResponse {
  const _GetGroupsTabModelResponse({this.data, this.message});
  factory _GetGroupsTabModelResponse.fromJson(Map<String, dynamic> json) => _$GetGroupsTabModelResponseFromJson(json);

@override final  LatestGroupsData? data;
@override final  String? message;

/// Create a copy of GetGroupsTabModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetGroupsTabModelResponseCopyWith<_GetGroupsTabModelResponse> get copyWith => __$GetGroupsTabModelResponseCopyWithImpl<_GetGroupsTabModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetGroupsTabModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetGroupsTabModelResponse&&(identical(other.data, data) || other.data == data)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data,message);
}

@override
String toString() {
    return 'GetGroupsTabModelResponse(data: $data, message: $message)';
}


}

/// @nodoc
abstract mixin class _$GetGroupsTabModelResponseCopyWith<$Res> implements $GetGroupsTabModelResponseCopyWith<$Res> {
  factory _$GetGroupsTabModelResponseCopyWith(_GetGroupsTabModelResponse value, $Res Function(_GetGroupsTabModelResponse) _then) = __$GetGroupsTabModelResponseCopyWithImpl;
@override @useResult
$Res call({
 LatestGroupsData? data, String? message
});


@override $LatestGroupsDataCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetGroupsTabModelResponseCopyWithImpl<$Res>
    implements _$GetGroupsTabModelResponseCopyWith<$Res> {
  __$GetGroupsTabModelResponseCopyWithImpl(this._self, this._then);

  final _GetGroupsTabModelResponse _self;
  final $Res Function(_GetGroupsTabModelResponse) _then;

/// Create a copy of GetGroupsTabModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,Object? message = freezed,}) {
  return _then(_GetGroupsTabModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LatestGroupsData?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GetGroupsTabModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LatestGroupsDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $LatestGroupsDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$LatestGroupsData {

@JsonKey(name: 'latest_groups') List<GroupModel>? get latestGroups;@JsonKey(name: 'random_posts') GetPostsCommunityDataModelResponse? get randomPosts;
/// Create a copy of LatestGroupsData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LatestGroupsDataCopyWith<LatestGroupsData> get copyWith => _$LatestGroupsDataCopyWithImpl<LatestGroupsData>(this as LatestGroupsData, _$identity);

  /// Serializes this LatestGroupsData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LatestGroupsData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LatestGroupsData&&const DeepCollectionEquality().equals(other.latestGroups, _this.latestGroups)&&(identical(other.randomPosts, _this.randomPosts) || other.randomPosts == _this.randomPosts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LatestGroupsData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.latestGroups),_this.randomPosts);
}

@override
String toString() {
  final _this = this as LatestGroupsData;
  return 'LatestGroupsData(latestGroups: ${_this.latestGroups}, randomPosts: ${_this.randomPosts})';
}


}

/// @nodoc
abstract mixin class $LatestGroupsDataCopyWith<$Res>  {
  factory $LatestGroupsDataCopyWith(LatestGroupsData value, $Res Function(LatestGroupsData) _then) = _$LatestGroupsDataCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'latest_groups') List<GroupModel>? latestGroups,@JsonKey(name: 'random_posts') GetPostsCommunityDataModelResponse? randomPosts
});


$GetPostsCommunityDataModelResponseCopyWith<$Res>? get randomPosts;

}
/// @nodoc
class _$LatestGroupsDataCopyWithImpl<$Res>
    implements $LatestGroupsDataCopyWith<$Res> {
  _$LatestGroupsDataCopyWithImpl(this._self, this._then);

  final LatestGroupsData _self;
  final $Res Function(LatestGroupsData) _then;

/// Create a copy of LatestGroupsData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? latestGroups = freezed,Object? randomPosts = freezed,}) {
  return _then(LatestGroupsData(
latestGroups: freezed == latestGroups ? _self.latestGroups : latestGroups // ignore: cast_nullable_to_non_nullable
as List<GroupModel>?,randomPosts: freezed == randomPosts ? _self.randomPosts : randomPosts // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}
/// Create a copy of LatestGroupsData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<$Res>? get randomPosts {
    if (_self.randomPosts == null) {
    return null;
  }

  return $GetPostsCommunityDataModelResponseCopyWith<$Res>(_self.randomPosts!, (value) {
    return _then(_self.copyWith(randomPosts: value));
  });
}
}


/// Adds pattern-matching-related methods to [LatestGroupsData].
extension LatestGroupsDataPatterns on LatestGroupsData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LatestGroupsData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LatestGroupsData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LatestGroupsData value)  $default,){
final _that = this;
switch (_that) {
case _LatestGroupsData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LatestGroupsData value)?  $default,){
final _that = this;
switch (_that) {
case _LatestGroupsData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'latest_groups')  List<GroupModel>? latestGroups, @JsonKey(name: 'random_posts')  GetPostsCommunityDataModelResponse? randomPosts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LatestGroupsData() when $default != null:
return $default(_that.latestGroups,_that.randomPosts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'latest_groups')  List<GroupModel>? latestGroups, @JsonKey(name: 'random_posts')  GetPostsCommunityDataModelResponse? randomPosts)  $default,) {final _that = this;
switch (_that) {
case _LatestGroupsData():
return $default(_that.latestGroups,_that.randomPosts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'latest_groups')  List<GroupModel>? latestGroups, @JsonKey(name: 'random_posts')  GetPostsCommunityDataModelResponse? randomPosts)?  $default,) {final _that = this;
switch (_that) {
case _LatestGroupsData() when $default != null:
return $default(_that.latestGroups,_that.randomPosts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LatestGroupsData implements LatestGroupsData {
  const _LatestGroupsData({@JsonKey(name: 'latest_groups')  List<GroupModel>? latestGroups, @JsonKey(name: 'random_posts') this.randomPosts}): _latestGroups = latestGroups;
  factory _LatestGroupsData.fromJson(Map<String, dynamic> json) => _$LatestGroupsDataFromJson(json);

 final  List<GroupModel>? _latestGroups;
@override@JsonKey(name: 'latest_groups') List<GroupModel>? get latestGroups {
  final value = _latestGroups;
  if (value == null) return null;
  if (_latestGroups is EqualUnmodifiableListView) return _latestGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'random_posts') final  GetPostsCommunityDataModelResponse? randomPosts;

/// Create a copy of LatestGroupsData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LatestGroupsDataCopyWith<_LatestGroupsData> get copyWith => __$LatestGroupsDataCopyWithImpl<_LatestGroupsData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LatestGroupsDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LatestGroupsData&&const DeepCollectionEquality().equals(other.latestGroups, _latestGroups)&&(identical(other.randomPosts, randomPosts) || other.randomPosts == randomPosts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_latestGroups),randomPosts);
}

@override
String toString() {
    return 'LatestGroupsData(latestGroups: $latestGroups, randomPosts: $randomPosts)';
}


}

/// @nodoc
abstract mixin class _$LatestGroupsDataCopyWith<$Res> implements $LatestGroupsDataCopyWith<$Res> {
  factory _$LatestGroupsDataCopyWith(_LatestGroupsData value, $Res Function(_LatestGroupsData) _then) = __$LatestGroupsDataCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'latest_groups') List<GroupModel>? latestGroups,@JsonKey(name: 'random_posts') GetPostsCommunityDataModelResponse? randomPosts
});


@override $GetPostsCommunityDataModelResponseCopyWith<$Res>? get randomPosts;

}
/// @nodoc
class __$LatestGroupsDataCopyWithImpl<$Res>
    implements _$LatestGroupsDataCopyWith<$Res> {
  __$LatestGroupsDataCopyWithImpl(this._self, this._then);

  final _LatestGroupsData _self;
  final $Res Function(_LatestGroupsData) _then;

/// Create a copy of LatestGroupsData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? latestGroups = freezed,Object? randomPosts = freezed,}) {
  return _then(_LatestGroupsData(
latestGroups: freezed == latestGroups ? _self._latestGroups : latestGroups // ignore: cast_nullable_to_non_nullable
as List<GroupModel>?,randomPosts: freezed == randomPosts ? _self.randomPosts : randomPosts // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}

/// Create a copy of LatestGroupsData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<$Res>? get randomPosts {
    if (_self.randomPosts == null) {
    return null;
  }

  return $GetPostsCommunityDataModelResponseCopyWith<$Res>(_self.randomPosts!, (value) {
    return _then(_self.copyWith(randomPosts: value));
  });
}
}


/// @nodoc
mixin _$GroupModel {

 int? get id; String? get name; String? get description;@JsonKey(name: 'header_picture') String? get headerPicture;@JsonKey(name: 'group_image') String? get groupImage;@JsonKey(name: 'has_pending_invitations') bool? get isHasPendingInvitations; String? get privacy;@JsonKey(name: 'owner_id') int? get ownerId;@JsonKey(name: 'invitation_id') int? get invitationId;@JsonKey(name: 'member_count') int? get memberCount;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;@JsonKey(name: 'user_status') String? get userStatus; DoctorModel? get owner;/// Who sent the invitation, with the whole name in [DoctorModel.firstName]
/// (v4 invitations only).
@JsonKey(name: 'invited_by') DoctorModel? get invitedBy;
/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupModelCopyWith<GroupModel> get copyWith => _$GroupModelCopyWithImpl<GroupModel>(this as GroupModel, _$identity);

  /// Serializes this GroupModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GroupModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.headerPicture, _this.headerPicture) || other.headerPicture == _this.headerPicture)&&(identical(other.groupImage, _this.groupImage) || other.groupImage == _this.groupImage)&&(identical(other.isHasPendingInvitations, _this.isHasPendingInvitations) || other.isHasPendingInvitations == _this.isHasPendingInvitations)&&(identical(other.privacy, _this.privacy) || other.privacy == _this.privacy)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.invitationId, _this.invitationId) || other.invitationId == _this.invitationId)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.userStatus, _this.userStatus) || other.userStatus == _this.userStatus)&&(identical(other.owner, _this.owner) || other.owner == _this.owner)&&(identical(other.invitedBy, _this.invitedBy) || other.invitedBy == _this.invitedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.description,_this.headerPicture,_this.groupImage,_this.isHasPendingInvitations,_this.privacy,_this.ownerId,_this.invitationId,_this.memberCount,_this.createdAt,_this.updatedAt,_this.userStatus,_this.owner,_this.invitedBy);
}

@override
String toString() {
  final _this = this as GroupModel;
  return 'GroupModel(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, headerPicture: ${_this.headerPicture}, groupImage: ${_this.groupImage}, isHasPendingInvitations: ${_this.isHasPendingInvitations}, privacy: ${_this.privacy}, ownerId: ${_this.ownerId}, invitationId: ${_this.invitationId}, memberCount: ${_this.memberCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, userStatus: ${_this.userStatus}, owner: ${_this.owner}, invitedBy: ${_this.invitedBy})';
}


}

/// @nodoc
abstract mixin class $GroupModelCopyWith<$Res>  {
  factory $GroupModelCopyWith(GroupModel value, $Res Function(GroupModel) _then) = _$GroupModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, String? description,@JsonKey(name: 'header_picture') String? headerPicture,@JsonKey(name: 'group_image') String? groupImage,@JsonKey(name: 'has_pending_invitations') bool? isHasPendingInvitations, String? privacy,@JsonKey(name: 'owner_id') int? ownerId,@JsonKey(name: 'invitation_id') int? invitationId,@JsonKey(name: 'member_count') int? memberCount,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'user_status') String? userStatus, DoctorModel? owner,@JsonKey(name: 'invited_by') DoctorModel? invitedBy
});


$DoctorModelCopyWith<$Res>? get owner;$DoctorModelCopyWith<$Res>? get invitedBy;

}
/// @nodoc
class _$GroupModelCopyWithImpl<$Res>
    implements $GroupModelCopyWith<$Res> {
  _$GroupModelCopyWithImpl(this._self, this._then);

  final GroupModel _self;
  final $Res Function(GroupModel) _then;

/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? description = freezed,Object? headerPicture = freezed,Object? groupImage = freezed,Object? isHasPendingInvitations = freezed,Object? privacy = freezed,Object? ownerId = freezed,Object? invitationId = freezed,Object? memberCount = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? userStatus = freezed,Object? owner = freezed,Object? invitedBy = freezed,}) {
  return _then(GroupModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,headerPicture: freezed == headerPicture ? _self.headerPicture : headerPicture // ignore: cast_nullable_to_non_nullable
as String?,groupImage: freezed == groupImage ? _self.groupImage : groupImage // ignore: cast_nullable_to_non_nullable
as String?,isHasPendingInvitations: freezed == isHasPendingInvitations ? _self.isHasPendingInvitations : isHasPendingInvitations // ignore: cast_nullable_to_non_nullable
as bool?,privacy: freezed == privacy ? _self.privacy : privacy // ignore: cast_nullable_to_non_nullable
as String?,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as int?,invitationId: freezed == invitationId ? _self.invitationId : invitationId // ignore: cast_nullable_to_non_nullable
as int?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,userStatus: freezed == userStatus ? _self.userStatus : userStatus // ignore: cast_nullable_to_non_nullable
as String?,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as DoctorModel?,invitedBy: freezed == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as DoctorModel?,
  ));
}
/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get owner {
    if (_self.owner == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.owner!, (value) {
    return _then(_self.copyWith(owner: value));
  });
}/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get invitedBy {
    if (_self.invitedBy == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.invitedBy!, (value) {
    return _then(_self.copyWith(invitedBy: value));
  });
}
}


/// Adds pattern-matching-related methods to [GroupModel].
extension GroupModelPatterns on GroupModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupModel value)  $default,){
final _that = this;
switch (_that) {
case _GroupModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupModel value)?  $default,){
final _that = this;
switch (_that) {
case _GroupModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  String? description, @JsonKey(name: 'header_picture')  String? headerPicture, @JsonKey(name: 'group_image')  String? groupImage, @JsonKey(name: 'has_pending_invitations')  bool? isHasPendingInvitations,  String? privacy, @JsonKey(name: 'owner_id')  int? ownerId, @JsonKey(name: 'invitation_id')  int? invitationId, @JsonKey(name: 'member_count')  int? memberCount, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'user_status')  String? userStatus,  DoctorModel? owner, @JsonKey(name: 'invited_by')  DoctorModel? invitedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupModel() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.headerPicture,_that.groupImage,_that.isHasPendingInvitations,_that.privacy,_that.ownerId,_that.invitationId,_that.memberCount,_that.createdAt,_that.updatedAt,_that.userStatus,_that.owner,_that.invitedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  String? description, @JsonKey(name: 'header_picture')  String? headerPicture, @JsonKey(name: 'group_image')  String? groupImage, @JsonKey(name: 'has_pending_invitations')  bool? isHasPendingInvitations,  String? privacy, @JsonKey(name: 'owner_id')  int? ownerId, @JsonKey(name: 'invitation_id')  int? invitationId, @JsonKey(name: 'member_count')  int? memberCount, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'user_status')  String? userStatus,  DoctorModel? owner, @JsonKey(name: 'invited_by')  DoctorModel? invitedBy)  $default,) {final _that = this;
switch (_that) {
case _GroupModel():
return $default(_that.id,_that.name,_that.description,_that.headerPicture,_that.groupImage,_that.isHasPendingInvitations,_that.privacy,_that.ownerId,_that.invitationId,_that.memberCount,_that.createdAt,_that.updatedAt,_that.userStatus,_that.owner,_that.invitedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  String? description, @JsonKey(name: 'header_picture')  String? headerPicture, @JsonKey(name: 'group_image')  String? groupImage, @JsonKey(name: 'has_pending_invitations')  bool? isHasPendingInvitations,  String? privacy, @JsonKey(name: 'owner_id')  int? ownerId, @JsonKey(name: 'invitation_id')  int? invitationId, @JsonKey(name: 'member_count')  int? memberCount, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'user_status')  String? userStatus,  DoctorModel? owner, @JsonKey(name: 'invited_by')  DoctorModel? invitedBy)?  $default,) {final _that = this;
switch (_that) {
case _GroupModel() when $default != null:
return $default(_that.id,_that.name,_that.description,_that.headerPicture,_that.groupImage,_that.isHasPendingInvitations,_that.privacy,_that.ownerId,_that.invitationId,_that.memberCount,_that.createdAt,_that.updatedAt,_that.userStatus,_that.owner,_that.invitedBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GroupModel implements GroupModel {
  const _GroupModel({this.id, this.name, this.description, @JsonKey(name: 'header_picture') this.headerPicture, @JsonKey(name: 'group_image') this.groupImage, @JsonKey(name: 'has_pending_invitations') this.isHasPendingInvitations, this.privacy, @JsonKey(name: 'owner_id') this.ownerId, @JsonKey(name: 'invitation_id') this.invitationId, @JsonKey(name: 'member_count') this.memberCount, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'user_status') this.userStatus, this.owner, @JsonKey(name: 'invited_by') this.invitedBy});
  factory _GroupModel.fromJson(Map<String, dynamic> json) => _$GroupModelFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  String? description;
@override@JsonKey(name: 'header_picture') final  String? headerPicture;
@override@JsonKey(name: 'group_image') final  String? groupImage;
@override@JsonKey(name: 'has_pending_invitations') final  bool? isHasPendingInvitations;
@override final  String? privacy;
@override@JsonKey(name: 'owner_id') final  int? ownerId;
@override@JsonKey(name: 'invitation_id') final  int? invitationId;
@override@JsonKey(name: 'member_count') final  int? memberCount;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override@JsonKey(name: 'user_status') final  String? userStatus;
@override final  DoctorModel? owner;
/// Who sent the invitation, with the whole name in [DoctorModel.firstName]
/// (v4 invitations only).
@override@JsonKey(name: 'invited_by') final  DoctorModel? invitedBy;

/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupModelCopyWith<_GroupModel> get copyWith => __$GroupModelCopyWithImpl<_GroupModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GroupModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.headerPicture, headerPicture) || other.headerPicture == headerPicture)&&(identical(other.groupImage, groupImage) || other.groupImage == groupImage)&&(identical(other.isHasPendingInvitations, isHasPendingInvitations) || other.isHasPendingInvitations == isHasPendingInvitations)&&(identical(other.privacy, privacy) || other.privacy == privacy)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.invitationId, invitationId) || other.invitationId == invitationId)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.userStatus, userStatus) || other.userStatus == userStatus)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.invitedBy, invitedBy) || other.invitedBy == invitedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,description,headerPicture,groupImage,isHasPendingInvitations,privacy,ownerId,invitationId,memberCount,createdAt,updatedAt,userStatus,owner,invitedBy);
}

@override
String toString() {
    return 'GroupModel(id: $id, name: $name, description: $description, headerPicture: $headerPicture, groupImage: $groupImage, isHasPendingInvitations: $isHasPendingInvitations, privacy: $privacy, ownerId: $ownerId, invitationId: $invitationId, memberCount: $memberCount, createdAt: $createdAt, updatedAt: $updatedAt, userStatus: $userStatus, owner: $owner, invitedBy: $invitedBy)';
}


}

/// @nodoc
abstract mixin class _$GroupModelCopyWith<$Res> implements $GroupModelCopyWith<$Res> {
  factory _$GroupModelCopyWith(_GroupModel value, $Res Function(_GroupModel) _then) = __$GroupModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, String? description,@JsonKey(name: 'header_picture') String? headerPicture,@JsonKey(name: 'group_image') String? groupImage,@JsonKey(name: 'has_pending_invitations') bool? isHasPendingInvitations, String? privacy,@JsonKey(name: 'owner_id') int? ownerId,@JsonKey(name: 'invitation_id') int? invitationId,@JsonKey(name: 'member_count') int? memberCount,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'user_status') String? userStatus, DoctorModel? owner,@JsonKey(name: 'invited_by') DoctorModel? invitedBy
});


@override $DoctorModelCopyWith<$Res>? get owner;@override $DoctorModelCopyWith<$Res>? get invitedBy;

}
/// @nodoc
class __$GroupModelCopyWithImpl<$Res>
    implements _$GroupModelCopyWith<$Res> {
  __$GroupModelCopyWithImpl(this._self, this._then);

  final _GroupModel _self;
  final $Res Function(_GroupModel) _then;

/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? description = freezed,Object? headerPicture = freezed,Object? groupImage = freezed,Object? isHasPendingInvitations = freezed,Object? privacy = freezed,Object? ownerId = freezed,Object? invitationId = freezed,Object? memberCount = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? userStatus = freezed,Object? owner = freezed,Object? invitedBy = freezed,}) {
  return _then(_GroupModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,headerPicture: freezed == headerPicture ? _self.headerPicture : headerPicture // ignore: cast_nullable_to_non_nullable
as String?,groupImage: freezed == groupImage ? _self.groupImage : groupImage // ignore: cast_nullable_to_non_nullable
as String?,isHasPendingInvitations: freezed == isHasPendingInvitations ? _self.isHasPendingInvitations : isHasPendingInvitations // ignore: cast_nullable_to_non_nullable
as bool?,privacy: freezed == privacy ? _self.privacy : privacy // ignore: cast_nullable_to_non_nullable
as String?,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as int?,invitationId: freezed == invitationId ? _self.invitationId : invitationId // ignore: cast_nullable_to_non_nullable
as int?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,userStatus: freezed == userStatus ? _self.userStatus : userStatus // ignore: cast_nullable_to_non_nullable
as String?,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as DoctorModel?,invitedBy: freezed == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as DoctorModel?,
  ));
}

/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get owner {
    if (_self.owner == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.owner!, (value) {
    return _then(_self.copyWith(owner: value));
  });
}/// Create a copy of GroupModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get invitedBy {
    if (_self.invitedBy == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.invitedBy!, (value) {
    return _then(_self.copyWith(invitedBy: value));
  });
}
}

// dart format on
