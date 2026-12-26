// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_search_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetSearchModelResponse {

 bool? get value;@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? get sortOptions;@JsonKey(name: 'sort') AppliedSortModelResponse? get sort; GetSearchDataModelResponse? get data;
/// Create a copy of GetSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetSearchModelResponseCopyWith<GetSearchModelResponse> get copyWith => _$GetSearchModelResponseCopyWithImpl<GetSearchModelResponse>(this as GetSearchModelResponse, _$identity);

  /// Serializes this GetSearchModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetSearchModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetSearchModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&const DeepCollectionEquality().equals(other.sortOptions, _this.sortOptions)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetSearchModelResponse;
  return Object.hash(runtimeType,_this.value,const DeepCollectionEquality().hash(_this.sortOptions),_this.sort,_this.data);
}

@override
String toString() {
  final _this = this as GetSearchModelResponse;
  return 'GetSearchModelResponse(value: ${_this.value}, sortOptions: ${_this.sortOptions}, sort: ${_this.sort}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetSearchModelResponseCopyWith<$Res>  {
  factory $GetSearchModelResponseCopyWith(GetSearchModelResponse value, $Res Function(GetSearchModelResponse) _then) = _$GetSearchModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort, GetSearchDataModelResponse? data
});


$AppliedSortModelResponseCopyWith<$Res>? get sort;$GetSearchDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$GetSearchModelResponseCopyWithImpl<$Res>
    implements $GetSearchModelResponseCopyWith<$Res> {
  _$GetSearchModelResponseCopyWithImpl(this._self, this._then);

  final GetSearchModelResponse _self;
  final $Res Function(GetSearchModelResponse) _then;

/// Create a copy of GetSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? data = freezed,}) {
  return _then(GetSearchModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,sortOptions: freezed == sortOptions ? _self.sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetSearchDataModelResponse?,
  ));
}
/// Create a copy of GetSearchModelResponse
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
}/// Create a copy of GetSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetSearchDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetSearchDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetSearchModelResponse].
extension GetSearchModelResponsePatterns on GetSearchModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetSearchModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetSearchModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetSearchModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetSearchModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetSearchDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetSearchDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _GetSearchModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  GetSearchDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _GetSearchModelResponse() when $default != null:
return $default(_that.value,_that.sortOptions,_that.sort,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetSearchModelResponse implements GetSearchModelResponse {
  const _GetSearchModelResponse({this.value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort') this.sort, this.data}): _sortOptions = sortOptions;
  factory _GetSearchModelResponse.fromJson(Map<String, dynamic> json) => _$GetSearchModelResponseFromJson(json);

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
@override final  GetSearchDataModelResponse? data;

/// Create a copy of GetSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetSearchModelResponseCopyWith<_GetSearchModelResponse> get copyWith => __$GetSearchModelResponseCopyWithImpl<_GetSearchModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetSearchModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetSearchModelResponse&&(identical(other.value, value) || other.value == value)&&const DeepCollectionEquality().equals(other.sortOptions, _sortOptions)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,const DeepCollectionEquality().hash(_sortOptions),sort,data);
}

@override
String toString() {
    return 'GetSearchModelResponse(value: $value, sortOptions: $sortOptions, sort: $sort, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetSearchModelResponseCopyWith<$Res> implements $GetSearchModelResponseCopyWith<$Res> {
  factory _$GetSearchModelResponseCopyWith(_GetSearchModelResponse value, $Res Function(_GetSearchModelResponse) _then) = __$GetSearchModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort, GetSearchDataModelResponse? data
});


@override $AppliedSortModelResponseCopyWith<$Res>? get sort;@override $GetSearchDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$GetSearchModelResponseCopyWithImpl<$Res>
    implements _$GetSearchModelResponseCopyWith<$Res> {
  __$GetSearchModelResponseCopyWithImpl(this._self, this._then);

  final _GetSearchModelResponse _self;
  final $Res Function(_GetSearchModelResponse) _then;

/// Create a copy of GetSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? data = freezed,}) {
  return _then(_GetSearchModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,sortOptions: freezed == sortOptions ? _self._sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as GetSearchDataModelResponse?,
  ));
}

/// Create a copy of GetSearchModelResponse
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
}/// Create a copy of GetSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GetSearchDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $GetSearchDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$GetSearchDataModelResponse {

 List<PatientHomeDataModel>? get patients; List<SearchDataForDosesModelResponse>? get doses;/// Colleagues whose name matches; only the v4 search sends them.
 List<DoctorModel>? get doctors;
