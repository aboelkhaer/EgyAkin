// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_trending_tab_in_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetTrendingTabInCommunityModelResponse {

 List<TrendModel>? get data;@JsonKey(name: 'current_page') int? get currentPage;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path; int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of GetTrendingTabInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetTrendingTabInCommunityModelResponseCopyWith<GetTrendingTabInCommunityModelResponse> get copyWith => _$GetTrendingTabInCommunityModelResponseCopyWithImpl<GetTrendingTabInCommunityModelResponse>(this as GetTrendingTabInCommunityModelResponse, _$identity);

  /// Serializes this GetTrendingTabInCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetTrendingTabInCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetTrendingTabInCommunityModelResponse&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetTrendingTabInCommunityModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data),_this.currentPage,_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as GetTrendingTabInCommunityModelResponse;
  return 'GetTrendingTabInCommunityModelResponse(data: ${_this.data}, currentPage: ${_this.currentPage}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $GetTrendingTabInCommunityModelResponseCopyWith<$Res>  {
  factory $GetTrendingTabInCommunityModelResponseCopyWith(GetTrendingTabInCommunityModelResponse value, $Res Function(GetTrendingTabInCommunityModelResponse) _then) = _$GetTrendingTabInCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 List<TrendModel>? data,@JsonKey(name: 'current_page') int? currentPage,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$GetTrendingTabInCommunityModelResponseCopyWithImpl<$Res>
    implements $GetTrendingTabInCommunityModelResponseCopyWith<$Res> {
  _$GetTrendingTabInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final GetTrendingTabInCommunityModelResponse _self;
  final $Res Function(GetTrendingTabInCommunityModelResponse) _then;

/// Create a copy of GetTrendingTabInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,Object? currentPage = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(GetTrendingTabInCommunityModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<TrendModel>?,currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [GetTrendingTabInCommunityModelResponse].
extension GetTrendingTabInCommunityModelResponsePatterns on GetTrendingTabInCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetTrendingTabInCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetTrendingTabInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetTrendingTabInCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetTrendingTabInCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetTrendingTabInCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetTrendingTabInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TrendModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetTrendingTabInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TrendModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)  $default,) {final _that = this;
switch (_that) {
case _GetTrendingTabInCommunityModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TrendModel>? data, @JsonKey(name: 'current_page')  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,) {final _that = this;
switch (_that) {
case _GetTrendingTabInCommunityModelResponse() when $default != null:
return $default(_that.data,_that.currentPage,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetTrendingTabInCommunityModelResponse implements GetTrendingTabInCommunityModelResponse {
  const _GetTrendingTabInCommunityModelResponse({ List<TrendModel>? data, @JsonKey(name: 'current_page') this.currentPage, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data;
  factory _GetTrendingTabInCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$GetTrendingTabInCommunityModelResponseFromJson(json);

 final  List<TrendModel>? _data;
@override List<TrendModel>? get data {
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

/// Create a copy of GetTrendingTabInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetTrendingTabInCommunityModelResponseCopyWith<_GetTrendingTabInCommunityModelResponse> get copyWith => __$GetTrendingTabInCommunityModelResponseCopyWithImpl<_GetTrendingTabInCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetTrendingTabInCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetTrendingTabInCommunityModelResponse&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data),currentPage,firstPageUrl,from,lastPage,lastPageUrl,nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'GetTrendingTabInCommunityModelResponse(data: $data, currentPage: $currentPage, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$GetTrendingTabInCommunityModelResponseCopyWith<$Res> implements $GetTrendingTabInCommunityModelResponseCopyWith<$Res> {
  factory _$GetTrendingTabInCommunityModelResponseCopyWith(_GetTrendingTabInCommunityModelResponse value, $Res Function(_GetTrendingTabInCommunityModelResponse) _then) = __$GetTrendingTabInCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 List<TrendModel>? data,@JsonKey(name: 'current_page') int? currentPage,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$GetTrendingTabInCommunityModelResponseCopyWithImpl<$Res>
    implements _$GetTrendingTabInCommunityModelResponseCopyWith<$Res> {
  __$GetTrendingTabInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _GetTrendingTabInCommunityModelResponse _self;
  final $Res Function(_GetTrendingTabInCommunityModelResponse) _then;

/// Create a copy of GetTrendingTabInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,Object? currentPage = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_GetTrendingTabInCommunityModelResponse(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<TrendModel>?,currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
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


/// @nodoc
mixin _$TrendModel {

 int? get id; String? get tag;@JsonKey(name: 'usage_count') int? get usageCount;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of TrendModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrendModelCopyWith<TrendModel> get copyWith => _$TrendModelCopyWithImpl<TrendModel>(this as TrendModel, _$identity);

  /// Serializes this TrendModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TrendModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrendModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.tag, _this.tag) || other.tag == _this.tag)&&(identical(other.usageCount, _this.usageCount) || other.usageCount == _this.usageCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TrendModel;
  return Object.hash(runtimeType,_this.id,_this.tag,_this.usageCount,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as TrendModel;
  return 'TrendModel(id: ${_this.id}, tag: ${_this.tag}, usageCount: ${_this.usageCount}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TrendModelCopyWith<$Res>  {
  factory $TrendModelCopyWith(TrendModel value, $Res Function(TrendModel) _then) = _$TrendModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? tag,@JsonKey(name: 'usage_count') int? usageCount,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class _$TrendModelCopyWithImpl<$Res>
    implements $TrendModelCopyWith<$Res> {
  _$TrendModelCopyWithImpl(this._self, this._then);

  final TrendModel _self;
  final $Res Function(TrendModel) _then;

/// Create a copy of TrendModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? tag = freezed,Object? usageCount = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(TrendModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,usageCount: freezed == usageCount ? _self.usageCount : usageCount // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TrendModel].
extension TrendModelPatterns on TrendModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrendModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrendModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrendModel value)  $default,){
final _that = this;
switch (_that) {
case _TrendModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrendModel value)?  $default,){
final _that = this;
switch (_that) {
case _TrendModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? tag, @JsonKey(name: 'usage_count')  int? usageCount, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrendModel() when $default != null:
return $default(_that.id,_that.tag,_that.usageCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? tag, @JsonKey(name: 'usage_count')  int? usageCount, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TrendModel():
return $default(_that.id,_that.tag,_that.usageCount,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? tag, @JsonKey(name: 'usage_count')  int? usageCount, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TrendModel() when $default != null:
return $default(_that.id,_that.tag,_that.usageCount,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TrendModel implements TrendModel {
  const _TrendModel({this.id, this.tag, @JsonKey(name: 'usage_count') this.usageCount, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _TrendModel.fromJson(Map<String, dynamic> json) => _$TrendModelFromJson(json);

@override final  int? id;
@override final  String? tag;
@override@JsonKey(name: 'usage_count') final  int? usageCount;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of TrendModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrendModelCopyWith<_TrendModel> get copyWith => __$TrendModelCopyWithImpl<_TrendModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TrendModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrendModel&&(identical(other.id, id) || other.id == id)&&(identical(other.tag, tag) || other.tag == tag)&&(identical(other.usageCount, usageCount) || other.usageCount == usageCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,tag,usageCount,createdAt,updatedAt);
}

@override
String toString() {
    return 'TrendModel(id: $id, tag: $tag, usageCount: $usageCount, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TrendModelCopyWith<$Res> implements $TrendModelCopyWith<$Res> {
  factory _$TrendModelCopyWith(_TrendModel value, $Res Function(_TrendModel) _then) = __$TrendModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? tag,@JsonKey(name: 'usage_count') int? usageCount,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class __$TrendModelCopyWithImpl<$Res>
    implements _$TrendModelCopyWith<$Res> {
  __$TrendModelCopyWithImpl(this._self, this._then);

  final _TrendModel _self;
  final $Res Function(_TrendModel) _then;

/// Create a copy of TrendModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? tag = freezed,Object? usageCount = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_TrendModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,tag: freezed == tag ? _self.tag : tag // ignore: cast_nullable_to_non_nullable
as String?,usageCount: freezed == usageCount ? _self.usageCount : usageCount // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
