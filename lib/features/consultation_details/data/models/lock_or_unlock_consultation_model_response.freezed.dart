// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'lock_or_unlock_consultation_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LockOrUnlockConsultationModelResponse {

 String? get message; LockOrUnlockConsultationModelResponseData? get data;
/// Create a copy of LockOrUnlockConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LockOrUnlockConsultationModelResponseCopyWith<LockOrUnlockConsultationModelResponse> get copyWith => _$LockOrUnlockConsultationModelResponseCopyWithImpl<LockOrUnlockConsultationModelResponse>(this as LockOrUnlockConsultationModelResponse, _$identity);

  /// Serializes this LockOrUnlockConsultationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LockOrUnlockConsultationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LockOrUnlockConsultationModelResponse&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LockOrUnlockConsultationModelResponse;
  return Object.hash(runtimeType,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as LockOrUnlockConsultationModelResponse;
  return 'LockOrUnlockConsultationModelResponse(message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $LockOrUnlockConsultationModelResponseCopyWith<$Res>  {
  factory $LockOrUnlockConsultationModelResponseCopyWith(LockOrUnlockConsultationModelResponse value, $Res Function(LockOrUnlockConsultationModelResponse) _then) = _$LockOrUnlockConsultationModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message, LockOrUnlockConsultationModelResponseData? data
});


$LockOrUnlockConsultationModelResponseDataCopyWith<$Res>? get data;

}
/// @nodoc
class _$LockOrUnlockConsultationModelResponseCopyWithImpl<$Res>
    implements $LockOrUnlockConsultationModelResponseCopyWith<$Res> {
  _$LockOrUnlockConsultationModelResponseCopyWithImpl(this._self, this._then);

  final LockOrUnlockConsultationModelResponse _self;
  final $Res Function(LockOrUnlockConsultationModelResponse) _then;

/// Create a copy of LockOrUnlockConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(LockOrUnlockConsultationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LockOrUnlockConsultationModelResponseData?,
  ));
}
/// Create a copy of LockOrUnlockConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LockOrUnlockConsultationModelResponseDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $LockOrUnlockConsultationModelResponseDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [LockOrUnlockConsultationModelResponse].
extension LockOrUnlockConsultationModelResponsePatterns on LockOrUnlockConsultationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LockOrUnlockConsultationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LockOrUnlockConsultationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LockOrUnlockConsultationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  LockOrUnlockConsultationModelResponseData? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  LockOrUnlockConsultationModelResponseData? data)  $default,) {final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponse():
return $default(_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  LockOrUnlockConsultationModelResponseData? data)?  $default,) {final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LockOrUnlockConsultationModelResponse implements LockOrUnlockConsultationModelResponse {
  const _LockOrUnlockConsultationModelResponse({this.message, this.data});
  factory _LockOrUnlockConsultationModelResponse.fromJson(Map<String, dynamic> json) => _$LockOrUnlockConsultationModelResponseFromJson(json);

@override final  String? message;
@override final  LockOrUnlockConsultationModelResponseData? data;

/// Create a copy of LockOrUnlockConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LockOrUnlockConsultationModelResponseCopyWith<_LockOrUnlockConsultationModelResponse> get copyWith => __$LockOrUnlockConsultationModelResponseCopyWithImpl<_LockOrUnlockConsultationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LockOrUnlockConsultationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LockOrUnlockConsultationModelResponse&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,data);
}

@override
String toString() {
    return 'LockOrUnlockConsultationModelResponse(message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$LockOrUnlockConsultationModelResponseCopyWith<$Res> implements $LockOrUnlockConsultationModelResponseCopyWith<$Res> {
  factory _$LockOrUnlockConsultationModelResponseCopyWith(_LockOrUnlockConsultationModelResponse value, $Res Function(_LockOrUnlockConsultationModelResponse) _then) = __$LockOrUnlockConsultationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message, LockOrUnlockConsultationModelResponseData? data
});


@override $LockOrUnlockConsultationModelResponseDataCopyWith<$Res>? get data;

}
/// @nodoc
class __$LockOrUnlockConsultationModelResponseCopyWithImpl<$Res>
    implements _$LockOrUnlockConsultationModelResponseCopyWith<$Res> {
  __$LockOrUnlockConsultationModelResponseCopyWithImpl(this._self, this._then);

  final _LockOrUnlockConsultationModelResponse _self;
  final $Res Function(_LockOrUnlockConsultationModelResponse) _then;

/// Create a copy of LockOrUnlockConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(_LockOrUnlockConsultationModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LockOrUnlockConsultationModelResponseData?,
  ));
}

/// Create a copy of LockOrUnlockConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LockOrUnlockConsultationModelResponseDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $LockOrUnlockConsultationModelResponseDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$LockOrUnlockConsultationModelResponseData {

@JsonKey(name: 'consultation_id') int? get consultationId;@JsonKey(name: 'is_open') bool? get isOpen;
/// Create a copy of LockOrUnlockConsultationModelResponseData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LockOrUnlockConsultationModelResponseDataCopyWith<LockOrUnlockConsultationModelResponseData> get copyWith => _$LockOrUnlockConsultationModelResponseDataCopyWithImpl<LockOrUnlockConsultationModelResponseData>(this as LockOrUnlockConsultationModelResponseData, _$identity);

  /// Serializes this LockOrUnlockConsultationModelResponseData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LockOrUnlockConsultationModelResponseData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LockOrUnlockConsultationModelResponseData&&(identical(other.consultationId, _this.consultationId) || other.consultationId == _this.consultationId)&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LockOrUnlockConsultationModelResponseData;
  return Object.hash(runtimeType,_this.consultationId,_this.isOpen);
}

