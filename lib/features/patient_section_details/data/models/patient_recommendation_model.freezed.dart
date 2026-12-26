// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'patient_recommendation_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PatientRecommendationModel {

 String get id; String? get doseName; String? get dose; String? get route; String? get frequency; String? get duration; String? get type; String? get content;
/// Create a copy of PatientRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientRecommendationModelCopyWith<PatientRecommendationModel> get copyWith => _$PatientRecommendationModelCopyWithImpl<PatientRecommendationModel>(this as PatientRecommendationModel, _$identity);

  /// Serializes this PatientRecommendationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PatientRecommendationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientRecommendationModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.doseName, _this.doseName) || other.doseName == _this.doseName)&&(identical(other.dose, _this.dose) || other.dose == _this.dose)&&(identical(other.route, _this.route) || other.route == _this.route)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.content, _this.content) || other.content == _this.content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PatientRecommendationModel;
  return Object.hash(runtimeType,_this.id,_this.doseName,_this.dose,_this.route,_this.frequency,_this.duration,_this.type,_this.content);
}

@override
String toString() {
  final _this = this as PatientRecommendationModel;
  return 'PatientRecommendationModel(id: ${_this.id}, doseName: ${_this.doseName}, dose: ${_this.dose}, route: ${_this.route}, frequency: ${_this.frequency}, duration: ${_this.duration}, type: ${_this.type}, content: ${_this.content})';
}


}

/// @nodoc
abstract mixin class $PatientRecommendationModelCopyWith<$Res>  {
  factory $PatientRecommendationModelCopyWith(PatientRecommendationModel value, $Res Function(PatientRecommendationModel) _then) = _$PatientRecommendationModelCopyWithImpl;
@useResult
$Res call({
 String id, String? doseName, String? dose, String? route, String? frequency, String? duration, String? type, String? content
});




}
/// @nodoc
class _$PatientRecommendationModelCopyWithImpl<$Res>
    implements $PatientRecommendationModelCopyWith<$Res> {
  _$PatientRecommendationModelCopyWithImpl(this._self, this._then);

  final PatientRecommendationModel _self;
  final $Res Function(PatientRecommendationModel) _then;

/// Create a copy of PatientRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? doseName = freezed,Object? dose = freezed,Object? route = freezed,Object? frequency = freezed,Object? duration = freezed,Object? type = freezed,Object? content = freezed,}) {
  return _then(PatientRecommendationModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,doseName: freezed == doseName ? _self.doseName : doseName // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [PatientRecommendationModel].
extension PatientRecommendationModelPatterns on PatientRecommendationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PatientRecommendationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PatientRecommendationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PatientRecommendationModel value)  $default,){
final _that = this;
switch (_that) {
case _PatientRecommendationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PatientRecommendationModel value)?  $default,){
final _that = this;
switch (_that) {
case _PatientRecommendationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? doseName,  String? dose,  String? route,  String? frequency,  String? duration,  String? type,  String? content)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PatientRecommendationModel() when $default != null:
return $default(_that.id,_that.doseName,_that.dose,_that.route,_that.frequency,_that.duration,_that.type,_that.content);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? doseName,  String? dose,  String? route,  String? frequency,  String? duration,  String? type,  String? content)  $default,) {final _that = this;
switch (_that) {
case _PatientRecommendationModel():
return $default(_that.id,_that.doseName,_that.dose,_that.route,_that.frequency,_that.duration,_that.type,_that.content);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? doseName,  String? dose,  String? route,  String? frequency,  String? duration,  String? type,  String? content)?  $default,) {final _that = this;
switch (_that) {
case _PatientRecommendationModel() when $default != null:
return $default(_that.id,_that.doseName,_that.dose,_that.route,_that.frequency,_that.duration,_that.type,_that.content);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PatientRecommendationModel implements PatientRecommendationModel {
  const _PatientRecommendationModel({required this.id, required this.doseName, required this.dose, required this.route, required this.frequency, required this.duration, required this.type, required this.content});
  factory _PatientRecommendationModel.fromJson(Map<String, dynamic> json) => _$PatientRecommendationModelFromJson(json);

@override final  String id;
@override final  String? doseName;
@override final  String? dose;
@override final  String? route;
@override final  String? frequency;
@override final  String? duration;
@override final  String? type;
@override final  String? content;

/// Create a copy of PatientRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientRecommendationModelCopyWith<_PatientRecommendationModel> get copyWith => __$PatientRecommendationModelCopyWithImpl<_PatientRecommendationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientRecommendationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PatientRecommendationModel&&(identical(other.id, id) || other.id == id)&&(identical(other.doseName, doseName) || other.doseName == doseName)&&(identical(other.dose, dose) || other.dose == dose)&&(identical(other.route, route) || other.route == route)&&(identical(other.frequency, frequency) || other.frequency == frequency)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.type, type) || other.type == type)&&(identical(other.content, content) || other.content == content));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,doseName,dose,route,frequency,duration,type,content);
}

@override
String toString() {
    return 'PatientRecommendationModel(id: $id, doseName: $doseName, dose: $dose, route: $route, frequency: $frequency, duration: $duration, type: $type, content: $content)';
}


}

/// @nodoc
abstract mixin class _$PatientRecommendationModelCopyWith<$Res> implements $PatientRecommendationModelCopyWith<$Res> {
  factory _$PatientRecommendationModelCopyWith(_PatientRecommendationModel value, $Res Function(_PatientRecommendationModel) _then) = __$PatientRecommendationModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String? doseName, String? dose, String? route, String? frequency, String? duration, String? type, String? content
});




}
/// @nodoc
class __$PatientRecommendationModelCopyWithImpl<$Res>
    implements _$PatientRecommendationModelCopyWith<$Res> {
  __$PatientRecommendationModelCopyWithImpl(this._self, this._then);

  final _PatientRecommendationModel _self;
  final $Res Function(_PatientRecommendationModel) _then;

/// Create a copy of PatientRecommendationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? doseName = freezed,Object? dose = freezed,Object? route = freezed,Object? frequency = freezed,Object? duration = freezed,Object? type = freezed,Object? content = freezed,}) {
  return _then(_PatientRecommendationModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,doseName: freezed == doseName ? _self.doseName : doseName // ignore: cast_nullable_to_non_nullable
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
