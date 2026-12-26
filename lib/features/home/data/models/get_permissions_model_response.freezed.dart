// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_permissions_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPermissionsModelResponse {

 bool? get value; String? get message; List<String>? get permissions;
/// Create a copy of GetPermissionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPermissionsModelResponseCopyWith<GetPermissionsModelResponse> get copyWith => _$GetPermissionsModelResponseCopyWithImpl<GetPermissionsModelResponse>(this as GetPermissionsModelResponse, _$identity);

  /// Serializes this GetPermissionsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPermissionsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPermissionsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.permissions, _this.permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPermissionsModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,const DeepCollectionEquality().hash(_this.permissions));
}

@override
String toString() {
  final _this = this as GetPermissionsModelResponse;
  return 'GetPermissionsModelResponse(value: ${_this.value}, message: ${_this.message}, permissions: ${_this.permissions})';
}


}

/// @nodoc
abstract mixin class $GetPermissionsModelResponseCopyWith<$Res>  {
  factory $GetPermissionsModelResponseCopyWith(GetPermissionsModelResponse value, $Res Function(GetPermissionsModelResponse) _then) = _$GetPermissionsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, List<String>? permissions
});




}
/// @nodoc
class _$GetPermissionsModelResponseCopyWithImpl<$Res>
    implements $GetPermissionsModelResponseCopyWith<$Res> {
  _$GetPermissionsModelResponseCopyWithImpl(this._self, this._then);

  final GetPermissionsModelResponse _self;
  final $Res Function(GetPermissionsModelResponse) _then;

/// Create a copy of GetPermissionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? permissions = freezed,}) {
  return _then(GetPermissionsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetPermissionsModelResponse].
extension GetPermissionsModelResponsePatterns on GetPermissionsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPermissionsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPermissionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPermissionsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPermissionsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPermissionsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPermissionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  List<String>? permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPermissionsModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.permissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  List<String>? permissions)  $default,) {final _that = this;
switch (_that) {
case _GetPermissionsModelResponse():
return $default(_that.value,_that.message,_that.permissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  List<String>? permissions)?  $default,) {final _that = this;
switch (_that) {
case _GetPermissionsModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.permissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPermissionsModelResponse implements GetPermissionsModelResponse {
  const _GetPermissionsModelResponse({this.value, this.message,  List<String>? permissions}): _permissions = permissions;
  factory _GetPermissionsModelResponse.fromJson(Map<String, dynamic> json) => _$GetPermissionsModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
 final  List<String>? _permissions;
@override List<String>? get permissions {
  final value = _permissions;
  if (value == null) return null;
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetPermissionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPermissionsModelResponseCopyWith<_GetPermissionsModelResponse> get copyWith => __$GetPermissionsModelResponseCopyWithImpl<_GetPermissionsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPermissionsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPermissionsModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.permissions, _permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,const DeepCollectionEquality().hash(_permissions));
}

@override
String toString() {
    return 'GetPermissionsModelResponse(value: $value, message: $message, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$GetPermissionsModelResponseCopyWith<$Res> implements $GetPermissionsModelResponseCopyWith<$Res> {
  factory _$GetPermissionsModelResponseCopyWith(_GetPermissionsModelResponse value, $Res Function(_GetPermissionsModelResponse) _then) = __$GetPermissionsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, List<String>? permissions
});




}
/// @nodoc
class __$GetPermissionsModelResponseCopyWithImpl<$Res>
    implements _$GetPermissionsModelResponseCopyWith<$Res> {
  __$GetPermissionsModelResponseCopyWithImpl(this._self, this._then);

  final _GetPermissionsModelResponse _self;
  final $Res Function(_GetPermissionsModelResponse) _then;

/// Create a copy of GetPermissionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? permissions = freezed,}) {
  return _then(_GetPermissionsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}

// dart format on
