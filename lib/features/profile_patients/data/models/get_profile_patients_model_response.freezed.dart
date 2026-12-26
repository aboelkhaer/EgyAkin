// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_profile_patients_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetProfilePatientsModelResponse {

 bool? get value;@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? get sortOptions;@JsonKey(name: 'sort') AppliedSortModelResponse? get sort; GetProfilePatientsDataModelResponse? get data;
/// Create a copy of GetProfilePatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetProfilePatientsModelResponseCopyWith<GetProfilePatientsModelResponse> get copyWith => _$GetProfilePatientsModelResponseCopyWithImpl<GetProfilePatientsModelResponse>(this as GetProfilePatientsModelResponse, _$identity);

  /// Serializes this GetProfilePatientsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetProfilePatientsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetProfilePatientsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&const DeepCollectionEquality().equals(other.sortOptions, _this.sortOptions)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetProfilePatientsModelResponse;
  return Object.hash(runtimeType,_this.value,const DeepCollectionEquality().hash(_this.sortOptions),_this.sort,_this.data);
}

@override
String toString() {
  final _this = this as GetProfilePatientsModelResponse;
  return 'GetProfilePatientsModelResponse(value: ${_this.value}, sortOptions: ${_this.sortOptions}, sort: ${_this.sort}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetProfilePatientsModelResponseCopyWith<$Res>  {
  factory $GetProfilePatientsModelResponseCopyWith(GetProfilePatientsModelResponse value, $Res Function(GetProfilePatientsModelResponse) _then) = _$GetProfilePatientsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort, GetProfilePatientsDataModelResponse? data
});


