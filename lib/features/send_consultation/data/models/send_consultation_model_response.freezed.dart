// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_consultation_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SendConsultationModelResponse {

 String? get message; int? get id;@JsonKey(name: 'consultation_id') int? get consultationId; Map<String, dynamic>? get data;
/// Create a copy of SendConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SendConsultationModelResponseCopyWith<SendConsultationModelResponse> get copyWith => _$SendConsultationModelResponseCopyWithImpl<SendConsultationModelResponse>(this as SendConsultationModelResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SendConsultationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SendConsultationModelResponse&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.consultationId, _this.consultationId) || other.consultationId == _this.consultationId)&&const DeepCollectionEquality().equals(other.data, _this.data));
}


@override
int get hashCode {
  final _this = this as SendConsultationModelResponse;
  return Object.hash(runtimeType,_this.message,_this.id,_this.consultationId,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as SendConsultationModelResponse;
  return 'SendConsultationModelResponse(message: ${_this.message}, id: ${_this.id}, consultationId: ${_this.consultationId}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $SendConsultationModelResponseCopyWith<$Res>  {
  factory $SendConsultationModelResponseCopyWith(SendConsultationModelResponse value, $Res Function(SendConsultationModelResponse) _then) = _$SendConsultationModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message, int? id,@JsonKey(name: 'consultation_id') int? consultationId, Map<String, dynamic>? data
});




}
/// @nodoc
class _$SendConsultationModelResponseCopyWithImpl<$Res>
    implements $SendConsultationModelResponseCopyWith<$Res> {
  _$SendConsultationModelResponseCopyWithImpl(this._self, this._then);

  final SendConsultationModelResponse _self;
  final $Res Function(SendConsultationModelResponse) _then;

/// Create a copy of SendConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? id = freezed,Object? consultationId = freezed,Object? data = freezed,}) {
  return _then(SendConsultationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,consultationId: freezed == consultationId ? _self.consultationId : consultationId // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [SendConsultationModelResponse].
extension SendConsultationModelResponsePatterns on SendConsultationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SendConsultationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SendConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SendConsultationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _SendConsultationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SendConsultationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _SendConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  int? id, @JsonKey(name: 'consultation_id')  int? consultationId,  Map<String, dynamic>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SendConsultationModelResponse() when $default != null:
return $default(_that.message,_that.id,_that.consultationId,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  int? id, @JsonKey(name: 'consultation_id')  int? consultationId,  Map<String, dynamic>? data)  $default,) {final _that = this;
switch (_that) {
case _SendConsultationModelResponse():
return $default(_that.message,_that.id,_that.consultationId,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  int? id, @JsonKey(name: 'consultation_id')  int? consultationId,  Map<String, dynamic>? data)?  $default,) {final _that = this;
switch (_that) {
case _SendConsultationModelResponse() when $default != null:
return $default(_that.message,_that.id,_that.consultationId,_that.data);case _:
  return null;

}
}

}

/// @nodoc


class _SendConsultationModelResponse extends SendConsultationModelResponse {
  const _SendConsultationModelResponse({this.message, this.id, @JsonKey(name: 'consultation_id') this.consultationId,  Map<String, dynamic>? data}): _data = data,super._();
  

@override final  String? message;
@override final  int? id;
@override@JsonKey(name: 'consultation_id') final  int? consultationId;
 final  Map<String, dynamic>? _data;
@override Map<String, dynamic>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableMapView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of SendConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SendConsultationModelResponseCopyWith<_SendConsultationModelResponse> get copyWith => __$SendConsultationModelResponseCopyWithImpl<_SendConsultationModelResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SendConsultationModelResponse&&(identical(other.message, message) || other.message == message)&&(identical(other.id, id) || other.id == id)&&(identical(other.consultationId, consultationId) || other.consultationId == consultationId)&&const DeepCollectionEquality().equals(other.data, _data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,message,id,consultationId,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'SendConsultationModelResponse(message: $message, id: $id, consultationId: $consultationId, data: $data)';
}


}

/// @nodoc
abstract mixin class _$SendConsultationModelResponseCopyWith<$Res> implements $SendConsultationModelResponseCopyWith<$Res> {
  factory _$SendConsultationModelResponseCopyWith(_SendConsultationModelResponse value, $Res Function(_SendConsultationModelResponse) _then) = __$SendConsultationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message, int? id,@JsonKey(name: 'consultation_id') int? consultationId, Map<String, dynamic>? data
});




}
/// @nodoc
class __$SendConsultationModelResponseCopyWithImpl<$Res>
    implements _$SendConsultationModelResponseCopyWith<$Res> {
  __$SendConsultationModelResponseCopyWithImpl(this._self, this._then);

  final _SendConsultationModelResponse _self;
  final $Res Function(_SendConsultationModelResponse) _then;

/// Create a copy of SendConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? id = freezed,Object? consultationId = freezed,Object? data = freezed,}) {
  return _then(_SendConsultationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,consultationId: freezed == consultationId ? _self.consultationId : consultationId // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
