// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_all_groups_in_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetAllGroupsInCommunityModelResponse {

 bool? get value; GetAllGroupsInCommunityDataModelResponse? get data;
/// Create a copy of GetAllGroupsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAllGroupsInCommunityModelResponseCopyWith<GetAllGroupsInCommunityModelResponse> get copyWith => _$GetAllGroupsInCommunityModelResponseCopyWithImpl<GetAllGroupsInCommunityModelResponse>(this as GetAllGroupsInCommunityModelResponse, _$identity);

  /// Serializes this GetAllGroupsInCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAllGroupsInCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAllGroupsInCommunityModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAllGroupsInCommunityModelResponse;
  return Object.hash(runtimeType,_this.value,_this.data);
}

@override
String toString() {
  final _this = this as GetAllGroupsInCommunityModelResponse;
  return 'GetAllGroupsInCommunityModelResponse(value: ${_this.value}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetAllGroupsInCommunityModelResponseCopyWith<$Res>  {
  factory $GetAllGroupsInCommunityModelResponseCopyWith(GetAllGroupsInCommunityModelResponse value, $Res Function(GetAllGroupsInCommunityModelResponse) _then) = _$GetAllGroupsInCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, GetAllGroupsInCommunityDataModelResponse? data
});


$GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetAllGroupsInCommunityModelResponseCopyWithImpl<$Res>
    implements $GetAllGroupsInCommunityModelResponseCopyWith<$Res> {
  _$GetAllGroupsInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final GetAllGroupsInCommunityModelResponse _self;
  final $Res Function(GetAllGroupsInCommunityModelResponse) _then;

/// Create a copy of GetAllGroupsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(GetAllGroupsInCommunityModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetAllGroupsInCommunityDataModelResponse?,
  ));
}
/// Create a copy of GetAllGroupsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetAllGroupsInCommunityModelResponse].
extension GetAllGroupsInCommunityModelResponsePatterns on GetAllGroupsInCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAllGroupsInCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAllGroupsInCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAllGroupsInCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  GetAllGroupsInCommunityDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  GetAllGroupsInCommunityDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  GetAllGroupsInCommunityDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAllGroupsInCommunityModelResponse implements GetAllGroupsInCommunityModelResponse {
  const _GetAllGroupsInCommunityModelResponse({this.value, this.data});
  factory _GetAllGroupsInCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$GetAllGroupsInCommunityModelResponseFromJson(json);

@override final  bool? value;
@override final  GetAllGroupsInCommunityDataModelResponse? data;

/// Create a copy of GetAllGroupsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAllGroupsInCommunityModelResponseCopyWith<_GetAllGroupsInCommunityModelResponse> get copyWith => __$GetAllGroupsInCommunityModelResponseCopyWithImpl<_GetAllGroupsInCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAllGroupsInCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAllGroupsInCommunityModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,data);
}

@override
String toString() {
    return 'GetAllGroupsInCommunityModelResponse(value: $value, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetAllGroupsInCommunityModelResponseCopyWith<$Res> implements $GetAllGroupsInCommunityModelResponseCopyWith<$Res> {
  factory _$GetAllGroupsInCommunityModelResponseCopyWith(_GetAllGroupsInCommunityModelResponse value, $Res Function(_GetAllGroupsInCommunityModelResponse) _then) = __$GetAllGroupsInCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, GetAllGroupsInCommunityDataModelResponse? data
});


@override $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetAllGroupsInCommunityModelResponseCopyWithImpl<$Res>
    implements _$GetAllGroupsInCommunityModelResponseCopyWith<$Res> {
  __$GetAllGroupsInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _GetAllGroupsInCommunityModelResponse _self;
  final $Res Function(_GetAllGroupsInCommunityModelResponse) _then;

/// Create a copy of GetAllGroupsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(_GetAllGroupsInCommunityModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetAllGroupsInCommunityDataModelResponse?,
  ));
}

/// Create a copy of GetAllGroupsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$GetAllGroupsInCommunityDataModelResponse {

 List<GroupModel>? get data;@JsonKey(name: 'current_page') int? get currentPage;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path; int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of GetAllGroupsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAllGroupsInCommunityDataModelResponseCopyWith<GetAllGroupsInCommunityDataModelResponse> get copyWith => _$GetAllGroupsInCommunityDataModelResponseCopyWithImpl<GetAllGroupsInCommunityDataModelResponse>(this as GetAllGroupsInCommunityDataModelResponse, _$identity);

  /// Serializes this GetAllGroupsInCommunityDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAllGroupsInCommunityDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAllGroupsInCommunityDataModelResponse&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAllGroupsInCommunityDataModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data),_this.currentPage,_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as GetAllGroupsInCommunityDataModelResponse;
  return 'GetAllGroupsInCommunityDataModelResponse(data: ${_this.data}, currentPage: ${_this.currentPage}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res>  {
  factory $GetAllGroupsInCommunityDataModelResponseCopyWith(GetAllGroupsInCommunityDataModelResponse value, $Res Function(GetAllGroupsInCommunityDataModelResponse) _then) = _$GetAllGroupsInCommunityDataModelResponseCopyWithImpl;
