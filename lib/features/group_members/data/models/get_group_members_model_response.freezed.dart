// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_group_members_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetGroupMembersModelResponse {

 GetGroupMembersDataModelResponse? get data;
/// Create a copy of GetGroupMembersModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetGroupMembersModelResponseCopyWith<GetGroupMembersModelResponse> get copyWith => _$GetGroupMembersModelResponseCopyWithImpl<GetGroupMembersModelResponse>(this as GetGroupMembersModelResponse, _$identity);

  /// Serializes this GetGroupMembersModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetGroupMembersModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetGroupMembersModelResponse&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetGroupMembersModelResponse;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as GetGroupMembersModelResponse;
  return 'GetGroupMembersModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetGroupMembersModelResponseCopyWith<$Res>  {
  factory $GetGroupMembersModelResponseCopyWith(GetGroupMembersModelResponse value, $Res Function(GetGroupMembersModelResponse) _then) = _$GetGroupMembersModelResponseCopyWithImpl;
@useResult
$Res call({
 GetGroupMembersDataModelResponse? data
});


$GetGroupMembersDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetGroupMembersModelResponseCopyWithImpl<$Res>
    implements $GetGroupMembersModelResponseCopyWith<$Res> {
  _$GetGroupMembersModelResponseCopyWithImpl(this._self, this._then);

  final GetGroupMembersModelResponse _self;
  final $Res Function(GetGroupMembersModelResponse) _then;

/// Create a copy of GetGroupMembersModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetGroupMembersModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetGroupMembersDataModelResponse?,
  ));
}
/// Create a copy of GetGroupMembersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetGroupMembersDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetGroupMembersDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetGroupMembersModelResponse].
extension GetGroupMembersModelResponsePatterns on GetGroupMembersModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetGroupMembersModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetGroupMembersModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetGroupMembersModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetGroupMembersModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetGroupMembersModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetGroupMembersModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GetGroupMembersDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetGroupMembersModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GetGroupMembersDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetGroupMembersModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GetGroupMembersDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetGroupMembersModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetGroupMembersModelResponse implements GetGroupMembersModelResponse {
  const _GetGroupMembersModelResponse({this.data});
  factory _GetGroupMembersModelResponse.fromJson(Map<String, dynamic> json) => _$GetGroupMembersModelResponseFromJson(json);

@override final  GetGroupMembersDataModelResponse? data;

/// Create a copy of GetGroupMembersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetGroupMembersModelResponseCopyWith<_GetGroupMembersModelResponse> get copyWith => __$GetGroupMembersModelResponseCopyWithImpl<_GetGroupMembersModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetGroupMembersModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetGroupMembersModelResponse&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'GetGroupMembersModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetGroupMembersModelResponseCopyWith<$Res> implements $GetGroupMembersModelResponseCopyWith<$Res> {
  factory _$GetGroupMembersModelResponseCopyWith(_GetGroupMembersModelResponse value, $Res Function(_GetGroupMembersModelResponse) _then) = __$GetGroupMembersModelResponseCopyWithImpl;
@override @useResult
$Res call({
 GetGroupMembersDataModelResponse? data
});


@override $GetGroupMembersDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetGroupMembersModelResponseCopyWithImpl<$Res>
    implements _$GetGroupMembersModelResponseCopyWith<$Res> {
  __$GetGroupMembersModelResponseCopyWithImpl(this._self, this._then);

  final _GetGroupMembersModelResponse _self;
  final $Res Function(_GetGroupMembersModelResponse) _then;

/// Create a copy of GetGroupMembersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetGroupMembersModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetGroupMembersDataModelResponse?,
  ));
}

/// Create a copy of GetGroupMembersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetGroupMembersDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetGroupMembersDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$GetGroupMembersDataModelResponse {

 MembersDataModelResponse? get members;@JsonKey(name: 'pending_invitations') List<DoctorModel>? get pendingInvitations;
