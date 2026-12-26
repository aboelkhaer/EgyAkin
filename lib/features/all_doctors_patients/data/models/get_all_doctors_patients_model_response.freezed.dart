// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_all_doctors_patients_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetAllDoctorsPatientsModelResponse {

 bool? get value; bool? get verified;@JsonKey(name: 'filter') List<GetFiltersOptionsDataModelResponse>? get filters;@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? get sortOptions;@JsonKey(name: 'sort') AppliedSortModelResponse? get sort;@JsonKey(name: 'score_value') String? get scoreValue;@JsonKey(name: 'patient_count') String? get patientCount; GetAllDoctorsPatientDataModelResponse? get data;
/// Create a copy of GetAllDoctorsPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAllDoctorsPatientsModelResponseCopyWith<GetAllDoctorsPatientsModelResponse> get copyWith => _$GetAllDoctorsPatientsModelResponseCopyWithImpl<GetAllDoctorsPatientsModelResponse>(this as GetAllDoctorsPatientsModelResponse, _$identity);

  /// Serializes this GetAllDoctorsPatientsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAllDoctorsPatientsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAllDoctorsPatientsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&const DeepCollectionEquality().equals(other.filters, _this.filters)&&const DeepCollectionEquality().equals(other.sortOptions, _this.sortOptions)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.scoreValue, _this.scoreValue) || other.scoreValue == _this.scoreValue)&&(identical(other.patientCount, _this.patientCount) || other.patientCount == _this.patientCount)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAllDoctorsPatientsModelResponse;
  return Object.hash(runtimeType,_this.value,_this.verified,const DeepCollectionEquality().hash(_this.filters),const DeepCollectionEquality().hash(_this.sortOptions),_this.sort,_this.scoreValue,_this.patientCount,_this.data);
}

@override
String toString() {
  final _this = this as GetAllDoctorsPatientsModelResponse;
  return 'GetAllDoctorsPatientsModelResponse(value: ${_this.value}, verified: ${_this.verified}, filters: ${_this.filters}, sortOptions: ${_this.sortOptions}, sort: ${_this.sort}, scoreValue: ${_this.scoreValue}, patientCount: ${_this.patientCount}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetAllDoctorsPatientsModelResponseCopyWith<$Res>  {
  factory $GetAllDoctorsPatientsModelResponseCopyWith(GetAllDoctorsPatientsModelResponse value, $Res Function(GetAllDoctorsPatientsModelResponse) _then) = _$GetAllDoctorsPatientsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, bool? verified,@JsonKey(name: 'filter') List<GetFiltersOptionsDataModelResponse>? filters,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort,@JsonKey(name: 'score_value') String? scoreValue,@JsonKey(name: 'patient_count') String? patientCount, GetAllDoctorsPatientDataModelResponse? data
});


