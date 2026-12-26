// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'apply_patient_filters_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ApplyPatientFiltersModelResponse {

 bool? get value;@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? get sortOptions;@JsonKey(name: 'sort') AppliedSortModelResponse? get sort; List<PatientHomeDataModel>? get data; PaginationFiltersModelResponse? get pagination;
/// Create a copy of ApplyPatientFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplyPatientFiltersModelResponseCopyWith<ApplyPatientFiltersModelResponse> get copyWith => _$ApplyPatientFiltersModelResponseCopyWithImpl<ApplyPatientFiltersModelResponse>(this as ApplyPatientFiltersModelResponse, _$identity);

  /// Serializes this ApplyPatientFiltersModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ApplyPatientFiltersModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplyPatientFiltersModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&const DeepCollectionEquality().equals(other.sortOptions, _this.sortOptions)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.pagination, _this.pagination) || other.pagination == _this.pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ApplyPatientFiltersModelResponse;
  return Object.hash(runtimeType,_this.value,const DeepCollectionEquality().hash(_this.sortOptions),_this.sort,const DeepCollectionEquality().hash(_this.data),_this.pagination);
}

@override
String toString() {
  final _this = this as ApplyPatientFiltersModelResponse;
  return 'ApplyPatientFiltersModelResponse(value: ${_this.value}, sortOptions: ${_this.sortOptions}, sort: ${_this.sort}, data: ${_this.data}, pagination: ${_this.pagination})';
}


}

/// @nodoc
abstract mixin class $ApplyPatientFiltersModelResponseCopyWith<$Res>  {
  factory $ApplyPatientFiltersModelResponseCopyWith(ApplyPatientFiltersModelResponse value, $Res Function(ApplyPatientFiltersModelResponse) _then) = _$ApplyPatientFiltersModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort, List<PatientHomeDataModel>? data, PaginationFiltersModelResponse? pagination
});