/// Create a copy of GetGroupMembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetGroupMembersDataModelResponseCopyWith<GetGroupMembersDataModelResponse> get copyWith => _$GetGroupMembersDataModelResponseCopyWithImpl<GetGroupMembersDataModelResponse>(this as GetGroupMembersDataModelResponse, _$identity);

  /// Serializes this GetGroupMembersDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetGroupMembersDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetGroupMembersDataModelResponse&&(identical(other.members, _this.members) || other.members == _this.members)&&const DeepCollectionEquality().equals(other.pendingInvitations, _this.pendingInvitations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetGroupMembersDataModelResponse;
  return Object.hash(runtimeType,_this.members,const DeepCollectionEquality().hash(_this.pendingInvitations));
}

@override
String toString() {
  final _this = this as GetGroupMembersDataModelResponse;
  return 'GetGroupMembersDataModelResponse(members: ${_this.members}, pendingInvitations: ${_this.pendingInvitations})';
}


}

/// @nodoc
abstract mixin class $GetGroupMembersDataModelResponseCopyWith<$Res>  {
  factory $GetGroupMembersDataModelResponseCopyWith(GetGroupMembersDataModelResponse value, $Res Function(GetGroupMembersDataModelResponse) _then) = _$GetGroupMembersDataModelResponseCopyWithImpl;
@useResult
$Res call({
 MembersDataModelResponse? members,@JsonKey(name: 'pending_invitations') List<DoctorModel>? pendingInvitations
});


$MembersDataModelResponseCopyWith<$Res>? get members;

}
/// @nodoc
class _$GetGroupMembersDataModelResponseCopyWithImpl<$Res>
    implements $GetGroupMembersDataModelResponseCopyWith<$Res> {
  _$GetGroupMembersDataModelResponseCopyWithImpl(this._self, this._then);

  final GetGroupMembersDataModelResponse _self;
  final $Res Function(GetGroupMembersDataModelResponse) _then;

/// Create a copy of GetGroupMembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? members = freezed,Object? pendingInvitations = freezed,}) {
  return _then(GetGroupMembersDataModelResponse(
members: freezed == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as MembersDataModelResponse?,pendingInvitations: freezed == pendingInvitations ? _self.pendingInvitations : pendingInvitations // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,
  ));
}
/// Create a copy of GetGroupMembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MembersDataModelResponseCopyWith<$Res>? get members {
    if (_self.members == null) {
    return null;
  }

  return $MembersDataModelResponseCopyWith<$Res>(_self.members!, (value) {
    return _then(_self.copyWith(members: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetGroupMembersDataModelResponse].
extension GetGroupMembersDataModelResponsePatterns on GetGroupMembersDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetGroupMembersDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetGroupMembersDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetGroupMembersDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetGroupMembersDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetGroupMembersDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetGroupMembersDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MembersDataModelResponse? members, @JsonKey(name: 'pending_invitations')  List<DoctorModel>? pendingInvitations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetGroupMembersDataModelResponse() when $default != null:
return $default(_that.members,_that.pendingInvitations);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MembersDataModelResponse? members, @JsonKey(name: 'pending_invitations')  List<DoctorModel>? pendingInvitations)  $default,) {final _that = this;
switch (_that) {
case _GetGroupMembersDataModelResponse():
return $default(_that.members,_that.pendingInvitations);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MembersDataModelResponse? members, @JsonKey(name: 'pending_invitations')  List<DoctorModel>? pendingInvitations)?  $default,) {final _that = this;
switch (_that) {
case _GetGroupMembersDataModelResponse() when $default != null:
return $default(_that.members,_that.pendingInvitations);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetGroupMembersDataModelResponse implements GetGroupMembersDataModelResponse {
  const _GetGroupMembersDataModelResponse({this.members, @JsonKey(name: 'pending_invitations')  List<DoctorModel>? pendingInvitations}): _pendingInvitations = pendingInvitations;
  factory _GetGroupMembersDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetGroupMembersDataModelResponseFromJson(json);

@override final  MembersDataModelResponse? members;
 final  List<DoctorModel>? _pendingInvitations;
@override@JsonKey(name: 'pending_invitations') List<DoctorModel>? get pendingInvitations {
  final value = _pendingInvitations;
  if (value == null) return null;
  if (_pendingInvitations is EqualUnmodifiableListView) return _pendingInvitations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetGroupMembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetGroupMembersDataModelResponseCopyWith<_GetGroupMembersDataModelResponse> get copyWith => __$GetGroupMembersDataModelResponseCopyWithImpl<_GetGroupMembersDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetGroupMembersDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetGroupMembersDataModelResponse&&(identical(other.members, members) || other.members == members)&&const DeepCollectionEquality().equals(other.pendingInvitations, _pendingInvitations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,members,const DeepCollectionEquality().hash(_pendingInvitations));
}

@override
String toString() {
    return 'GetGroupMembersDataModelResponse(members: $members, pendingInvitations: $pendingInvitations)';
}


}

/// @nodoc
abstract mixin class _$GetGroupMembersDataModelResponseCopyWith<$Res> implements $GetGroupMembersDataModelResponseCopyWith<$Res> {
  factory _$GetGroupMembersDataModelResponseCopyWith(_GetGroupMembersDataModelResponse value, $Res Function(_GetGroupMembersDataModelResponse) _then) = __$GetGroupMembersDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 MembersDataModelResponse? members,@JsonKey(name: 'pending_invitations') List<DoctorModel>? pendingInvitations
});


@override $MembersDataModelResponseCopyWith<$Res>? get members;

}
/// @nodoc
class __$GetGroupMembersDataModelResponseCopyWithImpl<$Res>
    implements _$GetGroupMembersDataModelResponseCopyWith<$Res> {
  __$GetGroupMembersDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetGroupMembersDataModelResponse _self;
  final $Res Function(_GetGroupMembersDataModelResponse) _then;

/// Create a copy of GetGroupMembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? members = freezed,Object? pendingInvitations = freezed,}) {
  return _then(_GetGroupMembersDataModelResponse(
members: freezed == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as MembersDataModelResponse?,pendingInvitations: freezed == pendingInvitations ? _self._pendingInvitations : pendingInvitations // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,
  ));
}

/// Create a copy of GetGroupMembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MembersDataModelResponseCopyWith<$Res>? get members {
    if (_self.members == null) {
    return null;
  }

  return $MembersDataModelResponseCopyWith<$Res>(_self.members!, (value) {
    return _then(_self.copyWith(members: value));
  });
}
}