$AppliedSortModelResponseCopyWith<$Res>? get sort;$GetAllDoctorsPatientDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetAllDoctorsPatientsModelResponseCopyWithImpl<$Res>
    implements $GetAllDoctorsPatientsModelResponseCopyWith<$Res> {
  _$GetAllDoctorsPatientsModelResponseCopyWithImpl(this._self, this._then);

  final GetAllDoctorsPatientsModelResponse _self;
  final $Res Function(GetAllDoctorsPatientsModelResponse) _then;

/// Create a copy of GetAllDoctorsPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? verified = freezed,Object? filters = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? scoreValue = freezed,Object? patientCount = freezed,Object? data = freezed,}) {
  return _then(GetAllDoctorsPatientsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,verified: freezed == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool?,filters: freezed == filters ? _self.filters : filters // ignore: cast_nullable_to_non_nullable
as List<GetFiltersOptionsDataModelResponse>?,sortOptions: freezed == sortOptions ? _self.sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetAllDoctorsPatientDataModelResponse?,
  ));
}
/// Create a copy of GetAllDoctorsPatientsModelResponse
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
}/// Create a copy of GetAllDoctorsPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetAllDoctorsPatientDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetAllDoctorsPatientDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetAllDoctorsPatientsModelResponse].
extension GetAllDoctorsPatientsModelResponsePatterns on GetAllDoctorsPatientsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAllDoctorsPatientsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAllDoctorsPatientsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAllDoctorsPatientsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAllDoctorsPatientsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAllDoctorsPatientsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAllDoctorsPatientsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  bool? verified, @JsonKey(name: 'filter')  List<GetFiltersOptionsDataModelResponse>? filters, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'patient_count')  String? patientCount,  GetAllDoctorsPatientDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetAllDoctorsPatientsModelResponse() when $default != null:
return $default(_that.value,_that.verified,_that.filters,_that.sortOptions,_that.sort,_that.scoreValue,_that.patientCount,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  bool? verified, @JsonKey(name: 'filter')  List<GetFiltersOptionsDataModelResponse>? filters, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'patient_count')  String? patientCount,  GetAllDoctorsPatientDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetAllDoctorsPatientsModelResponse():
return $default(_that.value,_that.verified,_that.filters,_that.sortOptions,_that.sort,_that.scoreValue,_that.patientCount,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  bool? verified, @JsonKey(name: 'filter')  List<GetFiltersOptionsDataModelResponse>? filters, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort, @JsonKey(name: 'score_value')  String? scoreValue, @JsonKey(name: 'patient_count')  String? patientCount,  GetAllDoctorsPatientDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetAllDoctorsPatientsModelResponse() when $default != null:
return $default(_that.value,_that.verified,_that.filters,_that.sortOptions,_that.sort,_that.scoreValue,_that.patientCount,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAllDoctorsPatientsModelResponse implements GetAllDoctorsPatientsModelResponse {
  const _GetAllDoctorsPatientsModelResponse({this.value, this.verified, @JsonKey(name: 'filter')  List<GetFiltersOptionsDataModelResponse>? filters, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort') this.sort, @JsonKey(name: 'score_value') this.scoreValue, @JsonKey(name: 'patient_count') this.patientCount, this.data}): _filters = filters,_sortOptions = sortOptions;
  factory _GetAllDoctorsPatientsModelResponse.fromJson(Map<String, dynamic> json) => _$GetAllDoctorsPatientsModelResponseFromJson(json);

@override final  bool? value;
@override final  bool? verified;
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
@override@JsonKey(name: 'score_value') final  String? scoreValue;
@override@JsonKey(name: 'patient_count') final  String? patientCount;
@override final  GetAllDoctorsPatientDataModelResponse? data;

/// Create a copy of GetAllDoctorsPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAllDoctorsPatientsModelResponseCopyWith<_GetAllDoctorsPatientsModelResponse> get copyWith => __$GetAllDoctorsPatientsModelResponseCopyWithImpl<_GetAllDoctorsPatientsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAllDoctorsPatientsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAllDoctorsPatientsModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.verified, verified) || other.verified == verified)&&const DeepCollectionEquality().equals(other.filters, _filters)&&const DeepCollectionEquality().equals(other.sortOptions, _sortOptions)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.scoreValue, scoreValue) || other.scoreValue == scoreValue)&&(identical(other.patientCount, patientCount) || other.patientCount == patientCount)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,verified,const DeepCollectionEquality().hash(_filters),const DeepCollectionEquality().hash(_sortOptions),sort,scoreValue,patientCount,data);
}

@override
String toString() {
    return 'GetAllDoctorsPatientsModelResponse(value: $value, verified: $verified, filters: $filters, sortOptions: $sortOptions, sort: $sort, scoreValue: $scoreValue, patientCount: $patientCount, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetAllDoctorsPatientsModelResponseCopyWith<$Res> implements $GetAllDoctorsPatientsModelResponseCopyWith<$Res> {
  factory _$GetAllDoctorsPatientsModelResponseCopyWith(_GetAllDoctorsPatientsModelResponse value, $Res Function(_GetAllDoctorsPatientsModelResponse) _then) = __$GetAllDoctorsPatientsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, bool? verified,@JsonKey(name: 'filter') List<GetFiltersOptionsDataModelResponse>? filters,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort,@JsonKey(name: 'score_value') String? scoreValue,@JsonKey(name: 'patient_count') String? patientCount, GetAllDoctorsPatientDataModelResponse? data
});


@override $AppliedSortModelResponseCopyWith<$Res>? get sort;@override $GetAllDoctorsPatientDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetAllDoctorsPatientsModelResponseCopyWithImpl<$Res>
    implements _$GetAllDoctorsPatientsModelResponseCopyWith<$Res> {
  __$GetAllDoctorsPatientsModelResponseCopyWithImpl(this._self, this._then);

  final _GetAllDoctorsPatientsModelResponse _self;
  final $Res Function(_GetAllDoctorsPatientsModelResponse) _then;

/// Create a copy of GetAllDoctorsPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? verified = freezed,Object? filters = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? scoreValue = freezed,Object? patientCount = freezed,Object? data = freezed,}) {
  return _then(_GetAllDoctorsPatientsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,verified: freezed == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool?,filters: freezed == filters ? _self._filters : filters // ignore: cast_nullable_to_non_nullable
as List<GetFiltersOptionsDataModelResponse>?,sortOptions: freezed == sortOptions ? _self._sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetAllDoctorsPatientDataModelResponse?,
  ));
}

/// Create a copy of GetAllDoctorsPatientsModelResponse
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
}/// Create a copy of GetAllDoctorsPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetAllDoctorsPatientDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetAllDoctorsPatientDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$GetAllDoctorsPatientDataModelResponse {

@JsonKey(name: 'current_page') int? get currentPage; List<PatientHomeDataModel>? get data;@JsonKey(name: 'first_page_url') String? get firstPageUrl; int? get from;@JsonKey(name: 'last_page') int? get lastPage;@JsonKey(name: 'last_page_url') String? get lastPageUrl; List<Link>? get links;@JsonKey(name: 'next_page_url') String? get nextPageUrl; String? get path; int? get perPage;@JsonKey(name: 'prev_page_url') String? get prevPageUrl; int? get to; int? get total;
/// Create a copy of GetAllDoctorsPatientDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetAllDoctorsPatientDataModelResponseCopyWith<GetAllDoctorsPatientDataModelResponse> get copyWith => _$GetAllDoctorsPatientDataModelResponseCopyWithImpl<GetAllDoctorsPatientDataModelResponse>(this as GetAllDoctorsPatientDataModelResponse, _$identity);

  /// Serializes this GetAllDoctorsPatientDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetAllDoctorsPatientDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetAllDoctorsPatientDataModelResponse&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.firstPageUrl, _this.firstPageUrl) || other.firstPageUrl == _this.firstPageUrl)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage)&&(identical(other.lastPageUrl, _this.lastPageUrl) || other.lastPageUrl == _this.lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _this.links)&&(identical(other.nextPageUrl, _this.nextPageUrl) || other.nextPageUrl == _this.nextPageUrl)&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.prevPageUrl, _this.prevPageUrl) || other.prevPageUrl == _this.prevPageUrl)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetAllDoctorsPatientDataModelResponse;
  return Object.hash(runtimeType,_this.currentPage,const DeepCollectionEquality().hash(_this.data),_this.firstPageUrl,_this.from,_this.lastPage,_this.lastPageUrl,const DeepCollectionEquality().hash(_this.links),_this.nextPageUrl,_this.path,_this.perPage,_this.prevPageUrl,_this.to,_this.total);
}

