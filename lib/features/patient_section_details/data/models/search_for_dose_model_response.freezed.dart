// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'search_for_dose_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SearchForDoseInMedicationSectionModelResponse {

 SearchForDoseInMedicationSectionDataModelResponse? get data;
/// Create a copy of SearchForDoseInMedicationSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchForDoseInMedicationSectionModelResponseCopyWith<SearchForDoseInMedicationSectionModelResponse> get copyWith => _$SearchForDoseInMedicationSectionModelResponseCopyWithImpl<SearchForDoseInMedicationSectionModelResponse>(this as SearchForDoseInMedicationSectionModelResponse, _$identity);

  /// Serializes this SearchForDoseInMedicationSectionModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SearchForDoseInMedicationSectionModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchForDoseInMedicationSectionModelResponse&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SearchForDoseInMedicationSectionModelResponse;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as SearchForDoseInMedicationSectionModelResponse;
  return 'SearchForDoseInMedicationSectionModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $SearchForDoseInMedicationSectionModelResponseCopyWith<$Res>  {
  factory $SearchForDoseInMedicationSectionModelResponseCopyWith(SearchForDoseInMedicationSectionModelResponse value, $Res Function(SearchForDoseInMedicationSectionModelResponse) _then) = _$SearchForDoseInMedicationSectionModelResponseCopyWithImpl;
@useResult
$Res call({
 SearchForDoseInMedicationSectionDataModelResponse? data
});


$SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$SearchForDoseInMedicationSectionModelResponseCopyWithImpl<$Res>
    implements $SearchForDoseInMedicationSectionModelResponseCopyWith<$Res> {
  _$SearchForDoseInMedicationSectionModelResponseCopyWithImpl(this._self, this._then);

  final SearchForDoseInMedicationSectionModelResponse _self;
  final $Res Function(SearchForDoseInMedicationSectionModelResponse) _then;

/// Create a copy of SearchForDoseInMedicationSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(SearchForDoseInMedicationSectionModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SearchForDoseInMedicationSectionDataModelResponse?,
  ));
}
/// Create a copy of SearchForDoseInMedicationSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [SearchForDoseInMedicationSectionModelResponse].
extension SearchForDoseInMedicationSectionModelResponsePatterns on SearchForDoseInMedicationSectionModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchForDoseInMedicationSectionModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchForDoseInMedicationSectionModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchForDoseInMedicationSectionModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SearchForDoseInMedicationSectionDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SearchForDoseInMedicationSectionDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SearchForDoseInMedicationSectionDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SearchForDoseInMedicationSectionModelResponse implements SearchForDoseInMedicationSectionModelResponse {
  const _SearchForDoseInMedicationSectionModelResponse({this.data});
  factory _SearchForDoseInMedicationSectionModelResponse.fromJson(Map<String, dynamic> json) => _$SearchForDoseInMedicationSectionModelResponseFromJson(json);

@override final  SearchForDoseInMedicationSectionDataModelResponse? data;

/// Create a copy of SearchForDoseInMedicationSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchForDoseInMedicationSectionModelResponseCopyWith<_SearchForDoseInMedicationSectionModelResponse> get copyWith => __$SearchForDoseInMedicationSectionModelResponseCopyWithImpl<_SearchForDoseInMedicationSectionModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchForDoseInMedicationSectionModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchForDoseInMedicationSectionModelResponse&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'SearchForDoseInMedicationSectionModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$SearchForDoseInMedicationSectionModelResponseCopyWith<$Res> implements $SearchForDoseInMedicationSectionModelResponseCopyWith<$Res> {
  factory _$SearchForDoseInMedicationSectionModelResponseCopyWith(_SearchForDoseInMedicationSectionModelResponse value, $Res Function(_SearchForDoseInMedicationSectionModelResponse) _then) = __$SearchForDoseInMedicationSectionModelResponseCopyWithImpl;
@override @useResult
$Res call({
 SearchForDoseInMedicationSectionDataModelResponse? data
});


@override $SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$SearchForDoseInMedicationSectionModelResponseCopyWithImpl<$Res>
    implements _$SearchForDoseInMedicationSectionModelResponseCopyWith<$Res> {
  __$SearchForDoseInMedicationSectionModelResponseCopyWithImpl(this._self, this._then);

  final _SearchForDoseInMedicationSectionModelResponse _self;
  final $Res Function(_SearchForDoseInMedicationSectionModelResponse) _then;

/// Create a copy of SearchForDoseInMedicationSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_SearchForDoseInMedicationSectionModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SearchForDoseInMedicationSectionDataModelResponse?,
  ));
}

