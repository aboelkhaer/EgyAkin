// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_patient_sections_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetPatientSectionsModelResponse {

 bool? get value;@JsonKey(name: 'submit_status', fromJson: flexibleBoolFromJson) bool? get submitStatus;@JsonKey(name: 'patient_name') String? get patientName;@JsonKey(name: 'doctor_Id', fromJson: doctorIdFromJson) String? get doctorId;@JsonKey(name: 'is_marked', fromJson: flexibleBoolFromJson) bool? get isMarked; num? get bmi;@JsonKey(name: 'bmi_category') String? get bmiCategory; GFRModel? get gfr; List<SectionModel>? get data;
/// Create a copy of GetPatientSectionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetPatientSectionsModelResponseCopyWith<GetPatientSectionsModelResponse> get copyWith => _$GetPatientSectionsModelResponseCopyWithImpl<GetPatientSectionsModelResponse>(this as GetPatientSectionsModelResponse, _$identity);

  /// Serializes this GetPatientSectionsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetPatientSectionsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetPatientSectionsModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus)&&(identical(other.patientName, _this.patientName) || other.patientName == _this.patientName)&&(identical(other.doctorId, _this.doctorId) || other.doctorId == _this.doctorId)&&(identical(other.isMarked, _this.isMarked) || other.isMarked == _this.isMarked)&&(identical(other.bmi, _this.bmi) || other.bmi == _this.bmi)&&(identical(other.bmiCategory, _this.bmiCategory) || other.bmiCategory == _this.bmiCategory)&&(identical(other.gfr, _this.gfr) || other.gfr == _this.gfr)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetPatientSectionsModelResponse;
  return Object.hash(runtimeType,_this.value,_this.submitStatus,_this.patientName,_this.doctorId,_this.isMarked,_this.bmi,_this.bmiCategory,_this.gfr,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as GetPatientSectionsModelResponse;
  return 'GetPatientSectionsModelResponse(value: ${_this.value}, submitStatus: ${_this.submitStatus}, patientName: ${_this.patientName}, doctorId: ${_this.doctorId}, isMarked: ${_this.isMarked}, bmi: ${_this.bmi}, bmiCategory: ${_this.bmiCategory}, gfr: ${_this.gfr}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetPatientSectionsModelResponseCopyWith<$Res>  {
  factory $GetPatientSectionsModelResponseCopyWith(GetPatientSectionsModelResponse value, $Res Function(GetPatientSectionsModelResponse) _then) = _$GetPatientSectionsModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value,@JsonKey(name: 'submit_status', fromJson: flexibleBoolFromJson) bool? submitStatus,@JsonKey(name: 'patient_name') String? patientName,@JsonKey(name: 'doctor_Id', fromJson: doctorIdFromJson) String? doctorId,@JsonKey(name: 'is_marked', fromJson: flexibleBoolFromJson) bool? isMarked, num? bmi,@JsonKey(name: 'bmi_category') String? bmiCategory, GFRModel? gfr, List<SectionModel>? data
});


