// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_current_doctor_patients_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetDoctorPatientsModelResponse {

 bool? get value; bool? get verified;@JsonKey(name: 'score_value') String? get scoreValue;@JsonKey(name: 'patient_count') String? get patientCount;@JsonKey(name: 'filter') List<GetFiltersOptionsDataModelResponse>? get filters;@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? get sortOptions;@JsonKey(name: 'sort') AppliedSortModelResponse? get sort; GetDoctorPatientsDataModelResponse? get data;
/// Create a copy of GetDoctorPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetDoctorPatientsModelResponseCopyWith<GetDoctorPatientsModelResponse> get copyWith => _$GetDoctorPatientsModelResponseCopyWithImpl<GetDoctorPatientsModelResponse>(this as GetDoctorPatientsModelResponse, _$identity);

  /// Serializes this GetDoctorPatientsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetDoctorPatientsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetDoctorPatientsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.scoreValue, _this.scoreValue) || other.scoreValue == _this.scoreValue)&&(identical(other.patientCount, _this.patientCount) || other.patientCount == _this.patientCount)&&const DeepCollectionEquality().equals(other.filters, _this.filters)&&const DeepCollectionEquality().equals(other.sortOptions, _this.sortOptions)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetDoctorPatientsModelResponse;
  return Object.hash(runtimeType,_this.value,_this.verified,_this.scoreValue,_this.patientCount,const DeepCollectionEquality().hash(_this.filters),const DeepCollectionEquality().hash(_this.sortOptions),_this.sort,_this.data);
}

@override
String toString() {
  final _this = this as GetDoctorPatientsModelResponse;
  return 'GetDoctorPatientsModelResponse(value: ${_this.value}, verified: ${_this.verified}, scoreValue: ${_this.scoreValue}, patientCount: ${_this.patientCount}, filters: ${_this.filters}, sortOptions: ${_this.sortOptions}, sort: ${_this.sort}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetDoctorPatientsModelResponseCopyWith<$Res>  {
  factory $GetDoctorPatientsModelResponseCopyWith(GetDoctorPatientsModelResponse value, $Res Function(GetDoctorPatientsModelResponse) _then) = _$GetDoctorPatientsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, bool? verified,@JsonKey(name: 'score_value') String? scoreValue,@JsonKey(name: 'patient_count') String? patientCount,@JsonKey(name: 'filter') List<GetFiltersOptionsDataModelResponse>? filters,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort, GetDoctorPatientsDataModelResponse? data
});


