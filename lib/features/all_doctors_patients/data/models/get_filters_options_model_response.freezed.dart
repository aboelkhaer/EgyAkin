// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_filters_options_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetFiltersOptionsModelResponse {

 List<GetFiltersOptionsDataModelResponse>? get data;
/// Create a copy of GetFiltersOptionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetFiltersOptionsModelResponseCopyWith<GetFiltersOptionsModelResponse> get copyWith => _$GetFiltersOptionsModelResponseCopyWithImpl<GetFiltersOptionsModelResponse>(this as GetFiltersOptionsModelResponse, _$identity);

  /// Serializes this GetFiltersOptionsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetFiltersOptionsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetFiltersOptionsModelResponse&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetFiltersOptionsModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as GetFiltersOptionsModelResponse;
  return 'GetFiltersOptionsModelResponse(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetFiltersOptionsModelResponseCopyWith<$Res>  {
  factory $GetFiltersOptionsModelResponseCopyWith(GetFiltersOptionsModelResponse value, $Res Function(GetFiltersOptionsModelResponse) _then) = _$GetFiltersOptionsModelResponseCopyWithImpl;
@useResult
$Res call({
 List<GetFiltersOptionsDataModelResponse>? data
});




}
/// @nodoc
class _$GetFiltersOptionsModelResponseCopyWithImpl<$Res>
    implements $GetFiltersOptionsModelResponseCopyWith<$Res> {
  _$GetFiltersOptionsModelResponseCopyWithImpl(this._self, this._then);

  final GetFiltersOptionsModelResponse _self;
  final $Res Function(GetFiltersOptionsModelResponse) _then;

/// Create a copy of GetFiltersOptionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(GetFiltersOptionsModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<GetFiltersOptionsDataModelResponse>?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetFiltersOptionsModelResponse].
extension GetFiltersOptionsModelResponsePatterns on GetFiltersOptionsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetFiltersOptionsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetFiltersOptionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetFiltersOptionsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetFiltersOptionsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetFiltersOptionsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetFiltersOptionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GetFiltersOptionsDataModelResponse>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetFiltersOptionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GetFiltersOptionsDataModelResponse>? data)  $default,) {final _that = this;
switch (_that) {
case _GetFiltersOptionsModelResponse():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GetFiltersOptionsDataModelResponse>? data)?  $default,) {final _that = this;
switch (_that) {
case _GetFiltersOptionsModelResponse() when $default != null:
return $default(_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetFiltersOptionsModelResponse implements GetFiltersOptionsModelResponse {
  const _GetFiltersOptionsModelResponse({ List<GetFiltersOptionsDataModelResponse>? data}): _data = data;
  factory _GetFiltersOptionsModelResponse.fromJson(Map<String, dynamic> json) => _$GetFiltersOptionsModelResponseFromJson(json);

 final  List<GetFiltersOptionsDataModelResponse>? _data;
@override List<GetFiltersOptionsDataModelResponse>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetFiltersOptionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetFiltersOptionsModelResponseCopyWith<_GetFiltersOptionsModelResponse> get copyWith => __$GetFiltersOptionsModelResponseCopyWithImpl<_GetFiltersOptionsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetFiltersOptionsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetFiltersOptionsModelResponse&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'GetFiltersOptionsModelResponse(data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetFiltersOptionsModelResponseCopyWith<$Res> implements $GetFiltersOptionsModelResponseCopyWith<$Res> {
  factory _$GetFiltersOptionsModelResponseCopyWith(_GetFiltersOptionsModelResponse value, $Res Function(_GetFiltersOptionsModelResponse) _then) = __$GetFiltersOptionsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 List<GetFiltersOptionsDataModelResponse>? data
});




}
/// @nodoc
class __$GetFiltersOptionsModelResponseCopyWithImpl<$Res>
    implements _$GetFiltersOptionsModelResponseCopyWith<$Res> {
  __$GetFiltersOptionsModelResponseCopyWithImpl(this._self, this._then);

  final _GetFiltersOptionsModelResponse _self;
  final $Res Function(_GetFiltersOptionsModelResponse) _then;

/// Create a copy of GetFiltersOptionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(_GetFiltersOptionsModelResponse(
data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<GetFiltersOptionsDataModelResponse>?,
  ));
}


}