$GFRModelCopyWith<$Res>? get gfr;

}
/// @nodoc
class _$GetPatientSectionsModelResponseCopyWithImpl<$Res>
    implements $GetPatientSectionsModelResponseCopyWith<$Res> {
  _$GetPatientSectionsModelResponseCopyWithImpl(this._self, this._then);

  final GetPatientSectionsModelResponse _self;
  final $Res Function(GetPatientSectionsModelResponse) _then;

/// Create a copy of GetPatientSectionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? submitStatus = freezed,Object? patientName = freezed,Object? doctorId = freezed,Object? isMarked = freezed,Object? bmi = freezed,Object? bmiCategory = freezed,Object? gfr = freezed,Object? data = freezed,}) {
  return _then(GetPatientSectionsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,submitStatus: freezed == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as bool?,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as String?,isMarked: freezed == isMarked ? _self.isMarked : isMarked // ignore: cast_nullable_to_non_nullable
as bool?,bmi: freezed == bmi ? _self.bmi : bmi // ignore: cast_nullable_to_non_nullable
as num?,bmiCategory: freezed == bmiCategory ? _self.bmiCategory : bmiCategory // ignore: cast_nullable_to_non_nullable
as String?,gfr: freezed == gfr ? _self.gfr : gfr // ignore: cast_nullable_to_non_nullable
as GFRModel?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<SectionModel>?,
  ));
}
/// Create a copy of GetPatientSectionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GFRModelCopyWith<$Res>? get gfr {
    if (_self.gfr == null) {
    return null;
  }

  return $GFRModelCopyWith<$Res>(_self.gfr!, (value) {
    return _then(_self.copyWith(gfr: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetPatientSectionsModelResponse].
extension GetPatientSectionsModelResponsePatterns on GetPatientSectionsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetPatientSectionsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetPatientSectionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetPatientSectionsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetPatientSectionsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetPatientSectionsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetPatientSectionsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'submit_status', fromJson: flexibleBoolFromJson)  bool? submitStatus, @JsonKey(name: 'patient_name')  String? patientName, @JsonKey(name: 'doctor_Id', fromJson: doctorIdFromJson)  String? doctorId, @JsonKey(name: 'is_marked', fromJson: flexibleBoolFromJson)  bool? isMarked,  num? bmi, @JsonKey(name: 'bmi_category')  String? bmiCategory,  GFRModel? gfr,  List<SectionModel>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetPatientSectionsModelResponse() when $default != null:
return $default(_that.value,_that.submitStatus,_that.patientName,_that.doctorId,_that.isMarked,_that.bmi,_that.bmiCategory,_that.gfr,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value, @JsonKey(name: 'submit_status', fromJson: flexibleBoolFromJson)  bool? submitStatus, @JsonKey(name: 'patient_name')  String? patientName, @JsonKey(name: 'doctor_Id', fromJson: doctorIdFromJson)  String? doctorId, @JsonKey(name: 'is_marked', fromJson: flexibleBoolFromJson)  bool? isMarked,  num? bmi, @JsonKey(name: 'bmi_category')  String? bmiCategory,  GFRModel? gfr,  List<SectionModel>? data)  $default,) {final _that = this;
switch (_that) {
case _GetPatientSectionsModelResponse():
return $default(_that.value,_that.submitStatus,_that.patientName,_that.doctorId,_that.isMarked,_that.bmi,_that.bmiCategory,_that.gfr,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value, @JsonKey(name: 'submit_status', fromJson: flexibleBoolFromJson)  bool? submitStatus, @JsonKey(name: 'patient_name')  String? patientName, @JsonKey(name: 'doctor_Id', fromJson: doctorIdFromJson)  String? doctorId, @JsonKey(name: 'is_marked', fromJson: flexibleBoolFromJson)  bool? isMarked,  num? bmi, @JsonKey(name: 'bmi_category')  String? bmiCategory,  GFRModel? gfr,  List<SectionModel>? data)?  $default,) {final _that = this;
switch (_that) {
case _GetPatientSectionsModelResponse() when $default != null:
return $default(_that.value,_that.submitStatus,_that.patientName,_that.doctorId,_that.isMarked,_that.bmi,_that.bmiCategory,_that.gfr,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetPatientSectionsModelResponse implements GetPatientSectionsModelResponse {
  const _GetPatientSectionsModelResponse({this.value, @JsonKey(name: 'submit_status', fromJson: flexibleBoolFromJson) this.submitStatus, @JsonKey(name: 'patient_name') this.patientName, @JsonKey(name: 'doctor_Id', fromJson: doctorIdFromJson) this.doctorId, @JsonKey(name: 'is_marked', fromJson: flexibleBoolFromJson) this.isMarked, this.bmi, @JsonKey(name: 'bmi_category') this.bmiCategory, this.gfr,  List<SectionModel>? data}): _data = data;
  factory _GetPatientSectionsModelResponse.fromJson(Map<String, dynamic> json) => _$GetPatientSectionsModelResponseFromJson(json);

@override final  bool? value;
@override@JsonKey(name: 'submit_status', fromJson: flexibleBoolFromJson) final  bool? submitStatus;
@override@JsonKey(name: 'patient_name') final  String? patientName;
@override@JsonKey(name: 'doctor_Id', fromJson: doctorIdFromJson) final  String? doctorId;
@override@JsonKey(name: 'is_marked', fromJson: flexibleBoolFromJson) final  bool? isMarked;
@override final  num? bmi;
@override@JsonKey(name: 'bmi_category') final  String? bmiCategory;
@override final  GFRModel? gfr;
 final  List<SectionModel>? _data;
@override List<SectionModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetPatientSectionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetPatientSectionsModelResponseCopyWith<_GetPatientSectionsModelResponse> get copyWith => __$GetPatientSectionsModelResponseCopyWithImpl<_GetPatientSectionsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetPatientSectionsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetPatientSectionsModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.doctorId, doctorId) || other.doctorId == doctorId)&&(identical(other.isMarked, isMarked) || other.isMarked == isMarked)&&(identical(other.bmi, bmi) || other.bmi == bmi)&&(identical(other.bmiCategory, bmiCategory) || other.bmiCategory == bmiCategory)&&(identical(other.gfr, gfr) || other.gfr == gfr)&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,submitStatus,patientName,doctorId,isMarked,bmi,bmiCategory,gfr,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'GetPatientSectionsModelResponse(value: $value, submitStatus: $submitStatus, patientName: $patientName, doctorId: $doctorId, isMarked: $isMarked, bmi: $bmi, bmiCategory: $bmiCategory, gfr: $gfr, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetPatientSectionsModelResponseCopyWith<$Res> implements $GetPatientSectionsModelResponseCopyWith<$Res> {
  factory _$GetPatientSectionsModelResponseCopyWith(_GetPatientSectionsModelResponse value, $Res Function(_GetPatientSectionsModelResponse) _then) = __$GetPatientSectionsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value,@JsonKey(name: 'submit_status', fromJson: flexibleBoolFromJson) bool? submitStatus,@JsonKey(name: 'patient_name') String? patientName,@JsonKey(name: 'doctor_Id', fromJson: doctorIdFromJson) String? doctorId,@JsonKey(name: 'is_marked', fromJson: flexibleBoolFromJson) bool? isMarked, num? bmi,@JsonKey(name: 'bmi_category') String? bmiCategory, GFRModel? gfr, List<SectionModel>? data
});


@override $GFRModelCopyWith<$Res>? get gfr;

}
/// @nodoc
class __$GetPatientSectionsModelResponseCopyWithImpl<$Res>
    implements _$GetPatientSectionsModelResponseCopyWith<$Res> {
  __$GetPatientSectionsModelResponseCopyWithImpl(this._self, this._then);

  final _GetPatientSectionsModelResponse _self;
  final $Res Function(_GetPatientSectionsModelResponse) _then;

/// Create a copy of GetPatientSectionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? submitStatus = freezed,Object? patientName = freezed,Object? doctorId = freezed,Object? isMarked = freezed,Object? bmi = freezed,Object? bmiCategory = freezed,Object? gfr = freezed,Object? data = freezed,}) {
  return _then(_GetPatientSectionsModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,submitStatus: freezed == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as bool?,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as String?,isMarked: freezed == isMarked ? _self.isMarked : isMarked // ignore: cast_nullable_to_non_nullable
as bool?,bmi: freezed == bmi ? _self.bmi : bmi // ignore: cast_nullable_to_non_nullable
as num?,bmiCategory: freezed == bmiCategory ? _self.bmiCategory : bmiCategory // ignore: cast_nullable_to_non_nullable
as String?,gfr: freezed == gfr ? _self.gfr : gfr // ignore: cast_nullable_to_non_nullable
as GFRModel?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<SectionModel>?,
  ));
}

