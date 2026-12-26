// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gfr_calculator_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GFRCalculatorModelResponse {

 String? get age; String? get creatinine; String? get gender; String? get equationType; String? get weight; String? get height;
/// Create a copy of GFRCalculatorModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GFRCalculatorModelResponseCopyWith<GFRCalculatorModelResponse> get copyWith => _$GFRCalculatorModelResponseCopyWithImpl<GFRCalculatorModelResponse>(this as GFRCalculatorModelResponse, _$identity);

  /// Serializes this GFRCalculatorModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GFRCalculatorModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GFRCalculatorModelResponse&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.creatinine, _this.creatinine) || other.creatinine == _this.creatinine)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.equationType, _this.equationType) || other.equationType == _this.equationType)&&(identical(other.weight, _this.weight) || other.weight == _this.weight)&&(identical(other.height, _this.height) || other.height == _this.height));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GFRCalculatorModelResponse;
  return Object.hash(runtimeType,_this.age,_this.creatinine,_this.gender,_this.equationType,_this.weight,_this.height);
}

@override
String toString() {
  final _this = this as GFRCalculatorModelResponse;
  return 'GFRCalculatorModelResponse(age: ${_this.age}, creatinine: ${_this.creatinine}, gender: ${_this.gender}, equationType: ${_this.equationType}, weight: ${_this.weight}, height: ${_this.height})';
}


}

