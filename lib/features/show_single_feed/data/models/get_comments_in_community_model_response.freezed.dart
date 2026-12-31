// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_comments_in_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetCommentsInCommunityModelResponse {

 bool? get value; PostCommentsData? get data; String? get message;
/// Create a copy of GetCommentsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetCommentsInCommunityModelResponseCopyWith<GetCommentsInCommunityModelResponse> get copyWith => _$GetCommentsInCommunityModelResponseCopyWithImpl<GetCommentsInCommunityModelResponse>(this as GetCommentsInCommunityModelResponse, _$identity);

  /// Serializes this GetCommentsInCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetCommentsInCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetCommentsInCommunityModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetCommentsInCommunityModelResponse;
  return Object.hash(runtimeType,_this.value,_this.data,_this.message);
}

@override
String toString() {
  final _this = this as GetCommentsInCommunityModelResponse;
  return 'GetCommentsInCommunityModelResponse(value: ${_this.value}, data: ${_this.data}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $GetCommentsInCommunityModelResponseCopyWith<$Res>  {
  factory $GetCommentsInCommunityModelResponseCopyWith(GetCommentsInCommunityModelResponse value, $Res Function(GetCommentsInCommunityModelResponse) _then) = _$GetCommentsInCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, PostCommentsData? data, String? message
});


$PostCommentsDataCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetCommentsInCommunityModelResponseCopyWithImpl<$Res>
    implements $GetCommentsInCommunityModelResponseCopyWith<$Res> {
  _$GetCommentsInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final GetCommentsInCommunityModelResponse _self;
  final $Res Function(GetCommentsInCommunityModelResponse) _then;

/// Create a copy of GetCommentsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,Object? message = freezed,}) {
  return _then(GetCommentsInCommunityModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as PostCommentsData?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of GetCommentsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PostCommentsDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $PostCommentsDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetCommentsInCommunityModelResponse].
extension GetCommentsInCommunityModelResponsePatterns on GetCommentsInCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetCommentsInCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetCommentsInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetCommentsInCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetCommentsInCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetCommentsInCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetCommentsInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  PostCommentsData? data,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetCommentsInCommunityModelResponse() when $default != null:
return $default(_that.value,_that.data,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  PostCommentsData? data,  String? message)  $default,) {final _that = this;
switch (_that) {
case _GetCommentsInCommunityModelResponse():
return $default(_that.value,_that.data,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  PostCommentsData? data,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _GetCommentsInCommunityModelResponse() when $default != null:
return $default(_that.value,_that.data,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetCommentsInCommunityModelResponse implements GetCommentsInCommunityModelResponse {
  const _GetCommentsInCommunityModelResponse({this.value, this.data, this.message});
  factory _GetCommentsInCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$GetCommentsInCommunityModelResponseFromJson(json);

@override final  bool? value;
@override final  PostCommentsData? data;
@override final  String? message;

/// Create a copy of GetCommentsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetCommentsInCommunityModelResponseCopyWith<_GetCommentsInCommunityModelResponse> get copyWith => __$GetCommentsInCommunityModelResponseCopyWithImpl<_GetCommentsInCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetCommentsInCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetCommentsInCommunityModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.data, data) || other.data == data)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,data,message);
}

@override
String toString() {
    return 'GetCommentsInCommunityModelResponse(value: $value, data: $data, message: $message)';
}


}

/// @nodoc
abstract mixin class _$GetCommentsInCommunityModelResponseCopyWith<$Res> implements $GetCommentsInCommunityModelResponseCopyWith<$Res> {
  factory _$GetCommentsInCommunityModelResponseCopyWith(_GetCommentsInCommunityModelResponse value, $Res Function(_GetCommentsInCommunityModelResponse) _then) = __$GetCommentsInCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, PostCommentsData? data, String? message
});


@override $PostCommentsDataCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetCommentsInCommunityModelResponseCopyWithImpl<$Res>
    implements _$GetCommentsInCommunityModelResponseCopyWith<$Res> {
  __$GetCommentsInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _GetCommentsInCommunityModelResponse _self;
  final $Res Function(_GetCommentsInCommunityModelResponse) _then;

/// Create a copy of GetCommentsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,Object? message = freezed,}) {
  return _then(_GetCommentsInCommunityModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as PostCommentsData?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of GetCommentsInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PostCommentsDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $PostCommentsDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$PostCommentsData {

@JsonKey(name: 'current_page') int? get currentPage; List<CommentModelInCommunity>? get data;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl; List<Link>? get links;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path;@JsonKey(name: 'per_page') int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of PostCommentsData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PostCommentsDataCopyWith<PostCommentsData> get copyWith => _$PostCommentsDataCopyWithImpl<PostCommentsData>(this as PostCommentsData, _$identity);

  /// Serializes this PostCommentsData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PostCommentsData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PostCommentsData&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PostCommentsData;
  return Object.hash(runtimeType,_this.currentPage,const DeepCollectionEquality().hash(_this.data),_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,const DeepCollectionEquality().hash(_this.links),_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as PostCommentsData;
  return 'PostCommentsData(currentPage: ${_this.currentPage}, data: ${_this.data}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, links: ${_this.links}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $PostCommentsDataCopyWith<$Res>  {
  factory $PostCommentsDataCopyWith(PostCommentsData value, $Res Function(PostCommentsData) _then) = _$PostCommentsDataCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<CommentModelInCommunity>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path,@JsonKey(name: 'per_page') int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$PostCommentsDataCopyWithImpl<$Res>
    implements $PostCommentsDataCopyWith<$Res> {
  _$PostCommentsDataCopyWithImpl(this._self, this._then);

  final PostCommentsData _self;
  final $Res Function(PostCommentsData) _then;

/// Create a copy of PostCommentsData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(PostCommentsData(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<CommentModelInCommunity>?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [PostCommentsData].
extension PostCommentsDataPatterns on PostCommentsData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PostCommentsData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PostCommentsData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PostCommentsData value)  $default,){
final _that = this;
switch (_that) {
case _PostCommentsData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PostCommentsData value)?  $default,){
final _that = this;
switch (_that) {
case _PostCommentsData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<CommentModelInCommunity>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path, @JsonKey(name: 'per_page')  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PostCommentsData() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<CommentModelInCommunity>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path, @JsonKey(name: 'per_page')  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)  $default,) {final _that = this;
switch (_that) {
case _PostCommentsData():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'current_page')  int? currentPage,  List<CommentModelInCommunity>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path, @JsonKey(name: 'per_page')  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,) {final _that = this;
switch (_that) {
case _PostCommentsData() when $default != null:
return $default(_that.currentPage,_that.data,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PostCommentsData implements PostCommentsData {
  const _PostCommentsData({@JsonKey(name: 'current_page') this.currentPage,  List<CommentModelInCommunity>? data, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, @JsonKey(name: 'per_page') this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data,_links = links;
  factory _PostCommentsData.fromJson(Map<String, dynamic> json) => _$PostCommentsDataFromJson(json);

@override@JsonKey(name: 'current_page') final  int? currentPage;
 final  List<CommentModelInCommunity>? _data;
@override List<CommentModelInCommunity>? get data {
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
@override@JsonKey(name: 'per_page') final  int? perPage;
@override@JsonKey(name: 'prev_page_url') final  String? prevPageUrl;
@override final  int? to;
@override final  int? total;

/// Create a copy of PostCommentsData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PostCommentsDataCopyWith<_PostCommentsData> get copyWith => __$PostCommentsDataCopyWithImpl<_PostCommentsData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PostCommentsDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PostCommentsData&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,const DeepCollectionEquality().hash(_data),firstPageUrl,from,lastPage,lastPageUrl,const DeepCollectionEquality().hash(_links),nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'PostCommentsData(currentPage: $currentPage, data: $data, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, links: $links, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$PostCommentsDataCopyWith<$Res> implements $PostCommentsDataCopyWith<$Res> {
  factory _$PostCommentsDataCopyWith(_PostCommentsData value, $Res Function(_PostCommentsData) _then) = __$PostCommentsDataCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<CommentModelInCommunity>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path,@JsonKey(name: 'per_page') int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$PostCommentsDataCopyWithImpl<$Res>
    implements _$PostCommentsDataCopyWith<$Res> {
  __$PostCommentsDataCopyWithImpl(this._self, this._then);

  final _PostCommentsData _self;
  final $Res Function(_PostCommentsData) _then;

/// Create a copy of PostCommentsData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_PostCommentsData(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<CommentModelInCommunity>?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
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


/// @nodoc
mixin _$CommentModelInCommunity {

 int? get id;@JsonKey(name: 'feed_post_id') int? get feedPostId;@JsonKey(name: 'doctor_id') int? get doctorId; String? get comment;@JsonKey(name: 'parent_id') int? get parentId;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;/// When the author last corrected it (v4 only).
@JsonKey(name: 'edited_at') String? get editedAt;@JsonKey(name: 'likes_count') int? get likesCount;@JsonKey(name: 'replies_count') int? get repliesCount; bool? get isLiked; DoctorModel? get doctor; List<CommentModelInCommunity>? get replies;/// Doctors named in [comment] (v4 only).
@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? get mentions;/// v4 only.
@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? get voiceNote;/// v4 only.
@JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson) List<CommentPicture>? get images;
/// Create a copy of CommentModelInCommunity
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CommentModelInCommunityCopyWith<CommentModelInCommunity> get copyWith => _$CommentModelInCommunityCopyWithImpl<CommentModelInCommunity>(this as CommentModelInCommunity, _$identity);

  /// Serializes this CommentModelInCommunity to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CommentModelInCommunity;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CommentModelInCommunity&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.feedPostId, _this.feedPostId) || other.feedPostId == _this.feedPostId)&&(identical(other.doctorId, _this.doctorId) || other.doctorId == _this.doctorId)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.parentId, _this.parentId) || other.parentId == _this.parentId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.editedAt, _this.editedAt) || other.editedAt == _this.editedAt)&&(identical(other.likesCount, _this.likesCount) || other.likesCount == _this.likesCount)&&(identical(other.repliesCount, _this.repliesCount) || other.repliesCount == _this.repliesCount)&&(identical(other.isLiked, _this.isLiked) || other.isLiked == _this.isLiked)&&(identical(other.doctor, _this.doctor) || other.doctor == _this.doctor)&&const DeepCollectionEquality().equals(other.replies, _this.replies)&&const DeepCollectionEquality().equals(other.mentions, _this.mentions)&&(identical(other.voiceNote, _this.voiceNote) || other.voiceNote == _this.voiceNote)&&const DeepCollectionEquality().equals(other.images, _this.images));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CommentModelInCommunity;
  return Object.hash(runtimeType,_this.id,_this.feedPostId,_this.doctorId,_this.comment,_this.parentId,_this.createdAt,_this.updatedAt,_this.editedAt,_this.likesCount,_this.repliesCount,_this.isLiked,_this.doctor,const DeepCollectionEquality().hash(_this.replies),const DeepCollectionEquality().hash(_this.mentions),_this.voiceNote,const DeepCollectionEquality().hash(_this.images));
}

@override
String toString() {
  final _this = this as CommentModelInCommunity;
  return 'CommentModelInCommunity(id: ${_this.id}, feedPostId: ${_this.feedPostId}, doctorId: ${_this.doctorId}, comment: ${_this.comment}, parentId: ${_this.parentId}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, editedAt: ${_this.editedAt}, likesCount: ${_this.likesCount}, repliesCount: ${_this.repliesCount}, isLiked: ${_this.isLiked}, doctor: ${_this.doctor}, replies: ${_this.replies}, mentions: ${_this.mentions}, voiceNote: ${_this.voiceNote}, images: ${_this.images})';
}


}

/// @nodoc
abstract mixin class $CommentModelInCommunityCopyWith<$Res>  {
  factory $CommentModelInCommunityCopyWith(CommentModelInCommunity value, $Res Function(CommentModelInCommunity) _then) = _$CommentModelInCommunityCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'feed_post_id') int? feedPostId,@JsonKey(name: 'doctor_id') int? doctorId, String? comment,@JsonKey(name: 'parent_id') int? parentId,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'edited_at') String? editedAt,@JsonKey(name: 'likes_count') int? likesCount,@JsonKey(name: 'replies_count') int? repliesCount, bool? isLiked, DoctorModel? doctor, List<CommentModelInCommunity>? replies,@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? mentions,@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? voiceNote,@JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson) List<CommentPicture>? images
});


$DoctorModelCopyWith<$Res>? get doctor;

}
/// @nodoc
class _$CommentModelInCommunityCopyWithImpl<$Res>
    implements $CommentModelInCommunityCopyWith<$Res> {
  _$CommentModelInCommunityCopyWithImpl(this._self, this._then);

  final CommentModelInCommunity _self;
  final $Res Function(CommentModelInCommunity) _then;

/// Create a copy of CommentModelInCommunity
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? feedPostId = freezed,Object? doctorId = freezed,Object? comment = freezed,Object? parentId = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? editedAt = freezed,Object? likesCount = freezed,Object? repliesCount = freezed,Object? isLiked = freezed,Object? doctor = freezed,Object? replies = freezed,Object? mentions = freezed,Object? voiceNote = freezed,Object? images = freezed,}) {
  return _then(CommentModelInCommunity(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,feedPostId: freezed == feedPostId ? _self.feedPostId : feedPostId // ignore: cast_nullable_to_non_nullable
as int?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as int?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as String?,likesCount: freezed == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int?,repliesCount: freezed == repliesCount ? _self.repliesCount : repliesCount // ignore: cast_nullable_to_non_nullable
as int?,isLiked: freezed == isLiked ? _self.isLiked : isLiked // ignore: cast_nullable_to_non_nullable
as bool?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,replies: freezed == replies ? _self.replies : replies // ignore: cast_nullable_to_non_nullable
as List<CommentModelInCommunity>?,mentions: freezed == mentions ? _self.mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<Mention>?,voiceNote: freezed == voiceNote ? _self.voiceNote : voiceNote // ignore: cast_nullable_to_non_nullable
as VoiceNote?,images: freezed == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<CommentPicture>?,
  ));
}
/// Create a copy of CommentModelInCommunity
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
}
}


/// Adds pattern-matching-related methods to [CommentModelInCommunity].
extension CommentModelInCommunityPatterns on CommentModelInCommunity {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CommentModelInCommunity value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CommentModelInCommunity() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CommentModelInCommunity value)  $default,){
final _that = this;
switch (_that) {
case _CommentModelInCommunity():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CommentModelInCommunity value)?  $default,){
final _that = this;
switch (_that) {
case _CommentModelInCommunity() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'feed_post_id')  int? feedPostId, @JsonKey(name: 'doctor_id')  int? doctorId,  String? comment, @JsonKey(name: 'parent_id')  int? parentId, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'edited_at')  String? editedAt, @JsonKey(name: 'likes_count')  int? likesCount, @JsonKey(name: 'replies_count')  int? repliesCount,  bool? isLiked,  DoctorModel? doctor,  List<CommentModelInCommunity>? replies, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote, @JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson)  List<CommentPicture>? images)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CommentModelInCommunity() when $default != null:
return $default(_that.id,_that.feedPostId,_that.doctorId,_that.comment,_that.parentId,_that.createdAt,_that.updatedAt,_that.editedAt,_that.likesCount,_that.repliesCount,_that.isLiked,_that.doctor,_that.replies,_that.mentions,_that.voiceNote,_that.images);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'feed_post_id')  int? feedPostId, @JsonKey(name: 'doctor_id')  int? doctorId,  String? comment, @JsonKey(name: 'parent_id')  int? parentId, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'edited_at')  String? editedAt, @JsonKey(name: 'likes_count')  int? likesCount, @JsonKey(name: 'replies_count')  int? repliesCount,  bool? isLiked,  DoctorModel? doctor,  List<CommentModelInCommunity>? replies, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote, @JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson)  List<CommentPicture>? images)  $default,) {final _that = this;
switch (_that) {
case _CommentModelInCommunity():
return $default(_that.id,_that.feedPostId,_that.doctorId,_that.comment,_that.parentId,_that.createdAt,_that.updatedAt,_that.editedAt,_that.likesCount,_that.repliesCount,_that.isLiked,_that.doctor,_that.replies,_that.mentions,_that.voiceNote,_that.images);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'feed_post_id')  int? feedPostId, @JsonKey(name: 'doctor_id')  int? doctorId,  String? comment, @JsonKey(name: 'parent_id')  int? parentId, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'edited_at')  String? editedAt, @JsonKey(name: 'likes_count')  int? likesCount, @JsonKey(name: 'replies_count')  int? repliesCount,  bool? isLiked,  DoctorModel? doctor,  List<CommentModelInCommunity>? replies, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote, @JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson)  List<CommentPicture>? images)?  $default,) {final _that = this;
switch (_that) {
case _CommentModelInCommunity() when $default != null:
return $default(_that.id,_that.feedPostId,_that.doctorId,_that.comment,_that.parentId,_that.createdAt,_that.updatedAt,_that.editedAt,_that.likesCount,_that.repliesCount,_that.isLiked,_that.doctor,_that.replies,_that.mentions,_that.voiceNote,_that.images);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CommentModelInCommunity implements CommentModelInCommunity {
  const _CommentModelInCommunity({this.id, @JsonKey(name: 'feed_post_id') this.feedPostId, @JsonKey(name: 'doctor_id') this.doctorId, this.comment, @JsonKey(name: 'parent_id') this.parentId, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'edited_at') this.editedAt, @JsonKey(name: 'likes_count') this.likesCount, @JsonKey(name: 'replies_count') this.repliesCount, this.isLiked, this.doctor,  List<CommentModelInCommunity>? replies, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) this.voiceNote, @JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson)  List<CommentPicture>? images}): _replies = replies,_mentions = mentions,_images = images;
  factory _CommentModelInCommunity.fromJson(Map<String, dynamic> json) => _$CommentModelInCommunityFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'feed_post_id') final  int? feedPostId;
