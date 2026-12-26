// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_recommendations_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetRecommendationsModelResponse {

 List<GetRecommendationsDataModelResponse>? get data;
/// Create a copy of GetRecommendationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetRecommendationsModelResponseCopyWith<GetRecommendationsModelResponse> get copyWith => _$GetRecommendationsModelResponseCopyWithImpl<GetRecommendationsModelResponse>(this as GetRecommendationsModelResponse, _$identity);

  /// Serializes this GetRecommendationsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetRecommendationsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetRecommendationsModelResponse&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetRecommendationsModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as GetRecommendationsModelResponse;
  return 'GetRecommendationsModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetRecommendationsModelResponseCopyWith<$Res>  {
  factory $GetRecommendationsModelResponseCopyWith(GetRecommendationsModelResponse value, $Res Function(GetRecommendationsModelResponse) _then) = _$GetRecommendationsModelResponseCopyWithImpl;
@useResult
$Res call({
 List<GetRecommendationsDataModelResponse>? data
});




}
/// @nodoc
class _$GetRecommendationsModelResponseCopyWithImpl<$Res>
    implements $GetRecommendationsModelResponseCopyWith<$Res> {
  _$GetRecommendationsModelResponseCopyWithImpl(this._self, this._then);

  final GetRecommendationsModelResponse _self;
  final $Res Function(GetRecommendationsModelResponse) _then;

/// Create a copy of GetRecommendationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetRecommendationsModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<GetRecommendationsDataModelResponse>?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetRecommendationsModelResponse].
extension GetRecommendationsModelResponsePatterns on GetRecommendationsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetRecommendationsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetRecommendationsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetRecommendationsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetRecommendationsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetRecommendationsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetRecommendationsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GetRecommendationsDataModelResponse>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetRecommendationsModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GetRecommendationsDataModelResponse>? data)  $default,) {final _that = this;
switch (_that) {
case _GetRecommendationsModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GetRecommendationsDataModelResponse>? data)?  $default,) {final _that = this;
switch (_that) {
case _GetRecommendationsModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetRecommendationsModelResponse implements GetRecommendationsModelResponse {
  const _GetRecommendationsModelResponse({ List<GetRecommendationsDataModelResponse>? data}): _data = data;
  factory _GetRecommendationsModelResponse.fromJson(Map<String, dynamic> json) => _$GetRecommendationsModelResponseFromJson(json);

 final  List<GetRecommendationsDataModelResponse>? _data;
@override List<GetRecommendationsDataModelResponse>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetRecommendationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetRecommendationsModelResponseCopyWith<_GetRecommendationsModelResponse> get copyWith => __$GetRecommendationsModelResponseCopyWithImpl<_GetRecommendationsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetRecommendationsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetRecommendationsModelResponse&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'GetRecommendationsModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetRecommendationsModelResponseCopyWith<$Res> implements $GetRecommendationsModelResponseCopyWith<$Res> {
  factory _$GetRecommendationsModelResponseCopyWith(_GetRecommendationsModelResponse value, $Res Function(_GetRecommendationsModelResponse) _then) = __$GetRecommendationsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 List<GetRecommendationsDataModelResponse>? data
});




}
/// @nodoc
class __$GetRecommendationsModelResponseCopyWithImpl<$Res>
    implements _$GetRecommendationsModelResponseCopyWith<$Res> {
  __$GetRecommendationsModelResponseCopyWithImpl(this._self, this._then);

  final _GetRecommendationsModelResponse _self;
  final $Res Function(_GetRecommendationsModelResponse) _then;

/// Create a copy of GetRecommendationsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetRecommendationsModelResponse(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<GetRecommendationsDataModelResponse>?,
  ));
}


}


/// @nodoc
mixin _$GetRecommendationsDataModelResponse {

 int? get id;@JsonKey(name: 'patient_id') int? get patientId;@JsonKey(name: 'dose_name') String? get doseName;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt; String? get dose; String? get route; String? get frequency; String? get duration; String? get type; String? get content;
/// Create a copy of GetRecommendationsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetRecommendationsDataModelResponseCopyWith<GetRecommendationsDataModelResponse> get copyWith => _$GetRecommendationsDataModelResponseCopyWithImpl<GetRecommendationsDataModelResponse>(this as GetRecommendationsDataModelResponse, _$identity);

  /// Serializes this GetRecommendationsDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetRecommendationsDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetRecommendationsDataModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.doseName, _this.doseName) || other.doseName == _this.doseName)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.dose, _this.dose) || other.dose == _this.dose)&&(identical(other.route, _this.route) || other.route == _this.route)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.content, _this.content) || other.content == _this.content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetRecommendationsDataModelResponse;
  return Object.hash(runtimeType,_this.id,_this.patientId,_this.doseName,_this.createdAt,_this.updatedAt,_this.dose,_this.route,_this.frequency,_this.duration,_this.type,_this.content);
}

@override
String toString() {
  final _this = this as GetRecommendationsDataModelResponse;
  return 'GetRecommendationsDataModelResponse(id: ${_this.id}, patientId: ${_this.patientId}, doseName: ${_this.doseName}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, dose: ${_this.dose}, route: ${_this.route}, frequency: ${_this.frequency}, duration: ${_this.duration}, type: ${_this.type}, content: ${_this.content})';
}


}

