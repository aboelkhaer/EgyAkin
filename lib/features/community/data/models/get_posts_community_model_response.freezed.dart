// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_posts_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPostsCommunityModelResponse {

 GetPostsCommunityDataModelResponse? get data;
/// Create a copy of GetPostsCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPostsCommunityModelResponseCopyWith<GetPostsCommunityModelResponse> get copyWith => _$GetPostsCommunityModelResponseCopyWithImpl<GetPostsCommunityModelResponse>(this as GetPostsCommunityModelResponse, _$identity);

  /// Serializes this GetPostsCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPostsCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPostsCommunityModelResponse&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPostsCommunityModelResponse;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as GetPostsCommunityModelResponse;
  return 'GetPostsCommunityModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetPostsCommunityModelResponseCopyWith<$Res>  {
  factory $GetPostsCommunityModelResponseCopyWith(GetPostsCommunityModelResponse value, $Res Function(GetPostsCommunityModelResponse) _then) = _$GetPostsCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 GetPostsCommunityDataModelResponse? data
});


$GetPostsCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetPostsCommunityModelResponseCopyWithImpl<$Res>
    implements $GetPostsCommunityModelResponseCopyWith<$Res> {
  _$GetPostsCommunityModelResponseCopyWithImpl(this._self, this._then);

  final GetPostsCommunityModelResponse _self;
  final $Res Function(GetPostsCommunityModelResponse) _then;

/// Create a copy of GetPostsCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetPostsCommunityModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}
/// Create a copy of GetPostsCommunityModelResponse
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


/// Adds pattern-matching-related methods to [GetPostsCommunityModelResponse].
extension GetPostsCommunityModelResponsePatterns on GetPostsCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPostsCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPostsCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPostsCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPostsCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPostsCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPostsCommunityModelResponse() when $default != null:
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
case _GetPostsCommunityModelResponse() when $default != null:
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
case _GetPostsCommunityModelResponse():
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
case _GetPostsCommunityModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPostsCommunityModelResponse implements GetPostsCommunityModelResponse {
  const _GetPostsCommunityModelResponse({this.data});
  factory _GetPostsCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$GetPostsCommunityModelResponseFromJson(json);

@override final  GetPostsCommunityDataModelResponse? data;

/// Create a copy of GetPostsCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPostsCommunityModelResponseCopyWith<_GetPostsCommunityModelResponse> get copyWith => __$GetPostsCommunityModelResponseCopyWithImpl<_GetPostsCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPostsCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPostsCommunityModelResponse&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'GetPostsCommunityModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetPostsCommunityModelResponseCopyWith<$Res> implements $GetPostsCommunityModelResponseCopyWith<$Res> {
  factory _$GetPostsCommunityModelResponseCopyWith(_GetPostsCommunityModelResponse value, $Res Function(_GetPostsCommunityModelResponse) _then) = __$GetPostsCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 GetPostsCommunityDataModelResponse? data
});


@override $GetPostsCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetPostsCommunityModelResponseCopyWithImpl<$Res>
    implements _$GetPostsCommunityModelResponseCopyWith<$Res> {
  __$GetPostsCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _GetPostsCommunityModelResponse _self;
  final $Res Function(_GetPostsCommunityModelResponse) _then;

/// Create a copy of GetPostsCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetPostsCommunityModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetPostsCommunityDataModelResponse?,
  ));
}

/// Create a copy of GetPostsCommunityModelResponse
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