/// Create a copy of SearchForDoseInMedicationSectionModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$SearchForDoseInMedicationSectionDataModelResponse {

 List<DoseModelInSearch>? get data;
/// Create a copy of SearchForDoseInMedicationSectionDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SearchForDoseInMedicationSectionDataModelResponseCopyWith<SearchForDoseInMedicationSectionDataModelResponse> get copyWith => _$SearchForDoseInMedicationSectionDataModelResponseCopyWithImpl<SearchForDoseInMedicationSectionDataModelResponse>(this as SearchForDoseInMedicationSectionDataModelResponse, _$identity);

  /// Serializes this SearchForDoseInMedicationSectionDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SearchForDoseInMedicationSectionDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SearchForDoseInMedicationSectionDataModelResponse&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SearchForDoseInMedicationSectionDataModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as SearchForDoseInMedicationSectionDataModelResponse;
  return 'SearchForDoseInMedicationSectionDataModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res>  {
  factory $SearchForDoseInMedicationSectionDataModelResponseCopyWith(SearchForDoseInMedicationSectionDataModelResponse value, $Res Function(SearchForDoseInMedicationSectionDataModelResponse) _then) = _$SearchForDoseInMedicationSectionDataModelResponseCopyWithImpl;
@useResult
$Res call({
 List<DoseModelInSearch>? data
});




}
/// @nodoc
class _$SearchForDoseInMedicationSectionDataModelResponseCopyWithImpl<$Res>
    implements $SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res> {
  _$SearchForDoseInMedicationSectionDataModelResponseCopyWithImpl(this._self, this._then);

  final SearchForDoseInMedicationSectionDataModelResponse _self;
  final $Res Function(SearchForDoseInMedicationSectionDataModelResponse) _then;

/// Create a copy of SearchForDoseInMedicationSectionDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(SearchForDoseInMedicationSectionDataModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<DoseModelInSearch>?,
  ));
}

}


/// Adds pattern-matching-related methods to [SearchForDoseInMedicationSectionDataModelResponse].
extension SearchForDoseInMedicationSectionDataModelResponsePatterns on SearchForDoseInMedicationSectionDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SearchForDoseInMedicationSectionDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SearchForDoseInMedicationSectionDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SearchForDoseInMedicationSectionDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<DoseModelInSearch>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<DoseModelInSearch>? data)  $default,) {final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionDataModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<DoseModelInSearch>? data)?  $default,) {final _that = this;
switch (_that) {
case _SearchForDoseInMedicationSectionDataModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SearchForDoseInMedicationSectionDataModelResponse implements SearchForDoseInMedicationSectionDataModelResponse {
  const _SearchForDoseInMedicationSectionDataModelResponse({ List<DoseModelInSearch>? data}): _data = data;
  factory _SearchForDoseInMedicationSectionDataModelResponse.fromJson(Map<String, dynamic> json) => _$SearchForDoseInMedicationSectionDataModelResponseFromJson(json);

 final  List<DoseModelInSearch>? _data;
@override List<DoseModelInSearch>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of SearchForDoseInMedicationSectionDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SearchForDoseInMedicationSectionDataModelResponseCopyWith<_SearchForDoseInMedicationSectionDataModelResponse> get copyWith => __$SearchForDoseInMedicationSectionDataModelResponseCopyWithImpl<_SearchForDoseInMedicationSectionDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SearchForDoseInMedicationSectionDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SearchForDoseInMedicationSectionDataModelResponse&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'SearchForDoseInMedicationSectionDataModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res> implements $SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res> {
  factory _$SearchForDoseInMedicationSectionDataModelResponseCopyWith(_SearchForDoseInMedicationSectionDataModelResponse value, $Res Function(_SearchForDoseInMedicationSectionDataModelResponse) _then) = __$SearchForDoseInMedicationSectionDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 List<DoseModelInSearch>? data
});




}
/// @nodoc
class __$SearchForDoseInMedicationSectionDataModelResponseCopyWithImpl<$Res>
    implements _$SearchForDoseInMedicationSectionDataModelResponseCopyWith<$Res> {
  __$SearchForDoseInMedicationSectionDataModelResponseCopyWithImpl(this._self, this._then);

  final _SearchForDoseInMedicationSectionDataModelResponse _self;
  final $Res Function(_SearchForDoseInMedicationSectionDataModelResponse) _then;

/// Create a copy of SearchForDoseInMedicationSectionDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_SearchForDoseInMedicationSectionDataModelResponse(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<DoseModelInSearch>?,
  ));
}


}


