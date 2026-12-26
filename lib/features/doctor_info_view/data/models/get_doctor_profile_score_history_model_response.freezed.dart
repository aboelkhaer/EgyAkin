// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_doctor_profile_score_history_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetDoctorProfileScoreModelResponse {

 bool? get value; GetDoctorProfileScoreDataModelResponse? get data;
/// Create a copy of GetDoctorProfileScoreModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetDoctorProfileScoreModelResponseCopyWith<GetDoctorProfileScoreModelResponse> get copyWith => _$GetDoctorProfileScoreModelResponseCopyWithImpl<GetDoctorProfileScoreModelResponse>(this as GetDoctorProfileScoreModelResponse, _$identity);

  /// Serializes this GetDoctorProfileScoreModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetDoctorProfileScoreModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetDoctorProfileScoreModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetDoctorProfileScoreModelResponse;
  return Object.hash(runtimeType,_this.value,_this.data);
}

@override
String toString() {
  final _this = this as GetDoctorProfileScoreModelResponse;
  return 'GetDoctorProfileScoreModelResponse(value: ${_this.value}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetDoctorProfileScoreModelResponseCopyWith<$Res>  {
  factory $GetDoctorProfileScoreModelResponseCopyWith(GetDoctorProfileScoreModelResponse value, $Res Function(GetDoctorProfileScoreModelResponse) _then) = _$GetDoctorProfileScoreModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, GetDoctorProfileScoreDataModelResponse? data
});


$GetDoctorProfileScoreDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetDoctorProfileScoreModelResponseCopyWithImpl<$Res>
    implements $GetDoctorProfileScoreModelResponseCopyWith<$Res> {
  _$GetDoctorProfileScoreModelResponseCopyWithImpl(this._self, this._then);

  final GetDoctorProfileScoreModelResponse _self;
  final $Res Function(GetDoctorProfileScoreModelResponse) _then;

/// Create a copy of GetDoctorProfileScoreModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(GetDoctorProfileScoreModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetDoctorProfileScoreDataModelResponse?,
  ));
}
/// Create a copy of GetDoctorProfileScoreModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetDoctorProfileScoreDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetDoctorProfileScoreDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetDoctorProfileScoreModelResponse].
extension GetDoctorProfileScoreModelResponsePatterns on GetDoctorProfileScoreModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetDoctorProfileScoreModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetDoctorProfileScoreModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetDoctorProfileScoreModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetDoctorProfileScoreModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetDoctorProfileScoreModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetDoctorProfileScoreModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  GetDoctorProfileScoreDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetDoctorProfileScoreModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  GetDoctorProfileScoreDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetDoctorProfileScoreModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  GetDoctorProfileScoreDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetDoctorProfileScoreModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetDoctorProfileScoreModelResponse implements GetDoctorProfileScoreModelResponse {
  const _GetDoctorProfileScoreModelResponse({this.value, this.data});
  factory _GetDoctorProfileScoreModelResponse.fromJson(Map<String, dynamic> json) => _$GetDoctorProfileScoreModelResponseFromJson(json);

@override final  bool? value;
@override final  GetDoctorProfileScoreDataModelResponse? data;

/// Create a copy of GetDoctorProfileScoreModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetDoctorProfileScoreModelResponseCopyWith<_GetDoctorProfileScoreModelResponse> get copyWith => __$GetDoctorProfileScoreModelResponseCopyWithImpl<_GetDoctorProfileScoreModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetDoctorProfileScoreModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetDoctorProfileScoreModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,data);
}

@override
String toString() {
    return 'GetDoctorProfileScoreModelResponse(value: $value, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetDoctorProfileScoreModelResponseCopyWith<$Res> implements $GetDoctorProfileScoreModelResponseCopyWith<$Res> {
  factory _$GetDoctorProfileScoreModelResponseCopyWith(_GetDoctorProfileScoreModelResponse value, $Res Function(_GetDoctorProfileScoreModelResponse) _then) = __$GetDoctorProfileScoreModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, GetDoctorProfileScoreDataModelResponse? data
});


@override $GetDoctorProfileScoreDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetDoctorProfileScoreModelResponseCopyWithImpl<$Res>
    implements _$GetDoctorProfileScoreModelResponseCopyWith<$Res> {
  __$GetDoctorProfileScoreModelResponseCopyWithImpl(this._self, this._then);

  final _GetDoctorProfileScoreModelResponse _self;
  final $Res Function(_GetDoctorProfileScoreModelResponse) _then;

/// Create a copy of GetDoctorProfileScoreModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(_GetDoctorProfileScoreModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetDoctorProfileScoreDataModelResponse?,
  ));
}

/// Create a copy of GetDoctorProfileScoreModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetDoctorProfileScoreDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetDoctorProfileScoreDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$GetDoctorProfileScoreDataModelResponse {