/// @nodoc
mixin _$GetPostsCommunityDataModelResponse {

 List<PostCommunityModel>? get data;@JsonKey(name: 'current_page', fromJson: _parseInt) int? get currentPage;@JsonKey(name: 'first_page_url') String? get firstPageUrl;@JsonKey(fromJson: _parseInt) int? get from;@JsonKey(name: 'last_page', fromJson: _parseInt) int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path;@JsonKey(fromJson: _parseInt) int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl;@JsonKey(fromJson: _parseInt) int? get to;@JsonKey(fromJson: _parseInt) int? get total;
/// Create a copy of GetPostsCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPostsCommunityDataModelResponseCopyWith<GetPostsCommunityDataModelResponse> get copyWith => _$GetPostsCommunityDataModelResponseCopyWithImpl<GetPostsCommunityDataModelResponse>(this as GetPostsCommunityDataModelResponse, _$identity);

  /// Serializes this GetPostsCommunityDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPostsCommunityDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPostsCommunityDataModelResponse&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPostsCommunityDataModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data),_this.currentPage,_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as GetPostsCommunityDataModelResponse;
  return 'GetPostsCommunityDataModelResponse(data: ${_this.data}, currentPage: ${_this.currentPage}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $GetPostsCommunityDataModelResponseCopyWith<$Res>  {
  factory $GetPostsCommunityDataModelResponseCopyWith(GetPostsCommunityDataModelResponse value, $Res Function(GetPostsCommunityDataModelResponse) _then) = _$GetPostsCommunityDataModelResponseCopyWithImpl;
@useResult
$Res call({
 List<PostCommunityModel>? data,@JsonKey(name: 'current_page', fromJson: _parseInt) int? currentPage,@JsonKey(name: 'first_page_url') String? firstPageUrl,@JsonKey(fromJson: _parseInt) int? from,@JsonKey(name: 'last_page', fromJson: _parseInt) int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path,@JsonKey(fromJson: _parseInt) int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl,@JsonKey(fromJson: _parseInt) int? to,@JsonKey(fromJson: _parseInt) int? total
});




}
/// @nodoc
class _$GetPostsCommunityDataModelResponseCopyWithImpl<$Res>
    implements $GetPostsCommunityDataModelResponseCopyWith<$Res> {
  _$GetPostsCommunityDataModelResponseCopyWithImpl(this._self, this._then);

  final GetPostsCommunityDataModelResponse _self;
  final $Res Function(GetPostsCommunityDataModelResponse) _then;

/// Create a copy of GetPostsCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,Object? currentPage = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(GetPostsCommunityDataModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<PostCommunityModel>?,currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [GetPostsCommunityDataModelResponse].
extension GetPostsCommunityDataModelResponsePatterns on GetPostsCommunityDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPostsCommunityDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPostsCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPostsCommunityDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPostsCommunityDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPostsCommunityDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPostsCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PostCommunityModel>? data, @JsonKey(name: 'current_page', fromJson: _parseInt)  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl, @JsonKey(fromJson: _parseInt)  int? from, @JsonKey(name: 'last_page', fromJson: _parseInt)  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path, @JsonKey(fromJson: _parseInt)  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl, @JsonKey(fromJson: _parseInt)  int? to, @JsonKey(fromJson: _parseInt)  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPostsCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PostCommunityModel>? data, @JsonKey(name: 'current_page', fromJson: _parseInt)  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl, @JsonKey(fromJson: _parseInt)  int? from, @JsonKey(name: 'last_page', fromJson: _parseInt)  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path, @JsonKey(fromJson: _parseInt)  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl, @JsonKey(fromJson: _parseInt)  int? to, @JsonKey(fromJson: _parseInt)  int? total)  $default,) {final _that = this;
switch (_that) {
case _GetPostsCommunityDataModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PostCommunityModel>? data, @JsonKey(name: 'current_page', fromJson: _parseInt)  int? currentPage, @JsonKey(name: 'first_page_url')  String? firstPageUrl, @JsonKey(fromJson: _parseInt)  int? from, @JsonKey(name: 'last_page', fromJson: _parseInt)  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path, @JsonKey(fromJson: _parseInt)  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl, @JsonKey(fromJson: _parseInt)  int? to, @JsonKey(fromJson: _parseInt)  int? total)?  $default,) {final _that = this;
switch (_that) {
case _GetPostsCommunityDataModelResponse() when $default != null:
return $default(_that.data,_that.currentPage,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPostsCommunityDataModelResponse implements GetPostsCommunityDataModelResponse {
  const _GetPostsCommunityDataModelResponse({ List<PostCommunityModel>? data, @JsonKey(name: 'current_page', fromJson: _parseInt) this.currentPage, @JsonKey(name: 'first_page_url') this.firstPageUrl, @JsonKey(fromJson: _parseInt) this.from, @JsonKey(name: 'last_page', fromJson: _parseInt) this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, @JsonKey(fromJson: _parseInt) this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, @JsonKey(fromJson: _parseInt) this.to, @JsonKey(fromJson: _parseInt) this.total}): _data = data;
  factory _GetPostsCommunityDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetPostsCommunityDataModelResponseFromJson(json);

 final  List<PostCommunityModel>? _data;
@override List<PostCommunityModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'current_page', fromJson: _parseInt) final  int? currentPage;
@override@JsonKey(name: 'first_page_url') final  String? firstPageUrl;
@override@JsonKey(fromJson: _parseInt) final  int? from;
@override@JsonKey(name: 'last_page', fromJson: _parseInt) final  int? lastPage;
@override@JsonKey(name: 'last_page_url') final  String? lastPageUrl;
@override@JsonKey(name: 'next_page_url') final  String? nextPageUrl;
@override final  String? path;
@override@JsonKey(fromJson: _parseInt) final  int? perPage;
@override@JsonKey(name: 'prev_page_url') final  String? prevPageUrl;
@override@JsonKey(fromJson: _parseInt) final  int? to;
@override@JsonKey(fromJson: _parseInt) final  int? total;

/// Create a copy of GetPostsCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPostsCommunityDataModelResponseCopyWith<_GetPostsCommunityDataModelResponse> get copyWith => __$GetPostsCommunityDataModelResponseCopyWithImpl<_GetPostsCommunityDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPostsCommunityDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPostsCommunityDataModelResponse&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data),currentPage,firstPageUrl,from,lastPage,lastPageUrl,nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'GetPostsCommunityDataModelResponse(data: $data, currentPage: $currentPage, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$GetPostsCommunityDataModelResponseCopyWith<$Res> implements $GetPostsCommunityDataModelResponseCopyWith<$Res> {
  factory _$GetPostsCommunityDataModelResponseCopyWith(_GetPostsCommunityDataModelResponse value, $Res Function(_GetPostsCommunityDataModelResponse) _then) = __$GetPostsCommunityDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 List<PostCommunityModel>? data,@JsonKey(name: 'current_page', fromJson: _parseInt) int? currentPage,@JsonKey(name: 'first_page_url') String? firstPageUrl,@JsonKey(fromJson: _parseInt) int? from,@JsonKey(name: 'last_page', fromJson: _parseInt) int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path,@JsonKey(fromJson: _parseInt) int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl,@JsonKey(fromJson: _parseInt) int? to,@JsonKey(fromJson: _parseInt) int? total
});




}
/// @nodoc
class __$GetPostsCommunityDataModelResponseCopyWithImpl<$Res>
    implements _$GetPostsCommunityDataModelResponseCopyWith<$Res> {
  __$GetPostsCommunityDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetPostsCommunityDataModelResponse _self;
  final $Res Function(_GetPostsCommunityDataModelResponse) _then;

/// Create a copy of GetPostsCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,Object? currentPage = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_GetPostsCommunityDataModelResponse(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<PostCommunityModel>?,currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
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
mixin _$PostCommunityModel {

@JsonKey(fromJson: _parseInt) int? get id; String? get content;@JsonKey(name: 'media_type') String? get mediaType;@JsonKey(name: 'media_path') List<String>? get mediaPath; String? get visibility;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;@JsonKey(name: 'likes_count', fromJson: _parseInt) int? get likesCount;@JsonKey(name: 'comments_count', fromJson: _parseInt) int? get commentsCount;@JsonKey(name: 'isSaved') bool? get isSaved;@JsonKey(name: 'isLiked') bool? get isLiked;@JsonKey(name: 'existing_media_path') List<String>? get existingMediaPath; GroupDetails? get group; DoctorModel? get doctor; PollModelResponse? get poll;/// A discussed case or a case of the week (v4 only).
@JsonKey(name: 'case_post', readValue: CasePost.readFrom, fromJson: CasePost.fromJson, toJson: CasePost.toJson) CasePost? get casePost;/// Doctors named in [content] (v4 only).
@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? get mentions;/// v4 only.
@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? get voiceNote;
/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PostCommunityModelCopyWith<PostCommunityModel> get copyWith => _$PostCommunityModelCopyWithImpl<PostCommunityModel>(this as PostCommunityModel, _$identity);

  /// Serializes this PostCommunityModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PostCommunityModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PostCommunityModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.mediaType, _this.mediaType) || other.mediaType == _this.mediaType)&&const DeepCollectionEquality().equals(other.mediaPath, _this.mediaPath)&&(identical(other.visibility, _this.visibility) || other.visibility == _this.visibility)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.likesCount, _this.likesCount) || other.likesCount == _this.likesCount)&&(identical(other.commentsCount, _this.commentsCount) || other.commentsCount == _this.commentsCount)&&(identical(other.isSaved, _this.isSaved) || other.isSaved == _this.isSaved)&&(identical(other.isLiked, _this.isLiked) || other.isLiked == _this.isLiked)&&const DeepCollectionEquality().equals(other.existingMediaPath, _this.existingMediaPath)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.doctor, _this.doctor) || other.doctor == _this.doctor)&&(identical(other.poll, _this.poll) || other.poll == _this.poll)&&(identical(other.casePost, _this.casePost) || other.casePost == _this.casePost)&&const DeepCollectionEquality().equals(other.mentions, _this.mentions)&&(identical(other.voiceNote, _this.voiceNote) || other.voiceNote == _this.voiceNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PostCommunityModel;
  return Object.hash(runtimeType,_this.id,_this.content,_this.mediaType,const DeepCollectionEquality().hash(_this.mediaPath),_this.visibility,_this.createdAt,_this.updatedAt,_this.likesCount,_this.commentsCount,_this.isSaved,_this.isLiked,const DeepCollectionEquality().hash(_this.existingMediaPath),_this.group,_this.doctor,_this.poll,_this.casePost,const DeepCollectionEquality().hash(_this.mentions),_this.voiceNote);
}

@override
String toString() {
  final _this = this as PostCommunityModel;
  return 'PostCommunityModel(id: ${_this.id}, content: ${_this.content}, mediaType: ${_this.mediaType}, mediaPath: ${_this.mediaPath}, visibility: ${_this.visibility}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, likesCount: ${_this.likesCount}, commentsCount: ${_this.commentsCount}, isSaved: ${_this.isSaved}, isLiked: ${_this.isLiked}, existingMediaPath: ${_this.existingMediaPath}, group: ${_this.group}, doctor: ${_this.doctor}, poll: ${_this.poll}, casePost: ${_this.casePost}, mentions: ${_this.mentions}, voiceNote: ${_this.voiceNote})';
}


}

