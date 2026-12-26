// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_current_doctor_consultation_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetCurrentDoctorConsultationModelResponse {

 String? get id;@JsonKey(name: 'doctor_id') String? get doctorId;@JsonKey(name: 'patient_id') String? get patientId;@JsonKey(name: 'doctor_fname') String? get doctorFirstName;@JsonKey(name: 'doctor_lname') String? get doctorLastName; String? get image; String? get workingplace;@JsonKey(name: 'isSyndicateCard') String? get isSyndicateCard;@JsonKey(name: 'patient_name') String? get patientName; String? get status;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;@JsonKey(name: 'consult_message') String? get consultMessage;@JsonKey(name: 'is_open') bool? get isOpen;/// v4: every asked doctor once; null from an older server.
@JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? get asked;@JsonKey(name: 'answered_count') int? get answeredCount;/// Answers this doctor has not read yet.
@JsonKey(name: 'new_answers') int? get newAnswers;
/// Create a copy of GetCurrentDoctorConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetCurrentDoctorConsultationModelResponseCopyWith<GetCurrentDoctorConsultationModelResponse> get copyWith => _$GetCurrentDoctorConsultationModelResponseCopyWithImpl<GetCurrentDoctorConsultationModelResponse>(this as GetCurrentDoctorConsultationModelResponse, _$identity);

  /// Serializes this GetCurrentDoctorConsultationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetCurrentDoctorConsultationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetCurrentDoctorConsultationModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.doctorId, _this.doctorId) || other.doctorId == _this.doctorId)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.doctorFirstName, _this.doctorFirstName) || other.doctorFirstName == _this.doctorFirstName)&&(identical(other.doctorLastName, _this.doctorLastName) || other.doctorLastName == _this.doctorLastName)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace)&&(identical(other.isSyndicateCard, _this.isSyndicateCard) || other.isSyndicateCard == _this.isSyndicateCard)&&(identical(other.patientName, _this.patientName) || other.patientName == _this.patientName)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.consultMessage, _this.consultMessage) || other.consultMessage == _this.consultMessage)&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen)&&const DeepCollectionEquality().equals(other.asked, _this.asked)&&(identical(other.answeredCount, _this.answeredCount) || other.answeredCount == _this.answeredCount)&&(identical(other.newAnswers, _this.newAnswers) || other.newAnswers == _this.newAnswers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetCurrentDoctorConsultationModelResponse;
  return Object.hash(runtimeType,_this.id,_this.doctorId,_this.patientId,_this.doctorFirstName,_this.doctorLastName,_this.image,_this.workingplace,_this.isSyndicateCard,_this.patientName,_this.status,_this.createdAt,_this.updatedAt,_this.consultMessage,_this.isOpen,const DeepCollectionEquality().hash(_this.asked),_this.answeredCount,_this.newAnswers);
}

@override
String toString() {
  final _this = this as GetCurrentDoctorConsultationModelResponse;
  return 'GetCurrentDoctorConsultationModelResponse(id: ${_this.id}, doctorId: ${_this.doctorId}, patientId: ${_this.patientId}, doctorFirstName: ${_this.doctorFirstName}, doctorLastName: ${_this.doctorLastName}, image: ${_this.image}, workingplace: ${_this.workingplace}, isSyndicateCard: ${_this.isSyndicateCard}, patientName: ${_this.patientName}, status: ${_this.status}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, consultMessage: ${_this.consultMessage}, isOpen: ${_this.isOpen}, asked: ${_this.asked}, answeredCount: ${_this.answeredCount}, newAnswers: ${_this.newAnswers})';
}


}

