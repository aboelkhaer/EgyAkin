// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_option_in_poll_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AddOptionInPollModelResponse {

 AddOptionInPollDataModelResponse? get data; String? get message;
/// Create a copy of AddOptionInPollModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddOptionInPollModelResponseCopyWith<AddOptionInPollModelResponse> get copyWith => _$AddOptionInPollModelResponseCopyWithImpl<AddOptionInPollModelResponse>(this as AddOptionInPollModelResponse, _$identity);

  /// Serializes this AddOptionInPollModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddOptionInPollModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddOptionInPollModelResponse&&(identical(other.data, _this.data) || other.data == _this.data)&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddOptionInPollModelResponse;
  return Object.hash(runtimeType,_this.data,_this.message);
}

@override
String toString() {
  final _this = this as AddOptionInPollModelResponse;
  return 'AddOptionInPollModelResponse(data: ${_this.data}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AddOptionInPollModelResponseCopyWith<$Res>  {
  factory $AddOptionInPollModelResponseCopyWith(AddOptionInPollModelResponse value, $Res Function(AddOptionInPollModelResponse) _then) = _$AddOptionInPollModelResponseCopyWithImpl;
@useResult
$Res call({
 AddOptionInPollDataModelResponse? data, String? message
});


$AddOptionInPollDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$AddOptionInPollModelResponseCopyWithImpl<$Res>
    implements $AddOptionInPollModelResponseCopyWith<$Res> {
  _$AddOptionInPollModelResponseCopyWithImpl(this._self, this._then);

  final AddOptionInPollModelResponse _self;
  final $Res Function(AddOptionInPollModelResponse) _then;

/// Create a copy of AddOptionInPollModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,Object? message = freezed,}) {
  return _then(AddOptionInPollModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AddOptionInPollDataModelResponse?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of AddOptionInPollModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AddOptionInPollDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $AddOptionInPollDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [AddOptionInPollModelResponse].
extension AddOptionInPollModelResponsePatterns on AddOptionInPollModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddOptionInPollModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddOptionInPollModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddOptionInPollModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AddOptionInPollModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddOptionInPollModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AddOptionInPollModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AddOptionInPollDataModelResponse? data,  String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddOptionInPollModelResponse() when $default != null:
return $default(_that.data,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AddOptionInPollDataModelResponse? data,  String? message)  $default,) {final _that = this;
switch (_that) {
case _AddOptionInPollModelResponse():
return $default(_that.data,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AddOptionInPollDataModelResponse? data,  String? message)?  $default,) {final _that = this;
switch (_that) {
case _AddOptionInPollModelResponse() when $default != null:
return $default(_that.data,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddOptionInPollModelResponse implements AddOptionInPollModelResponse {
  const _AddOptionInPollModelResponse({this.data, this.message});
  factory _AddOptionInPollModelResponse.fromJson(Map<String, dynamic> json) => _$AddOptionInPollModelResponseFromJson(json);

@override final  AddOptionInPollDataModelResponse? data;
@override final  String? message;

/// Create a copy of AddOptionInPollModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddOptionInPollModelResponseCopyWith<_AddOptionInPollModelResponse> get copyWith => __$AddOptionInPollModelResponseCopyWithImpl<_AddOptionInPollModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddOptionInPollModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddOptionInPollModelResponse&&(identical(other.data, data) || other.data == data)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,data,message);
}

@override
String toString() {
    return 'AddOptionInPollModelResponse(data: $data, message: $message)';
}


}

/// @nodoc
abstract mixin class _$AddOptionInPollModelResponseCopyWith<$Res> implements $AddOptionInPollModelResponseCopyWith<$Res> {
  factory _$AddOptionInPollModelResponseCopyWith(_AddOptionInPollModelResponse value, $Res Function(_AddOptionInPollModelResponse) _then) = __$AddOptionInPollModelResponseCopyWithImpl;
@override @useResult
$Res call({
 AddOptionInPollDataModelResponse? data, String? message
});


@override $AddOptionInPollDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$AddOptionInPollModelResponseCopyWithImpl<$Res>
    implements _$AddOptionInPollModelResponseCopyWith<$Res> {
  __$AddOptionInPollModelResponseCopyWithImpl(this._self, this._then);

  final _AddOptionInPollModelResponse _self;
  final $Res Function(_AddOptionInPollModelResponse) _then;

/// Create a copy of AddOptionInPollModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,Object? message = freezed,}) {
  return _then(_AddOptionInPollModelResponse(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AddOptionInPollDataModelResponse?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of AddOptionInPollModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AddOptionInPollDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $AddOptionInPollDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$AddOptionInPollDataModelResponse {

 int? get id;@JsonKey(name: 'poll_id') int? get pollId;@JsonKey(name: 'option_text') String? get option;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of AddOptionInPollDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AddOptionInPollDataModelResponseCopyWith<AddOptionInPollDataModelResponse> get copyWith => _$AddOptionInPollDataModelResponseCopyWithImpl<AddOptionInPollDataModelResponse>(this as AddOptionInPollDataModelResponse, _$identity);

  /// Serializes this AddOptionInPollDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AddOptionInPollDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AddOptionInPollDataModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.pollId, _this.pollId) || other.pollId == _this.pollId)&&(identical(other.option, _this.option) || other.option == _this.option)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AddOptionInPollDataModelResponse;
  return Object.hash(runtimeType,_this.id,_this.pollId,_this.option,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as AddOptionInPollDataModelResponse;
  return 'AddOptionInPollDataModelResponse(id: ${_this.id}, pollId: ${_this.pollId}, option: ${_this.option}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $AddOptionInPollDataModelResponseCopyWith<$Res>  {
  factory $AddOptionInPollDataModelResponseCopyWith(AddOptionInPollDataModelResponse value, $Res Function(AddOptionInPollDataModelResponse) _then) = _$AddOptionInPollDataModelResponseCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'poll_id') int? pollId,@JsonKey(name: 'option_text') String? option,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class _$AddOptionInPollDataModelResponseCopyWithImpl<$Res>
    implements $AddOptionInPollDataModelResponseCopyWith<$Res> {
  _$AddOptionInPollDataModelResponseCopyWithImpl(this._self, this._then);

  final AddOptionInPollDataModelResponse _self;
  final $Res Function(AddOptionInPollDataModelResponse) _then;

/// Create a copy of AddOptionInPollDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? pollId = freezed,Object? option = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(AddOptionInPollDataModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,pollId: freezed == pollId ? _self.pollId : pollId // ignore: cast_nullable_to_non_nullable
as int?,option: freezed == option ? _self.option : option // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AddOptionInPollDataModelResponse].
extension AddOptionInPollDataModelResponsePatterns on AddOptionInPollDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AddOptionInPollDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AddOptionInPollDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AddOptionInPollDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _AddOptionInPollDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AddOptionInPollDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _AddOptionInPollDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'poll_id')  int? pollId, @JsonKey(name: 'option_text')  String? option, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AddOptionInPollDataModelResponse() when $default != null:
return $default(_that.id,_that.pollId,_that.option,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'poll_id')  int? pollId, @JsonKey(name: 'option_text')  String? option, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _AddOptionInPollDataModelResponse():
return $default(_that.id,_that.pollId,_that.option,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'poll_id')  int? pollId, @JsonKey(name: 'option_text')  String? option, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _AddOptionInPollDataModelResponse() when $default != null:
return $default(_that.id,_that.pollId,_that.option,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AddOptionInPollDataModelResponse implements AddOptionInPollDataModelResponse {
  const _AddOptionInPollDataModelResponse({this.id, @JsonKey(name: 'poll_id') this.pollId, @JsonKey(name: 'option_text') this.option, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _AddOptionInPollDataModelResponse.fromJson(Map<String, dynamic> json) => _$AddOptionInPollDataModelResponseFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'poll_id') final  int? pollId;
@override@JsonKey(name: 'option_text') final  String? option;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of AddOptionInPollDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AddOptionInPollDataModelResponseCopyWith<_AddOptionInPollDataModelResponse> get copyWith => __$AddOptionInPollDataModelResponseCopyWithImpl<_AddOptionInPollDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AddOptionInPollDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AddOptionInPollDataModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.pollId, pollId) || other.pollId == pollId)&&(identical(other.option, option) || other.option == option)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,pollId,option,createdAt,updatedAt);
}

@override
String toString() {
    return 'AddOptionInPollDataModelResponse(id: $id, pollId: $pollId, option: $option, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$AddOptionInPollDataModelResponseCopyWith<$Res> implements $AddOptionInPollDataModelResponseCopyWith<$Res> {
  factory _$AddOptionInPollDataModelResponseCopyWith(_AddOptionInPollDataModelResponse value, $Res Function(_AddOptionInPollDataModelResponse) _then) = __$AddOptionInPollDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'poll_id') int? pollId,@JsonKey(name: 'option_text') String? option,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class __$AddOptionInPollDataModelResponseCopyWithImpl<$Res>
    implements _$AddOptionInPollDataModelResponseCopyWith<$Res> {
  __$AddOptionInPollDataModelResponseCopyWithImpl(this._self, this._then);

  final _AddOptionInPollDataModelResponse _self;
  final $Res Function(_AddOptionInPollDataModelResponse) _then;

/// Create a copy of AddOptionInPollDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? pollId = freezed,Object? option = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_AddOptionInPollDataModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,pollId: freezed == pollId ? _self.pollId : pollId // ignore: cast_nullable_to_non_nullable
as int?,option: freezed == option ? _self.option : option // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
