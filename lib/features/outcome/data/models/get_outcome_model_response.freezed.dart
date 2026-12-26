// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_outcome_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetOutcomeModelResponse {

 bool? get value; List<QuestionModel>? get data;@JsonKey(name: 'ai_mode') String? get aiMode;@JsonKey(name: 'ai_hint') String? get aiHint;@JsonKey(name: 'ai_voice_time') int? get aiVoiceTime;@JsonKey(name: 'Submitter') OutcomeSubmitterModel? get submitter;
/// Create a copy of GetOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetOutcomeModelResponseCopyWith<GetOutcomeModelResponse> get copyWith => _$GetOutcomeModelResponseCopyWithImpl<GetOutcomeModelResponse>(this as GetOutcomeModelResponse, _$identity);

  /// Serializes this GetOutcomeModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetOutcomeModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetOutcomeModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.aiMode, _this.aiMode) || other.aiMode == _this.aiMode)&&(identical(other.aiHint, _this.aiHint) || other.aiHint == _this.aiHint)&&(identical(other.aiVoiceTime, _this.aiVoiceTime) || other.aiVoiceTime == _this.aiVoiceTime)&&(identical(other.submitter, _this.submitter) || other.submitter == _this.submitter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetOutcomeModelResponse;
  return Object.hash(runtimeType,_this.value,const DeepCollectionEquality().hash(_this.data),_this.aiMode,_this.aiHint,_this.aiVoiceTime,_this.submitter);
}

@override
String toString() {
  final _this = this as GetOutcomeModelResponse;
  return 'GetOutcomeModelResponse(value: ${_this.value}, data: ${_this.data}, aiMode: ${_this.aiMode}, aiHint: ${_this.aiHint}, aiVoiceTime: ${_this.aiVoiceTime}, submitter: ${_this.submitter})';
}


}

/// @nodoc
abstract mixin class $GetOutcomeModelResponseCopyWith<$Res>  {
  factory $GetOutcomeModelResponseCopyWith(GetOutcomeModelResponse value, $Res Function(GetOutcomeModelResponse) _then) = _$GetOutcomeModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, List<QuestionModel>? data,@JsonKey(name: 'ai_mode') String? aiMode,@JsonKey(name: 'ai_hint') String? aiHint,@JsonKey(name: 'ai_voice_time') int? aiVoiceTime,@JsonKey(name: 'Submitter') OutcomeSubmitterModel? submitter
});