/// Create a copy of GetSearchDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetSearchDataModelResponseCopyWith<GetSearchDataModelResponse> get copyWith => _$GetSearchDataModelResponseCopyWithImpl<GetSearchDataModelResponse>(this as GetSearchDataModelResponse, _$identity);

  /// Serializes this GetSearchDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetSearchDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetSearchDataModelResponse&&const DeepCollectionEquality().equals(other.patients, _this.patients)&&const DeepCollectionEquality().equals(other.doses, _this.doses)&&const DeepCollectionEquality().equals(other.doctors, _this.doctors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetSearchDataModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.patients),const DeepCollectionEquality().hash(_this.doses),const DeepCollectionEquality().hash(_this.doctors));
}

@override
String toString() {
  final _this = this as GetSearchDataModelResponse;
  return 'GetSearchDataModelResponse(patients: ${_this.patients}, doses: ${_this.doses}, doctors: ${_this.doctors})';
}


}

/// @nodoc
abstract mixin class $GetSearchDataModelResponseCopyWith<$Res>  {
  factory $GetSearchDataModelResponseCopyWith(GetSearchDataModelResponse value, $Res Function(GetSearchDataModelResponse) _then) = _$GetSearchDataModelResponseCopyWithImpl;
@useResult
$Res call({
 List<PatientHomeDataModel>? patients, List<SearchDataForDosesModelResponse>? doses, List<DoctorModel>? doctors
});




}
/// @nodoc
class _$GetSearchDataModelResponseCopyWithImpl<$Res>
    implements $GetSearchDataModelResponseCopyWith<$Res> {
  _$GetSearchDataModelResponseCopyWithImpl(this._self, this._then);

  final GetSearchDataModelResponse _self;
  final $Res Function(GetSearchDataModelResponse) _then;

/// Create a copy of GetSearchDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patients = freezed,Object? doses = freezed,Object? doctors = freezed,}) {
  return _then(GetSearchDataModelResponse(
patients: freezed == patients ? _self.patients : patients // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,doses: freezed == doses ? _self.doses : doses // ignore: cast_nullable_to_non_nullable
as List<SearchDataForDosesModelResponse>?,doctors: freezed == doctors ? _self.doctors : doctors // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetSearchDataModelResponse].
extension GetSearchDataModelResponsePatterns on GetSearchDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetSearchDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetSearchDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetSearchDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetSearchDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetSearchDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetSearchDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PatientHomeDataModel>? patients,  List<SearchDataForDosesModelResponse>? doses,  List<DoctorModel>? doctors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetSearchDataModelResponse() when $default != null:
return $default(_that.patients,_that.doses,_that.doctors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PatientHomeDataModel>? patients,  List<SearchDataForDosesModelResponse>? doses,  List<DoctorModel>? doctors)  $default,) {final _that = this;
switch (_that) {
case _GetSearchDataModelResponse():
return $default(_that.patients,_that.doses,_that.doctors);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PatientHomeDataModel>? patients,  List<SearchDataForDosesModelResponse>? doses,  List<DoctorModel>? doctors)?  $default,) {final _that = this;
switch (_that) {
case _GetSearchDataModelResponse() when $default != null:
return $default(_that.patients,_that.doses,_that.doctors);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetSearchDataModelResponse implements GetSearchDataModelResponse {
  const _GetSearchDataModelResponse({ List<PatientHomeDataModel>? patients,  List<SearchDataForDosesModelResponse>? doses,  List<DoctorModel>? doctors}): _patients = patients,_doses = doses,_doctors = doctors;
  factory _GetSearchDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetSearchDataModelResponseFromJson(json);

 final  List<PatientHomeDataModel>? _patients;
@override List<PatientHomeDataModel>? get patients {
  final value = _patients;
  if (value == null) return null;
  if (_patients is EqualUnmodifiableListView) return _patients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<SearchDataForDosesModelResponse>? _doses;
@override List<SearchDataForDosesModelResponse>? get doses {
  final value = _doses;
  if (value == null) return null;
  if (_doses is EqualUnmodifiableListView) return _doses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Colleagues whose name matches; only the v4 search sends them.
 final  List<DoctorModel>? _doctors;
/// Colleagues whose name matches; only the v4 search sends them.
@override List<DoctorModel>? get doctors {
  final value = _doctors;
  if (value == null) return null;
  if (_doctors is EqualUnmodifiableListView) return _doctors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetSearchDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetSearchDataModelResponseCopyWith<_GetSearchDataModelResponse> get copyWith => __$GetSearchDataModelResponseCopyWithImpl<_GetSearchDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetSearchDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetSearchDataModelResponse&&const DeepCollectionEquality().equals(other.patients, _patients)&&const DeepCollectionEquality().equals(other.doses, _doses)&&const DeepCollectionEquality().equals(other.doctors, _doctors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_patients),const DeepCollectionEquality().hash(_doses),const DeepCollectionEquality().hash(_doctors));
}

@override
String toString() {
    return 'GetSearchDataModelResponse(patients: $patients, doses: $doses, doctors: $doctors)';
}


}

/// @nodoc
abstract mixin class _$GetSearchDataModelResponseCopyWith<$Res> implements $GetSearchDataModelResponseCopyWith<$Res> {
  factory _$GetSearchDataModelResponseCopyWith(_GetSearchDataModelResponse value, $Res Function(_GetSearchDataModelResponse) _then) = __$GetSearchDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 List<PatientHomeDataModel>? patients, List<SearchDataForDosesModelResponse>? doses, List<DoctorModel>? doctors
});




}
/// @nodoc
class __$GetSearchDataModelResponseCopyWithImpl<$Res>
    implements _$GetSearchDataModelResponseCopyWith<$Res> {
  __$GetSearchDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetSearchDataModelResponse _self;
  final $Res Function(_GetSearchDataModelResponse) _then;

/// Create a copy of GetSearchDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patients = freezed,Object? doses = freezed,Object? doctors = freezed,}) {
  return _then(_GetSearchDataModelResponse(
patients: freezed == patients ? _self._patients : patients // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,doses: freezed == doses ? _self._doses : doses // ignore: cast_nullable_to_non_nullable
as List<SearchDataForDosesModelResponse>?,doctors: freezed == doctors ? _self._doctors : doctors // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,
  ));
}


}


/// @nodoc
mixin _$SearchDataForDosesModelResponse {

 int? get id; String? get title; String? get description; String? get dose;@JsonKey(name: 'created_at') String? get createdAt;/// The doctor's own dose (v4): only they see it. The shared ones say
/// nothing here.
 bool get mine;/// Where the doctor's suggestion stands: own, suggested, added, sent_back.
 String? get status;@JsonKey(name: 'review_note') String? get reviewNote;
/// Create a copy of SearchDataForDosesModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchDataForDosesModelResponseCopyWith<SearchDataForDosesModelResponse> get copyWith => _$SearchDataForDosesModelResponseCopyWithImpl<SearchDataForDosesModelResponse>(this as SearchDataForDosesModelResponse, _$identity);

  /// Serializes this SearchDataForDosesModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SearchDataForDosesModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchDataForDosesModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.dose, _this.dose) || other.dose == _this.dose)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.mine, _this.mine) || other.mine == _this.mine)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.reviewNote, _this.reviewNote) || other.reviewNote == _this.reviewNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SearchDataForDosesModelResponse;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.dose,_this.createdAt,_this.mine,_this.status,_this.reviewNote);
}

@override
String toString() {
  final _this = this as SearchDataForDosesModelResponse;
  return 'SearchDataForDosesModelResponse(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, dose: ${_this.dose}, createdAt: ${_this.createdAt}, mine: ${_this.mine}, status: ${_this.status}, reviewNote: ${_this.reviewNote})';
}


}

/// @nodoc
abstract mixin class $SearchDataForDosesModelResponseCopyWith<$Res>  {
  factory $SearchDataForDosesModelResponseCopyWith(SearchDataForDosesModelResponse value, $Res Function(SearchDataForDosesModelResponse) _then) = _$SearchDataForDosesModelResponseCopyWithImpl;
@useResult
$Res call({
 int? id, String? title, String? description, String? dose,@JsonKey(name: 'created_at') String? createdAt, bool mine, String? status,@JsonKey(name: 'review_note') String? reviewNote
});




}
/// @nodoc
class _$SearchDataForDosesModelResponseCopyWithImpl<$Res>
    implements $SearchDataForDosesModelResponseCopyWith<$Res> {
  _$SearchDataForDosesModelResponseCopyWithImpl(this._self, this._then);

  final SearchDataForDosesModelResponse _self;
  final $Res Function(SearchDataForDosesModelResponse) _then;

/// Create a copy of SearchDataForDosesModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = freezed,Object? description = freezed,Object? dose = freezed,Object? createdAt = freezed,Object? mine = null,Object? status = freezed,Object? reviewNote = freezed,}) {
  return _then(SearchDataForDosesModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dose: freezed == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,reviewNote: freezed == reviewNote ? _self.reviewNote : reviewNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchDataForDosesModelResponse].
extension SearchDataForDosesModelResponsePatterns on SearchDataForDosesModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchDataForDosesModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchDataForDosesModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchDataForDosesModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SearchDataForDosesModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchDataForDosesModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SearchDataForDosesModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? title,  String? description,  String? dose, @JsonKey(name: 'created_at')  String? createdAt,  bool mine,  String? status, @JsonKey(name: 'review_note')  String? reviewNote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchDataForDosesModelResponse() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.dose,_that.createdAt,_that.mine,_that.status,_that.reviewNote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? title,  String? description,  String? dose, @JsonKey(name: 'created_at')  String? createdAt,  bool mine,  String? status, @JsonKey(name: 'review_note')  String? reviewNote)  $default,) {final _that = this;
switch (_that) {
case _SearchDataForDosesModelResponse():
return $default(_that.id,_that.title,_that.description,_that.dose,_that.createdAt,_that.mine,_that.status,_that.reviewNote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? title,  String? description,  String? dose, @JsonKey(name: 'created_at')  String? createdAt,  bool mine,  String? status, @JsonKey(name: 'review_note')  String? reviewNote)?  $default,) {final _that = this;
switch (_that) {
case _SearchDataForDosesModelResponse() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.dose,_that.createdAt,_that.mine,_that.status,_that.reviewNote);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SearchDataForDosesModelResponse implements SearchDataForDosesModelResponse {
  const _SearchDataForDosesModelResponse({this.id, this.title, this.description, this.dose, @JsonKey(name: 'created_at') this.createdAt, this.mine = false, this.status, @JsonKey(name: 'review_note') this.reviewNote});
  factory _SearchDataForDosesModelResponse.fromJson(Map<String, dynamic> json) => _$SearchDataForDosesModelResponseFromJson(json);

@override final  int? id;
@override final  String? title;
@override final  String? description;
@override final  String? dose;
@override@JsonKey(name: 'created_at') final  String? createdAt;
/// The doctor's own dose (v4): only they see it. The shared ones say
/// nothing here.
@override@JsonKey() final  bool mine;
/// Where the doctor's suggestion stands: own, suggested, added, sent_back.
@override final  String? status;
@override@JsonKey(name: 'review_note') final  String? reviewNote;

/// Create a copy of SearchDataForDosesModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchDataForDosesModelResponseCopyWith<_SearchDataForDosesModelResponse> get copyWith => __$SearchDataForDosesModelResponseCopyWithImpl<_SearchDataForDosesModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchDataForDosesModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchDataForDosesModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.dose, dose) || other.dose == dose)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.mine, mine) || other.mine == mine)&&(identical(other.status, status) || other.status == status)&&(identical(other.reviewNote, reviewNote) || other.reviewNote == reviewNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,dose,createdAt,mine,status,reviewNote);
}

@override
String toString() {
    return 'SearchDataForDosesModelResponse(id: $id, title: $title, description: $description, dose: $dose, createdAt: $createdAt, mine: $mine, status: $status, reviewNote: $reviewNote)';
}


}

/// @nodoc
abstract mixin class _$SearchDataForDosesModelResponseCopyWith<$Res> implements $SearchDataForDosesModelResponseCopyWith<$Res> {
  factory _$SearchDataForDosesModelResponseCopyWith(_SearchDataForDosesModelResponse value, $Res Function(_SearchDataForDosesModelResponse) _then) = __$SearchDataForDosesModelResponseCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? title, String? description, String? dose,@JsonKey(name: 'created_at') String? createdAt, bool mine, String? status,@JsonKey(name: 'review_note') String? reviewNote
});




}
/// @nodoc
class __$SearchDataForDosesModelResponseCopyWithImpl<$Res>
    implements _$SearchDataForDosesModelResponseCopyWith<$Res> {
  __$SearchDataForDosesModelResponseCopyWithImpl(this._self, this._then);

  final _SearchDataForDosesModelResponse _self;
  final $Res Function(_SearchDataForDosesModelResponse) _then;

/// Create a copy of SearchDataForDosesModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = freezed,Object? description = freezed,Object? dose = freezed,Object? createdAt = freezed,Object? mine = null,Object? status = freezed,Object? reviewNote = freezed,}) {
  return _then(_SearchDataForDosesModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dose: freezed == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,mine: null == mine ? _self.mine : mine // ignore: cast_nullable_to_non_nullable
as bool,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,reviewNote: freezed == reviewNote ? _self.reviewNote : reviewNote // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