$AppliedSortModelResponseCopyWith<$Res>? get sort;$GetDoctorPatientsDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetDoctorPatientsModelResponseCopyWithImpl<$Res>
    implements $GetDoctorPatientsModelResponseCopyWith<$Res> {
  _$GetDoctorPatientsModelResponseCopyWithImpl(this._self, this._then);

  final GetDoctorPatientsModelResponse _self;
  final $Res Function(GetDoctorPatientsModelResponse) _then;

/// Create a copy of GetDoctorPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? verified = freezed,Object? scoreValue = freezed,Object? patientCount = freezed,Object? filters = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? data = freezed,}) {
  return _then(GetDoctorPatientsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,verified: freezed == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as String?,filters: freezed == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as List<GetFiltersOptionsDataModelResponse>?,sortOptions: freezed == sortOptions ? _self.sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetDoctorPatientsDataModelResponse?,
  ));
}
/// Create a copy of GetDoctorPatientsModelResponse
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
}/// Create a copy of GetDoctorPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetDoctorPatientsDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetDoctorPatientsDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetDoctorPatientsModelResponse].
extension GetDoctorPatientsModelResponsePatterns on GetDoctorPatientsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetDoctorPatientsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetDoctorPatientsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetDoctorPatientsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetDoctorPatientsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetDoctorPatientsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetDoctorPatientsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  bool? verified, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'patient_count')  String? patientCount, @JsonKey(name: 'filter')  List<GetFiltersOptionsDataModelResponse>? filters, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetDoctorPatientsDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetDoctorPatientsModelResponse() when $default != null:
return $default(_that.value,_that.verified,_that.scoreValue,_that.patientCount,_that.filters,_that.sortOptions,_that.sort,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  bool? verified, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'patient_count')  String? patientCount, @JsonKey(name: 'filter')  List<GetFiltersOptionsDataModelResponse>? filters, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetDoctorPatientsDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetDoctorPatientsModelResponse():
return $default(_that.value,_that.verified,_that.scoreValue,_that.patientCount,_that.filters,_that.sortOptions,_that.sort,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  bool? verified, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'patient_count')  String? patientCount, @JsonKey(name: 'filter')  List<GetFiltersOptionsDataModelResponse>? filters, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetDoctorPatientsDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetDoctorPatientsModelResponse() when $default != null:
return $default(_that.value,_that.verified,_that.scoreValue,_that.patientCount,_that.filters,_that.sortOptions,_that.sort,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetDoctorPatientsModelResponse implements GetDoctorPatientsModelResponse {
  const _GetDoctorPatientsModelResponse({this.value, this.verified, @JsonKey(name: 'score_value') this.scoreValue, @JsonKey(name: 'patient_count') this.patientCount, @JsonKey(name: 'filter')  List<GetFiltersOptionsDataModelResponse>? filters, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort') this.sort, this.data}): _filters = filters,_sortOptions = sortOptions;
  factory _GetDoctorPatientsModelResponse.fromJson(Map<String, dynamic> json) => _$GetDoctorPatientsModelResponseFromJson(json);

@override final  bool? value;
@override final  bool? verified;
@override@JsonKey(name: 'score_value') final  String? scoreValue;
@override@JsonKey(name: 'patient_count') final  String? patientCount;
 final  List<GetFiltersOptionsDataModelResponse>? _filters;
@override@JsonKey(name: 'filter') List<GetFiltersOptionsDataModelResponse>? get filters {
  final value = _filters;
  if (value == null) return null;
  if (_filters is EqualUnmodifiableListView) return _filters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<SortOptionModelResponse>? _sortOptions;
@override@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? get sortOptions {
  final value = _sortOptions;
  if (value == null) return null;
  if (_sortOptions is EqualUnmodifiableListView) return _sortOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'sort') final  AppliedSortModelResponse? sort;
@override final  GetDoctorPatientsDataModelResponse? data;

/// Create a copy of GetDoctorPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetDoctorPatientsModelResponseCopyWith<_GetDoctorPatientsModelResponse> get copyWith => __$GetDoctorPatientsModelResponseCopyWithImpl<_GetDoctorPatientsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetDoctorPatientsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetDoctorPatientsModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.scoreValue, scoreValue) || other.scoreValue == scoreValue)&&(identical(other.patientCount, patientCount) || other.patientCount == patientCount)&&const DeepCollectionEquality().equals(other.filters, _filters)&&const DeepCollectionEquality().equals(other.sortOptions, _sortOptions)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,verified,scoreValue,patientCount,const DeepCollectionEquality().hash(_filters),const DeepCollectionEquality().hash(_sortOptions),sort,data);
}

@override
String toString() {
    return 'GetDoctorPatientsModelResponse(value: $value, verified: $verified, scoreValue: $scoreValue, patientCount: $patientCount, filters: $filters, sortOptions: $sortOptions, sort: $sort, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetDoctorPatientsModelResponseCopyWith<$Res> implements $GetDoctorPatientsModelResponseCopyWith<$Res> {
  factory _$GetDoctorPatientsModelResponseCopyWith(_GetDoctorPatientsModelResponse value, $Res Function(_GetDoctorPatientsModelResponse) _then) = __$GetDoctorPatientsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, bool? verified,@JsonKey(name: 'score_value') String? scoreValue,@JsonKey(name: 'patient_count') String? patientCount,@JsonKey(name: 'filter') List<GetFiltersOptionsDataModelResponse>? filters,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort, GetDoctorPatientsDataModelResponse? data
});


@override $AppliedSortModelResponseCopyWith<$Res>? get sort;@override $GetDoctorPatientsDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetDoctorPatientsModelResponseCopyWithImpl<$Res>
    implements _$GetDoctorPatientsModelResponseCopyWith<$Res> {
  __$GetDoctorPatientsModelResponseCopyWithImpl(this._self, this._then);

  final _GetDoctorPatientsModelResponse _self;
  final $Res Function(_GetDoctorPatientsModelResponse) _then;

/// Create a copy of GetDoctorPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? verified = freezed,Object? scoreValue = freezed,Object? patientCount = freezed,Object? filters = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? data = freezed,}) {
  return _then(_GetDoctorPatientsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,verified: freezed == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as String?,filters: freezed == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as List<GetFiltersOptionsDataModelResponse>?,sortOptions: freezed == sortOptions ? _self._sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetDoctorPatientsDataModelResponse?,
  ));
}

/// Create a copy of GetDoctorPatientsModelResponse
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
}/// Create a copy of GetDoctorPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetDoctorPatientsDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetDoctorPatientsDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$GetDoctorPatientsDataModelResponse {

@JsonKey(name: 'current_page') int? get currentPage; List<PatientHomeDataModel>? get data;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl; List<Link>? get links;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path; int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of GetDoctorPatientsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetDoctorPatientsDataModelResponseCopyWith<GetDoctorPatientsDataModelResponse> get copyWith => _$GetDoctorPatientsDataModelResponseCopyWithImpl<GetDoctorPatientsDataModelResponse>(this as GetDoctorPatientsDataModelResponse, _$identity);

  /// Serializes this GetDoctorPatientsDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetDoctorPatientsDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetDoctorPatientsDataModelResponse&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetDoctorPatientsDataModelResponse;
  return Object.hash(runtimeType,_this.currentPage,const DeepCollectionEquality().hash(_this.data),_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,const DeepCollectionEquality().hash(_this.links),_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as GetDoctorPatientsDataModelResponse;
  return 'GetDoctorPatientsDataModelResponse(currentPage: ${_this.currentPage}, data: ${_this.data}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, links: ${_this.links}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $GetDoctorPatientsDataModelResponseCopyWith<$Res>  {
  factory $GetDoctorPatientsDataModelResponseCopyWith(GetDoctorPatientsDataModelResponse value, $Res Function(GetDoctorPatientsDataModelResponse) _then) = _$GetDoctorPatientsDataModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<PatientHomeDataModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$GetDoctorPatientsDataModelResponseCopyWithImpl<$Res>
    implements $GetDoctorPatientsDataModelResponseCopyWith<$Res> {
  _$GetDoctorPatientsDataModelResponseCopyWithImpl(this._self, this._then);

  final GetDoctorPatientsDataModelResponse _self;
  final $Res Function(GetDoctorPatientsDataModelResponse) _then;

/// Create a copy of GetDoctorPatientsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(GetDoctorPatientsDataModelResponse(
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


/// Adds pattern-matching-related methods to [GetDoctorPatientsDataModelResponse].
extension GetDoctorPatientsDataModelResponsePatterns on GetDoctorPatientsDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetDoctorPatientsDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetDoctorPatientsDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetDoctorPatientsDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetDoctorPatientsDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetDoctorPatientsDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetDoctorPatientsDataModelResponse() when $default != null:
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
case _GetDoctorPatientsDataModelResponse() when $default != null:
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
case _GetDoctorPatientsDataModelResponse():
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
case _GetDoctorPatientsDataModelResponse() when $default != null:
return $default(_that.currentPage,_that.data,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetDoctorPatientsDataModelResponse implements GetDoctorPatientsDataModelResponse {
  const _GetDoctorPatientsDataModelResponse({@JsonKey(name: 'current_page') this.currentPage,  List<PatientHomeDataModel>? data, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data,_links = links;
  factory _GetDoctorPatientsDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetDoctorPatientsDataModelResponseFromJson(json);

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

/// Create a copy of GetDoctorPatientsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetDoctorPatientsDataModelResponseCopyWith<_GetDoctorPatientsDataModelResponse> get copyWith => __$GetDoctorPatientsDataModelResponseCopyWithImpl<_GetDoctorPatientsDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetDoctorPatientsDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetDoctorPatientsDataModelResponse&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,const DeepCollectionEquality().hash(_data),firstPageUrl,from,lastPage,lastPageUrl,const DeepCollectionEquality().hash(_links),nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'GetDoctorPatientsDataModelResponse(currentPage: $currentPage, data: $data, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, links: $links, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$GetDoctorPatientsDataModelResponseCopyWith<$Res> implements $GetDoctorPatientsDataModelResponseCopyWith<$Res> {
  factory _$GetDoctorPatientsDataModelResponseCopyWith(_GetDoctorPatientsDataModelResponse value, $Res Function(_GetDoctorPatientsDataModelResponse) _then) = __$GetDoctorPatientsDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<PatientHomeDataModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$GetDoctorPatientsDataModelResponseCopyWithImpl<$Res>
    implements _$GetDoctorPatientsDataModelResponseCopyWith<$Res> {
  __$GetDoctorPatientsDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetDoctorPatientsDataModelResponse _self;
  final $Res Function(_GetDoctorPatientsDataModelResponse) _then;

/// Create a copy of GetDoctorPatientsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_GetDoctorPatientsDataModelResponse(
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