/// Create a copy of GetPatientSectionsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GFRModelCopyWith<$Res>? get gfr {
    if (_self.gfr == null) {
    return null;
  }

  return $GFRModelCopyWith<$Res>(_self.gfr!, (value) {
    return _then(_self.copyWith(gfr: value));
  });
}
}


/// @nodoc
mixin _$SectionModel {

@JsonKey(name: 'section_id') int? get sectionId;@JsonKey(name: 'section_status', fromJson: flexibleBoolFromJson) bool? get sectionStatus;@JsonKey(name: 'updated_at') dynamic get updatedAt;@JsonKey(name: 'section_name') String? get sectionName;@JsonKey(name: 'always_open', fromJson: alwaysOpenFromJson) bool? get alwaysOpen;
/// Create a copy of SectionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SectionModelCopyWith<SectionModel> get copyWith => _$SectionModelCopyWithImpl<SectionModel>(this as SectionModel, _$identity);

  /// Serializes this SectionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SectionModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SectionModel&&(identical(other.sectionId, _this.sectionId) || other.sectionId == _this.sectionId)&&(identical(other.sectionStatus, _this.sectionStatus) || other.sectionStatus == _this.sectionStatus)&&const DeepCollectionEquality().equals(other.updatedAt, _this.updatedAt)&&(identical(other.sectionName, _this.sectionName) || other.sectionName == _this.sectionName)&&(identical(other.alwaysOpen, _this.alwaysOpen) || other.alwaysOpen == _this.alwaysOpen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SectionModel;
  return Object.hash(runtimeType,_this.sectionId,_this.sectionStatus,const DeepCollectionEquality().hash(_this.updatedAt),_this.sectionName,_this.alwaysOpen);
}

@override
String toString() {
  final _this = this as SectionModel;
  return 'SectionModel(sectionId: ${_this.sectionId}, sectionStatus: ${_this.sectionStatus}, updatedAt: ${_this.updatedAt}, sectionName: ${_this.sectionName}, alwaysOpen: ${_this.alwaysOpen})';
}


}