/// @nodoc
abstract mixin class $PostCommunityModelCopyWith<$Res>  {
  factory $PostCommunityModelCopyWith(PostCommunityModel value, $Res Function(PostCommunityModel) _then) = _$PostCommunityModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _parseInt) int? id, String? content,@JsonKey(name: 'media_type') String? mediaType,@JsonKey(name: 'media_path') List<String>? mediaPath, String? visibility,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'likes_count', fromJson: _parseInt) int? likesCount,@JsonKey(name: 'comments_count', fromJson: _parseInt) int? commentsCount,@JsonKey(name: 'isSaved') bool? isSaved,@JsonKey(name: 'isLiked') bool? isLiked,@JsonKey(name: 'existing_media_path') List<String>? existingMediaPath, GroupDetails? group, DoctorModel? doctor, PollModelResponse? poll,@JsonKey(name: 'case_post', readValue: CasePost.readFrom, fromJson: CasePost.fromJson, toJson: CasePost.toJson) CasePost? casePost,@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? mentions,@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? voiceNote
});


$GroupDetailsCopyWith<$Res>? get group;$DoctorModelCopyWith<$Res>? get doctor;$PollModelResponseCopyWith<$Res>? get poll;

}
/// @nodoc
class _$PostCommunityModelCopyWithImpl<$Res>
    implements $PostCommunityModelCopyWith<$Res> {
  _$PostCommunityModelCopyWithImpl(this._self, this._then);

  final PostCommunityModel _self;
  final $Res Function(PostCommunityModel) _then;

/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? content = freezed,Object? mediaType = freezed,Object? mediaPath = freezed,Object? visibility = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? likesCount = freezed,Object? commentsCount = freezed,Object? isSaved = freezed,Object? isLiked = freezed,Object? existingMediaPath = freezed,Object? group = freezed,Object? doctor = freezed,Object? poll = freezed,Object? casePost = freezed,Object? mentions = freezed,Object? voiceNote = freezed,}) {
  return _then(PostCommunityModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,mediaType: freezed == mediaType ? _self.mediaType : mediaType // ignore: cast_nullable_to_non_nullable
as String?,mediaPath: freezed == mediaPath ? _self.mediaPath : mediaPath // ignore: cast_nullable_to_non_nullable
as List<String>?,visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,likesCount: freezed == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int?,commentsCount: freezed == commentsCount ? _self.commentsCount : commentsCount // ignore: cast_nullable_to_non_nullable
as int?,isSaved: freezed == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool?,isLiked: freezed == isLiked ? _self.isLiked : isLiked // ignore: cast_nullable_to_non_nullable
as bool?,existingMediaPath: freezed == existingMediaPath ? _self.existingMediaPath : existingMediaPath // ignore: cast_nullable_to_non_nullable
as List<String>?,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as GroupDetails?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,poll: freezed == poll ? _self.poll : poll // ignore: cast_nullable_to_non_nullable
as PollModelResponse?,casePost: freezed == casePost ? _self.casePost : casePost // ignore: cast_nullable_to_non_nullable
as CasePost?,mentions: freezed == mentions ? _self.mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<Mention>?,voiceNote: freezed == voiceNote ? _self.voiceNote : voiceNote // ignore: cast_nullable_to_non_nullable
as VoiceNote?,
  ));
}
/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupDetailsCopyWith<$Res>? get group {
    if (_self.group == null) {
    return null;
  }

  return $GroupDetailsCopyWith<$Res>(_self.group!, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get doctor {
    if (_self.doctor == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.doctor!, (value) {
    return _then(_self.copyWith(doctor: value));
  });
}/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PollModelResponseCopyWith<$Res>? get poll {
    if (_self.poll == null) {
    return null;
  }

  return $PollModelResponseCopyWith<$Res>(_self.poll!, (value) {
    return _then(_self.copyWith(poll: value));
  });
}
}


/// Adds pattern-matching-related methods to [PostCommunityModel].
extension PostCommunityModelPatterns on PostCommunityModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PostCommunityModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PostCommunityModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PostCommunityModel value)  $default,){
final _that = this;
switch (_that) {
case _PostCommunityModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PostCommunityModel value)?  $default,){
final _that = this;
switch (_that) {
case _PostCommunityModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseInt)  int? id,  String? content, @JsonKey(name: 'media_type')  String? mediaType, @JsonKey(name: 'media_path')  List<String>? mediaPath,  String? visibility, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'likes_count', fromJson: _parseInt)  int? likesCount, @JsonKey(name: 'comments_count', fromJson: _parseInt)  int? commentsCount, @JsonKey(name: 'isSaved')  bool? isSaved, @JsonKey(name: 'isLiked')  bool? isLiked, @JsonKey(name: 'existing_media_path')  List<String>? existingMediaPath,  GroupDetails? group,  DoctorModel? doctor,  PollModelResponse? poll, @JsonKey(name: 'case_post', readValue: CasePost.readFrom, fromJson: CasePost.fromJson, toJson: CasePost.toJson)  CasePost? casePost, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PostCommunityModel() when $default != null:
return $default(_that.id,_that.content,_that.mediaType,_that.mediaPath,_that.visibility,_that.createdAt,_that.updatedAt,_that.likesCount,_that.commentsCount,_that.isSaved,_that.isLiked,_that.existingMediaPath,_that.group,_that.doctor,_that.poll,_that.casePost,_that.mentions,_that.voiceNote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseInt)  int? id,  String? content, @JsonKey(name: 'media_type')  String? mediaType, @JsonKey(name: 'media_path')  List<String>? mediaPath,  String? visibility, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'likes_count', fromJson: _parseInt)  int? likesCount, @JsonKey(name: 'comments_count', fromJson: _parseInt)  int? commentsCount, @JsonKey(name: 'isSaved')  bool? isSaved, @JsonKey(name: 'isLiked')  bool? isLiked, @JsonKey(name: 'existing_media_path')  List<String>? existingMediaPath,  GroupDetails? group,  DoctorModel? doctor,  PollModelResponse? poll, @JsonKey(name: 'case_post', readValue: CasePost.readFrom, fromJson: CasePost.fromJson, toJson: CasePost.toJson)  CasePost? casePost, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote)  $default,) {final _that = this;
switch (_that) {
case _PostCommunityModel():
return $default(_that.id,_that.content,_that.mediaType,_that.mediaPath,_that.visibility,_that.createdAt,_that.updatedAt,_that.likesCount,_that.commentsCount,_that.isSaved,_that.isLiked,_that.existingMediaPath,_that.group,_that.doctor,_that.poll,_that.casePost,_that.mentions,_that.voiceNote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _parseInt)  int? id,  String? content, @JsonKey(name: 'media_type')  String? mediaType, @JsonKey(name: 'media_path')  List<String>? mediaPath,  String? visibility, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'likes_count', fromJson: _parseInt)  int? likesCount, @JsonKey(name: 'comments_count', fromJson: _parseInt)  int? commentsCount, @JsonKey(name: 'isSaved')  bool? isSaved, @JsonKey(name: 'isLiked')  bool? isLiked, @JsonKey(name: 'existing_media_path')  List<String>? existingMediaPath,  GroupDetails? group,  DoctorModel? doctor,  PollModelResponse? poll, @JsonKey(name: 'case_post', readValue: CasePost.readFrom, fromJson: CasePost.fromJson, toJson: CasePost.toJson)  CasePost? casePost, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote)?  $default,) {final _that = this;
switch (_that) {
case _PostCommunityModel() when $default != null:
return $default(_that.id,_that.content,_that.mediaType,_that.mediaPath,_that.visibility,_that.createdAt,_that.updatedAt,_that.likesCount,_that.commentsCount,_that.isSaved,_that.isLiked,_that.existingMediaPath,_that.group,_that.doctor,_that.poll,_that.casePost,_that.mentions,_that.voiceNote);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PostCommunityModel implements PostCommunityModel {
  const _PostCommunityModel({@JsonKey(fromJson: _parseInt) this.id, this.content, @JsonKey(name: 'media_type') this.mediaType, @JsonKey(name: 'media_path')  List<String>? mediaPath, this.visibility, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'likes_count', fromJson: _parseInt) this.likesCount, @JsonKey(name: 'comments_count', fromJson: _parseInt) this.commentsCount, @JsonKey(name: 'isSaved') this.isSaved, @JsonKey(name: 'isLiked') this.isLiked, @JsonKey(name: 'existing_media_path')  List<String>? existingMediaPath, this.group, this.doctor, this.poll, @JsonKey(name: 'case_post', readValue: CasePost.readFrom, fromJson: CasePost.fromJson, toJson: CasePost.toJson) this.casePost, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) this.voiceNote}): _mediaPath = mediaPath,_existingMediaPath = existingMediaPath,_mentions = mentions;
  factory _PostCommunityModel.fromJson(Map<String, dynamic> json) => _$PostCommunityModelFromJson(json);

@override@JsonKey(fromJson: _parseInt) final  int? id;
@override final  String? content;
@override@JsonKey(name: 'media_type') final  String? mediaType;
 final  List<String>? _mediaPath;
@override@JsonKey(name: 'media_path') List<String>? get mediaPath {
  final value = _mediaPath;
  if (value == null) return null;
  if (_mediaPath is EqualUnmodifiableListView) return _mediaPath;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? visibility;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override@JsonKey(name: 'likes_count', fromJson: _parseInt) final  int? likesCount;
@override@JsonKey(name: 'comments_count', fromJson: _parseInt) final  int? commentsCount;
@override@JsonKey(name: 'isSaved') final  bool? isSaved;
@override@JsonKey(name: 'isLiked') final  bool? isLiked;
 final  List<String>? _existingMediaPath;
@override@JsonKey(name: 'existing_media_path') List<String>? get existingMediaPath {
  final value = _existingMediaPath;
  if (value == null) return null;
  if (_existingMediaPath is EqualUnmodifiableListView) return _existingMediaPath;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  GroupDetails? group;
@override final  DoctorModel? doctor;
@override final  PollModelResponse? poll;
/// A discussed case or a case of the week (v4 only).
@override@JsonKey(name: 'case_post', readValue: CasePost.readFrom, fromJson: CasePost.fromJson, toJson: CasePost.toJson) final  CasePost? casePost;
/// Doctors named in [content] (v4 only).
 final  List<Mention>? _mentions;
/// Doctors named in [content] (v4 only).
@override@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? get mentions {
  final value = _mentions;
  if (value == null) return null;
  if (_mentions is EqualUnmodifiableListView) return _mentions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// v4 only.
@override@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) final  VoiceNote? voiceNote;

/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PostCommunityModelCopyWith<_PostCommunityModel> get copyWith => __$PostCommunityModelCopyWithImpl<_PostCommunityModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PostCommunityModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PostCommunityModel&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.mediaType, mediaType) || other.mediaType == mediaType)&&const DeepCollectionEquality().equals(other.mediaPath, _mediaPath)&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.likesCount, likesCount) || other.likesCount == likesCount)&&(identical(other.commentsCount, commentsCount) || other.commentsCount == commentsCount)&&(identical(other.isSaved, isSaved) || other.isSaved == isSaved)&&(identical(other.isLiked, isLiked) || other.isLiked == isLiked)&&const DeepCollectionEquality().equals(other.existingMediaPath, _existingMediaPath)&&(identical(other.group, group) || other.group == group)&&(identical(other.doctor, doctor) || other.doctor == doctor)&&(identical(other.poll, poll) || other.poll == poll)&&(identical(other.casePost, casePost) || other.casePost == casePost)&&const DeepCollectionEquality().equals(other.mentions, _mentions)&&(identical(other.voiceNote, voiceNote) || other.voiceNote == voiceNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,content,mediaType,const DeepCollectionEquality().hash(_mediaPath),visibility,createdAt,updatedAt,likesCount,commentsCount,isSaved,isLiked,const DeepCollectionEquality().hash(_existingMediaPath),group,doctor,poll,casePost,const DeepCollectionEquality().hash(_mentions),voiceNote);
}