$AppliedSortModelResponseCopyWith<$Res>? get sort;$PaginationFiltersModelResponseCopyWith<$Res>? get pagination;

}
/// @nodoc
class _$ApplyPatientFiltersModelResponseCopyWithImpl<$Res>
    implements $ApplyPatientFiltersModelResponseCopyWith<$Res> {
  _$ApplyPatientFiltersModelResponseCopyWithImpl(this._self, this._then);

  final ApplyPatientFiltersModelResponse _self;
  final $Res Function(ApplyPatientFiltersModelResponse) _then;

/// Create a copy of ApplyPatientFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? data = freezed,Object? pagination = freezed,}) {
  return _then(ApplyPatientFiltersModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,sortOptions: freezed == sortOptions ? _self.sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,pagination: freezed == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationFiltersModelResponse?,
  ));
}
/// Create a copy of ApplyPatientFiltersModelResponse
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
}/// Create a copy of ApplyPatientFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationFiltersModelResponseCopyWith<$Res>? get pagination {
    if (_self.pagination == null) {
    return null;
  }

  return $PaginationFiltersModelResponseCopyWith<$Res>(_self.pagination!, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// Adds pattern-matching-related methods to [ApplyPatientFiltersModelResponse].
extension ApplyPatientFiltersModelResponsePatterns on ApplyPatientFiltersModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApplyPatientFiltersModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApplyPatientFiltersModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApplyPatientFiltersModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ApplyPatientFiltersModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApplyPatientFiltersModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ApplyPatientFiltersModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  List<PatientHomeDataModel>? data,  PaginationFiltersModelResponse? pagination)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApplyPatientFiltersModelResponse() when $default != null:
return $default(_that.value,_that.sortOptions,_that.sort,_that.data,_that.pagination);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  List<PatientHomeDataModel>? data,  PaginationFiltersModelResponse? pagination)  $default,) {final _that = this;
switch (_that) {
case _ApplyPatientFiltersModelResponse():
return $default(_that.value,_that.sortOptions,_that.sort,_that.data,_that.pagination);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort')  AppliedSortModelResponse? sort,  List<PatientHomeDataModel>? data,  PaginationFiltersModelResponse? pagination)?  $default,) {final _that = this;
switch (_that) {
case _ApplyPatientFiltersModelResponse() when $default != null:
return $default(_that.value,_that.sortOptions,_that.sort,_that.data,_that.pagination);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApplyPatientFiltersModelResponse implements ApplyPatientFiltersModelResponse {
  const _ApplyPatientFiltersModelResponse({this.value, @JsonKey(name: 'sort_options')  List<SortOptionModelResponse>? sortOptions, @JsonKey(name: 'sort') this.sort,  List<PatientHomeDataModel>? data, this.pagination}): _sortOptions = sortOptions,_data = data;
  factory _ApplyPatientFiltersModelResponse.fromJson(Map<String, dynamic> json) => _$ApplyPatientFiltersModelResponseFromJson(json);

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
 final  List<PatientHomeDataModel>? _data;
@override List<PatientHomeDataModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  PaginationFiltersModelResponse? pagination;

/// Create a copy of ApplyPatientFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApplyPatientFiltersModelResponseCopyWith<_ApplyPatientFiltersModelResponse> get copyWith => __$ApplyPatientFiltersModelResponseCopyWithImpl<_ApplyPatientFiltersModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApplyPatientFiltersModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApplyPatientFiltersModelResponse&&(identical(other.value, value) || other.value == value)&&const DeepCollectionEquality().equals(other.sortOptions, _sortOptions)&&(identical(other.sort, sort) || other.sort == sort)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.pagination, pagination) || other.pagination == pagination));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,const DeepCollectionEquality().hash(_sortOptions),sort,const DeepCollectionEquality().hash(_data),pagination);
}

@override
String toString() {
    return 'ApplyPatientFiltersModelResponse(value: $value, sortOptions: $sortOptions, sort: $sort, data: $data, pagination: $pagination)';
}


}

/// @nodoc
abstract mixin class _$ApplyPatientFiltersModelResponseCopyWith<$Res> implements $ApplyPatientFiltersModelResponseCopyWith<$Res> {
  factory _$ApplyPatientFiltersModelResponseCopyWith(_ApplyPatientFiltersModelResponse value, $Res Function(_ApplyPatientFiltersModelResponse) _then) = __$ApplyPatientFiltersModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value,@JsonKey(name: 'sort_options') List<SortOptionModelResponse>? sortOptions,@JsonKey(name: 'sort') AppliedSortModelResponse? sort, List<PatientHomeDataModel>? data, PaginationFiltersModelResponse? pagination
});


@override $AppliedSortModelResponseCopyWith<$Res>? get sort;@override $PaginationFiltersModelResponseCopyWith<$Res>? get pagination;

}
/// @nodoc
class __$ApplyPatientFiltersModelResponseCopyWithImpl<$Res>
    implements _$ApplyPatientFiltersModelResponseCopyWith<$Res> {
  __$ApplyPatientFiltersModelResponseCopyWithImpl(this._self, this._then);

  final _ApplyPatientFiltersModelResponse _self;
  final $Res Function(_ApplyPatientFiltersModelResponse) _then;

/// Create a copy of ApplyPatientFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? sortOptions = freezed,Object? sort = freezed,Object? data = freezed,Object? pagination = freezed,}) {
  return _then(_ApplyPatientFiltersModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,sortOptions: freezed == sortOptions ? _self._sortOptions : sortOptions // ignore: cast_nullable_to_non_nullable
as List<SortOptionModelResponse>?,sort: freezed == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as AppliedSortModelResponse?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,pagination: freezed == pagination ? _self.pagination : pagination // ignore: cast_nullable_to_non_nullable
as PaginationFiltersModelResponse?,
  ));
}

/// Create a copy of ApplyPatientFiltersModelResponse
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
}/// Create a copy of ApplyPatientFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaginationFiltersModelResponseCopyWith<$Res>? get pagination {
    if (_self.pagination == null) {
    return null;
  }

  return $PaginationFiltersModelResponseCopyWith<$Res>(_self.pagination!, (value) {
    return _then(_self.copyWith(pagination: value));
  });
}
}