/// @nodoc
abstract mixin class $SectionModelCopyWith<$Res>  {
  factory $SectionModelCopyWith(SectionModel value, $Res Function(SectionModel) _then) = _$SectionModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'section_id') int? sectionId,@JsonKey(name: 'section_status', fromJson: flexibleBoolFromJson) bool? sectionStatus,@JsonKey(name: 'updated_at') dynamic updatedAt,@JsonKey(name: 'section_name') String? sectionName,@JsonKey(name: 'always_open', fromJson: alwaysOpenFromJson) bool? alwaysOpen
});




}
/// @nodoc
class _$SectionModelCopyWithImpl<$Res>
    implements $SectionModelCopyWith<$Res> {
  _$SectionModelCopyWithImpl(this._self, this._then);

  final SectionModel _self;
  final $Res Function(SectionModel) _then;

/// Create a copy of SectionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sectionId = freezed,Object? sectionStatus = freezed,Object? updatedAt = freezed,Object? sectionName = freezed,Object? alwaysOpen = freezed,}) {
  return _then(SectionModel(
sectionId: freezed == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as int?,sectionStatus: freezed == sectionStatus ? _self.sectionStatus : sectionStatus // ignore: cast_nullable_to_non_nullable
as bool?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as dynamic,sectionName: freezed == sectionName ? _self.sectionName : sectionName // ignore: cast_nullable_to_non_nullable
as String?,alwaysOpen: freezed == alwaysOpen ? _self.alwaysOpen : alwaysOpen // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [SectionModel].
extension SectionModelPatterns on SectionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SectionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SectionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SectionModel value)  $default,){
final _that = this;
switch (_that) {
case _SectionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SectionModel value)?  $default,){
final _that = this;
switch (_that) {
case _SectionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'section_id')  int? sectionId, @JsonKey(name: 'section_status', fromJson: flexibleBoolFromJson)  bool? sectionStatus, @JsonKey(name: 'updated_at')  dynamic updatedAt, @JsonKey(name: 'section_name')  String? sectionName, @JsonKey(name: 'always_open', fromJson: alwaysOpenFromJson)  bool? alwaysOpen)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SectionModel() when $default != null:
return $default(_that.sectionId,_that.sectionStatus,_that.updatedAt,_that.sectionName,_that.alwaysOpen);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'section_id')  int? sectionId, @JsonKey(name: 'section_status', fromJson: flexibleBoolFromJson)  bool? sectionStatus, @JsonKey(name: 'updated_at')  dynamic updatedAt, @JsonKey(name: 'section_name')  String? sectionName, @JsonKey(name: 'always_open', fromJson: alwaysOpenFromJson)  bool? alwaysOpen)  $default,) {final _that = this;
switch (_that) {
case _SectionModel():
return $default(_that.sectionId,_that.sectionStatus,_that.updatedAt,_that.sectionName,_that.alwaysOpen);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'section_id')  int? sectionId, @JsonKey(name: 'section_status', fromJson: flexibleBoolFromJson)  bool? sectionStatus, @JsonKey(name: 'updated_at')  dynamic updatedAt, @JsonKey(name: 'section_name')  String? sectionName, @JsonKey(name: 'always_open', fromJson: alwaysOpenFromJson)  bool? alwaysOpen)?  $default,) {final _that = this;
switch (_that) {
case _SectionModel() when $default != null:
return $default(_that.sectionId,_that.sectionStatus,_that.updatedAt,_that.sectionName,_that.alwaysOpen);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SectionModel implements SectionModel {
  const _SectionModel({@JsonKey(name: 'section_id') this.sectionId, @JsonKey(name: 'section_status', fromJson: flexibleBoolFromJson) this.sectionStatus, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'section_name') this.sectionName, @JsonKey(name: 'always_open', fromJson: alwaysOpenFromJson) this.alwaysOpen});
  factory _SectionModel.fromJson(Map<String, dynamic> json) => _$SectionModelFromJson(json);

@override@JsonKey(name: 'section_id') final  int? sectionId;
@override@JsonKey(name: 'section_status', fromJson: flexibleBoolFromJson) final  bool? sectionStatus;
@override@JsonKey(name: 'updated_at') final  dynamic updatedAt;
@override@JsonKey(name: 'section_name') final  String? sectionName;
@override@JsonKey(name: 'always_open', fromJson: alwaysOpenFromJson) final  bool? alwaysOpen;

/// Create a copy of SectionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SectionModelCopyWith<_SectionModel> get copyWith => __$SectionModelCopyWithImpl<_SectionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SectionModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SectionModel&&(identical(other.sectionId, sectionId) || other.sectionId == sectionId)&&(identical(other.sectionStatus, sectionStatus) || other.sectionStatus == sectionStatus)&&const DeepCollectionEquality().equals(other.updatedAt, updatedAt)&&(identical(other.sectionName, sectionName) || other.sectionName == sectionName)&&(identical(other.alwaysOpen, alwaysOpen) || other.alwaysOpen == alwaysOpen));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sectionId,sectionStatus,const DeepCollectionEquality().hash(updatedAt),sectionName,alwaysOpen);
}

@override
String toString() {
    return 'SectionModel(sectionId: $sectionId, sectionStatus: $sectionStatus, updatedAt: $updatedAt, sectionName: $sectionName, alwaysOpen: $alwaysOpen)';
}


}