@override
String toString() {
    return 'PostCommunityModel(id: $id, content: $content, mediaType: $mediaType, mediaPath: $mediaPath, visibility: $visibility, createdAt: $createdAt, updatedAt: $updatedAt, likesCount: $likesCount, commentsCount: $commentsCount, isSaved: $isSaved, isLiked: $isLiked, existingMediaPath: $existingMediaPath, group: $group, doctor: $doctor, poll: $poll, casePost: $casePost, mentions: $mentions, voiceNote: $voiceNote)';
}


}

/// @nodoc
abstract mixin class _$PostCommunityModelCopyWith<$Res> implements $PostCommunityModelCopyWith<$Res> {
  factory _$PostCommunityModelCopyWith(_PostCommunityModel value, $Res Function(_PostCommunityModel) _then) = __$PostCommunityModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _parseInt) int? id, String? content,@JsonKey(name: 'media_type') String? mediaType,@JsonKey(name: 'media_path') List<String>? mediaPath, String? visibility,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'likes_count', fromJson: _parseInt) int? likesCount,@JsonKey(name: 'comments_count', fromJson: _parseInt) int? commentsCount,@JsonKey(name: 'isSaved') bool? isSaved,@JsonKey(name: 'isLiked') bool? isLiked,@JsonKey(name: 'existing_media_path') List<String>? existingMediaPath, GroupDetails? group, DoctorModel? doctor, PollModelResponse? poll,@JsonKey(name: 'case_post', readValue: CasePost.readFrom, fromJson: CasePost.fromJson, toJson: CasePost.toJson) CasePost? casePost,@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? mentions,@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? voiceNote
});


