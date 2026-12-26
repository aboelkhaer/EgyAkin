// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_patient_section_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPatientSectionDetailsModelResponse {

 bool? get value;@JsonKey(name: 'ai_mode') String? get aiMode;@JsonKey(name: 'ai_hint') String? get aiHint;@JsonKey(name: 'ai_voice_time') int? get aiVoiceTime; List<QuestionModel>? get data;
/// Create a copy of GetPatientSectionDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPatientSectionDetailsModelResponseCopyWith<GetPatientSectionDetailsModelResponse> get copyWith => _$GetPatientSectionDetailsModelResponseCopyWithImpl<GetPatientSectionDetailsModelResponse>(this as GetPatientSectionDetailsModelResponse, _$identity);

  /// Serializes this GetPatientSectionDetailsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPatientSectionDetailsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPatientSectionDetailsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.aiMode, _this.aiMode) || other.aiMode == _this.aiMode)&&(identical(other.aiHint, _this.aiHint) || other.aiHint == _this.aiHint)&&(identical(other.aiVoiceTime, _this.aiVoiceTime) || other.aiVoiceTime == _this.aiVoiceTime)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPatientSectionDetailsModelResponse;
  return Object.hash(runtimeType,_this.value,_this.aiMode,_this.aiHint,_this.aiVoiceTime,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as GetPatientSectionDetailsModelResponse;
  return 'GetPatientSectionDetailsModelResponse(value: ${_this.value}, aiMode: ${_this.aiMode}, aiHint: ${_this.aiHint}, aiVoiceTime: ${_this.aiVoiceTime}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetPatientSectionDetailsModelResponseCopyWith<$Res>  {
  factory $GetPatientSectionDetailsModelResponseCopyWith(GetPatientSectionDetailsModelResponse value, $Res Function(GetPatientSectionDetailsModelResponse) _then) = _$GetPatientSectionDetailsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value,@JsonKey(name: 'ai_mode') String? aiMode,@JsonKey(name: 'ai_hint') String? aiHint,@JsonKey(name: 'ai_voice_time') int? aiVoiceTime, List<QuestionModel>? data
});




}
/// @nodoc
class _$GetPatientSectionDetailsModelResponseCopyWithImpl<$Res>
    implements $GetPatientSectionDetailsModelResponseCopyWith<$Res> {
  _$GetPatientSectionDetailsModelResponseCopyWithImpl(this._self, this._then);

  final GetPatientSectionDetailsModelResponse _self;
  final $Res Function(GetPatientSectionDetailsModelResponse) _then;

/// Create a copy of GetPatientSectionDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? aiMode = freezed,Object? aiHint = freezed,Object? aiVoiceTime = freezed,Object? data = freezed,}) {
  return _then(GetPatientSectionDetailsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,aiMode: freezed == aiMode ? _self.aiMode : aiMode // ignore: cast_nullable_to_non_nullable
as String?,aiHint: freezed == aiHint ? _self.aiHint : aiHint // ignore: cast_nullable_to_non_nullable
as String?,aiVoiceTime: freezed == aiVoiceTime ? _self.aiVoiceTime : aiVoiceTime // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetPatientSectionDetailsModelResponse].
extension GetPatientSectionDetailsModelResponsePatterns on GetPatientSectionDetailsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPatientSectionDetailsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPatientSectionDetailsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPatientSectionDetailsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPatientSectionDetailsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPatientSectionDetailsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPatientSectionDetailsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'ai_mode')  String? aiMode, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime,  List<QuestionModel>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPatientSectionDetailsModelResponse() when $default != null:
return $default(_that.value,_that.aiMode,_that.aiHint,_that.aiVoiceTime,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'ai_mode')  String? aiMode, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime,  List<QuestionModel>? data)  $default,) {final _that = this;
switch (_that) {
case _GetPatientSectionDetailsModelResponse():
return $default(_that.value,_that.aiMode,_that.aiHint,_that.aiVoiceTime,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value, @JsonKey(name: 'ai_mode')  String? aiMode, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime,  List<QuestionModel>? data)?  $default,) {final _that = this;
switch (_that) {
case _GetPatientSectionDetailsModelResponse() when $default != null:
return $default(_that.value,_that.aiMode,_that.aiHint,_that.aiVoiceTime,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPatientSectionDetailsModelResponse implements GetPatientSectionDetailsModelResponse {
  const _GetPatientSectionDetailsModelResponse({this.value, @JsonKey(name: 'ai_mode') this.aiMode, @JsonKey(name: 'ai_hint') this.aiHint, @JsonKey(name: 'ai_voice_time') this.aiVoiceTime,  List<QuestionModel>? data}): _data = data;
  factory _GetPatientSectionDetailsModelResponse.fromJson(Map<String, dynamic> json) => _$GetPatientSectionDetailsModelResponseFromJson(json);

@override final  bool? value;
@override@JsonKey(name: 'ai_mode') final  String? aiMode;
@override@JsonKey(name: 'ai_hint') final  String? aiHint;
@override@JsonKey(name: 'ai_voice_time') final  int? aiVoiceTime;
 final  List<QuestionModel>? _data;
@override List<QuestionModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetPatientSectionDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPatientSectionDetailsModelResponseCopyWith<_GetPatientSectionDetailsModelResponse> get copyWith => __$GetPatientSectionDetailsModelResponseCopyWithImpl<_GetPatientSectionDetailsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPatientSectionDetailsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPatientSectionDetailsModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.aiMode, aiMode) || other.aiMode == aiMode)&&(identical(other.aiHint, aiHint) || other.aiHint == aiHint)&&(identical(other.aiVoiceTime, aiVoiceTime) || other.aiVoiceTime == aiVoiceTime)&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,aiMode,aiHint,aiVoiceTime,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'GetPatientSectionDetailsModelResponse(value: $value, aiMode: $aiMode, aiHint: $aiHint, aiVoiceTime: $aiVoiceTime, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetPatientSectionDetailsModelResponseCopyWith<$Res> implements $GetPatientSectionDetailsModelResponseCopyWith<$Res> {
  factory _$GetPatientSectionDetailsModelResponseCopyWith(_GetPatientSectionDetailsModelResponse value, $Res Function(_GetPatientSectionDetailsModelResponse) _then) = __$GetPatientSectionDetailsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value,@JsonKey(name: 'ai_mode') String? aiMode,@JsonKey(name: 'ai_hint') String? aiHint,@JsonKey(name: 'ai_voice_time') int? aiVoiceTime, List<QuestionModel>? data
});




}
/// @nodoc
class __$GetPatientSectionDetailsModelResponseCopyWithImpl<$Res>
    implements _$GetPatientSectionDetailsModelResponseCopyWith<$Res> {
  __$GetPatientSectionDetailsModelResponseCopyWithImpl(this._self, this._then);

  final _GetPatientSectionDetailsModelResponse _self;
  final $Res Function(_GetPatientSectionDetailsModelResponse) _then;

/// Create a copy of GetPatientSectionDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? aiMode = freezed,Object? aiHint = freezed,Object? aiVoiceTime = freezed,Object? data = freezed,}) {
  return _then(_GetPatientSectionDetailsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,aiMode: freezed == aiMode ? _self.aiMode : aiMode // ignore: cast_nullable_to_non_nullable
as String?,aiHint: freezed == aiHint ? _self.aiHint : aiHint // ignore: cast_nullable_to_non_nullable
as String?,aiVoiceTime: freezed == aiVoiceTime ? _self.aiVoiceTime : aiVoiceTime // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,
  ));
}


}

// dart format on