$OutcomeSubmitterModelCopyWith<$Res>? get submitter;

}
/// @nodoc
class _$GetOutcomeModelResponseCopyWithImpl<$Res>
    implements $GetOutcomeModelResponseCopyWith<$Res> {
  _$GetOutcomeModelResponseCopyWithImpl(this._self, this._then);

  final GetOutcomeModelResponse _self;
  final $Res Function(GetOutcomeModelResponse) _then;

/// Create a copy of GetOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,Object? aiMode = freezed,Object? aiHint = freezed,Object? aiVoiceTime = freezed,Object? submitter = freezed,}) {
  return _then(GetOutcomeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,aiMode: freezed == aiMode ? _self.aiMode : aiMode // ignore: cast_nullable_to_non_nullable
as String?,aiHint: freezed == aiHint ? _self.aiHint : aiHint // ignore: cast_nullable_to_non_nullable
as String?,aiVoiceTime: freezed == aiVoiceTime ? _self.aiVoiceTime : aiVoiceTime // ignore: cast_nullable_to_non_nullable
as int?,submitter: freezed == submitter ? _self.submitter : submitter // ignore: cast_nullable_to_non_nullable
as OutcomeSubmitterModel?,
  ));
}
/// Create a copy of GetOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutcomeSubmitterModelCopyWith<$Res>? get submitter {
    if (_self.submitter == null) {
    return null;
  }

  return $OutcomeSubmitterModelCopyWith<$Res>(_self.submitter!, (value) {
    return _then(_self.copyWith(submitter: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetOutcomeModelResponse].
extension GetOutcomeModelResponsePatterns on GetOutcomeModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetOutcomeModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetOutcomeModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetOutcomeModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetOutcomeModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetOutcomeModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetOutcomeModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  List<QuestionModel>? data, @JsonKey(name: 'ai_mode')  String? aiMode, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime, @JsonKey(name: 'Submitter')  OutcomeSubmitterModel? submitter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetOutcomeModelResponse() when $default != null:
return $default(_that.value,_that.data,_that.aiMode,_that.aiHint,_that.aiVoiceTime,_that.submitter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  List<QuestionModel>? data, @JsonKey(name: 'ai_mode')  String? aiMode, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime, @JsonKey(name: 'Submitter')  OutcomeSubmitterModel? submitter)  $default,) {final _that = this;
switch (_that) {
case _GetOutcomeModelResponse():
return $default(_that.value,_that.data,_that.aiMode,_that.aiHint,_that.aiVoiceTime,_that.submitter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  List<QuestionModel>? data, @JsonKey(name: 'ai_mode')  String? aiMode, @JsonKey(name: 'ai_hint')  String? aiHint, @JsonKey(name: 'ai_voice_time')  int? aiVoiceTime, @JsonKey(name: 'Submitter')  OutcomeSubmitterModel? submitter)?  $default,) {final _that = this;
switch (_that) {
case _GetOutcomeModelResponse() when $default != null:
return $default(_that.value,_that.data,_that.aiMode,_that.aiHint,_that.aiVoiceTime,_that.submitter);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetOutcomeModelResponse implements GetOutcomeModelResponse {
  const _GetOutcomeModelResponse({this.value,  List<QuestionModel>? data, @JsonKey(name: 'ai_mode') this.aiMode, @JsonKey(name: 'ai_hint') this.aiHint, @JsonKey(name: 'ai_voice_time') this.aiVoiceTime, @JsonKey(name: 'Submitter') this.submitter}): _data = data;
  factory _GetOutcomeModelResponse.fromJson(Map<String, dynamic> json) => _$GetOutcomeModelResponseFromJson(json);

@override final  bool? value;
 final  List<QuestionModel>? _data;
@override List<QuestionModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'ai_mode') final  String? aiMode;
@override@JsonKey(name: 'ai_hint') final  String? aiHint;
@override@JsonKey(name: 'ai_voice_time') final  int? aiVoiceTime;
@override@JsonKey(name: 'Submitter') final  OutcomeSubmitterModel? submitter;

/// Create a copy of GetOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetOutcomeModelResponseCopyWith<_GetOutcomeModelResponse> get copyWith => __$GetOutcomeModelResponseCopyWithImpl<_GetOutcomeModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetOutcomeModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetOutcomeModelResponse&&(identical(other.value, value) || other.value == value)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.aiMode, aiMode) || other.aiMode == aiMode)&&(identical(other.aiHint, aiHint) || other.aiHint == aiHint)&&(identical(other.aiVoiceTime, aiVoiceTime) || other.aiVoiceTime == aiVoiceTime)&&(identical(other.submitter, submitter) || other.submitter == submitter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,const DeepCollectionEquality().hash(_data),aiMode,aiHint,aiVoiceTime,submitter);
}

@override
String toString() {
    return 'GetOutcomeModelResponse(value: $value, data: $data, aiMode: $aiMode, aiHint: $aiHint, aiVoiceTime: $aiVoiceTime, submitter: $submitter)';
}


}

/// @nodoc
abstract mixin class _$GetOutcomeModelResponseCopyWith<$Res> implements $GetOutcomeModelResponseCopyWith<$Res> {
  factory _$GetOutcomeModelResponseCopyWith(_GetOutcomeModelResponse value, $Res Function(_GetOutcomeModelResponse) _then) = __$GetOutcomeModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, List<QuestionModel>? data,@JsonKey(name: 'ai_mode') String? aiMode,@JsonKey(name: 'ai_hint') String? aiHint,@JsonKey(name: 'ai_voice_time') int? aiVoiceTime,@JsonKey(name: 'Submitter') OutcomeSubmitterModel? submitter
});


@override $OutcomeSubmitterModelCopyWith<$Res>? get submitter;

}
/// @nodoc
class __$GetOutcomeModelResponseCopyWithImpl<$Res>
    implements _$GetOutcomeModelResponseCopyWith<$Res> {
  __$GetOutcomeModelResponseCopyWithImpl(this._self, this._then);

  final _GetOutcomeModelResponse _self;
  final $Res Function(_GetOutcomeModelResponse) _then;

/// Create a copy of GetOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,Object? aiMode = freezed,Object? aiHint = freezed,Object? aiVoiceTime = freezed,Object? submitter = freezed,}) {
  return _then(_GetOutcomeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<QuestionModel>?,aiMode: freezed == aiMode ? _self.aiMode : aiMode // ignore: cast_nullable_to_non_nullable
as String?,aiHint: freezed == aiHint ? _self.aiHint : aiHint // ignore: cast_nullable_to_non_nullable
as String?,aiVoiceTime: freezed == aiVoiceTime ? _self.aiVoiceTime : aiVoiceTime // ignore: cast_nullable_to_non_nullable
as int?,submitter: freezed == submitter ? _self.submitter : submitter // ignore: cast_nullable_to_non_nullable
as OutcomeSubmitterModel?,
  ));
}