/// @nodoc
mixin _$GetFiltersOptionsDataModelResponse {

 int? get id; String? get condition; List<dynamic>? get values; String? get type;@JsonKey(name: 'keyboard_type') String? get keyboardType;/// v4: each value with the text to show, `[{value, label}]`.
 List<Map<String, dynamic>>? get options;/// v4: the part of the panel this filter belongs to.
 String? get group;@JsonKey(name: 'group_name') String? get groupName;
/// Create a copy of GetFiltersOptionsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetFiltersOptionsDataModelResponseCopyWith<GetFiltersOptionsDataModelResponse> get copyWith => _$GetFiltersOptionsDataModelResponseCopyWithImpl<GetFiltersOptionsDataModelResponse>(this as GetFiltersOptionsDataModelResponse, _$identity);

  /// Serializes this GetFiltersOptionsDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetFiltersOptionsDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetFiltersOptionsDataModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&const DeepCollectionEquality().equals(other.values, _this.values)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.keyboardType, _this.keyboardType) || other.keyboardType == _this.keyboardType)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.groupName, _this.groupName) || other.groupName == _this.groupName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetFiltersOptionsDataModelResponse;
  return Object.hash(runtimeType,_this.id,_this.condition,const DeepCollectionEquality().hash(_this.values),_this.type,_this.keyboardType,const DeepCollectionEquality().hash(_this.options),_this.group,_this.groupName);
}

@override
String toString() {
  final _this = this as GetFiltersOptionsDataModelResponse;
  return 'GetFiltersOptionsDataModelResponse(id: ${_this.id}, condition: ${_this.condition}, values: ${_this.values}, type: ${_this.type}, keyboardType: ${_this.keyboardType}, options: ${_this.options}, group: ${_this.group}, groupName: ${_this.groupName})';
}


}