/// @nodoc
abstract mixin class _$SectionModelCopyWith<$Res> implements $SectionModelCopyWith<$Res> {
  factory _$SectionModelCopyWith(_SectionModel value, $Res Function(_SectionModel) _then) = __$SectionModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'section_id') int? sectionId,@JsonKey(name: 'section_status', fromJson: flexibleBoolFromJson) bool? sectionStatus,@JsonKey(name: 'updated_at') dynamic updatedAt,@JsonKey(name: 'section_name') String? sectionName,@JsonKey(name: 'always_open', fromJson: alwaysOpenFromJson) bool? alwaysOpen
});




}
/// @nodoc
class __$SectionModelCopyWithImpl<$Res>
    implements _$SectionModelCopyWith<$Res> {
  __$SectionModelCopyWithImpl(this._self, this._then);

  final _SectionModel _self;
  final $Res Function(_SectionModel) _then;

/// Create a copy of SectionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sectionId = freezed,Object? sectionStatus = freezed,Object? updatedAt = freezed,Object? sectionName = freezed,Object? alwaysOpen = freezed,}) {
  return _then(_SectionModel(
sectionId: freezed == sectionId ? _self.sectionId : sectionId // ignore: cast_nullable_to_non_nullable
as int?,sectionStatus: freezed == sectionStatus ? _self.sectionStatus : sectionStatus // ignore: cast_nullable_to_non_nullable
as bool?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as dynamic,sectionName: freezed == sectionName ? _self.sectionName : sectionName // ignore: cast_nullable_to_non_nullable
as String?,alwaysOpen: freezed == alwaysOpen ? _self.alwaysOpen : alwaysOpen // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$GFRModel {

 EquationModel? get ckd; EquationModel? get sobh; EquationModel? get mdrd;
/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GFRModelCopyWith<GFRModel> get copyWith => _$GFRModelCopyWithImpl<GFRModel>(this as GFRModel, _$identity);

  /// Serializes this GFRModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GFRModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GFRModel&&(identical(other.ckd, _this.ckd) || other.ckd == _this.ckd)&&(identical(other.sobh, _this.sobh) || other.sobh == _this.sobh)&&(identical(other.mdrd, _this.mdrd) || other.mdrd == _this.mdrd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GFRModel;
  return Object.hash(runtimeType,_this.ckd,_this.sobh,_this.mdrd);
}

@override
String toString() {
  final _this = this as GFRModel;
  return 'GFRModel(ckd: ${_this.ckd}, sobh: ${_this.sobh}, mdrd: ${_this.mdrd})';
}


}

/// @nodoc
abstract mixin class $GFRModelCopyWith<$Res>  {
  factory $GFRModelCopyWith(GFRModel value, $Res Function(GFRModel) _then) = _$GFRModelCopyWithImpl;
@useResult
$Res call({
 EquationModel? ckd, EquationModel? sobh, EquationModel? mdrd
});


$EquationModelCopyWith<$Res>? get ckd;$EquationModelCopyWith<$Res>? get sobh;$EquationModelCopyWith<$Res>? get mdrd;

}
/// @nodoc
class _$GFRModelCopyWithImpl<$Res>
    implements $GFRModelCopyWith<$Res> {
  _$GFRModelCopyWithImpl(this._self, this._then);

  final GFRModel _self;
  final $Res Function(GFRModel) _then;

/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ckd = freezed,Object? sobh = freezed,Object? mdrd = freezed,}) {
  return _then(GFRModel(
ckd: freezed == ckd ? _self.ckd : ckd // ignore: cast_nullable_to_non_nullable
as EquationModel?,sobh: freezed == sobh ? _self.sobh : sobh // ignore: cast_nullable_to_non_nullable
as EquationModel?,mdrd: freezed == mdrd ? _self.mdrd : mdrd // ignore: cast_nullable_to_non_nullable
as EquationModel?,
  ));
}
/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationModelCopyWith<$Res>? get ckd {
    if (_self.ckd == null) {
    return null;
  }

  return $EquationModelCopyWith<$Res>(_self.ckd!, (value) {
    return _then(_self.copyWith(ckd: value));
  });
}/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationModelCopyWith<$Res>? get sobh {
    if (_self.sobh == null) {
    return null;
  }

  return $EquationModelCopyWith<$Res>(_self.sobh!, (value) {
    return _then(_self.copyWith(sobh: value));
  });
}/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationModelCopyWith<$Res>? get mdrd {
    if (_self.mdrd == null) {
    return null;
  }

  return $EquationModelCopyWith<$Res>(_self.mdrd!, (value) {
    return _then(_self.copyWith(mdrd: value));
  });
}
}


/// Adds pattern-matching-related methods to [GFRModel].
extension GFRModelPatterns on GFRModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GFRModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GFRModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GFRModel value)  $default,){
final _that = this;
switch (_that) {
case _GFRModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GFRModel value)?  $default,){
final _that = this;
switch (_that) {
case _GFRModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EquationModel? ckd,  EquationModel? sobh,  EquationModel? mdrd)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GFRModel() when $default != null:
return $default(_that.ckd,_that.sobh,_that.mdrd);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EquationModel? ckd,  EquationModel? sobh,  EquationModel? mdrd)  $default,) {final _that = this;
switch (_that) {
case _GFRModel():
return $default(_that.ckd,_that.sobh,_that.mdrd);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EquationModel? ckd,  EquationModel? sobh,  EquationModel? mdrd)?  $default,) {final _that = this;
switch (_that) {
case _GFRModel() when $default != null:
return $default(_that.ckd,_that.sobh,_that.mdrd);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GFRModel implements GFRModel {
  const _GFRModel({this.ckd, this.sobh, this.mdrd});
  factory _GFRModel.fromJson(Map<String, dynamic> json) => _$GFRModelFromJson(json);

@override final  EquationModel? ckd;
@override final  EquationModel? sobh;
@override final  EquationModel? mdrd;

/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GFRModelCopyWith<_GFRModel> get copyWith => __$GFRModelCopyWithImpl<_GFRModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GFRModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GFRModel&&(identical(other.ckd, ckd) || other.ckd == ckd)&&(identical(other.sobh, sobh) || other.sobh == sobh)&&(identical(other.mdrd, mdrd) || other.mdrd == mdrd));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ckd,sobh,mdrd);
}

@override
String toString() {
    return 'GFRModel(ckd: $ckd, sobh: $sobh, mdrd: $mdrd)';
}


}