@override
String toString() {
  final _this = this as LockOrUnlockConsultationModelResponseData;
  return 'LockOrUnlockConsultationModelResponseData(consultationId: ${_this.consultationId}, isOpen: ${_this.isOpen})';
}


}

/// @nodoc
abstract mixin class $LockOrUnlockConsultationModelResponseDataCopyWith<$Res>  {
  factory $LockOrUnlockConsultationModelResponseDataCopyWith(LockOrUnlockConsultationModelResponseData value, $Res Function(LockOrUnlockConsultationModelResponseData) _then) = _$LockOrUnlockConsultationModelResponseDataCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'consultation_id') int? consultationId,@JsonKey(name: 'is_open') bool? isOpen
});




}
/// @nodoc
class _$LockOrUnlockConsultationModelResponseDataCopyWithImpl<$Res>
    implements $LockOrUnlockConsultationModelResponseDataCopyWith<$Res> {
  _$LockOrUnlockConsultationModelResponseDataCopyWithImpl(this._self, this._then);

  final LockOrUnlockConsultationModelResponseData _self;
  final $Res Function(LockOrUnlockConsultationModelResponseData) _then;

/// Create a copy of LockOrUnlockConsultationModelResponseData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? consultationId = freezed,Object? isOpen = freezed,}) {
  return _then(LockOrUnlockConsultationModelResponseData(
consultationId: freezed == consultationId ? _self.consultationId : consultationId // ignore: cast_nullable_to_non_nullable
as int?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [LockOrUnlockConsultationModelResponseData].
extension LockOrUnlockConsultationModelResponseDataPatterns on LockOrUnlockConsultationModelResponseData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LockOrUnlockConsultationModelResponseData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponseData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LockOrUnlockConsultationModelResponseData value)  $default,){
final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponseData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LockOrUnlockConsultationModelResponseData value)?  $default,){
final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponseData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'consultation_id')  int? consultationId, @JsonKey(name: 'is_open')  bool? isOpen)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponseData() when $default != null:
return $default(_that.consultationId,_that.isOpen);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'consultation_id')  int? consultationId, @JsonKey(name: 'is_open')  bool? isOpen)  $default,) {final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponseData():
return $default(_that.consultationId,_that.isOpen);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'consultation_id')  int? consultationId, @JsonKey(name: 'is_open')  bool? isOpen)?  $default,) {final _that = this;
switch (_that) {
case _LockOrUnlockConsultationModelResponseData() when $default != null:
return $default(_that.consultationId,_that.isOpen);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LockOrUnlockConsultationModelResponseData implements LockOrUnlockConsultationModelResponseData {
  const _LockOrUnlockConsultationModelResponseData({@JsonKey(name: 'consultation_id') this.consultationId, @JsonKey(name: 'is_open') this.isOpen});
  factory _LockOrUnlockConsultationModelResponseData.fromJson(Map<String, dynamic> json) => _$LockOrUnlockConsultationModelResponseDataFromJson(json);

@override@JsonKey(name: 'consultation_id') final  int? consultationId;
@override@JsonKey(name: 'is_open') final  bool? isOpen;

/// Create a copy of LockOrUnlockConsultationModelResponseData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LockOrUnlockConsultationModelResponseDataCopyWith<_LockOrUnlockConsultationModelResponseData> get copyWith => __$LockOrUnlockConsultationModelResponseDataCopyWithImpl<_LockOrUnlockConsultationModelResponseData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LockOrUnlockConsultationModelResponseDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LockOrUnlockConsultationModelResponseData&&(identical(other.consultationId, consultationId) || other.consultationId == consultationId)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,consultationId,isOpen);
}

@override
String toString() {
    return 'LockOrUnlockConsultationModelResponseData(consultationId: $consultationId, isOpen: $isOpen)';
}


}

/// @nodoc
abstract mixin class _$LockOrUnlockConsultationModelResponseDataCopyWith<$Res> implements $LockOrUnlockConsultationModelResponseDataCopyWith<$Res> {
  factory _$LockOrUnlockConsultationModelResponseDataCopyWith(_LockOrUnlockConsultationModelResponseData value, $Res Function(_LockOrUnlockConsultationModelResponseData) _then) = __$LockOrUnlockConsultationModelResponseDataCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'consultation_id') int? consultationId,@JsonKey(name: 'is_open') bool? isOpen
});




}
/// @nodoc
class __$LockOrUnlockConsultationModelResponseDataCopyWithImpl<$Res>
    implements _$LockOrUnlockConsultationModelResponseDataCopyWith<$Res> {
  __$LockOrUnlockConsultationModelResponseDataCopyWithImpl(this._self, this._then);

  final _LockOrUnlockConsultationModelResponseData _self;
  final $Res Function(_LockOrUnlockConsultationModelResponseData) _then;

/// Create a copy of LockOrUnlockConsultationModelResponseData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? consultationId = freezed,Object? isOpen = freezed,}) {
  return _then(_LockOrUnlockConsultationModelResponseData(
consultationId: freezed == consultationId ? _self.consultationId : consultationId // ignore: cast_nullable_to_non_nullable
as int?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