$AppliedSortModelResponseCopyWith<$Res>? get sort;$GetProfilePatientsDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetProfilePatientsModelResponseCopyWithImpl<$Res>
    implements $GetProfilePatientsModelResponseCopyWith<$Res> {
  _$GetProfilePatientsModelResponseCopyWithImpl(this._self, this._then);

  final GetProfilePatientsModelResponse _self;
  final $Res Function(GetProfilePatientsModelResponse) _then;

/// Create a copy of GetProfilePatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? data = freezed,}) {
  return _then(GetProfilePatientsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,sortOptions: freezed == sortOptions ? _self.sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetProfilePatientsDataModelResponse?,
  ));
}
/// Create a copy of GetProfilePatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppliedSortModelResponseCopyWith<$Res>? get sort {
    if (_self.sort == null) {
    return null;
  }

  return $AppliedSortModelResponseCopyWith<$Res>(_self.sort!, (value) {
    return _then(_self.copyWith(sort: value));
  });
}/// Create a copy of GetProfilePatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetProfilePatientsDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetProfilePatientsDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetProfilePatientsModelResponse].
extension GetProfilePatientsModelResponsePatterns on GetProfilePatientsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetProfilePatientsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetProfilePatientsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetProfilePatientsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetProfilePatientsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetProfilePatientsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetProfilePatientsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetProfilePatientsDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetProfilePatientsModelResponse() when $default != null:
return $default(_that.value,_that.sortOptions,_that.sort,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetProfilePatientsDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetProfilePatientsModelResponse():
return $default(_that.value,_that.sortOptions,_that.sort,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetProfilePatientsDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetProfilePatientsModelResponse() when $default != null:
return $default(_that.value,_that.sortOptions,_that.sort,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetProfilePatientsModelResponse implements GetProfilePatientsModelResponse {
  const _GetProfilePatientsModelResponse({this.value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort') this.sort, this.data}): _sortOptions = sortOptions;
  factory _GetProfilePatientsModelResponse.fromJson(Map<String, dynamic> json) => _$GetProfilePatientsModelResponseFromJson(json);

@override final  bool? value;
 final  List<SortOptionModelResponse>? _sortOptions;
@override@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? get sortOptions {
  final value = _sortOptions;
  if (value == null) return null;
  if (_sortOptions is EqualUnmodifiableListView) return _sortOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'sort') final  AppliedSortModelResponse? sort;
@override final  GetProfilePatientsDataModelResponse? data;

/// Create a copy of GetProfilePatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetProfilePatientsModelResponseCopyWith<_GetProfilePatientsModelResponse> get copyWith => __$GetProfilePatientsModelResponseCopyWithImpl<_GetProfilePatientsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetProfilePatientsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetProfilePatientsModelResponse&&(identical(other.value, value) || other.value == value)&&const DeepCollectionEquality().equals(other.sortOptions, _sortOptions)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,const DeepCollectionEquality().hash(_sortOptions),sort,data);
}

@override
String toString() {
    return 'GetProfilePatientsModelResponse(value: $value, sortOptions: $sortOptions, sort: $sort, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetProfilePatientsModelResponseCopyWith<$Res> implements $GetProfilePatientsModelResponseCopyWith<$Res> {
  factory _$GetProfilePatientsModelResponseCopyWith(_GetProfilePatientsModelResponse value, $Res Function(_GetProfilePatientsModelResponse) _then) = __$GetProfilePatientsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort, GetProfilePatientsDataModelResponse? data
});


@override $AppliedSortModelResponseCopyWith<$Res>? get sort;@override $GetProfilePatientsDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetProfilePatientsModelResponseCopyWithImpl<$Res>
    implements _$GetProfilePatientsModelResponseCopyWith<$Res> {
  __$GetProfilePatientsModelResponseCopyWithImpl(this._self, this._then);

  final _GetProfilePatientsModelResponse _self;
  final $Res Function(_GetProfilePatientsModelResponse) _then;

/// Create a copy of GetProfilePatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? data = freezed,}) {
  return _then(_GetProfilePatientsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,sortOptions: freezed == sortOptions ? _self._sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetProfilePatientsDataModelResponse?,
  ));
}

/// Create a copy of GetProfilePatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppliedSortModelResponseCopyWith<$Res>? get sort {
    if (_self.sort == null) {
    return null;
  }

  return $AppliedSortModelResponseCopyWith<$Res>(_self.sort!, (value) {
    return _then(_self.copyWith(sort: value));
  });
}/// Create a copy of GetProfilePatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetProfilePatientsDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetProfilePatientsDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$GetProfilePatientsDataModelResponse {

@JsonKey(name: 'current_page') int? get currentPage; List<PatientHomeDataModel>? get data;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl; List<Link>? get links;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path; int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of GetProfilePatientsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetProfilePatientsDataModelResponseCopyWith<GetProfilePatientsDataModelResponse> get copyWith => _$GetProfilePatientsDataModelResponseCopyWithImpl<GetProfilePatientsDataModelResponse>(this as GetProfilePatientsDataModelResponse, _$identity);

  /// Serializes this GetProfilePatientsDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetProfilePatientsDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetProfilePatientsDataModelResponse&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetProfilePatientsDataModelResponse;
  return Object.hash(runtimeType,_this.currentPage,const DeepCollectionEquality().hash(_this.data),_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,const DeepCollectionEquality().hash(_this.links),_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as GetProfilePatientsDataModelResponse;
  return 'GetProfilePatientsDataModelResponse(currentPage: ${_this.currentPage}, data: ${_this.data}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, links: ${_this.links}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $GetProfilePatientsDataModelResponseCopyWith<$Res>  {
  factory $GetProfilePatientsDataModelResponseCopyWith(GetProfilePatientsDataModelResponse value, $Res Function(GetProfilePatientsDataModelResponse) _then) = _$GetProfilePatientsDataModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<PatientHomeDataModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$GetProfilePatientsDataModelResponseCopyWithImpl<$Res>
    implements $GetProfilePatientsDataModelResponseCopyWith<$Res> {
  _$GetProfilePatientsDataModelResponseCopyWithImpl(this._self, this._then);

  final GetProfilePatientsDataModelResponse _self;
  final $Res Function(GetProfilePatientsDataModelResponse) _then;

/// Create a copy of GetProfilePatientsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(GetProfilePatientsDataModelResponse(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [GetProfilePatientsDataModelResponse].
extension GetProfilePatientsDataModelResponsePatterns on GetProfilePatientsDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetProfilePatientsDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetProfilePatientsDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetProfilePatientsDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetProfilePatientsDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetProfilePatientsDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetProfilePatientsDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<PatientHomeDataModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetProfilePatientsDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page')  int? currentPage,  List<PatientHomeDataModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)  $default,) {final _that = this;
switch (_that) {
case _GetProfilePatientsDataModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'current_page')  int? currentPage,  List<PatientHomeDataModel>? data, @JsonKey(name: 'first_page_url')  String? firstPageUrl,  int? from, @JsonKey(name: 'last_page')  int? lastPage, @JsonKey(name: 'last_page_url')  String? lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url')  String? nextPageUrl,  String? path,  int? perPage, @JsonKey(name: 'prev_page_url')  String? prevPageUrl,  int? to,  int? total)?  $default,) {final _that = this;
switch (_that) {
case _GetProfilePatientsDataModelResponse() when $default != null:
return $default(_that.currentPage,_that.data,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetProfilePatientsDataModelResponse implements GetProfilePatientsDataModelResponse {
  const _GetProfilePatientsDataModelResponse({@JsonKey(name: 'current_page') this.currentPage,  List<PatientHomeDataModel>? data, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data,_links = links;
  factory _GetProfilePatientsDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetProfilePatientsDataModelResponseFromJson(json);

@override@JsonKey(name: 'current_page') final  int? currentPage;
 final  List<PatientHomeDataModel>? _data;
@override List<PatientHomeDataModel>? get data {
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

/// Create a copy of GetProfilePatientsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetProfilePatientsDataModelResponseCopyWith<_GetProfilePatientsDataModelResponse> get copyWith => __$GetProfilePatientsDataModelResponseCopyWithImpl<_GetProfilePatientsDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetProfilePatientsDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetProfilePatientsDataModelResponse&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,const DeepCollectionEquality().hash(_data),firstPageUrl,from,lastPage,lastPageUrl,const DeepCollectionEquality().hash(_links),nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'GetProfilePatientsDataModelResponse(currentPage: $currentPage, data: $data, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, links: $links, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$GetProfilePatientsDataModelResponseCopyWith<$Res> implements $GetProfilePatientsDataModelResponseCopyWith<$Res> {
  factory _$GetProfilePatientsDataModelResponseCopyWith(_GetProfilePatientsDataModelResponse value, $Res Function(_GetProfilePatientsDataModelResponse) _then) = __$GetProfilePatientsDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<PatientHomeDataModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$GetProfilePatientsDataModelResponseCopyWithImpl<$Res>
    implements _$GetProfilePatientsDataModelResponseCopyWith<$Res> {
  __$GetProfilePatientsDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetProfilePatientsDataModelResponse _self;
  final $Res Function(_GetProfilePatientsDataModelResponse) _then;

/// Create a copy of GetProfilePatientsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_GetProfilePatientsDataModelResponse(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,firstPageUrl: freezed == firstPageUrl ? _self.firstPageUrl : firstPageUrl // ignore: cast_nullable_to_non_nullable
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