/// @nodoc
mixin _$MembersDataModelResponse {

@JsonKey(name: 'current_page') int? get currentPage; List<DoctorModel>? get data;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl; List<Link>? get links;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path; int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of MembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MembersDataModelResponseCopyWith<MembersDataModelResponse> get copyWith => _$MembersDataModelResponseCopyWithImpl<MembersDataModelResponse>(this as MembersDataModelResponse, _$identity);

  /// Serializes this MembersDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MembersDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MembersDataModelResponse&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MembersDataModelResponse;
  return Object.hash(runtimeType,_this.currentPage,const DeepCollectionEquality().hash(_this.data),_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,const DeepCollectionEquality().hash(_this.links),_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as MembersDataModelResponse;
  return 'MembersDataModelResponse(currentPage: ${_this.currentPage}, data: ${_this.data}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, links: ${_this.links}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $MembersDataModelResponseCopyWith<$Res>  {
  factory $MembersDataModelResponseCopyWith(MembersDataModelResponse value, $Res Function(MembersDataModelResponse) _then) = _$MembersDataModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<DoctorModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$MembersDataModelResponseCopyWithImpl<$Res>
    implements $MembersDataModelResponseCopyWith<$Res> {
  _$MembersDataModelResponseCopyWithImpl(this._self, this._then);

  final MembersDataModelResponse _self;
  final $Res Function(MembersDataModelResponse) _then;

/// Create a copy of MembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(MembersDataModelResponse(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
as String?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,lastPageUrl: freezed == lastPageUrl ? _self.lastPageUrl : lastPageUrl // ignore: cast_nullable_to_non_nullable
as String?,links: freezed == links ? _self.links : links // ignore: cast_nullable_to_non_nullable
as List<Link>?,nextPageUrl: freezed == nextPageUrl ? _self.nextPageUrl : nextPageUrl // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,prevPageUrl: freezed == prevPageUrl ? _self.prevPageUrl : prevPageUrl // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [MembersDataModelResponse].
extension MembersDataModelResponsePatterns on MembersDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MembersDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MembersDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MembersDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _MembersDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MembersDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _MembersDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<DoctorModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MembersDataModelResponse() when $default != null:
return $default(_that.currentPage,_that.data,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<DoctorModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)  $default,) {final _that = this;
switch (_that) {
case _MembersDataModelResponse():
return $default(_that.currentPage,_that.data,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'current_page')  int? currentPage,  List<DoctorModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,) {final _that = this;
switch (_that) {
case _MembersDataModelResponse() when $default != null:
return $default(_that.currentPage,_that.data,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MembersDataModelResponse implements MembersDataModelResponse {
  const _MembersDataModelResponse({@JsonKey(name: 'current_page') this.currentPage,  List<DoctorModel>? data, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data,_links = links;
  factory _MembersDataModelResponse.fromJson(Map<String, dynamic> json) => _$MembersDataModelResponseFromJson(json);

@override@JsonKey(name: 'current_page') final  int? currentPage;
 final  List<DoctorModel>? _data;
@override List<DoctorModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'first_page_url') final  String? firstPageUrl;
@override final  int? from;
@override@JsonKey(name: 'last_page') final  int? lastPage;
@override@JsonKey(name: 'last_page_url') final  String? lastPageUrl;
 final  List<Link>? _links;
@override List<Link>? get links {
  final value = _links;
  if (value == null) return null;
  if (_links is EqualUnmodifiableListView) return _links;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'next_page_url') final  String? nextPageUrl;
@override final  String? path;
@override final  int? perPage;
@override@JsonKey(name: 'prev_page_url') final  String? prevPageUrl;
@override final  int? to;
@override final  int? total;

/// Create a copy of MembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MembersDataModelResponseCopyWith<_MembersDataModelResponse> get copyWith => __$MembersDataModelResponseCopyWithImpl<_MembersDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MembersDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MembersDataModelResponse&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,const DeepCollectionEquality().hash(_data),firstPageUrl,from,lastPage,lastPageUrl,const DeepCollectionEquality().hash(_links),nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'MembersDataModelResponse(currentPage: $currentPage, data: $data, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, links: $links, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$MembersDataModelResponseCopyWith<$Res> implements $MembersDataModelResponseCopyWith<$Res> {
  factory _$MembersDataModelResponseCopyWith(_MembersDataModelResponse value, $Res Function(_MembersDataModelResponse) _then) = __$MembersDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<DoctorModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$MembersDataModelResponseCopyWithImpl<$Res>
    implements _$MembersDataModelResponseCopyWith<$Res> {
  __$MembersDataModelResponseCopyWithImpl(this._self, this._then);

  final _MembersDataModelResponse _self;
  final $Res Function(_MembersDataModelResponse) _then;

/// Create a copy of MembersDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_MembersDataModelResponse(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
as String?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,lastPageUrl: freezed == lastPageUrl ? _self.lastPageUrl : lastPageUrl // ignore: cast_nullable_to_non_nullable
as String?,links: freezed == links ? _self._links : links // ignore: cast_nullable_to_non_nullable
as List<Link>?,nextPageUrl: freezed == nextPageUrl ? _self.nextPageUrl : nextPageUrl // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,prevPageUrl: freezed == prevPageUrl ? _self.prevPageUrl : prevPageUrl // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