@useResult
$Res call({
 List<GroupModel>? data,@JsonKey(name: 'current_page') int? currentPage,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$GetAllGroupsInCommunityDataModelResponseCopyWithImpl<$Res>
    implements $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res> {
  _$GetAllGroupsInCommunityDataModelResponseCopyWithImpl(this._self, this._then);

  final GetAllGroupsInCommunityDataModelResponse _self;
  final $Res Function(GetAllGroupsInCommunityDataModelResponse) _then;

/// Create a copy of GetAllGroupsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,Object? currentPage = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(GetAllGroupsInCommunityDataModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<GroupModel>?,currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
as String?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,lastPageUrl: freezed == lastPageUrl ? _self.lastPageUrl : lastPageUrl // ignore: cast_nullable_to_non_nullable
as String?,nextPageUrl: freezed == nextPageUrl ? _self.nextPageUrl : nextPageUrl // ignore: cast_nullable_to_non_nullable
as String?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,prevPageUrl: freezed == prevPageUrl ? _self.prevPageUrl : prevPageUrl // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetAllGroupsInCommunityDataModelResponse].
extension GetAllGroupsInCommunityDataModelResponsePatterns on GetAllGroupsInCommunityDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAllGroupsInCommunityDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAllGroupsInCommunityDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAllGroupsInCommunityDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GroupModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityDataModelResponse() when $default != null:
return $default(_that.data,_that.currentPage,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GroupModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)  $default,) {final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityDataModelResponse():
return $default(_that.data,_that.currentPage,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GroupModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,) {final _that = this;
switch (_that) {
case _GetAllGroupsInCommunityDataModelResponse() when $default != null:
return $default(_that.data,_that.currentPage,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAllGroupsInCommunityDataModelResponse implements GetAllGroupsInCommunityDataModelResponse {
  const _GetAllGroupsInCommunityDataModelResponse({ List<GroupModel>? data, @JsonKey(name: 'current_page') this.currentPage, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data;
  factory _GetAllGroupsInCommunityDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetAllGroupsInCommunityDataModelResponseFromJson(json);

 final  List<GroupModel>? _data;
@override List<GroupModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'current_page') final  int? currentPage;
@override@JsonKey(name: 'first_page_url') final  String? firstPageUrl;
@override final  int? from;
@override@JsonKey(name: 'last_page') final  int? lastPage;
@override@JsonKey(name: 'last_page_url') final  String? lastPageUrl;
@override@JsonKey(name: 'next_page_url') final  String? nextPageUrl;
@override final  String? path;
@override final  int? perPage;
@override@JsonKey(name: 'prev_page_url') final  String? prevPageUrl;
@override final  int? to;
@override final  int? total;

/// Create a copy of GetAllGroupsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAllGroupsInCommunityDataModelResponseCopyWith<_GetAllGroupsInCommunityDataModelResponse> get copyWith => __$GetAllGroupsInCommunityDataModelResponseCopyWithImpl<_GetAllGroupsInCommunityDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAllGroupsInCommunityDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAllGroupsInCommunityDataModelResponse&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data),currentPage,firstPageUrl,from,lastPage,lastPageUrl,nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'GetAllGroupsInCommunityDataModelResponse(data: $data, currentPage: $currentPage, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$GetAllGroupsInCommunityDataModelResponseCopyWith<$Res> implements $GetAllGroupsInCommunityDataModelResponseCopyWith<$Res> {
  factory _$GetAllGroupsInCommunityDataModelResponseCopyWith(_GetAllGroupsInCommunityDataModelResponse value, $Res Function(_GetAllGroupsInCommunityDataModelResponse) _then) = __$GetAllGroupsInCommunityDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 List<GroupModel>? data,@JsonKey(name: 'current_page') int? currentPage,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$GetAllGroupsInCommunityDataModelResponseCopyWithImpl<$Res>
    implements _$GetAllGroupsInCommunityDataModelResponseCopyWith<$Res> {
  __$GetAllGroupsInCommunityDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetAllGroupsInCommunityDataModelResponse _self;
  final $Res Function(_GetAllGroupsInCommunityDataModelResponse) _then;

/// Create a copy of GetAllGroupsInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,Object? currentPage = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_GetAllGroupsInCommunityDataModelResponse(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<GroupModel>?,currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
as String?,from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,lastPageUrl: freezed == lastPageUrl ? _self.lastPageUrl : lastPageUrl // ignore: cast_nullable_to_non_nullable
as String?,nextPageUrl: freezed == nextPageUrl ? _self.nextPageUrl : nextPageUrl // ignore: cast_nullable_to_non_nullable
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
