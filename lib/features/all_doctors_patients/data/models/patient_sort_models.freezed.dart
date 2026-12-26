// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'patient_sort_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SortOptionModelResponse {

 String? get key; String? get label;@JsonKey(name: 'default_direction') String? get defaultDirection;
/// Create a copy of SortOptionModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SortOptionModelResponseCopyWith<SortOptionModelResponse> get copyWith => _$SortOptionModelResponseCopyWithImpl<SortOptionModelResponse>(this as SortOptionModelResponse, _$identity);

  /// Serializes this SortOptionModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SortOptionModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SortOptionModelResponse&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.defaultDirection, _this.defaultDirection) || other.defaultDirection == _this.defaultDirection));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SortOptionModelResponse;
  return Object.hash(runtimeType,_this.key,_this.label,_this.defaultDirection);
}

@override
String toString() {
  final _this = this as SortOptionModelResponse;
  return 'SortOptionModelResponse(key: ${_this.key}, label: ${_this.label}, defaultDirection: ${_this.defaultDirection})';
}


}

/// @nodoc
abstract mixin class $SortOptionModelResponseCopyWith<$Res>  {
  factory $SortOptionModelResponseCopyWith(SortOptionModelResponse value, $Res Function(SortOptionModelResponse) _then) = _$SortOptionModelResponseCopyWithImpl;
@useResult
$Res call({
 String? key, String? label,@JsonKey(name: 'default_direction') String? defaultDirection
});




}
/// @nodoc
class _$SortOptionModelResponseCopyWithImpl<$Res>
    implements $SortOptionModelResponseCopyWith<$Res> {
  _$SortOptionModelResponseCopyWithImpl(this._self, this._then);

  final SortOptionModelResponse _self;
  final $Res Function(SortOptionModelResponse) _then;

/// Create a copy of SortOptionModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = freezed,Object? label = freezed,Object? defaultDirection = freezed,}) {
  return _then(SortOptionModelResponse(
key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,defaultDirection: freezed == defaultDirection ? _self.defaultDirection : defaultDirection // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SortOptionModelResponse].
extension SortOptionModelResponsePatterns on SortOptionModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SortOptionModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SortOptionModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SortOptionModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SortOptionModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SortOptionModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SortOptionModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? key,  String? label, @JsonKey(name: 'default_direction')  String? defaultDirection)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SortOptionModelResponse() when $default != null:
return $default(_that.key,_that.label,_that.defaultDirection);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? key,  String? label, @JsonKey(name: 'default_direction')  String? defaultDirection)  $default,) {final _that = this;
switch (_that) {
case _SortOptionModelResponse():
return $default(_that.key,_that.label,_that.defaultDirection);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? key,  String? label, @JsonKey(name: 'default_direction')  String? defaultDirection)?  $default,) {final _that = this;
switch (_that) {
case _SortOptionModelResponse() when $default != null:
return $default(_that.key,_that.label,_that.defaultDirection);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SortOptionModelResponse implements SortOptionModelResponse {
  const _SortOptionModelResponse({this.key, this.label, @JsonKey(name: 'default_direction') this.defaultDirection});
  factory _SortOptionModelResponse.fromJson(Map<String, dynamic> json) => _$SortOptionModelResponseFromJson(json);

@override final  String? key;
@override final  String? label;
@override@JsonKey(name: 'default_direction') final  String? defaultDirection;

/// Create a copy of SortOptionModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SortOptionModelResponseCopyWith<_SortOptionModelResponse> get copyWith => __$SortOptionModelResponseCopyWithImpl<_SortOptionModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SortOptionModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SortOptionModelResponse&&(identical(other.key, key) || other.key == key)&&(identical(other.label, label) || other.label == label)&&(identical(other.defaultDirection, defaultDirection) || other.defaultDirection == defaultDirection));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,label,defaultDirection);
}

@override
String toString() {
    return 'SortOptionModelResponse(key: $key, label: $label, defaultDirection: $defaultDirection)';
}


}

/// @nodoc
abstract mixin class _$SortOptionModelResponseCopyWith<$Res> implements $SortOptionModelResponseCopyWith<$Res> {
  factory _$SortOptionModelResponseCopyWith(_SortOptionModelResponse value, $Res Function(_SortOptionModelResponse) _then) = __$SortOptionModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? key, String? label,@JsonKey(name: 'default_direction') String? defaultDirection
});




}
/// @nodoc
class __$SortOptionModelResponseCopyWithImpl<$Res>
    implements _$SortOptionModelResponseCopyWith<$Res> {
  __$SortOptionModelResponseCopyWithImpl(this._self, this._then);

  final _SortOptionModelResponse _self;
  final $Res Function(_SortOptionModelResponse) _then;

/// Create a copy of SortOptionModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = freezed,Object? label = freezed,Object? defaultDirection = freezed,}) {
  return _then(_SortOptionModelResponse(
key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,defaultDirection: freezed == defaultDirection ? _self.defaultDirection : defaultDirection // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$AppliedSortModelResponse {

 String? get key; String? get direction;
/// Create a copy of AppliedSortModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppliedSortModelResponseCopyWith<AppliedSortModelResponse> get copyWith => _$AppliedSortModelResponseCopyWithImpl<AppliedSortModelResponse>(this as AppliedSortModelResponse, _$identity);

  /// Serializes this AppliedSortModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppliedSortModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppliedSortModelResponse&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.direction, _this.direction) || other.direction == _this.direction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppliedSortModelResponse;
  return Object.hash(runtimeType,_this.key,_this.direction);
}

@override
String toString() {
  final _this = this as AppliedSortModelResponse;
  return 'AppliedSortModelResponse(key: ${_this.key}, direction: ${_this.direction})';
}


}

/// @nodoc
abstract mixin class $AppliedSortModelResponseCopyWith<$Res>  {
  factory $AppliedSortModelResponseCopyWith(AppliedSortModelResponse value, $Res Function(AppliedSortModelResponse) _then) = _$AppliedSortModelResponseCopyWithImpl;
@useResult
$Res call({
 String? key, String? direction
});




}
/// @nodoc
class _$AppliedSortModelResponseCopyWithImpl<$Res>
    implements $AppliedSortModelResponseCopyWith<$Res> {
  _$AppliedSortModelResponseCopyWithImpl(this._self, this._then);

  final AppliedSortModelResponse _self;
  final $Res Function(AppliedSortModelResponse) _then;

/// Create a copy of AppliedSortModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = freezed,Object? direction = freezed,}) {
  return _then(AppliedSortModelResponse(
key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppliedSortModelResponse].
extension AppliedSortModelResponsePatterns on AppliedSortModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppliedSortModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppliedSortModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppliedSortModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AppliedSortModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppliedSortModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AppliedSortModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? key,  String? direction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppliedSortModelResponse() when $default != null:
return $default(_that.key,_that.direction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? key,  String? direction)  $default,) {final _that = this;
switch (_that) {
case _AppliedSortModelResponse():
return $default(_that.key,_that.direction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? key,  String? direction)?  $default,) {final _that = this;
switch (_that) {
case _AppliedSortModelResponse() when $default != null:
return $default(_that.key,_that.direction);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppliedSortModelResponse implements AppliedSortModelResponse {
  const _AppliedSortModelResponse({this.key, this.direction});
  factory _AppliedSortModelResponse.fromJson(Map<String, dynamic> json) => _$AppliedSortModelResponseFromJson(json);

@override final  String? key;
@override final  String? direction;

/// Create a copy of AppliedSortModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppliedSortModelResponseCopyWith<_AppliedSortModelResponse> get copyWith => __$AppliedSortModelResponseCopyWithImpl<_AppliedSortModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppliedSortModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppliedSortModelResponse&&(identical(other.key, key) || other.key == key)&&(identical(other.direction, direction) || other.direction == direction));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,direction);
}

@override
String toString() {
    return 'AppliedSortModelResponse(key: $key, direction: $direction)';
}


}

/// @nodoc
abstract mixin class _$AppliedSortModelResponseCopyWith<$Res> implements $AppliedSortModelResponseCopyWith<$Res> {
  factory _$AppliedSortModelResponseCopyWith(_AppliedSortModelResponse value, $Res Function(_AppliedSortModelResponse) _then) = __$AppliedSortModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? key, String? direction
});




}
/// @nodoc
class __$AppliedSortModelResponseCopyWithImpl<$Res>
    implements _$AppliedSortModelResponseCopyWith<$Res> {
  __$AppliedSortModelResponseCopyWithImpl(this._self, this._then);

  final _AppliedSortModelResponse _self;
  final $Res Function(_AppliedSortModelResponse) _then;

/// Create a copy of AppliedSortModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = freezed,Object? direction = freezed,}) {
  return _then(_AppliedSortModelResponse(
key: freezed == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String?,direction: freezed == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