/// @nodoc
mixin _$PaginationFiltersModelResponse {

 int? get total;@JsonKey(name: 'last_page') int? get lastPage;
/// Create a copy of PaginationFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaginationFiltersModelResponseCopyWith<PaginationFiltersModelResponse> get copyWith => _$PaginationFiltersModelResponseCopyWithImpl<PaginationFiltersModelResponse>(this as PaginationFiltersModelResponse, _$identity);

  /// Serializes this PaginationFiltersModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PaginationFiltersModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaginationFiltersModelResponse&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaginationFiltersModelResponse;
  return Object.hash(runtimeType,_this.total,_this.lastPage);
}

@override
String toString() {
  final _this = this as PaginationFiltersModelResponse;
  return 'PaginationFiltersModelResponse(total: ${_this.total}, lastPage: ${_this.lastPage})';
}


}

/// @nodoc
abstract mixin class $PaginationFiltersModelResponseCopyWith<$Res>  {
  factory $PaginationFiltersModelResponseCopyWith(PaginationFiltersModelResponse value, $Res Function(PaginationFiltersModelResponse) _then) = _$PaginationFiltersModelResponseCopyWithImpl;
@useResult
$Res call({
 int? total,@JsonKey(name: 'last_page') int? lastPage
});




}
/// @nodoc
class _$PaginationFiltersModelResponseCopyWithImpl<$Res>
    implements $PaginationFiltersModelResponseCopyWith<$Res> {
  _$PaginationFiltersModelResponseCopyWithImpl(this._self, this._then);

  final PaginationFiltersModelResponse _self;
  final $Res Function(PaginationFiltersModelResponse) _then;

/// Create a copy of PaginationFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = freezed,Object? lastPage = freezed,}) {
  return _then(PaginationFiltersModelResponse(
total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaginationFiltersModelResponse].
extension PaginationFiltersModelResponsePatterns on PaginationFiltersModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaginationFiltersModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaginationFiltersModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaginationFiltersModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _PaginationFiltersModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaginationFiltersModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _PaginationFiltersModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? total, @JsonKey(name: 'last_page')  int? lastPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaginationFiltersModelResponse() when $default != null:
return $default(_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? total, @JsonKey(name: 'last_page')  int? lastPage)  $default,) {final _that = this;
switch (_that) {
case _PaginationFiltersModelResponse():
return $default(_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? total, @JsonKey(name: 'last_page')  int? lastPage)?  $default,) {final _that = this;
switch (_that) {
case _PaginationFiltersModelResponse() when $default != null:
return $default(_that.total,_that.lastPage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaginationFiltersModelResponse implements PaginationFiltersModelResponse {
  const _PaginationFiltersModelResponse({this.total, @JsonKey(name: 'last_page') this.lastPage});
  factory _PaginationFiltersModelResponse.fromJson(Map<String, dynamic> json) => _$PaginationFiltersModelResponseFromJson(json);

@override final  int? total;
@override@JsonKey(name: 'last_page') final  int? lastPage;

/// Create a copy of PaginationFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaginationFiltersModelResponseCopyWith<_PaginationFiltersModelResponse> get copyWith => __$PaginationFiltersModelResponseCopyWithImpl<_PaginationFiltersModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaginationFiltersModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaginationFiltersModelResponse&&(identical(other.total, total) || other.total == total)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,lastPage);
}

@override
String toString() {
    return 'PaginationFiltersModelResponse(total: $total, lastPage: $lastPage)';
}


}

/// @nodoc
abstract mixin class _$PaginationFiltersModelResponseCopyWith<$Res> implements $PaginationFiltersModelResponseCopyWith<$Res> {
  factory _$PaginationFiltersModelResponseCopyWith(_PaginationFiltersModelResponse value, $Res Function(_PaginationFiltersModelResponse) _then) = __$PaginationFiltersModelResponseCopyWithImpl;
@override @useResult
$Res call({
 int? total,@JsonKey(name: 'last_page') int? lastPage
});




}
/// @nodoc
class __$PaginationFiltersModelResponseCopyWithImpl<$Res>
    implements _$PaginationFiltersModelResponseCopyWith<$Res> {
  __$PaginationFiltersModelResponseCopyWithImpl(this._self, this._then);

  final _PaginationFiltersModelResponse _self;
  final $Res Function(_PaginationFiltersModelResponse) _then;

/// Create a copy of PaginationFiltersModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = freezed,Object? lastPage = freezed,}) {
  return _then(_PaginationFiltersModelResponse(
total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