/// @nodoc
abstract mixin class $GFRCalculatorModelResponseCopyWith<$Res>  {
  factory $GFRCalculatorModelResponseCopyWith(GFRCalculatorModelResponse value, $Res Function(GFRCalculatorModelResponse) _then) = _$GFRCalculatorModelResponseCopyWithImpl;
@useResult
$Res call({
 String? age, String? creatinine, String? gender, String? equationType, String? weight, String? height
});




}
/// @nodoc
class _$GFRCalculatorModelResponseCopyWithImpl<$Res>
    implements $GFRCalculatorModelResponseCopyWith<$Res> {
  _$GFRCalculatorModelResponseCopyWithImpl(this._self, this._then);

  final GFRCalculatorModelResponse _self;
  final $Res Function(GFRCalculatorModelResponse) _then;

/// Create a copy of GFRCalculatorModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? age = freezed,Object? creatinine = freezed,Object? gender = freezed,Object? equationType = freezed,Object? weight = freezed,Object? height = freezed,}) {
  return _then(GFRCalculatorModelResponse(
age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,creatinine: freezed == creatinine ? _self.creatinine : creatinine // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,equationType: freezed == equationType ? _self.equationType : equationType // ignore: cast_nullable_to_non_nullable
as String?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GFRCalculatorModelResponse].
extension GFRCalculatorModelResponsePatterns on GFRCalculatorModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GFRCalculatorModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GFRCalculatorModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GFRCalculatorModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GFRCalculatorModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GFRCalculatorModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GFRCalculatorModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? age,  String? creatinine,  String? gender,  String? equationType,  String? weight,  String? height)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GFRCalculatorModelResponse() when $default != null:
return $default(_that.age,_that.creatinine,_that.gender,_that.equationType,_that.weight,_that.height);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? age,  String? creatinine,  String? gender,  String? equationType,  String? weight,  String? height)  $default,) {final _that = this;
switch (_that) {
case _GFRCalculatorModelResponse():
return $default(_that.age,_that.creatinine,_that.gender,_that.equationType,_that.weight,_that.height);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? age,  String? creatinine,  String? gender,  String? equationType,  String? weight,  String? height)?  $default,) {final _that = this;
switch (_that) {
case _GFRCalculatorModelResponse() when $default != null:
return $default(_that.age,_that.creatinine,_that.gender,_that.equationType,_that.weight,_that.height);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GFRCalculatorModelResponse implements GFRCalculatorModelResponse {
  const _GFRCalculatorModelResponse({this.age, this.creatinine, this.gender, this.equationType, this.weight, this.height});
  factory _GFRCalculatorModelResponse.fromJson(Map<String, dynamic> json) => _$GFRCalculatorModelResponseFromJson(json);

@override final  String? age;
@override final  String? creatinine;
@override final  String? gender;
@override final  String? equationType;
@override final  String? weight;
@override final  String? height;

/// Create a copy of GFRCalculatorModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GFRCalculatorModelResponseCopyWith<_GFRCalculatorModelResponse> get copyWith => __$GFRCalculatorModelResponseCopyWithImpl<_GFRCalculatorModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GFRCalculatorModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GFRCalculatorModelResponse&&(identical(other.age, age) || other.age == age)&&(identical(other.creatinine, creatinine) || other.creatinine == creatinine)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.equationType, equationType) || other.equationType == equationType)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.height, height) || other.height == height));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,age,creatinine,gender,equationType,weight,height);
}

@override
String toString() {
    return 'GFRCalculatorModelResponse(age: $age, creatinine: $creatinine, gender: $gender, equationType: $equationType, weight: $weight, height: $height)';
}


}

/// @nodoc
abstract mixin class _$GFRCalculatorModelResponseCopyWith<$Res> implements $GFRCalculatorModelResponseCopyWith<$Res> {
  factory _$GFRCalculatorModelResponseCopyWith(_GFRCalculatorModelResponse value, $Res Function(_GFRCalculatorModelResponse) _then) = __$GFRCalculatorModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? age, String? creatinine, String? gender, String? equationType, String? weight, String? height
});




}
/// @nodoc
class __$GFRCalculatorModelResponseCopyWithImpl<$Res>
    implements _$GFRCalculatorModelResponseCopyWith<$Res> {
  __$GFRCalculatorModelResponseCopyWithImpl(this._self, this._then);

  final _GFRCalculatorModelResponse _self;
  final $Res Function(_GFRCalculatorModelResponse) _then;

/// Create a copy of GFRCalculatorModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? age = freezed,Object? creatinine = freezed,Object? gender = freezed,Object? equationType = freezed,Object? weight = freezed,Object? height = freezed,}) {
  return _then(_GFRCalculatorModelResponse(
age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,creatinine: freezed == creatinine ? _self.creatinine : creatinine // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,equationType: freezed == equationType ? _self.equationType : equationType // ignore: cast_nullable_to_non_nullable
as String?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$GFRCalculatorHistoryModelResponse {

 String? get age; String? get creatinine; String? get cystatin; String? get gender; String? get result; String? get date; String? get weight; String? get height; String? get equationType;/// `mg/dL` or `umol/L`. Null means mg/dL (older saved entries).
 String? get creatinineUnit;
/// Create a copy of GFRCalculatorHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GFRCalculatorHistoryModelResponseCopyWith<GFRCalculatorHistoryModelResponse> get copyWith => _$GFRCalculatorHistoryModelResponseCopyWithImpl<GFRCalculatorHistoryModelResponse>(this as GFRCalculatorHistoryModelResponse, _$identity);

  /// Serializes this GFRCalculatorHistoryModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GFRCalculatorHistoryModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GFRCalculatorHistoryModelResponse&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.creatinine, _this.creatinine) || other.creatinine == _this.creatinine)&&(identical(other.cystatin, _this.cystatin) || other.cystatin == _this.cystatin)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.result, _this.result) || other.result == _this.result)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.weight, _this.weight) || other.weight == _this.weight)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.equationType, _this.equationType) || other.equationType == _this.equationType)&&(identical(other.creatinineUnit, _this.creatinineUnit) || other.creatinineUnit == _this.creatinineUnit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GFRCalculatorHistoryModelResponse;
  return Object.hash(runtimeType,_this.age,_this.creatinine,_this.cystatin,_this.gender,_this.result,_this.date,_this.weight,_this.height,_this.equationType,_this.creatinineUnit);
}

@override
String toString() {
  final _this = this as GFRCalculatorHistoryModelResponse;
  return 'GFRCalculatorHistoryModelResponse(age: ${_this.age}, creatinine: ${_this.creatinine}, cystatin: ${_this.cystatin}, gender: ${_this.gender}, result: ${_this.result}, date: ${_this.date}, weight: ${_this.weight}, height: ${_this.height}, equationType: ${_this.equationType}, creatinineUnit: ${_this.creatinineUnit})';
}


}

/// @nodoc
abstract mixin class $GFRCalculatorHistoryModelResponseCopyWith<$Res>  {
  factory $GFRCalculatorHistoryModelResponseCopyWith(GFRCalculatorHistoryModelResponse value, $Res Function(GFRCalculatorHistoryModelResponse) _then) = _$GFRCalculatorHistoryModelResponseCopyWithImpl;
@useResult
$Res call({
 String? age, String? creatinine, String? cystatin, String? gender, String? result, String? date, String? weight, String? height, String? equationType, String? creatinineUnit
});




}
/// @nodoc
class _$GFRCalculatorHistoryModelResponseCopyWithImpl<$Res>
    implements $GFRCalculatorHistoryModelResponseCopyWith<$Res> {
  _$GFRCalculatorHistoryModelResponseCopyWithImpl(this._self, this._then);

  final GFRCalculatorHistoryModelResponse _self;
  final $Res Function(GFRCalculatorHistoryModelResponse) _then;

/// Create a copy of GFRCalculatorHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? age = freezed,Object? creatinine = freezed,Object? cystatin = freezed,Object? gender = freezed,Object? result = freezed,Object? date = freezed,Object? weight = freezed,Object? height = freezed,Object? equationType = freezed,Object? creatinineUnit = freezed,}) {
  return _then(GFRCalculatorHistoryModelResponse(
age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,creatinine: freezed == creatinine ? _self.creatinine : creatinine // ignore: cast_nullable_to_non_nullable
as String?,cystatin: freezed == cystatin ? _self.cystatin : cystatin // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String?,equationType: freezed == equationType ? _self.equationType : equationType // ignore: cast_nullable_to_non_nullable
as String?,creatinineUnit: freezed == creatinineUnit ? _self.creatinineUnit : creatinineUnit // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GFRCalculatorHistoryModelResponse].
extension GFRCalculatorHistoryModelResponsePatterns on GFRCalculatorHistoryModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GFRCalculatorHistoryModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GFRCalculatorHistoryModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GFRCalculatorHistoryModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GFRCalculatorHistoryModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GFRCalculatorHistoryModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GFRCalculatorHistoryModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? age,  String? creatinine,  String? cystatin,  String? gender,  String? result,  String? date,  String? weight,  String? height,  String? equationType,  String? creatinineUnit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GFRCalculatorHistoryModelResponse() when $default != null:
return $default(_that.age,_that.creatinine,_that.cystatin,_that.gender,_that.result,_that.date,_that.weight,_that.height,_that.equationType,_that.creatinineUnit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? age,  String? creatinine,  String? cystatin,  String? gender,  String? result,  String? date,  String? weight,  String? height,  String? equationType,  String? creatinineUnit)  $default,) {final _that = this;
switch (_that) {
case _GFRCalculatorHistoryModelResponse():
return $default(_that.age,_that.creatinine,_that.cystatin,_that.gender,_that.result,_that.date,_that.weight,_that.height,_that.equationType,_that.creatinineUnit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? age,  String? creatinine,  String? cystatin,  String? gender,  String? result,  String? date,  String? weight,  String? height,  String? equationType,  String? creatinineUnit)?  $default,) {final _that = this;
switch (_that) {
case _GFRCalculatorHistoryModelResponse() when $default != null:
return $default(_that.age,_that.creatinine,_that.cystatin,_that.gender,_that.result,_that.date,_that.weight,_that.height,_that.equationType,_that.creatinineUnit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GFRCalculatorHistoryModelResponse implements GFRCalculatorHistoryModelResponse {
  const _GFRCalculatorHistoryModelResponse({this.age, this.creatinine, this.cystatin, this.gender, this.result, this.date, this.weight, this.height, this.equationType, this.creatinineUnit});
  factory _GFRCalculatorHistoryModelResponse.fromJson(Map<String, dynamic> json) => _$GFRCalculatorHistoryModelResponseFromJson(json);

@override final  String? age;
@override final  String? creatinine;
@override final  String? cystatin;
@override final  String? gender;
@override final  String? result;
@override final  String? date;
@override final  String? weight;
@override final  String? height;
@override final  String? equationType;
/// `mg/dL` or `umol/L`. Null means mg/dL (older saved entries).
@override final  String? creatinineUnit;

/// Create a copy of GFRCalculatorHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GFRCalculatorHistoryModelResponseCopyWith<_GFRCalculatorHistoryModelResponse> get copyWith => __$GFRCalculatorHistoryModelResponseCopyWithImpl<_GFRCalculatorHistoryModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GFRCalculatorHistoryModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GFRCalculatorHistoryModelResponse&&(identical(other.age, age) || other.age == age)&&(identical(other.creatinine, creatinine) || other.creatinine == creatinine)&&(identical(other.cystatin, cystatin) || other.cystatin == cystatin)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.result, result) || other.result == result)&&(identical(other.date, date) || other.date == date)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.height, height) || other.height == height)&&(identical(other.equationType, equationType) || other.equationType == equationType)&&(identical(other.creatinineUnit, creatinineUnit) || other.creatinineUnit == creatinineUnit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,age,creatinine,cystatin,gender,result,date,weight,height,equationType,creatinineUnit);
}

@override
String toString() {
    return 'GFRCalculatorHistoryModelResponse(age: $age, creatinine: $creatinine, cystatin: $cystatin, gender: $gender, result: $result, date: $date, weight: $weight, height: $height, equationType: $equationType, creatinineUnit: $creatinineUnit)';
}


}

/// @nodoc
abstract mixin class _$GFRCalculatorHistoryModelResponseCopyWith<$Res> implements $GFRCalculatorHistoryModelResponseCopyWith<$Res> {
  factory _$GFRCalculatorHistoryModelResponseCopyWith(_GFRCalculatorHistoryModelResponse value, $Res Function(_GFRCalculatorHistoryModelResponse) _then) = __$GFRCalculatorHistoryModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? age, String? creatinine, String? cystatin, String? gender, String? result, String? date, String? weight, String? height, String? equationType, String? creatinineUnit
});




}
/// @nodoc
class __$GFRCalculatorHistoryModelResponseCopyWithImpl<$Res>
    implements _$GFRCalculatorHistoryModelResponseCopyWith<$Res> {
  __$GFRCalculatorHistoryModelResponseCopyWithImpl(this._self, this._then);

  final _GFRCalculatorHistoryModelResponse _self;
  final $Res Function(_GFRCalculatorHistoryModelResponse) _then;

/// Create a copy of GFRCalculatorHistoryModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? age = freezed,Object? creatinine = freezed,Object? cystatin = freezed,Object? gender = freezed,Object? result = freezed,Object? date = freezed,Object? weight = freezed,Object? height = freezed,Object? equationType = freezed,Object? creatinineUnit = freezed,}) {
  return _then(_GFRCalculatorHistoryModelResponse(
age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,creatinine: freezed == creatinine ? _self.creatinine : creatinine // ignore: cast_nullable_to_non_nullable
as String?,cystatin: freezed == cystatin ? _self.cystatin : cystatin // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String?,equationType: freezed == equationType ? _self.equationType : equationType // ignore: cast_nullable_to_non_nullable
as String?,creatinineUnit: freezed == creatinineUnit ? _self.creatinineUnit : creatinineUnit // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