@override $GroupDetailsCopyWith<$Res>? get group;@override $DoctorModelCopyWith<$Res>? get doctor;@override $PollModelResponseCopyWith<$Res>? get poll;

}
/// @nodoc
class __$PostCommunityModelCopyWithImpl<$Res>
    implements _$PostCommunityModelCopyWith<$Res> {
  __$PostCommunityModelCopyWithImpl(this._self, this._then);

  final _PostCommunityModel _self;
  final $Res Function(_PostCommunityModel) _then;

/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? content = freezed,Object? mediaType = freezed,Object? mediaPath = freezed,Object? visibility = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? likesCount = freezed,Object? commentsCount = freezed,Object? isSaved = freezed,Object? isLiked = freezed,Object? existingMediaPath = freezed,Object? group = freezed,Object? doctor = freezed,Object? poll = freezed,Object? casePost = freezed,Object? mentions = freezed,Object? voiceNote = freezed,}) {
  return _then(_PostCommunityModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,mediaType: freezed == mediaType ? _self.mediaType : mediaType // ignore: cast_nullable_to_non_nullable
as String?,mediaPath: freezed == mediaPath ? _self._mediaPath : mediaPath // ignore: cast_nullable_to_non_nullable
as List<String>?,visibility: freezed == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,likesCount: freezed == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int?,commentsCount: freezed == commentsCount ? _self.commentsCount : commentsCount // ignore: cast_nullable_to_non_nullable
as int?,isSaved: freezed == isSaved ? _self.isSaved : isSaved // ignore: cast_nullable_to_non_nullable
as bool?,isLiked: freezed == isLiked ? _self.isLiked : isLiked // ignore: cast_nullable_to_non_nullable
as bool?,existingMediaPath: freezed == existingMediaPath ? _self._existingMediaPath : existingMediaPath // ignore: cast_nullable_to_non_nullable
as List<String>?,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as GroupDetails?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,poll: freezed == poll ? _self.poll : poll // ignore: cast_nullable_to_non_nullable
as PollModelResponse?,casePost: freezed == casePost ? _self.casePost : casePost // ignore: cast_nullable_to_non_nullable
as CasePost?,mentions: freezed == mentions ? _self._mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<Mention>?,voiceNote: freezed == voiceNote ? _self.voiceNote : voiceNote // ignore: cast_nullable_to_non_nullable
as VoiceNote?,
  ));
}

/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GroupDetailsCopyWith<$Res>? get group {
    if (_self.group == null) {
    return null;
  }

  return $GroupDetailsCopyWith<$Res>(_self.group!, (value) {
    return _then(_self.copyWith(group: value));
  });
}/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get doctor {
    if (_self.doctor == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.doctor!, (value) {
    return _then(_self.copyWith(doctor: value));
  });
}/// Create a copy of PostCommunityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PollModelResponseCopyWith<$Res>? get poll {
    if (_self.poll == null) {
    return null;
  }

  return $PollModelResponseCopyWith<$Res>(_self.poll!, (value) {
    return _then(_self.copyWith(poll: value));
  });
}
}


/// @nodoc
mixin _$PollModelResponse {

@JsonKey(fromJson: _parseInt) int? get id; String? get content;@JsonKey(name: 'feed_post_id', fromJson: _parseInt) int? get feedPostId; String? get question;@JsonKey(name: 'allow_add_options') bool? get allowAddOptions;@JsonKey(name: 'allow_multiple_choice') bool? get allowMultipleChoice;/// Doctors can see who chose what. False or missing: the votes are
/// secret.
@JsonKey(name: 'show_names') bool? get showNames;/// Doctors who voted, each counted once.
@JsonKey(name: 'voters_count', fromJson: _parseInt) int? get votersCount;@JsonKey(readValue: _readOrder, includeToJson: false) int? get readOrder;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt; List<PollOptionsModelResponse>? get options;
/// Create a copy of PollModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PollModelResponseCopyWith<PollModelResponse> get copyWith => _$PollModelResponseCopyWithImpl<PollModelResponse>(this as PollModelResponse, _$identity);

  /// Serializes this PollModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PollModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PollModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.feedPostId, _this.feedPostId) || other.feedPostId == _this.feedPostId)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.allowAddOptions, _this.allowAddOptions) || other.allowAddOptions == _this.allowAddOptions)&&(identical(other.allowMultipleChoice, _this.allowMultipleChoice) || other.allowMultipleChoice == _this.allowMultipleChoice)&&(identical(other.showNames, _this.showNames) || other.showNames == _this.showNames)&&(identical(other.votersCount, _this.votersCount) || other.votersCount == _this.votersCount)&&(identical(other.readOrder, _this.readOrder) || other.readOrder == _this.readOrder)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.options, _this.options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PollModelResponse;
  return Object.hash(runtimeType,_this.id,_this.content,_this.feedPostId,_this.question,_this.allowAddOptions,_this.allowMultipleChoice,_this.showNames,_this.votersCount,_this.readOrder,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.options));
}

@override
String toString() {
  final _this = this as PollModelResponse;
  return 'PollModelResponse(id: ${_this.id}, content: ${_this.content}, feedPostId: ${_this.feedPostId}, question: ${_this.question}, allowAddOptions: ${_this.allowAddOptions}, allowMultipleChoice: ${_this.allowMultipleChoice}, showNames: ${_this.showNames}, votersCount: ${_this.votersCount}, readOrder: ${_this.readOrder}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, options: ${_this.options})';
}


}