/// @nodoc
abstract mixin class _$GFRModelCopyWith<$Res> implements $GFRModelCopyWith<$Res> {
  factory _$GFRModelCopyWith(_GFRModel value, $Res Function(_GFRModel) _then) = __$GFRModelCopyWithImpl;
@override @useResult
$Res call({
 EquationModel? ckd, EquationModel? sobh, EquationModel? mdrd
});


@override $EquationModelCopyWith<$Res>? get ckd;@override $EquationModelCopyWith<$Res>? get sobh;@override $EquationModelCopyWith<$Res>? get mdrd;

}
/// @nodoc
class __$GFRModelCopyWithImpl<$Res>
    implements _$GFRModelCopyWith<$Res> {
  __$GFRModelCopyWithImpl(this._self, this._then);

  final _GFRModel _self;
  final $Res Function(_GFRModel) _then;

/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ckd = freezed,Object? sobh = freezed,Object? mdrd = freezed,}) {
  return _then(_GFRModel(
ckd: freezed == ckd ? _self.ckd : ckd // ignore: cast_nullable_to_non_nullable
as EquationModel?,sobh: freezed == sobh ? _self.sobh : sobh // ignore: cast_nullable_to_non_nullable
as EquationModel?,mdrd: freezed == mdrd ? _self.mdrd : mdrd // ignore: cast_nullable_to_non_nullable
as EquationModel?,
  ));
}

/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationModelCopyWith<$Res>? get ckd {
    if (_self.ckd == null) {
    return null;
  }

  return $EquationModelCopyWith<$Res>(_self.ckd!, (value) {
    return _then(_self.copyWith(ckd: value));
  });
}/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationModelCopyWith<$Res>? get sobh {
    if (_self.sobh == null) {
    return null;
  }

  return $EquationModelCopyWith<$Res>(_self.sobh!, (value) {
    return _then(_self.copyWith(sobh: value));
  });
}/// Create a copy of GFRModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationModelCopyWith<$Res>? get mdrd {
    if (_self.mdrd == null) {
    return null;
  }

  return $EquationModelCopyWith<$Res>(_self.mdrd!, (value) {
    return _then(_self.copyWith(mdrd: value));
  });
}
}


/// @nodoc
mixin _$EquationModel {

@JsonKey(name: 'current_GFR') EquationDataModel? get currentGFR;@JsonKey(name: 'basal_creatinine_GFR') EquationDataModel? get basalCreatinine;@JsonKey(name: 'creatinine_on_discharge_GFR') EquationDataModel? get creatinineOnDischarge;
/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EquationModelCopyWith<EquationModel> get copyWith => _$EquationModelCopyWithImpl<EquationModel>(this as EquationModel, _$identity);

  /// Serializes this EquationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EquationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EquationModel&&(identical(other.currentGFR, _this.currentGFR) || other.currentGFR == _this.currentGFR)&&(identical(other.basalCreatinine, _this.basalCreatinine) || other.basalCreatinine == _this.basalCreatinine)&&(identical(other.creatinineOnDischarge, _this.creatinineOnDischarge) || other.creatinineOnDischarge == _this.creatinineOnDischarge));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EquationModel;
  return Object.hash(runtimeType,_this.currentGFR,_this.basalCreatinine,_this.creatinineOnDischarge);
}

@override
String toString() {
  final _this = this as EquationModel;
  return 'EquationModel(currentGFR: ${_this.currentGFR}, basalCreatinine: ${_this.basalCreatinine}, creatinineOnDischarge: ${_this.creatinineOnDischarge})';
}


}

/// @nodoc
abstract mixin class $EquationModelCopyWith<$Res>  {
  factory $EquationModelCopyWith(EquationModel value, $Res Function(EquationModel) _then) = _$EquationModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_GFR') EquationDataModel? currentGFR,@JsonKey(name: 'basal_creatinine_GFR') EquationDataModel? basalCreatinine,@JsonKey(name: 'creatinine_on_discharge_GFR') EquationDataModel? creatinineOnDischarge
});


$EquationDataModelCopyWith<$Res>? get currentGFR;$EquationDataModelCopyWith<$Res>? get basalCreatinine;$EquationDataModelCopyWith<$Res>? get creatinineOnDischarge;

}
/// @nodoc
class _$EquationModelCopyWithImpl<$Res>
    implements $EquationModelCopyWith<$Res> {
  _$EquationModelCopyWithImpl(this._self, this._then);

  final EquationModel _self;
  final $Res Function(EquationModel) _then;

/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentGFR = freezed,Object? basalCreatinine = freezed,Object? creatinineOnDischarge = freezed,}) {
  return _then(EquationModel(
currentGFR: freezed == currentGFR ? _self.currentGFR : currentGFR // ignore: cast_nullable_to_non_nullable
as EquationDataModel?,basalCreatinine: freezed == basalCreatinine ? _self.basalCreatinine : basalCreatinine // ignore: cast_nullable_to_non_nullable
as EquationDataModel?,creatinineOnDischarge: freezed == creatinineOnDischarge ? _self.creatinineOnDischarge : creatinineOnDischarge // ignore: cast_nullable_to_non_nullable
as EquationDataModel?,
  ));
}
/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationDataModelCopyWith<$Res>? get currentGFR {
    if (_self.currentGFR == null) {
    return null;
  }

  return $EquationDataModelCopyWith<$Res>(_self.currentGFR!, (value) {
    return _then(_self.copyWith(currentGFR: value));
  });
}/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationDataModelCopyWith<$Res>? get basalCreatinine {
    if (_self.basalCreatinine == null) {
    return null;
  }

  return $EquationDataModelCopyWith<$Res>(_self.basalCreatinine!, (value) {
    return _then(_self.copyWith(basalCreatinine: value));
  });
}/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationDataModelCopyWith<$Res>? get creatinineOnDischarge {
    if (_self.creatinineOnDischarge == null) {
    return null;
  }

  return $EquationDataModelCopyWith<$Res>(_self.creatinineOnDischarge!, (value) {
    return _then(_self.copyWith(creatinineOnDischarge: value));
  });
}
}