@JsonKey(name: 'current_page') int? get currentPage; List<ScoreModel>? get data;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl; List<Link>? get links;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path; int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of GetDoctorProfileScoreDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetDoctorProfileScoreDataModelResponseCopyWith<GetDoctorProfileScoreDataModelResponse> get copyWith => _$GetDoctorProfileScoreDataModelResponseCopyWithImpl<GetDoctorProfileScoreDataModelResponse>(this as GetDoctorProfileScoreDataModelResponse, _$identity);

  /// Serializes this GetDoctorProfileScoreDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetDoctorProfileScoreDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetDoctorProfileScoreDataModelResponse&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetDoctorProfileScoreDataModelResponse;
  return Object.hash(runtimeType,_this.currentPage,const DeepCollectionEquality().hash(_this.data),_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,const DeepCollectionEquality().hash(_this.links),_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as GetDoctorProfileScoreDataModelResponse;
  return 'GetDoctorProfileScoreDataModelResponse(currentPage: ${_this.currentPage}, data: ${_this.data}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, links: ${_this.links}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $GetDoctorProfileScoreDataModelResponseCopyWith<$Res>  {
  factory $GetDoctorProfileScoreDataModelResponseCopyWith(GetDoctorProfileScoreDataModelResponse value, $Res Function(GetDoctorProfileScoreDataModelResponse) _then) = _$GetDoctorProfileScoreDataModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<ScoreModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$GetDoctorProfileScoreDataModelResponseCopyWithImpl<$Res>
    implements $GetDoctorProfileScoreDataModelResponseCopyWith<$Res> {
  _$GetDoctorProfileScoreDataModelResponseCopyWithImpl(this._self, this._then);

  final GetDoctorProfileScoreDataModelResponse _self;
  final $Res Function(GetDoctorProfileScoreDataModelResponse) _then;

/// Create a copy of GetDoctorProfileScoreDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(GetDoctorProfileScoreDataModelResponse(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<ScoreModel>?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [GetDoctorProfileScoreDataModelResponse].
extension GetDoctorProfileScoreDataModelResponsePatterns on GetDoctorProfileScoreDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetDoctorProfileScoreDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetDoctorProfileScoreDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetDoctorProfileScoreDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetDoctorProfileScoreDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetDoctorProfileScoreDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetDoctorProfileScoreDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<ScoreModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetDoctorProfileScoreDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<ScoreModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)  $default,) {final _that = this;
switch (_that) {
case _GetDoctorProfileScoreDataModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'current_page')  int? currentPage,  List<ScoreModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,) {final _that = this;
switch (_that) {
case _GetDoctorProfileScoreDataModelResponse() when $default != null:
return $default(_that.currentPage,_that.data,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetDoctorProfileScoreDataModelResponse implements GetDoctorProfileScoreDataModelResponse {
  const _GetDoctorProfileScoreDataModelResponse({@JsonKey(name: 'current_page') this.currentPage,  List<ScoreModel>? data, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data,_links = links;
  factory _GetDoctorProfileScoreDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetDoctorProfileScoreDataModelResponseFromJson(json);

@override@JsonKey(name: 'current_page') final  int? currentPage;
 final  List<ScoreModel>? _data;
@override List<ScoreModel>? get data {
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

/// Create a copy of GetDoctorProfileScoreDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetDoctorProfileScoreDataModelResponseCopyWith<_GetDoctorProfileScoreDataModelResponse> get copyWith => __$GetDoctorProfileScoreDataModelResponseCopyWithImpl<_GetDoctorProfileScoreDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetDoctorProfileScoreDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetDoctorProfileScoreDataModelResponse&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,const DeepCollectionEquality().hash(_data),firstPageUrl,from,lastPage,lastPageUrl,const DeepCollectionEquality().hash(_links),nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'GetDoctorProfileScoreDataModelResponse(currentPage: $currentPage, data: $data, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, links: $links, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$GetDoctorProfileScoreDataModelResponseCopyWith<$Res> implements $GetDoctorProfileScoreDataModelResponseCopyWith<$Res> {
  factory _$GetDoctorProfileScoreDataModelResponseCopyWith(_GetDoctorProfileScoreDataModelResponse value, $Res Function(_GetDoctorProfileScoreDataModelResponse) _then) = __$GetDoctorProfileScoreDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<ScoreModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$GetDoctorProfileScoreDataModelResponseCopyWithImpl<$Res>
    implements _$GetDoctorProfileScoreDataModelResponseCopyWith<$Res> {
  __$GetDoctorProfileScoreDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetDoctorProfileScoreDataModelResponse _self;
  final $Res Function(_GetDoctorProfileScoreDataModelResponse) _then;

/// Create a copy of GetDoctorProfileScoreDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_GetDoctorProfileScoreDataModelResponse(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<ScoreModel>?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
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
mixin _$ScoreModel {

 int? get id; String? get score; String? get action; DoctorModel? get doctor;@JsonKey(name: 'updated_at') String? get updateAt;
/// Create a copy of ScoreModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScoreModelCopyWith<ScoreModel> get copyWith => _$ScoreModelCopyWithImpl<ScoreModel>(this as ScoreModel, _$identity);

  /// Serializes this ScoreModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScoreModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScoreModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.doctor, _this.doctor) || other.doctor == _this.doctor)&&(identical(other.updateAt, _this.updateAt) || other.updateAt == _this.updateAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScoreModel;
  return Object.hash(runtimeType,_this.id,_this.score,_this.action,_this.doctor,_this.updateAt);
}

@override
String toString() {
  final _this = this as ScoreModel;
  return 'ScoreModel(id: ${_this.id}, score: ${_this.score}, action: ${_this.action}, doctor: ${_this.doctor}, updateAt: ${_this.updateAt})';
}


}

/// @nodoc
abstract mixin class $ScoreModelCopyWith<$Res>  {
  factory $ScoreModelCopyWith(ScoreModel value, $Res Function(ScoreModel) _then) = _$ScoreModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? score, String? action, DoctorModel? doctor,@JsonKey(name: 'updated_at') String? updateAt
});


$DoctorModelCopyWith<$Res>? get doctor;

}
/// @nodoc
class _$ScoreModelCopyWithImpl<$Res>
    implements $ScoreModelCopyWith<$Res> {
  _$ScoreModelCopyWithImpl(this._self, this._then);

  final ScoreModel _self;
  final $Res Function(ScoreModel) _then;

/// Create a copy of ScoreModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? score = freezed,Object? action = freezed,Object? doctor = freezed,Object? updateAt = freezed,}) {
  return _then(ScoreModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as String?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,updateAt: freezed == updateAt ? _self.updateAt : updateAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ScoreModel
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


/// Adds pattern-matching-related methods to [ScoreModel].
extension ScoreModelPatterns on ScoreModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScoreModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScoreModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScoreModel value)  $default,){
final _that = this;
switch (_that) {
case _ScoreModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScoreModel value)?  $default,){
final _that = this;
switch (_that) {
case _ScoreModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? score,  String? action,  DoctorModel? doctor, @JsonKey(name: 'updated_at')  String? updateAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScoreModel() when $default != null:
return $default(_that.id,_that.score,_that.action,_that.doctor,_that.updateAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? score,  String? action,  DoctorModel? doctor, @JsonKey(name: 'updated_at')  String? updateAt)  $default,) {final _that = this;
switch (_that) {
case _ScoreModel():
return $default(_that.id,_that.score,_that.action,_that.doctor,_that.updateAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? score,  String? action,  DoctorModel? doctor, @JsonKey(name: 'updated_at')  String? updateAt)?  $default,) {final _that = this;
switch (_that) {
case _ScoreModel() when $default != null:
return $default(_that.id,_that.score,_that.action,_that.doctor,_that.updateAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScoreModel implements ScoreModel {
  const _ScoreModel({this.id, this.score, this.action, this.doctor, @JsonKey(name: 'updated_at') this.updateAt});
  factory _ScoreModel.fromJson(Map<String, dynamic> json) => _$ScoreModelFromJson(json);

@override final  int? id;
@override final  String? score;
@override final  String? action;
@override final  DoctorModel? doctor;
@override@JsonKey(name: 'updated_at') final  String? updateAt;

/// Create a copy of ScoreModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScoreModelCopyWith<_ScoreModel> get copyWith => __$ScoreModelCopyWithImpl<_ScoreModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScoreModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScoreModel&&(identical(other.id, id) || other.id == id)&&(identical(other.score, score) || other.score == score)&&(identical(other.action, action) || other.action == action)&&(identical(other.doctor, doctor) || other.doctor == doctor)&&(identical(other.updateAt, updateAt) || other.updateAt == updateAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,score,action,doctor,updateAt);
}

@override
String toString() {
    return 'ScoreModel(id: $id, score: $score, action: $action, doctor: $doctor, updateAt: $updateAt)';
}


}

/// @nodoc
abstract mixin class _$ScoreModelCopyWith<$Res> implements $ScoreModelCopyWith<$Res> {
  factory _$ScoreModelCopyWith(_ScoreModel value, $Res Function(_ScoreModel) _then) = __$ScoreModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? score, String? action, DoctorModel? doctor,@JsonKey(name: 'updated_at') String? updateAt
});


@override $DoctorModelCopyWith<$Res>? get doctor;

}
/// @nodoc
class __$ScoreModelCopyWithImpl<$Res>
    implements _$ScoreModelCopyWith<$Res> {
  __$ScoreModelCopyWithImpl(this._self, this._then);

  final _ScoreModel _self;
  final $Res Function(_ScoreModel) _then;

/// Create a copy of ScoreModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? score = freezed,Object? action = freezed,Object? doctor = freezed,Object? updateAt = freezed,}) {
  return _then(_ScoreModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as String?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,updateAt: freezed == updateAt ? _self.updateAt : updateAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ScoreModel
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