/// @nodoc
abstract mixin class $PollModelResponseCopyWith<$Res>  {
  factory $PollModelResponseCopyWith(PollModelResponse value, $Res Function(PollModelResponse) _then) = _$PollModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _parseInt) int? id, String? content,@JsonKey(name: 'feed_post_id', fromJson: _parseInt) int? feedPostId, String? question,@JsonKey(name: 'allow_add_options') bool? allowAddOptions,@JsonKey(name: 'allow_multiple_choice') bool? allowMultipleChoice,@JsonKey(name: 'show_names') bool? showNames,@JsonKey(name: 'voters_count', fromJson: _parseInt) int? votersCount,@JsonKey(readValue: _readOrder, includeToJson: false) int? readOrder,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt, List<PollOptionsModelResponse>? options
});




}
/// @nodoc
class _$PollModelResponseCopyWithImpl<$Res>
    implements $PollModelResponseCopyWith<$Res> {
  _$PollModelResponseCopyWithImpl(this._self, this._then);

  final PollModelResponse _self;
  final $Res Function(PollModelResponse) _then;

/// Create a copy of PollModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? content = freezed,Object? feedPostId = freezed,Object? question = freezed,Object? allowAddOptions = freezed,Object? allowMultipleChoice = freezed,Object? showNames = freezed,Object? votersCount = freezed,Object? readOrder = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? options = freezed,}) {
  return _then(PollModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,feedPostId: freezed == feedPostId ? _self.feedPostId : feedPostId // ignore: cast_nullable_to_non_nullable
as int?,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String?,allowAddOptions: freezed == allowAddOptions ? _self.allowAddOptions : allowAddOptions // ignore: cast_nullable_to_non_nullable
as bool?,allowMultipleChoice: freezed == allowMultipleChoice ? _self.allowMultipleChoice : allowMultipleChoice // ignore: cast_nullable_to_non_nullable
as bool?,showNames: freezed == showNames ? _self.showNames : showNames // ignore: cast_nullable_to_non_nullable
as bool?,votersCount: freezed == votersCount ? _self.votersCount : votersCount // ignore: cast_nullable_to_non_nullable
as int?,readOrder: freezed == readOrder ? _self.readOrder : readOrder // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,options: freezed == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<PollOptionsModelResponse>?,
  ));
}

}


/// Adds pattern-matching-related methods to [PollModelResponse].
extension PollModelResponsePatterns on PollModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PollModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PollModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PollModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _PollModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PollModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PollModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseInt)  int? id,  String? content, @JsonKey(name: 'feed_post_id', fromJson: _parseInt)  int? feedPostId,  String? question, @JsonKey(name: 'allow_add_options')  bool? allowAddOptions, @JsonKey(name: 'allow_multiple_choice')  bool? allowMultipleChoice, @JsonKey(name: 'show_names')  bool? showNames, @JsonKey(name: 'voters_count', fromJson: _parseInt)  int? votersCount, @JsonKey(readValue: _readOrder, includeToJson: false)  int? readOrder, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt,  List<PollOptionsModelResponse>? options)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PollModelResponse() when $default != null:
return $default(_that.id,_that.content,_that.feedPostId,_that.question,_that.allowAddOptions,_that.allowMultipleChoice,_that.showNames,_that.votersCount,_that.readOrder,_that.createdAt,_that.updatedAt,_that.options);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseInt)  int? id,  String? content, @JsonKey(name: 'feed_post_id', fromJson: _parseInt)  int? feedPostId,  String? question, @JsonKey(name: 'allow_add_options')  bool? allowAddOptions, @JsonKey(name: 'allow_multiple_choice')  bool? allowMultipleChoice, @JsonKey(name: 'show_names')  bool? showNames, @JsonKey(name: 'voters_count', fromJson: _parseInt)  int? votersCount, @JsonKey(readValue: _readOrder, includeToJson: false)  int? readOrder, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt,  List<PollOptionsModelResponse>? options)  $default,) {final _that = this;
switch (_that) {
case _PollModelResponse():
return $default(_that.id,_that.content,_that.feedPostId,_that.question,_that.allowAddOptions,_that.allowMultipleChoice,_that.showNames,_that.votersCount,_that.readOrder,_that.createdAt,_that.updatedAt,_that.options);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _parseInt)  int? id,  String? content, @JsonKey(name: 'feed_post_id', fromJson: _parseInt)  int? feedPostId,  String? question, @JsonKey(name: 'allow_add_options')  bool? allowAddOptions, @JsonKey(name: 'allow_multiple_choice')  bool? allowMultipleChoice, @JsonKey(name: 'show_names')  bool? showNames, @JsonKey(name: 'voters_count', fromJson: _parseInt)  int? votersCount, @JsonKey(readValue: _readOrder, includeToJson: false)  int? readOrder, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt,  List<PollOptionsModelResponse>? options)?  $default,) {final _that = this;
switch (_that) {
case _PollModelResponse() when $default != null:
return $default(_that.id,_that.content,_that.feedPostId,_that.question,_that.allowAddOptions,_that.allowMultipleChoice,_that.showNames,_that.votersCount,_that.readOrder,_that.createdAt,_that.updatedAt,_that.options);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PollModelResponse implements PollModelResponse {
  const _PollModelResponse({@JsonKey(fromJson: _parseInt) this.id, this.content, @JsonKey(name: 'feed_post_id', fromJson: _parseInt) this.feedPostId, this.question, @JsonKey(name: 'allow_add_options') this.allowAddOptions, @JsonKey(name: 'allow_multiple_choice') this.allowMultipleChoice, @JsonKey(name: 'show_names') this.showNames, @JsonKey(name: 'voters_count', fromJson: _parseInt) this.votersCount, @JsonKey(readValue: _readOrder, includeToJson: false) this.readOrder, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt,  List<PollOptionsModelResponse>? options}): _options = options;
  factory _PollModelResponse.fromJson(Map<String, dynamic> json) => _$PollModelResponseFromJson(json);

@override@JsonKey(fromJson: _parseInt) final  int? id;
@override final  String? content;
@override@JsonKey(name: 'feed_post_id', fromJson: _parseInt) final  int? feedPostId;
@override final  String? question;
@override@JsonKey(name: 'allow_add_options') final  bool? allowAddOptions;
@override@JsonKey(name: 'allow_multiple_choice') final  bool? allowMultipleChoice;
/// Doctors can see who chose what. False or missing: the votes are
/// secret.
@override@JsonKey(name: 'show_names') final  bool? showNames;
/// Doctors who voted, each counted once.
@override@JsonKey(name: 'voters_count', fromJson: _parseInt) final  int? votersCount;
@override@JsonKey(readValue: _readOrder, includeToJson: false) final  int? readOrder;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
 final  List<PollOptionsModelResponse>? _options;
@override List<PollOptionsModelResponse>? get options {
  final value = _options;
  if (value == null) return null;
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of PollModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PollModelResponseCopyWith<_PollModelResponse> get copyWith => __$PollModelResponseCopyWithImpl<_PollModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PollModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PollModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.content, content) || other.content == content)&&(identical(other.feedPostId, feedPostId) || other.feedPostId == feedPostId)&&(identical(other.question, question) || other.question == question)&&(identical(other.allowAddOptions, allowAddOptions) || other.allowAddOptions == allowAddOptions)&&(identical(other.allowMultipleChoice, allowMultipleChoice) || other.allowMultipleChoice == allowMultipleChoice)&&(identical(other.showNames, showNames) || other.showNames == showNames)&&(identical(other.votersCount, votersCount) || other.votersCount == votersCount)&&(identical(other.readOrder, readOrder) || other.readOrder == readOrder)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.options, _options));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,content,feedPostId,question,allowAddOptions,allowMultipleChoice,showNames,votersCount,readOrder,createdAt,updatedAt,const DeepCollectionEquality().hash(_options));
}