/// @nodoc
mixin _$DoseModelInSearch {

 int? get id; String? get title; String? get description; String? get dose;
/// Create a copy of DoseModelInSearch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoseModelInSearchCopyWith<DoseModelInSearch> get copyWith => _$DoseModelInSearchCopyWithImpl<DoseModelInSearch>(this as DoseModelInSearch, _$identity);

  /// Serializes this DoseModelInSearch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoseModelInSearch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoseModelInSearch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.dose, _this.dose) || other.dose == _this.dose));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoseModelInSearch;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.dose);
}

@override
String toString() {
  final _this = this as DoseModelInSearch;
  return 'DoseModelInSearch(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, dose: ${_this.dose})';
}


}

/// @nodoc
abstract mixin class $DoseModelInSearchCopyWith<$Res>  {
  factory $DoseModelInSearchCopyWith(DoseModelInSearch value, $Res Function(DoseModelInSearch) _then) = _$DoseModelInSearchCopyWithImpl;
@useResult
$Res call({
 int? id, String? title, String? description, String? dose
});




}
/// @nodoc
class _$DoseModelInSearchCopyWithImpl<$Res>
    implements $DoseModelInSearchCopyWith<$Res> {
  _$DoseModelInSearchCopyWithImpl(this._self, this._then);

  final DoseModelInSearch _self;
  final $Res Function(DoseModelInSearch) _then;

/// Create a copy of DoseModelInSearch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? title = freezed,Object? description = freezed,Object? dose = freezed,}) {
  return _then(DoseModelInSearch(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dose: freezed == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DoseModelInSearch].
extension DoseModelInSearchPatterns on DoseModelInSearch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoseModelInSearch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoseModelInSearch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoseModelInSearch value)  $default,){
final _that = this;
switch (_that) {
case _DoseModelInSearch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoseModelInSearch value)?  $default,){
final _that = this;
switch (_that) {
case _DoseModelInSearch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? title,  String? description,  String? dose)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoseModelInSearch() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.dose);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? title,  String? description,  String? dose)  $default,) {final _that = this;
switch (_that) {
case _DoseModelInSearch():
return $default(_that.id,_that.title,_that.description,_that.dose);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? title,  String? description,  String? dose)?  $default,) {final _that = this;
switch (_that) {
case _DoseModelInSearch() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.dose);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoseModelInSearch implements DoseModelInSearch {
  const _DoseModelInSearch({this.id, this.title, this.description, this.dose});
  factory _DoseModelInSearch.fromJson(Map<String, dynamic> json) => _$DoseModelInSearchFromJson(json);

@override final  int? id;
@override final  String? title;
@override final  String? description;
@override final  String? dose;

/// Create a copy of DoseModelInSearch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoseModelInSearchCopyWith<_DoseModelInSearch> get copyWith => __$DoseModelInSearchCopyWithImpl<_DoseModelInSearch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoseModelInSearchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoseModelInSearch&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.dose, dose) || other.dose == dose));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,dose);
}

@override
String toString() {
    return 'DoseModelInSearch(id: $id, title: $title, description: $description, dose: $dose)';
}


}

/// @nodoc
abstract mixin class _$DoseModelInSearchCopyWith<$Res> implements $DoseModelInSearchCopyWith<$Res> {
  factory _$DoseModelInSearchCopyWith(_DoseModelInSearch value, $Res Function(_DoseModelInSearch) _then) = __$DoseModelInSearchCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? title, String? description, String? dose
});




}
/// @nodoc
class __$DoseModelInSearchCopyWithImpl<$Res>
    implements _$DoseModelInSearchCopyWith<$Res> {
  __$DoseModelInSearchCopyWithImpl(this._self, this._then);

  final _DoseModelInSearch _self;
  final $Res Function(_DoseModelInSearch) _then;

/// Create a copy of DoseModelInSearch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? title = freezed,Object? description = freezed,Object? dose = freezed,}) {
  return _then(_DoseModelInSearch(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,dose: freezed == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