@override
String toString() {
  final _this = this as GetAllDoctorsPatientDataModelResponse;
  return 'GetAllDoctorsPatientDataModelResponse(currentPage: ${_this.currentPage}, data: ${_this.data}, firstPageUrl: ${_this.firstPageUrl}, from: ${_this.from}, lastPage: ${_this.lastPage}, lastPageUrl: ${_this.lastPageUrl}, links: ${_this.links}, nextPageUrl: ${_this.nextPageUrl}, path: ${_this.path}, perPage: ${_this.perPage}, prevPageUrl: ${_this.prevPageUrl}, to: ${_this.to}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $GetAllDoctorsPatientDataModelResponseCopyWith<$Res>  {
  factory $GetAllDoctorsPatientDataModelResponseCopyWith(GetAllDoctorsPatientDataModelResponse value, $Res Function(GetAllDoctorsPatientDataModelResponse) _then) = _$GetAllDoctorsPatientDataModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<PatientHomeDataModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class _$GetAllDoctorsPatientDataModelResponseCopyWithImpl<$Res>
    implements $GetAllDoctorsPatientDataModelResponseCopyWith<$Res> {
  _$GetAllDoctorsPatientDataModelResponseCopyWithImpl(this._self, this._then);

  final GetAllDoctorsPatientDataModelResponse _self;
  final $Res Function(GetAllDoctorsPatientDataModelResponse) _then;

/// Create a copy of GetAllDoctorsPatientDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(GetAllDoctorsPatientDataModelResponse(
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


/// Adds pattern-matching-related methods to [GetAllDoctorsPatientDataModelResponse].
extension GetAllDoctorsPatientDataModelResponsePatterns on GetAllDoctorsPatientDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetAllDoctorsPatientDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetAllDoctorsPatientDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetAllDoctorsPatientDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetAllDoctorsPatientDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetAllDoctorsPatientDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetAllDoctorsPatientDataModelResponse() when $default != null:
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
case _GetAllDoctorsPatientDataModelResponse() when $default != null:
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
case _GetAllDoctorsPatientDataModelResponse():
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
case _GetAllDoctorsPatientDataModelResponse() when $default != null:
return $default(_that.currentPage,_that.data,_that.firstPageUrl,_that.from,_that.lastPage,_that.lastPageUrl,_that.links,_that.nextPageUrl,_that.path,_that.perPage,_that.prevPageUrl,_that.to,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetAllDoctorsPatientDataModelResponse implements GetAllDoctorsPatientDataModelResponse {
  const _GetAllDoctorsPatientDataModelResponse({@JsonKey(name: 'current_page') this.currentPage,  List<PatientHomeDataModel>? data, @JsonKey(name: 'first_page_url') this.firstPageUrl, this.from, @JsonKey(name: 'last_page') this.lastPage, @JsonKey(name: 'last_page_url') this.lastPageUrl,  List<Link>? links, @JsonKey(name: 'next_page_url') this.nextPageUrl, this.path, this.perPage, @JsonKey(name: 'prev_page_url') this.prevPageUrl, this.to, this.total}): _data = data,_links = links;
  factory _GetAllDoctorsPatientDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetAllDoctorsPatientDataModelResponseFromJson(json);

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

/// Create a copy of GetAllDoctorsPatientDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetAllDoctorsPatientDataModelResponseCopyWith<_GetAllDoctorsPatientDataModelResponse> get copyWith => __$GetAllDoctorsPatientDataModelResponseCopyWithImpl<_GetAllDoctorsPatientDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetAllDoctorsPatientDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetAllDoctorsPatientDataModelResponse&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.firstPageUrl, firstPageUrl) || other.firstPageUrl == firstPageUrl)&&(identical(other.from, from) || other.from == from)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage)&&(identical(other.lastPageUrl, lastPageUrl) || other.lastPageUrl == lastPageUrl)&&const DeepCollectionEquality().equals(other.links, _links)&&(identical(other.nextPageUrl, nextPageUrl) || other.nextPageUrl == nextPageUrl)&&(identical(other.path, path) || other.path == path)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.prevPageUrl, prevPageUrl) || other.prevPageUrl == prevPageUrl)&&(identical(other.to, to) || other.to == to)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,const DeepCollectionEquality().hash(_data),firstPageUrl,from,lastPage,lastPageUrl,const DeepCollectionEquality().hash(_links),nextPageUrl,path,perPage,prevPageUrl,to,total);
}

@override
String toString() {
    return 'GetAllDoctorsPatientDataModelResponse(currentPage: $currentPage, data: $data, firstPageUrl: $firstPageUrl, from: $from, lastPage: $lastPage, lastPageUrl: $lastPageUrl, links: $links, nextPageUrl: $nextPageUrl, path: $path, perPage: $perPage, prevPageUrl: $prevPageUrl, to: $to, total: $total)';
}


}

/// @nodoc
abstract mixin class _$GetAllDoctorsPatientDataModelResponseCopyWith<$Res> implements $GetAllDoctorsPatientDataModelResponseCopyWith<$Res> {
  factory _$GetAllDoctorsPatientDataModelResponseCopyWith(_GetAllDoctorsPatientDataModelResponse value, $Res Function(_GetAllDoctorsPatientDataModelResponse) _then) = __$GetAllDoctorsPatientDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page') int? currentPage, List<PatientHomeDataModel>? data,@JsonKey(name: 'first_page_url') String? firstPageUrl, int? from,@JsonKey(name: 'last_page') int? lastPage,@JsonKey(name: 'last_page_url') String? lastPageUrl, List<Link>? links,@JsonKey(name: 'next_page_url') String? nextPageUrl, String? path, int? perPage,@JsonKey(name: 'prev_page_url') String? prevPageUrl, int? to, int? total
});




}
/// @nodoc
class __$GetAllDoctorsPatientDataModelResponseCopyWithImpl<$Res>
    implements _$GetAllDoctorsPatientDataModelResponseCopyWith<$Res> {
  __$GetAllDoctorsPatientDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetAllDoctorsPatientDataModelResponse _self;
  final $Res Function(_GetAllDoctorsPatientDataModelResponse) _then;

/// Create a copy of GetAllDoctorsPatientDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? data = freezed,Object? firstPageUrl = freezed,Object? from = freezed,Object? lastPage = freezed,Object? lastPageUrl = freezed,Object? links = freezed,Object? nextPageUrl = freezed,Object? path = freezed,Object? perPage = freezed,Object? prevPageUrl = freezed,Object? to = freezed,Object? total = freezed,}) {
  return _then(_GetAllDoctorsPatientDataModelResponse(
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