@override@JsonKey(name: 'doctor_id') final  int? doctorId;
@override final  String? comment;
@override@JsonKey(name: 'parent_id') final  int? parentId;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
/// When the author last corrected it (v4 only).
@override@JsonKey(name: 'edited_at') final  String? editedAt;
@override@JsonKey(name: 'likes_count') final  int? likesCount;
@override@JsonKey(name: 'replies_count') final  int? repliesCount;
@override final  bool? isLiked;
@override final  DoctorModel? doctor;
 final  List<CommentModelInCommunity>? _replies;
@override List<CommentModelInCommunity>? get replies {
  final value = _replies;
  if (value == null) return null;
  if (_replies is EqualUnmodifiableListView) return _replies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Doctors named in [comment] (v4 only).
 final  List<Mention>? _mentions;
/// Doctors named in [comment] (v4 only).
@override@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? get mentions {
  final value = _mentions;
  if (value == null) return null;
  if (_mentions is EqualUnmodifiableListView) return _mentions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// v4 only.
@override@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) final  VoiceNote? voiceNote;
/// v4 only.
 final  List<CommentPicture>? _images;
/// v4 only.
@override@JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson) List<CommentPicture>? get images {
  final value = _images;
  if (value == null) return null;
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of CommentModelInCommunity
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CommentModelInCommunityCopyWith<_CommentModelInCommunity> get copyWith => __$CommentModelInCommunityCopyWithImpl<_CommentModelInCommunity>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CommentModelInCommunityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CommentModelInCommunity&&(identical(other.id, id) || other.id == id)&&(identical(other.feedPostId, feedPostId) || other.feedPostId == feedPostId)&&(identical(other.doctorId, doctorId) || other.doctorId == doctorId)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.parentId, parentId) || other.parentId == parentId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.editedAt, editedAt) || other.editedAt == editedAt)&&(identical(other.likesCount, likesCount) || other.likesCount == likesCount)&&(identical(other.repliesCount, repliesCount) || other.repliesCount == repliesCount)&&(identical(other.isLiked, isLiked) || other.isLiked == isLiked)&&(identical(other.doctor, doctor) || other.doctor == doctor)&&const DeepCollectionEquality().equals(other.replies, _replies)&&const DeepCollectionEquality().equals(other.mentions, _mentions)&&(identical(other.voiceNote, voiceNote) || other.voiceNote == voiceNote)&&const DeepCollectionEquality().equals(other.images, _images));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,feedPostId,doctorId,comment,parentId,createdAt,updatedAt,editedAt,likesCount,repliesCount,isLiked,doctor,const DeepCollectionEquality().hash(_replies),const DeepCollectionEquality().hash(_mentions),voiceNote,const DeepCollectionEquality().hash(_images));
}