/// Create a copy of GetOutcomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutcomeSubmitterModelCopyWith<$Res>? get submitter {
    if (_self.submitter == null) {
    return null;
  }

  return $OutcomeSubmitterModelCopyWith<$Res>(_self.submitter!, (value) {
    return _then(_self.copyWith(submitter: value));
  });
}
}


/// @nodoc
mixin _$OutcomeSubmitterModel {

 String? get id; String? get name; String? get image;
/// Create a copy of OutcomeSubmitterModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutcomeSubmitterModelCopyWith<OutcomeSubmitterModel> get copyWith => _$OutcomeSubmitterModelCopyWithImpl<OutcomeSubmitterModel>(this as OutcomeSubmitterModel, _$identity);

  /// Serializes this OutcomeSubmitterModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OutcomeSubmitterModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutcomeSubmitterModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.image, _this.image) || other.image == _this.image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OutcomeSubmitterModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.image);
}

@override
String toString() {
  final _this = this as OutcomeSubmitterModel;
  return 'OutcomeSubmitterModel(id: ${_this.id}, name: ${_this.name}, image: ${_this.image})';
}


}

/// @nodoc
abstract mixin class $OutcomeSubmitterModelCopyWith<$Res>  {
  factory $OutcomeSubmitterModelCopyWith(OutcomeSubmitterModel value, $Res Function(OutcomeSubmitterModel) _then) = _$OutcomeSubmitterModelCopyWithImpl;
@useResult
$Res call({
 String? id, String? name, String? image
});




}
/// @nodoc
class _$OutcomeSubmitterModelCopyWithImpl<$Res>
    implements $OutcomeSubmitterModelCopyWith<$Res> {
  _$OutcomeSubmitterModelCopyWithImpl(this._self, this._then);

  final OutcomeSubmitterModel _self;
  final $Res Function(OutcomeSubmitterModel) _then;

/// Create a copy of OutcomeSubmitterModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? image = freezed,}) {
  return _then(OutcomeSubmitterModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OutcomeSubmitterModel].
extension OutcomeSubmitterModelPatterns on OutcomeSubmitterModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutcomeSubmitterModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutcomeSubmitterModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutcomeSubmitterModel value)  $default,){
final _that = this;
switch (_that) {
case _OutcomeSubmitterModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutcomeSubmitterModel value)?  $default,){
final _that = this;
switch (_that) {
case _OutcomeSubmitterModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id,  String? name,  String? image)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutcomeSubmitterModel() when $default != null:
return $default(_that.id,_that.name,_that.image);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id,  String? name,  String? image)  $default,) {final _that = this;
switch (_that) {
case _OutcomeSubmitterModel():
return $default(_that.id,_that.name,_that.image);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id,  String? name,  String? image)?  $default,) {final _that = this;
switch (_that) {
case _OutcomeSubmitterModel() when $default != null:
return $default(_that.id,_that.name,_that.image);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OutcomeSubmitterModel implements OutcomeSubmitterModel {
  const _OutcomeSubmitterModel({this.id, this.name, this.image});
  factory _OutcomeSubmitterModel.fromJson(Map<String, dynamic> json) => _$OutcomeSubmitterModelFromJson(json);

@override final  String? id;
@override final  String? name;
@override final  String? image;

/// Create a copy of OutcomeSubmitterModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutcomeSubmitterModelCopyWith<_OutcomeSubmitterModel> get copyWith => __$OutcomeSubmitterModelCopyWithImpl<_OutcomeSubmitterModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OutcomeSubmitterModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutcomeSubmitterModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.image, image) || other.image == image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,image);
}

@override
String toString() {
    return 'OutcomeSubmitterModel(id: $id, name: $name, image: $image)';
}


}

/// @nodoc
abstract mixin class _$OutcomeSubmitterModelCopyWith<$Res> implements $OutcomeSubmitterModelCopyWith<$Res> {
  factory _$OutcomeSubmitterModelCopyWith(_OutcomeSubmitterModel value, $Res Function(_OutcomeSubmitterModel) _then) = __$OutcomeSubmitterModelCopyWithImpl;
@override @useResult
$Res call({
 String? id, String? name, String? image
});




}
/// @nodoc
class __$OutcomeSubmitterModelCopyWithImpl<$Res>
    implements _$OutcomeSubmitterModelCopyWith<$Res> {
  __$OutcomeSubmitterModelCopyWithImpl(this._self, this._then);

  final _OutcomeSubmitterModel _self;
  final $Res Function(_OutcomeSubmitterModel) _then;

/// Create a copy of OutcomeSubmitterModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? image = freezed,}) {
  return _then(_OutcomeSubmitterModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