@override
String toString() {
    return 'PollModelResponse(id: $id, content: $content, feedPostId: $feedPostId, question: $question, allowAddOptions: $allowAddOptions, allowMultipleChoice: $allowMultipleChoice, showNames: $showNames, votersCount: $votersCount, readOrder: $readOrder, createdAt: $createdAt, updatedAt: $updatedAt, options: $options)';
}


}

/// @nodoc
abstract mixin class _$PollModelResponseCopyWith<$Res> implements $PollModelResponseCopyWith<$Res> {
  factory _$PollModelResponseCopyWith(_PollModelResponse value, $Res Function(_PollModelResponse) _then) = __$PollModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _parseInt) int? id, String? content,@JsonKey(name: 'feed_post_id', fromJson: _parseInt) int? feedPostId, String? question,@JsonKey(name: 'allow_add_options') bool? allowAddOptions,@JsonKey(name: 'allow_multiple_choice') bool? allowMultipleChoice,@JsonKey(name: 'show_names') bool? showNames,@JsonKey(name: 'voters_count', fromJson: _parseInt) int? votersCount,@JsonKey(readValue: _readOrder, includeToJson: false) int? readOrder,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt, List<PollOptionsModelResponse>? options
});




}
/// @nodoc
class __$PollModelResponseCopyWithImpl<$Res>
    implements _$PollModelResponseCopyWith<$Res> {
  __$PollModelResponseCopyWithImpl(this._self, this._then);

  final _PollModelResponse _self;
  final $Res Function(_PollModelResponse) _then;

/// Create a copy of PollModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? content = freezed,Object? feedPostId = freezed,Object? question = freezed,Object? allowAddOptions = freezed,Object? allowMultipleChoice = freezed,Object? showNames = freezed,Object? votersCount = freezed,Object? readOrder = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? options = freezed,}) {
  return _then(_PollModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,feedPostId: freezed == feedPostId ? _self.feedPostId : feedPostId // ignore: cast_nullable_to_non_nullable
as int?,question: freezed == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String?,allowAddOptions: freezed == allowAddOptions ? _self.allowAddOptions : allowAddOptions // ignore: cast_nullable_to_non_nullable
as bool?,allowMultipleChoice: freezed == allowMultipleChoice ? _self.allowMultipleChoice : allowMultipleChoice // ignore: cast_nullable_to_non_nullable
as bool?,showNames: freezed == showNames ? _self.showNames : showNames // ignore: cast_nullable_to_non_nullable
as bool?,votersCount: freezed == votersCount ? _self.votersCount : votersCount // ignore: cast_nullable_to_non_nullable
as int?,readOrder: freezed == readOrder ? _self.readOrder : readOrder // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,options: freezed == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<PollOptionsModelResponse>?,
  ));
}


}


/// @nodoc
mixin _$PollOptionsModelResponse {

@JsonKey(fromJson: _parseInt) int? get id;@JsonKey(name: 'poll_id', fromJson: _parseInt) int? get pollId;@JsonKey(name: 'option_text') String? get optionText;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;@JsonKey(name: 'votes_count', fromJson: _parseInt) int? get votesCount;@JsonKey(name: 'is_voted') bool? get isVoted;
/// Create a copy of PollOptionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PollOptionsModelResponseCopyWith<PollOptionsModelResponse> get copyWith => _$PollOptionsModelResponseCopyWithImpl<PollOptionsModelResponse>(this as PollOptionsModelResponse, _$identity);

  /// Serializes this PollOptionsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PollOptionsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PollOptionsModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.pollId, _this.pollId) || other.pollId == _this.pollId)&&(identical(other.optionText, _this.optionText) || other.optionText == _this.optionText)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.votesCount, _this.votesCount) || other.votesCount == _this.votesCount)&&(identical(other.isVoted, _this.isVoted) || other.isVoted == _this.isVoted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PollOptionsModelResponse;
  return Object.hash(runtimeType,_this.id,_this.pollId,_this.optionText,_this.createdAt,_this.updatedAt,_this.votesCount,_this.isVoted);
}

@override
String toString() {
  final _this = this as PollOptionsModelResponse;
  return 'PollOptionsModelResponse(id: ${_this.id}, pollId: ${_this.pollId}, optionText: ${_this.optionText}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, votesCount: ${_this.votesCount}, isVoted: ${_this.isVoted})';
}


}