@override
String toString() {
    return 'CommentModelInCommunity(id: $id, feedPostId: $feedPostId, doctorId: $doctorId, comment: $comment, parentId: $parentId, createdAt: $createdAt, updatedAt: $updatedAt, editedAt: $editedAt, likesCount: $likesCount, repliesCount: $repliesCount, isLiked: $isLiked, doctor: $doctor, replies: $replies, mentions: $mentions, voiceNote: $voiceNote, images: $images)';
}


}

/// @nodoc
abstract mixin class _$CommentModelInCommunityCopyWith<$Res> implements $CommentModelInCommunityCopyWith<$Res> {
  factory _$CommentModelInCommunityCopyWith(_CommentModelInCommunity value, $Res Function(_CommentModelInCommunity) _then) = __$CommentModelInCommunityCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'feed_post_id') int? feedPostId,@JsonKey(name: 'doctor_id') int? doctorId, String? comment,@JsonKey(name: 'parent_id') int? parentId,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'edited_at') String? editedAt,@JsonKey(name: 'likes_count') int? likesCount,@JsonKey(name: 'replies_count') int? repliesCount, bool? isLiked, DoctorModel? doctor, List<CommentModelInCommunity>? replies,@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? mentions,@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? voiceNote,@JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson) List<CommentPicture>? images
});