/// @nodoc
abstract mixin class $GetFiltersOptionsDataModelResponseCopyWith<$Res>  {
  factory $GetFiltersOptionsDataModelResponseCopyWith(GetFiltersOptionsDataModelResponse value, $Res Function(GetFiltersOptionsDataModelResponse) _then) = _$GetFiltersOptionsDataModelResponseCopyWithImpl;
@useResult
$Res call({
 int? id, String? condition, List<dynamic>? values, String? type,@JsonKey(name: 'keyboard_type') String? keyboardType, List<Map<String, dynamic>>? options, String? group,@JsonKey(name: 'group_name') String? groupName
});




}
/// @nodoc
class _$GetFiltersOptionsDataModelResponseCopyWithImpl<$Res>
    implements $GetFiltersOptionsDataModelResponseCopyWith<$Res> {
  _$GetFiltersOptionsDataModelResponseCopyWithImpl(this._self, this._then);

  final GetFiltersOptionsDataModelResponse _self;
  final $Res Function(GetFiltersOptionsDataModelResponse) _then;

/// Create a copy of GetFiltersOptionsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? condition = freezed,Object? values = freezed,Object? type = freezed,Object? keyboardType = freezed,Object? options = freezed,Object? group = freezed,Object? groupName = freezed,}) {
  return _then(GetFiltersOptionsDataModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as String?,values: freezed == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as List<dynamic>?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,keyboardType: freezed == keyboardType ? _self.keyboardType : keyboardType // ignore: cast_nullable_to_non_nullable
as String?,options: freezed == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetFiltersOptionsDataModelResponse].
extension GetFiltersOptionsDataModelResponsePatterns on GetFiltersOptionsDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetFiltersOptionsDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetFiltersOptionsDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetFiltersOptionsDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetFiltersOptionsDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetFiltersOptionsDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetFiltersOptionsDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? condition,  List<dynamic>? values,  String? type, @JsonKey(name: 'keyboard_type')  String? keyboardType,  List<Map<String, dynamic>>? options,  String? group, @JsonKey(name: 'group_name')  String? groupName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetFiltersOptionsDataModelResponse() when $default != null:
return $default(_that.id,_that.condition,_that.values,_that.type,_that.keyboardType,_that.options,_that.group,_that.groupName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? condition,  List<dynamic>? values,  String? type, @JsonKey(name: 'keyboard_type')  String? keyboardType,  List<Map<String, dynamic>>? options,  String? group, @JsonKey(name: 'group_name')  String? groupName)  $default,) {final _that = this;
switch (_that) {
case _GetFiltersOptionsDataModelResponse():
return $default(_that.id,_that.condition,_that.values,_that.type,_that.keyboardType,_that.options,_that.group,_that.groupName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? condition,  List<dynamic>? values,  String? type, @JsonKey(name: 'keyboard_type')  String? keyboardType,  List<Map<String, dynamic>>? options,  String? group, @JsonKey(name: 'group_name')  String? groupName)?  $default,) {final _that = this;
switch (_that) {
case _GetFiltersOptionsDataModelResponse() when $default != null:
return $default(_that.id,_that.condition,_that.values,_that.type,_that.keyboardType,_that.options,_that.group,_that.groupName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetFiltersOptionsDataModelResponse implements GetFiltersOptionsDataModelResponse {
  const _GetFiltersOptionsDataModelResponse({this.id, this.condition,  List<dynamic>? values, this.type, @JsonKey(name: 'keyboard_type') this.keyboardType,  List<Map<String, dynamic>>? options, this.group, @JsonKey(name: 'group_name') this.groupName}): _values = values,_options = options;
  factory _GetFiltersOptionsDataModelResponse.fromJson(Map<String, dynamic> json) => _$GetFiltersOptionsDataModelResponseFromJson(json);

@override final  int? id;
@override final  String? condition;
 final  List<dynamic>? _values;
@override List<dynamic>? get values {
  final value = _values;
  if (value == null) return null;
  if (_values is EqualUnmodifiableListView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? type;
@override@JsonKey(name: 'keyboard_type') final  String? keyboardType;
/// v4: each value with the text to show, `[{value, label}]`.
 final  List<Map<String, dynamic>>? _options;
/// v4: each value with the text to show, `[{value, label}]`.
@override List<Map<String, dynamic>>? get options {
  final value = _options;
  if (value == null) return null;
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// v4: the part of the panel this filter belongs to.
@override final  String? group;
@override@JsonKey(name: 'group_name') final  String? groupName;

/// Create a copy of GetFiltersOptionsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetFiltersOptionsDataModelResponseCopyWith<_GetFiltersOptionsDataModelResponse> get copyWith => __$GetFiltersOptionsDataModelResponseCopyWithImpl<_GetFiltersOptionsDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetFiltersOptionsDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetFiltersOptionsDataModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.condition, condition) || other.condition == condition)&&const DeepCollectionEquality().equals(other.values, _values)&&(identical(other.type, type) || other.type == type)&&(identical(other.keyboardType, keyboardType) || other.keyboardType == keyboardType)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.group, group) || other.group == group)&&(identical(other.groupName, groupName) || other.groupName == groupName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,condition,const DeepCollectionEquality().hash(_values),type,keyboardType,const DeepCollectionEquality().hash(_options),group,groupName);
}

@override
String toString() {
    return 'GetFiltersOptionsDataModelResponse(id: $id, condition: $condition, values: $values, type: $type, keyboardType: $keyboardType, options: $options, group: $group, groupName: $groupName)';
}


}

/// @nodoc
abstract mixin class _$GetFiltersOptionsDataModelResponseCopyWith<$Res> implements $GetFiltersOptionsDataModelResponseCopyWith<$Res> {
  factory _$GetFiltersOptionsDataModelResponseCopyWith(_GetFiltersOptionsDataModelResponse value, $Res Function(_GetFiltersOptionsDataModelResponse) _then) = __$GetFiltersOptionsDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? condition, List<dynamic>? values, String? type,@JsonKey(name: 'keyboard_type') String? keyboardType, List<Map<String, dynamic>>? options, String? group,@JsonKey(name: 'group_name') String? groupName
});




}
/// @nodoc
class __$GetFiltersOptionsDataModelResponseCopyWithImpl<$Res>
    implements _$GetFiltersOptionsDataModelResponseCopyWith<$Res> {
  __$GetFiltersOptionsDataModelResponseCopyWithImpl(this._self, this._then);

  final _GetFiltersOptionsDataModelResponse _self;
  final $Res Function(_GetFiltersOptionsDataModelResponse) _then;

/// Create a copy of GetFiltersOptionsDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? condition = freezed,Object? values = freezed,Object? type = freezed,Object? keyboardType = freezed,Object? options = freezed,Object? group = freezed,Object? groupName = freezed,}) {
  return _then(_GetFiltersOptionsDataModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as String?,values: freezed == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as List<dynamic>?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,keyboardType: freezed == keyboardType ? _self.keyboardType : keyboardType // ignore: cast_nullable_to_non_nullable
as String?,options: freezed == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,group: freezed == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as String?,groupName: freezed == groupName ? _self.groupName : groupName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