/// Adds pattern-matching-related methods to [EquationModel].
extension EquationModelPatterns on EquationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EquationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EquationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EquationModel value)  $default,){
final _that = this;
switch (_that) {
case _EquationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EquationModel value)?  $default,){
final _that = this;
switch (_that) {
case _EquationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_GFR')  EquationDataModel? currentGFR, @JsonKey(name: 'basal_creatinine_GFR')  EquationDataModel? basalCreatinine, @JsonKey(name: 'creatinine_on_discharge_GFR')  EquationDataModel? creatinineOnDischarge)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EquationModel() when $default != null:
return $default(_that.currentGFR,_that.basalCreatinine,_that.creatinineOnDischarge);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_GFR')  EquationDataModel? currentGFR, @JsonKey(name: 'basal_creatinine_GFR')  EquationDataModel? basalCreatinine, @JsonKey(name: 'creatinine_on_discharge_GFR')  EquationDataModel? creatinineOnDischarge)  $default,) {final _that = this;
switch (_that) {
case _EquationModel():
return $default(_that.currentGFR,_that.basalCreatinine,_that.creatinineOnDischarge);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'current_GFR')  EquationDataModel? currentGFR, @JsonKey(name: 'basal_creatinine_GFR')  EquationDataModel? basalCreatinine, @JsonKey(name: 'creatinine_on_discharge_GFR')  EquationDataModel? creatinineOnDischarge)?  $default,) {final _that = this;
switch (_that) {
case _EquationModel() when $default != null:
return $default(_that.currentGFR,_that.basalCreatinine,_that.creatinineOnDischarge);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EquationModel implements EquationModel {
  const _EquationModel({@JsonKey(name: 'current_GFR') this.currentGFR, @JsonKey(name: 'basal_creatinine_GFR') this.basalCreatinine, @JsonKey(name: 'creatinine_on_discharge_GFR') this.creatinineOnDischarge});
  factory _EquationModel.fromJson(Map<String, dynamic> json) => _$EquationModelFromJson(json);

@override@JsonKey(name: 'current_GFR') final  EquationDataModel? currentGFR;
@override@JsonKey(name: 'basal_creatinine_GFR') final  EquationDataModel? basalCreatinine;
@override@JsonKey(name: 'creatinine_on_discharge_GFR') final  EquationDataModel? creatinineOnDischarge;

/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EquationModelCopyWith<_EquationModel> get copyWith => __$EquationModelCopyWithImpl<_EquationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EquationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EquationModel&&(identical(other.currentGFR, currentGFR) || other.currentGFR == currentGFR)&&(identical(other.basalCreatinine, basalCreatinine) || other.basalCreatinine == basalCreatinine)&&(identical(other.creatinineOnDischarge, creatinineOnDischarge) || other.creatinineOnDischarge == creatinineOnDischarge));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentGFR,basalCreatinine,creatinineOnDischarge);
}

@override
String toString() {
    return 'EquationModel(currentGFR: $currentGFR, basalCreatinine: $basalCreatinine, creatinineOnDischarge: $creatinineOnDischarge)';
}


}

/// @nodoc
abstract mixin class _$EquationModelCopyWith<$Res> implements $EquationModelCopyWith<$Res> {
  factory _$EquationModelCopyWith(_EquationModel value, $Res Function(_EquationModel) _then) = __$EquationModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_GFR') EquationDataModel? currentGFR,@JsonKey(name: 'basal_creatinine_GFR') EquationDataModel? basalCreatinine,@JsonKey(name: 'creatinine_on_discharge_GFR') EquationDataModel? creatinineOnDischarge
});