/// @nodoc
abstract mixin class $GetCurrentDoctorConsultationModelResponseCopyWith<$Res>  {
  factory $GetCurrentDoctorConsultationModelResponseCopyWith(GetCurrentDoctorConsultationModelResponse value, $Res Function(GetCurrentDoctorConsultationModelResponse) _then) = _$GetCurrentDoctorConsultationModelResponseCopyWithImpl;
@useResult
$Res call({
 String? id,@JsonKey(name: 'doctor_id') String? doctorId,@JsonKey(name: 'patient_id') String? patientId,@JsonKey(name: 'doctor_fname') String? doctorFirstName,@JsonKey(name: 'doctor_lname') String? doctorLastName, String? image, String? workingplace,@JsonKey(name: 'isSyndicateCard') String? isSyndicateCard,@JsonKey(name: 'patient_name') String? patientName, String? status,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'consult_message') String? consultMessage,@JsonKey(name: 'is_open') bool? isOpen,@JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? asked,@JsonKey(name: 'answered_count') int? answeredCount,@JsonKey(name: 'new_answers') int? newAnswers
});




}
/// @nodoc
class _$GetCurrentDoctorConsultationModelResponseCopyWithImpl<$Res>
    implements $GetCurrentDoctorConsultationModelResponseCopyWith<$Res> {
  _$GetCurrentDoctorConsultationModelResponseCopyWithImpl(this._self, this._then);

  final GetCurrentDoctorConsultationModelResponse _self;
  final $Res Function(GetCurrentDoctorConsultationModelResponse) _then;

/// Create a copy of GetCurrentDoctorConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? doctorId = freezed,Object? patientId = freezed,Object? doctorFirstName = freezed,Object? doctorLastName = freezed,Object? image = freezed,Object? workingplace = freezed,Object? isSyndicateCard = freezed,Object? patientName = freezed,Object? status = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? consultMessage = freezed,Object? isOpen = freezed,Object? asked = freezed,Object? answeredCount = freezed,Object? newAnswers = freezed,}) {
  return _then(GetCurrentDoctorConsultationModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as String?,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String?,doctorFirstName: freezed == doctorFirstName ? _self.doctorFirstName : doctorFirstName // ignore: cast_nullable_to_non_nullable
as String?,doctorLastName: freezed == doctorLastName ? _self.doctorLastName : doctorLastName // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCard: freezed == isSyndicateCard ? _self.isSyndicateCard : isSyndicateCard // ignore: cast_nullable_to_non_nullable
as String?,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,consultMessage: freezed == consultMessage ? _self.consultMessage : consultMessage // ignore: cast_nullable_to_non_nullable
as String?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,asked: freezed == asked ? _self.asked : asked // ignore: cast_nullable_to_non_nullable
as List<AskedDoctor>?,answeredCount: freezed == answeredCount ? _self.answeredCount : answeredCount // ignore: cast_nullable_to_non_nullable
as int?,newAnswers: freezed == newAnswers ? _self.newAnswers : newAnswers // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetCurrentDoctorConsultationModelResponse].
extension GetCurrentDoctorConsultationModelResponsePatterns on GetCurrentDoctorConsultationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetCurrentDoctorConsultationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetCurrentDoctorConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetCurrentDoctorConsultationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetCurrentDoctorConsultationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetCurrentDoctorConsultationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetCurrentDoctorConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id, @JsonKey(name: 'doctor_id')  String? doctorId, @JsonKey(name: 'patient_id')  String? patientId, @JsonKey(name: 'doctor_fname')  String? doctorFirstName, @JsonKey(name: 'doctor_lname')  String? doctorLastName,  String? image,  String? workingplace, @JsonKey(name: 'isSyndicateCard')  String? isSyndicateCard, @JsonKey(name: 'patient_name')  String? patientName,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'consult_message')  String? consultMessage, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(fromJson: AskedDoctor.listFromJson)  List<AskedDoctor>? asked, @JsonKey(name: 'answered_count')  int? answeredCount, @JsonKey(name: 'new_answers')  int? newAnswers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetCurrentDoctorConsultationModelResponse() when $default != null:
return $default(_that.id,_that.doctorId,_that.patientId,_that.doctorFirstName,_that.doctorLastName,_that.image,_that.workingplace,_that.isSyndicateCard,_that.patientName,_that.status,_that.createdAt,_that.updatedAt,_that.consultMessage,_that.isOpen,_that.asked,_that.answeredCount,_that.newAnswers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id, @JsonKey(name: 'doctor_id')  String? doctorId, @JsonKey(name: 'patient_id')  String? patientId, @JsonKey(name: 'doctor_fname')  String? doctorFirstName, @JsonKey(name: 'doctor_lname')  String? doctorLastName,  String? image,  String? workingplace, @JsonKey(name: 'isSyndicateCard')  String? isSyndicateCard, @JsonKey(name: 'patient_name')  String? patientName,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'consult_message')  String? consultMessage, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(fromJson: AskedDoctor.listFromJson)  List<AskedDoctor>? asked, @JsonKey(name: 'answered_count')  int? answeredCount, @JsonKey(name: 'new_answers')  int? newAnswers)  $default,) {final _that = this;
switch (_that) {
case _GetCurrentDoctorConsultationModelResponse():
return $default(_that.id,_that.doctorId,_that.patientId,_that.doctorFirstName,_that.doctorLastName,_that.image,_that.workingplace,_that.isSyndicateCard,_that.patientName,_that.status,_that.createdAt,_that.updatedAt,_that.consultMessage,_that.isOpen,_that.asked,_that.answeredCount,_that.newAnswers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id, @JsonKey(name: 'doctor_id')  String? doctorId, @JsonKey(name: 'patient_id')  String? patientId, @JsonKey(name: 'doctor_fname')  String? doctorFirstName, @JsonKey(name: 'doctor_lname')  String? doctorLastName,  String? image,  String? workingplace, @JsonKey(name: 'isSyndicateCard')  String? isSyndicateCard, @JsonKey(name: 'patient_name')  String? patientName,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'consult_message')  String? consultMessage, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(fromJson: AskedDoctor.listFromJson)  List<AskedDoctor>? asked, @JsonKey(name: 'answered_count')  int? answeredCount, @JsonKey(name: 'new_answers')  int? newAnswers)?  $default,) {final _that = this;
switch (_that) {
case _GetCurrentDoctorConsultationModelResponse() when $default != null:
return $default(_that.id,_that.doctorId,_that.patientId,_that.doctorFirstName,_that.doctorLastName,_that.image,_that.workingplace,_that.isSyndicateCard,_that.patientName,_that.status,_that.createdAt,_that.updatedAt,_that.consultMessage,_that.isOpen,_that.asked,_that.answeredCount,_that.newAnswers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetCurrentDoctorConsultationModelResponse implements GetCurrentDoctorConsultationModelResponse {
  const _GetCurrentDoctorConsultationModelResponse({this.id, @JsonKey(name: 'doctor_id') this.doctorId, @JsonKey(name: 'patient_id') this.patientId, @JsonKey(name: 'doctor_fname') this.doctorFirstName, @JsonKey(name: 'doctor_lname') this.doctorLastName, this.image, this.workingplace, @JsonKey(name: 'isSyndicateCard') this.isSyndicateCard, @JsonKey(name: 'patient_name') this.patientName, this.status, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'consult_message') this.consultMessage, @JsonKey(name: 'is_open') this.isOpen, @JsonKey(fromJson: AskedDoctor.listFromJson)  List<AskedDoctor>? asked, @JsonKey(name: 'answered_count') this.answeredCount, @JsonKey(name: 'new_answers') this.newAnswers}): _asked = asked;
  factory _GetCurrentDoctorConsultationModelResponse.fromJson(Map<String, dynamic> json) => _$GetCurrentDoctorConsultationModelResponseFromJson(json);

@override final  String? id;
@override@JsonKey(name: 'doctor_id') final  String? doctorId;
@override@JsonKey(name: 'patient_id') final  String? patientId;
@override@JsonKey(name: 'doctor_fname') final  String? doctorFirstName;
@override@JsonKey(name: 'doctor_lname') final  String? doctorLastName;
@override final  String? image;
@override final  String? workingplace;
@override@JsonKey(name: 'isSyndicateCard') final  String? isSyndicateCard;
@override@JsonKey(name: 'patient_name') final  String? patientName;
@override final  String? status;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override@JsonKey(name: 'consult_message') final  String? consultMessage;
@override@JsonKey(name: 'is_open') final  bool? isOpen;
/// v4: every asked doctor once; null from an older server.
 final  List<AskedDoctor>? _asked;
/// v4: every asked doctor once; null from an older server.
@override@JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? get asked {
  final value = _asked;
  if (value == null) return null;
  if (_asked is EqualUnmodifiableListView) return _asked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'answered_count') final  int? answeredCount;
/// Answers this doctor has not read yet.
@override@JsonKey(name: 'new_answers') final  int? newAnswers;

/// Create a copy of GetCurrentDoctorConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetCurrentDoctorConsultationModelResponseCopyWith<_GetCurrentDoctorConsultationModelResponse> get copyWith => __$GetCurrentDoctorConsultationModelResponseCopyWithImpl<_GetCurrentDoctorConsultationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetCurrentDoctorConsultationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetCurrentDoctorConsultationModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.doctorId, doctorId) || other.doctorId == doctorId)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.doctorFirstName, doctorFirstName) || other.doctorFirstName == doctorFirstName)&&(identical(other.doctorLastName, doctorLastName) || other.doctorLastName == doctorLastName)&&(identical(other.image, image) || other.image == image)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace)&&(identical(other.isSyndicateCard, isSyndicateCard) || other.isSyndicateCard == isSyndicateCard)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.consultMessage, consultMessage) || other.consultMessage == consultMessage)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&const DeepCollectionEquality().equals(other.asked, _asked)&&(identical(other.answeredCount, answeredCount) || other.answeredCount == answeredCount)&&(identical(other.newAnswers, newAnswers) || other.newAnswers == newAnswers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,doctorId,patientId,doctorFirstName,doctorLastName,image,workingplace,isSyndicateCard,patientName,status,createdAt,updatedAt,consultMessage,isOpen,const DeepCollectionEquality().hash(_asked),answeredCount,newAnswers);
}

@override
String toString() {
    return 'GetCurrentDoctorConsultationModelResponse(id: $id, doctorId: $doctorId, patientId: $patientId, doctorFirstName: $doctorFirstName, doctorLastName: $doctorLastName, image: $image, workingplace: $workingplace, isSyndicateCard: $isSyndicateCard, patientName: $patientName, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, consultMessage: $consultMessage, isOpen: $isOpen, asked: $asked, answeredCount: $answeredCount, newAnswers: $newAnswers)';
}


}

/// @nodoc
abstract mixin class _$GetCurrentDoctorConsultationModelResponseCopyWith<$Res> implements $GetCurrentDoctorConsultationModelResponseCopyWith<$Res> {
  factory _$GetCurrentDoctorConsultationModelResponseCopyWith(_GetCurrentDoctorConsultationModelResponse value, $Res Function(_GetCurrentDoctorConsultationModelResponse) _then) = __$GetCurrentDoctorConsultationModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? id,@JsonKey(name: 'doctor_id') String? doctorId,@JsonKey(name: 'patient_id') String? patientId,@JsonKey(name: 'doctor_fname') String? doctorFirstName,@JsonKey(name: 'doctor_lname') String? doctorLastName, String? image, String? workingplace,@JsonKey(name: 'isSyndicateCard') String? isSyndicateCard,@JsonKey(name: 'patient_name') String? patientName, String? status,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'consult_message') String? consultMessage,@JsonKey(name: 'is_open') bool? isOpen,@JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? asked,@JsonKey(name: 'answered_count') int? answeredCount,@JsonKey(name: 'new_answers') int? newAnswers
});




}
/// @nodoc
class __$GetCurrentDoctorConsultationModelResponseCopyWithImpl<$Res>
    implements _$GetCurrentDoctorConsultationModelResponseCopyWith<$Res> {
  __$GetCurrentDoctorConsultationModelResponseCopyWithImpl(this._self, this._then);

  final _GetCurrentDoctorConsultationModelResponse _self;
  final $Res Function(_GetCurrentDoctorConsultationModelResponse) _then;

/// Create a copy of GetCurrentDoctorConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? doctorId = freezed,Object? patientId = freezed,Object? doctorFirstName = freezed,Object? doctorLastName = freezed,Object? image = freezed,Object? workingplace = freezed,Object? isSyndicateCard = freezed,Object? patientName = freezed,Object? status = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? consultMessage = freezed,Object? isOpen = freezed,Object? asked = freezed,Object? answeredCount = freezed,Object? newAnswers = freezed,}) {
  return _then(_GetCurrentDoctorConsultationModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as String?,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String?,doctorFirstName: freezed == doctorFirstName ? _self.doctorFirstName : doctorFirstName // ignore: cast_nullable_to_non_nullable
as String?,doctorLastName: freezed == doctorLastName ? _self.doctorLastName : doctorLastName // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCard: freezed == isSyndicateCard ? _self.isSyndicateCard : isSyndicateCard // ignore: cast_nullable_to_non_nullable
as String?,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,consultMessage: freezed == consultMessage ? _self.consultMessage : consultMessage // ignore: cast_nullable_to_non_nullable
as String?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,asked: freezed == asked ? _self._asked : asked // ignore: cast_nullable_to_non_nullable
as List<AskedDoctor>?,answeredCount: freezed == answeredCount ? _self.answeredCount : answeredCount // ignore: cast_nullable_to_non_nullable
as int?,newAnswers: freezed == newAnswers ? _self.newAnswers : newAnswers // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