/// @nodoc
abstract mixin class $PollOptionsModelResponseCopyWith<$Res>  {
  factory $PollOptionsModelResponseCopyWith(PollOptionsModelResponse value, $Res Function(PollOptionsModelResponse) _then) = _$PollOptionsModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _parseInt) int? id,@JsonKey(name: 'poll_id', fromJson: _parseInt) int? pollId,@JsonKey(name: 'option_text') String? optionText,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'votes_count', fromJson: _parseInt) int? votesCount,@JsonKey(name: 'is_voted') bool? isVoted
});




}
/// @nodoc
class _$PollOptionsModelResponseCopyWithImpl<$Res>
    implements $PollOptionsModelResponseCopyWith<$Res> {
  _$PollOptionsModelResponseCopyWithImpl(this._self, this._then);

  final PollOptionsModelResponse _self;
  final $Res Function(PollOptionsModelResponse) _then;

/// Create a copy of PollOptionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? pollId = freezed,Object? optionText = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? votesCount = freezed,Object? isVoted = freezed,}) {
  return _then(PollOptionsModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,pollId: freezed == pollId ? _self.pollId : pollId // ignore: cast_nullable_to_non_nullable
as int?,optionText: freezed == optionText ? _self.optionText : optionText // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,votesCount: freezed == votesCount ? _self.votesCount : votesCount // ignore: cast_nullable_to_non_nullable
as int?,isVoted: freezed == isVoted ? _self.isVoted : isVoted // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [PollOptionsModelResponse].
extension PollOptionsModelResponsePatterns on PollOptionsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PollOptionsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PollOptionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PollOptionsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _PollOptionsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PollOptionsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PollOptionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseInt)  int? id, @JsonKey(name: 'poll_id', fromJson: _parseInt)  int? pollId, @JsonKey(name: 'option_text')  String? optionText, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'votes_count', fromJson: _parseInt)  int? votesCount, @JsonKey(name: 'is_voted')  bool? isVoted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PollOptionsModelResponse() when $default != null:
return $default(_that.id,_that.pollId,_that.optionText,_that.createdAt,_that.updatedAt,_that.votesCount,_that.isVoted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseInt)  int? id, @JsonKey(name: 'poll_id', fromJson: _parseInt)  int? pollId, @JsonKey(name: 'option_text')  String? optionText, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'votes_count', fromJson: _parseInt)  int? votesCount, @JsonKey(name: 'is_voted')  bool? isVoted)  $default,) {final _that = this;
switch (_that) {
case _PollOptionsModelResponse():
return $default(_that.id,_that.pollId,_that.optionText,_that.createdAt,_that.updatedAt,_that.votesCount,_that.isVoted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _parseInt)  int? id, @JsonKey(name: 'poll_id', fromJson: _parseInt)  int? pollId, @JsonKey(name: 'option_text')  String? optionText, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'votes_count', fromJson: _parseInt)  int? votesCount, @JsonKey(name: 'is_voted')  bool? isVoted)?  $default,) {final _that = this;
switch (_that) {
case _PollOptionsModelResponse() when $default != null:
return $default(_that.id,_that.pollId,_that.optionText,_that.createdAt,_that.updatedAt,_that.votesCount,_that.isVoted);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PollOptionsModelResponse implements PollOptionsModelResponse {
  const _PollOptionsModelResponse({@JsonKey(fromJson: _parseInt) this.id, @JsonKey(name: 'poll_id', fromJson: _parseInt) this.pollId, @JsonKey(name: 'option_text') this.optionText, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'votes_count', fromJson: _parseInt) this.votesCount, @JsonKey(name: 'is_voted') this.isVoted});
  factory _PollOptionsModelResponse.fromJson(Map<String, dynamic> json) => _$PollOptionsModelResponseFromJson(json);

@override@JsonKey(fromJson: _parseInt) final  int? id;
@override@JsonKey(name: 'poll_id', fromJson: _parseInt) final  int? pollId;
@override@JsonKey(name: 'option_text') final  String? optionText;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override@JsonKey(name: 'votes_count', fromJson: _parseInt) final  int? votesCount;
@override@JsonKey(name: 'is_voted') final  bool? isVoted;

/// Create a copy of PollOptionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PollOptionsModelResponseCopyWith<_PollOptionsModelResponse> get copyWith => __$PollOptionsModelResponseCopyWithImpl<_PollOptionsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PollOptionsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PollOptionsModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.pollId, pollId) || other.pollId == pollId)&&(identical(other.optionText, optionText) || other.optionText == optionText)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.votesCount, votesCount) || other.votesCount == votesCount)&&(identical(other.isVoted, isVoted) || other.isVoted == isVoted));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,pollId,optionText,createdAt,updatedAt,votesCount,isVoted);
}

@override
String toString() {
    return 'PollOptionsModelResponse(id: $id, pollId: $pollId, optionText: $optionText, createdAt: $createdAt, updatedAt: $updatedAt, votesCount: $votesCount, isVoted: $isVoted)';
}


}

/// @nodoc
abstract mixin class _$PollOptionsModelResponseCopyWith<$Res> implements $PollOptionsModelResponseCopyWith<$Res> {
  factory _$PollOptionsModelResponseCopyWith(_PollOptionsModelResponse value, $Res Function(_PollOptionsModelResponse) _then) = __$PollOptionsModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _parseInt) int? id,@JsonKey(name: 'poll_id', fromJson: _parseInt) int? pollId,@JsonKey(name: 'option_text') String? optionText,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'votes_count', fromJson: _parseInt) int? votesCount,@JsonKey(name: 'is_voted') bool? isVoted
});




}
/// @nodoc
class __$PollOptionsModelResponseCopyWithImpl<$Res>
    implements _$PollOptionsModelResponseCopyWith<$Res> {
  __$PollOptionsModelResponseCopyWithImpl(this._self, this._then);

  final _PollOptionsModelResponse _self;
  final $Res Function(_PollOptionsModelResponse) _then;

/// Create a copy of PollOptionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? pollId = freezed,Object? optionText = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? votesCount = freezed,Object? isVoted = freezed,}) {
  return _then(_PollOptionsModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,pollId: freezed == pollId ? _self.pollId : pollId // ignore: cast_nullable_to_non_nullable
as int?,optionText: freezed == optionText ? _self.optionText : optionText // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,votesCount: freezed == votesCount ? _self.votesCount : votesCount // ignore: cast_nullable_to_non_nullable
as int?,isVoted: freezed == isVoted ? _self.isVoted : isVoted // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$GroupDetails {

@JsonKey(fromJson: _parseInt) int? get id; String? get name;
/// Create a copy of GroupDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GroupDetailsCopyWith<GroupDetails> get copyWith => _$GroupDetailsCopyWithImpl<GroupDetails>(this as GroupDetails, _$identity);

  /// Serializes this GroupDetails to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GroupDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GroupDetails&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GroupDetails;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as GroupDetails;
  return 'GroupDetails(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $GroupDetailsCopyWith<$Res>  {
  factory $GroupDetailsCopyWith(GroupDetails value, $Res Function(GroupDetails) _then) = _$GroupDetailsCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _parseInt) int? id, String? name
});




}
/// @nodoc
class _$GroupDetailsCopyWithImpl<$Res>
    implements $GroupDetailsCopyWith<$Res> {
  _$GroupDetailsCopyWithImpl(this._self, this._then);

  final GroupDetails _self;
  final $Res Function(GroupDetails) _then;

/// Create a copy of GroupDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,}) {
  return _then(GroupDetails(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GroupDetails].
extension GroupDetailsPatterns on GroupDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GroupDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GroupDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GroupDetails value)  $default,){
final _that = this;
switch (_that) {
case _GroupDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GroupDetails value)?  $default,){
final _that = this;
switch (_that) {
case _GroupDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseInt)  int? id,  String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GroupDetails() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseInt)  int? id,  String? name)  $default,) {final _that = this;
switch (_that) {
case _GroupDetails():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _parseInt)  int? id,  String? name)?  $default,) {final _that = this;
switch (_that) {
case _GroupDetails() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GroupDetails implements GroupDetails {
  const _GroupDetails({@JsonKey(fromJson: _parseInt) this.id, this.name});
  factory _GroupDetails.fromJson(Map<String, dynamic> json) => _$GroupDetailsFromJson(json);

@override@JsonKey(fromJson: _parseInt) final  int? id;
@override final  String? name;

/// Create a copy of GroupDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GroupDetailsCopyWith<_GroupDetails> get copyWith => __$GroupDetailsCopyWithImpl<_GroupDetails>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GroupDetailsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GroupDetails&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'GroupDetails(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$GroupDetailsCopyWith<$Res> implements $GroupDetailsCopyWith<$Res> {
  factory _$GroupDetailsCopyWith(_GroupDetails value, $Res Function(_GroupDetails) _then) = __$GroupDetailsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _parseInt) int? id, String? name
});




}
/// @nodoc
class __$GroupDetailsCopyWithImpl<$Res>
    implements _$GroupDetailsCopyWith<$Res> {
  __$GroupDetailsCopyWithImpl(this._self, this._then);

  final _GroupDetails _self;
  final $Res Function(_GroupDetails) _then;

/// Create a copy of GroupDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,}) {
  return _then(_GroupDetails(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