@override $EquationDataModelCopyWith<$Res>? get currentGFR;@override $EquationDataModelCopyWith<$Res>? get basalCreatinine;@override $EquationDataModelCopyWith<$Res>? get creatinineOnDischarge;

}
/// @nodoc
class __$EquationModelCopyWithImpl<$Res>
    implements _$EquationModelCopyWith<$Res> {
  __$EquationModelCopyWithImpl(this._self, this._then);

  final _EquationModel _self;
  final $Res Function(_EquationModel) _then;

/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentGFR = freezed,Object? basalCreatinine = freezed,Object? creatinineOnDischarge = freezed,}) {
  return _then(_EquationModel(
currentGFR: freezed == currentGFR ? _self.currentGFR : currentGFR // ignore: cast_nullable_to_non_nullable
as EquationDataModel?,basalCreatinine: freezed == basalCreatinine ? _self.basalCreatinine : basalCreatinine // ignore: cast_nullable_to_non_nullable
as EquationDataModel?,creatinineOnDischarge: freezed == creatinineOnDischarge ? _self.creatinineOnDischarge : creatinineOnDischarge // ignore: cast_nullable_to_non_nullable
as EquationDataModel?,
  ));
}

/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationDataModelCopyWith<$Res>? get currentGFR {
    if (_self.currentGFR == null) {
    return null;
  }

  return $EquationDataModelCopyWith<$Res>(_self.currentGFR!, (value) {
    return _then(_self.copyWith(currentGFR: value));
  });
}/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationDataModelCopyWith<$Res>? get basalCreatinine {
    if (_self.basalCreatinine == null) {
    return null;
  }

  return $EquationDataModelCopyWith<$Res>(_self.basalCreatinine!, (value) {
    return _then(_self.copyWith(basalCreatinine: value));
  });
}/// Create a copy of EquationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EquationDataModelCopyWith<$Res>? get creatinineOnDischarge {
    if (_self.creatinineOnDischarge == null) {
    return null;
  }

  return $EquationDataModelCopyWith<$Res>(_self.creatinineOnDischarge!, (value) {
    return _then(_self.copyWith(creatinineOnDischarge: value));
  });
}
}


/// @nodoc
mixin _$EquationDataModel {

 String? get localization; String? get value;
/// Create a copy of EquationDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EquationDataModelCopyWith<EquationDataModel> get copyWith => _$EquationDataModelCopyWithImpl<EquationDataModel>(this as EquationDataModel, _$identity);

  /// Serializes this EquationDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EquationDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EquationDataModel&&(identical(other.localization, _this.localization) || other.localization == _this.localization)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EquationDataModel;
  return Object.hash(runtimeType,_this.localization,_this.value);
}

@override
String toString() {
  final _this = this as EquationDataModel;
  return 'EquationDataModel(localization: ${_this.localization}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $EquationDataModelCopyWith<$Res>  {
  factory $EquationDataModelCopyWith(EquationDataModel value, $Res Function(EquationDataModel) _then) = _$EquationDataModelCopyWithImpl;
@useResult
$Res call({
 String? localization, String? value
});




}
/// @nodoc
class _$EquationDataModelCopyWithImpl<$Res>
    implements $EquationDataModelCopyWith<$Res> {
  _$EquationDataModelCopyWithImpl(this._self, this._then);

  final EquationDataModel _self;
  final $Res Function(EquationDataModel) _then;

/// Create a copy of EquationDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? localization = freezed,Object? value = freezed,}) {
  return _then(EquationDataModel(
localization: freezed == localization ? _self.localization : localization // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EquationDataModel].
extension EquationDataModelPatterns on EquationDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EquationDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EquationDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EquationDataModel value)  $default,){
final _that = this;
switch (_that) {
case _EquationDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EquationDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _EquationDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? localization,  String? value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EquationDataModel() when $default != null:
return $default(_that.localization,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? localization,  String? value)  $default,) {final _that = this;
switch (_that) {
case _EquationDataModel():
return $default(_that.localization,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? localization,  String? value)?  $default,) {final _that = this;
switch (_that) {
case _EquationDataModel() when $default != null:
return $default(_that.localization,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EquationDataModel implements EquationDataModel {
  const _EquationDataModel({this.localization, this.value});
  factory _EquationDataModel.fromJson(Map<String, dynamic> json) => _$EquationDataModelFromJson(json);

@override final  String? localization;
@override final  String? value;

/// Create a copy of EquationDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EquationDataModelCopyWith<_EquationDataModel> get copyWith => __$EquationDataModelCopyWithImpl<_EquationDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EquationDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EquationDataModel&&(identical(other.localization, localization) || other.localization == localization)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,localization,value);
}

@override
String toString() {
    return 'EquationDataModel(localization: $localization, value: $value)';
}


}

/// @nodoc
abstract mixin class _$EquationDataModelCopyWith<$Res> implements $EquationDataModelCopyWith<$Res> {
  factory _$EquationDataModelCopyWith(_EquationDataModel value, $Res Function(_EquationDataModel) _then) = __$EquationDataModelCopyWithImpl;
@override @useResult
$Res call({
 String? localization, String? value
});




}
/// @nodoc
class __$EquationDataModelCopyWithImpl<$Res>
    implements _$EquationDataModelCopyWith<$Res> {
  __$EquationDataModelCopyWithImpl(this._self, this._then);

  final _EquationDataModel _self;
  final $Res Function(_EquationDataModel) _then;

/// Create a copy of EquationDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? localization = freezed,Object? value = freezed,}) {
  return _then(_EquationDataModel(
localization: freezed == localization ? _self.localization : localization // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