/// @nodoc
abstract mixin class $GetRecommendationsDataModelResponseCopyWith<$Res>  {
  factory $GetRecommendationsDataModelResponseCopyWith(GetRecommendationsDataModelResponse value, $Res Function(GetRecommendationsDataModelResponse) _then) = _$GetRecommendationsDataModelResponseCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'patient_id') int? patientId,@JsonKey(name: 'dose_name') String? doseName,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt, String? dose, String? route, String? frequency, String? duration, String? type, String? content
});




}
/// @nodoc
class _$GetRecommendationsDataModelResponseCopyWithImpl<$Res>
    implements $GetRecommendationsDataModelResponseCopyWith<$Res> {
  _$GetRecommendationsDataModelResponseCopyWithImpl(this._self, this._then);

  final GetRecommendationsDataModelResponse _self;
  final $Res Function(GetRecommendationsDataModelResponse) _then;

/// Create a copy of GetRecommendationsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? patientId = freezed,Object? doseName = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? dose = freezed,Object? route = freezed,Object? frequency = freezed,Object? duration = freezed,Object? type = freezed,Object? content = freezed,}) {
  return _then(GetRecommendationsDataModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,doseName: freezed == doseName ? _self.doseName : doseName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,dose: freezed == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String?,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String?,frequency: freezed == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetRecommendationsDataModelResponse].
extension GetRecommendationsDataModelResponsePatterns on GetRecommendationsDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetRecommendationsDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetRecommendationsDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetRecommendationsDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetRecommendationsDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetRecommendationsDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetRecommendationsDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'dose_name')  String? doseName, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt,  String? dose,  String? route,  String? frequency,  String? duration,  String? type,  String? content)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetRecommendationsDataModelResponse() when $default != null:
return $default(_that.id,_that.patientId,_that.doseName,_that.createdAt,_that.updatedAt,_that.dose,_that.route,_that.frequency,_that.duration,_that.type,_that.content);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'dose_name')  String? doseName, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt,  String? dose,  String? route,  String? frequency,  String? duration,  String? type,  String? content)  $default,) {final _that = this;
switch (_that) {
case _GetRecommendationsDataModelResponse():
return $default(_that.id,_that.patientId,_that.doseName,_that.createdAt,_that.updatedAt,_that.dose,_that.route,_that.frequency,_that.duration,_that.type,_that.content);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'dose_name')  String? doseName, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt,  String? dose,  String? route,  String? frequency,  String? duration,  String? type,  String? content)?  $default,) {final _that = this;
switch (_that) {
case _GetRecommendationsDataModelResponse() when $default != null:
return $default(_that.id,_that.patientId,_that.doseName,_that.createdAt,_that.updatedAt,_that.dose,_that.route,_that.frequency,_that.duration,_that.type,_that.content);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetRecommendationsDataModelResponse implements GetRecommendationsDataModelResponse {
  const _GetRecommendationsDataModelResponse({this.id, @JsonKey(name: 'patient_id') this.patientId, @JsonKey(name: 'dose_name') this.doseName, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, this.dose, this.route, this.frequency, this.duration, this.type, this.content});
  factory _GetRecommendationsDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetRecommendationsDataModelResponseFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'patient_id') final  int? patientId;
@override@JsonKey(name: 'dose_name') final  String? doseName;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override final  String? dose;
@override final  String? route;
@override final  String? frequency;
@override final  String? duration;
@override final  String? type;
@override final  String? content;

/// Create a copy of GetRecommendationsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetRecommendationsDataModelResponseCopyWith<_GetRecommendationsDataModelResponse> get copyWith => __$GetRecommendationsDataModelResponseCopyWithImpl<_GetRecommendationsDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetRecommendationsDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetRecommendationsDataModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.doseName, doseName) || other.doseName == doseName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.dose, dose) || other.dose == dose)&&(identical(other.route, route) || other.route == route)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.type, type) || other.type == type)&&(identical(other.content, content) || other.content == content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,patientId,doseName,createdAt,updatedAt,dose,route,frequency,duration,type,content);
}

@override
String toString() {
    return 'GetRecommendationsDataModelResponse(id: $id, patientId: $patientId, doseName: $doseName, createdAt: $createdAt, updatedAt: $updatedAt, dose: $dose, route: $route, frequency: $frequency, duration: $duration, type: $type, content: $content)';
}


}

/// @nodoc
abstract mixin class _$GetRecommendationsDataModelResponseCopyWith<$Res> implements $GetRecommendationsDataModelResponseCopyWith<$Res> {
  factory _$GetRecommendationsDataModelResponseCopyWith(_GetRecommendationsDataModelResponse value, $Res Function(_GetRecommendationsDataModelResponse) _then) = __$GetRecommendationsDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'patient_id') int? patientId,@JsonKey(name: 'dose_name') String? doseName,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt, String? dose, String? route, String? frequency, String? duration, String? type, String? content
});




}
/// @nodoc
class __$GetRecommendationsDataModelResponseCopyWithImpl<$Res>
    implements _$GetRecommendationsDataModelResponseCopyWith<$Res> {
  __$GetRecommendationsDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetRecommendationsDataModelResponse _self;
  final $Res Function(_GetRecommendationsDataModelResponse) _then;

/// Create a copy of GetRecommendationsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? patientId = freezed,Object? doseName = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? dose = freezed,Object? route = freezed,Object? frequency = freezed,Object? duration = freezed,Object? type = freezed,Object? content = freezed,}) {
  return _then(_GetRecommendationsDataModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,doseName: freezed == doseName ? _self.doseName : doseName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,dose: freezed == dose ? _self.dose : dose // ignore: cast_nullable_to_non_nullable
as String?,route: freezed == route ? _self.route : route // ignore: cast_nullable_to_non_nullable
as String?,frequency: freezed == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as String?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