@override $DoctorModelCopyWith<$Res>? get doctor;

}
/// @nodoc
class __$CommentModelInCommunityCopyWithImpl<$Res>
    implements _$CommentModelInCommunityCopyWith<$Res> {
  __$CommentModelInCommunityCopyWithImpl(this._self, this._then);

  final _CommentModelInCommunity _self;
  final $Res Function(_CommentModelInCommunity) _then;

/// Create a copy of CommentModelInCommunity
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? feedPostId = freezed,Object? doctorId = freezed,Object? comment = freezed,Object? parentId = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? editedAt = freezed,Object? likesCount = freezed,Object? repliesCount = freezed,Object? isLiked = freezed,Object? doctor = freezed,Object? replies = freezed,Object? mentions = freezed,Object? voiceNote = freezed,Object? images = freezed,}) {
  return _then(_CommentModelInCommunity(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,feedPostId: freezed == feedPostId ? _self.feedPostId : feedPostId // ignore: cast_nullable_to_non_nullable
as int?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as int?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,parentId: freezed == parentId ? _self.parentId : parentId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,editedAt: freezed == editedAt ? _self.editedAt : editedAt // ignore: cast_nullable_to_non_nullable
as String?,likesCount: freezed == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int?,repliesCount: freezed == repliesCount ? _self.repliesCount : repliesCount // ignore: cast_nullable_to_non_nullable
as int?,isLiked: freezed == isLiked ? _self.isLiked : isLiked // ignore: cast_nullable_to_non_nullable
as bool?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,replies: freezed == replies ? _self._replies : replies // ignore: cast_nullable_to_non_nullable
as List<CommentModelInCommunity>?,mentions: freezed == mentions ? _self._mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<Mention>?,voiceNote: freezed == voiceNote ? _self.voiceNote : voiceNote // ignore: cast_nullable_to_non_nullable
as VoiceNote?,images: freezed == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<CommentPicture>?,
  ));
}

/// Create a copy of CommentModelInCommunity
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
}
}

// dart format on
