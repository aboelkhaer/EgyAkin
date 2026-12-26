// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_consultation_details_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetConsultationDetailsModelResponse {

 String? get id;@JsonKey(name: 'doctor_id') String? get doctorId;@JsonKey(name: 'patient_id') String? get patientId;@JsonKey(name: 'consult_message') String? get consultMessage; String? get status;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;@JsonKey(name: 'patient_name') String? get patientName;@JsonKey(name: 'doctor_fname') String? get doctorFirstName;@JsonKey(name: 'doctor_lname') String? get doctorLastName;@JsonKey(name: 'patient_info') PatientHomeDataModel? get patientModel; List<DoctorsConsultationDetailsModelResponse>? get consultationDoctors;@JsonKey(name: 'is_open') bool? get isOpen;/// Whether the server takes a reply from this doctor.
@JsonKey(name: 'can_reply') bool? get canReply;/// Whether the patient's file still opens for this doctor.
@JsonKey(name: 'file_open') bool? get fileOpen;/// The last day it does, after the consultation closed (yyyy-mm-dd).
@JsonKey(name: 'file_open_until') String? get fileOpenUntil;/// v4: every asked doctor once; null from an older server.
@JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? get asked;/// The patient's last numbers and medicines, beside the question.
@JsonKey(name: 'patient_numbers', fromJson: ConsultationNumbers.fromJson, toJson: ConsultationNumbers.toJsonOrNull) ConsultationNumbers? get patientNumbers;/// Whether an outcome is recorded: its tab is shown only then.
@JsonKey(name: 'has_outcome') bool? get hasOutcome;
/// Create a copy of GetConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetConsultationDetailsModelResponseCopyWith<GetConsultationDetailsModelResponse> get copyWith => _$GetConsultationDetailsModelResponseCopyWithImpl<GetConsultationDetailsModelResponse>(this as GetConsultationDetailsModelResponse, _$identity);

  /// Serializes this GetConsultationDetailsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetConsultationDetailsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetConsultationDetailsModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.doctorId, _this.doctorId) || other.doctorId == _this.doctorId)&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.consultMessage, _this.consultMessage) || other.consultMessage == _this.consultMessage)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.patientName, _this.patientName) || other.patientName == _this.patientName)&&(identical(other.doctorFirstName, _this.doctorFirstName) || other.doctorFirstName == _this.doctorFirstName)&&(identical(other.doctorLastName, _this.doctorLastName) || other.doctorLastName == _this.doctorLastName)&&(identical(other.patientModel, _this.patientModel) || other.patientModel == _this.patientModel)&&const DeepCollectionEquality().equals(other.consultationDoctors, _this.consultationDoctors)&&(identical(other.isOpen, _this.isOpen) || other.isOpen == _this.isOpen)&&(identical(other.canReply, _this.canReply) || other.canReply == _this.canReply)&&(identical(other.fileOpen, _this.fileOpen) || other.fileOpen == _this.fileOpen)&&(identical(other.fileOpenUntil, _this.fileOpenUntil) || other.fileOpenUntil == _this.fileOpenUntil)&&const DeepCollectionEquality().equals(other.asked, _this.asked)&&(identical(other.patientNumbers, _this.patientNumbers) || other.patientNumbers == _this.patientNumbers)&&(identical(other.hasOutcome, _this.hasOutcome) || other.hasOutcome == _this.hasOutcome));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetConsultationDetailsModelResponse;
  return Object.hashAll([runtimeType,_this.id,_this.doctorId,_this.patientId,_this.consultMessage,_this.status,_this.createdAt,_this.updatedAt,_this.patientName,_this.doctorFirstName,_this.doctorLastName,_this.patientModel,const DeepCollectionEquality().hash(_this.consultationDoctors),_this.isOpen,_this.canReply,_this.fileOpen,_this.fileOpenUntil,const DeepCollectionEquality().hash(_this.asked),_this.patientNumbers,_this.hasOutcome]);
}

@override
String toString() {
  final _this = this as GetConsultationDetailsModelResponse;
  return 'GetConsultationDetailsModelResponse(id: ${_this.id}, doctorId: ${_this.doctorId}, patientId: ${_this.patientId}, consultMessage: ${_this.consultMessage}, status: ${_this.status}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, patientName: ${_this.patientName}, doctorFirstName: ${_this.doctorFirstName}, doctorLastName: ${_this.doctorLastName}, patientModel: ${_this.patientModel}, consultationDoctors: ${_this.consultationDoctors}, isOpen: ${_this.isOpen}, canReply: ${_this.canReply}, fileOpen: ${_this.fileOpen}, fileOpenUntil: ${_this.fileOpenUntil}, asked: ${_this.asked}, patientNumbers: ${_this.patientNumbers}, hasOutcome: ${_this.hasOutcome})';
}


}

/// @nodoc
abstract mixin class $GetConsultationDetailsModelResponseCopyWith<$Res>  {
  factory $GetConsultationDetailsModelResponseCopyWith(GetConsultationDetailsModelResponse value, $Res Function(GetConsultationDetailsModelResponse) _then) = _$GetConsultationDetailsModelResponseCopyWithImpl;
@useResult
$Res call({
 String? id,@JsonKey(name: 'doctor_id') String? doctorId,@JsonKey(name: 'patient_id') String? patientId,@JsonKey(name: 'consult_message') String? consultMessage, String? status,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'patient_name') String? patientName,@JsonKey(name: 'doctor_fname') String? doctorFirstName,@JsonKey(name: 'doctor_lname') String? doctorLastName,@JsonKey(name: 'patient_info') PatientHomeDataModel? patientModel, List<DoctorsConsultationDetailsModelResponse>? consultationDoctors,@JsonKey(name: 'is_open') bool? isOpen,@JsonKey(name: 'can_reply') bool? canReply,@JsonKey(name: 'file_open') bool? fileOpen,@JsonKey(name: 'file_open_until') String? fileOpenUntil,@JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? asked,@JsonKey(name: 'patient_numbers', fromJson: ConsultationNumbers.fromJson, toJson: ConsultationNumbers.toJsonOrNull) ConsultationNumbers? patientNumbers,@JsonKey(name: 'has_outcome') bool? hasOutcome
});


$PatientHomeDataModelCopyWith<$Res>? get patientModel;

}
/// @nodoc
class _$GetConsultationDetailsModelResponseCopyWithImpl<$Res>
    implements $GetConsultationDetailsModelResponseCopyWith<$Res> {
  _$GetConsultationDetailsModelResponseCopyWithImpl(this._self, this._then);

  final GetConsultationDetailsModelResponse _self;
  final $Res Function(GetConsultationDetailsModelResponse) _then;

/// Create a copy of GetConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? doctorId = freezed,Object? patientId = freezed,Object? consultMessage = freezed,Object? status = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? patientName = freezed,Object? doctorFirstName = freezed,Object? doctorLastName = freezed,Object? patientModel = freezed,Object? consultationDoctors = freezed,Object? isOpen = freezed,Object? canReply = freezed,Object? fileOpen = freezed,Object? fileOpenUntil = freezed,Object? asked = freezed,Object? patientNumbers = freezed,Object? hasOutcome = freezed,}) {
  return _then(GetConsultationDetailsModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as String?,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String?,consultMessage: freezed == consultMessage ? _self.consultMessage : consultMessage // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,doctorFirstName: freezed == doctorFirstName ? _self.doctorFirstName : doctorFirstName // ignore: cast_nullable_to_non_nullable
as String?,doctorLastName: freezed == doctorLastName ? _self.doctorLastName : doctorLastName // ignore: cast_nullable_to_non_nullable
as String?,patientModel: freezed == patientModel ? _self.patientModel : patientModel // ignore: cast_nullable_to_non_nullable
as PatientHomeDataModel?,consultationDoctors: freezed == consultationDoctors ? _self.consultationDoctors : consultationDoctors // ignore: cast_nullable_to_non_nullable
as List<DoctorsConsultationDetailsModelResponse>?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,canReply: freezed == canReply ? _self.canReply : canReply // ignore: cast_nullable_to_non_nullable
as bool?,fileOpen: freezed == fileOpen ? _self.fileOpen : fileOpen // ignore: cast_nullable_to_non_nullable
as bool?,fileOpenUntil: freezed == fileOpenUntil ? _self.fileOpenUntil : fileOpenUntil // ignore: cast_nullable_to_non_nullable
as String?,asked: freezed == asked ? _self.asked : asked // ignore: cast_nullable_to_non_nullable
as List<AskedDoctor>?,patientNumbers: freezed == patientNumbers ? _self.patientNumbers : patientNumbers // ignore: cast_nullable_to_non_nullable
as ConsultationNumbers?,hasOutcome: freezed == hasOutcome ? _self.hasOutcome : hasOutcome // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of GetConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PatientHomeDataModelCopyWith<$Res>? get patientModel {
    if (_self.patientModel == null) {
    return null;
  }

  return $PatientHomeDataModelCopyWith<$Res>(_self.patientModel!, (value) {
    return _then(_self.copyWith(patientModel: value));
  });
}
}


/// Adds pattern-matching-related methods to [GetConsultationDetailsModelResponse].
extension GetConsultationDetailsModelResponsePatterns on GetConsultationDetailsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetConsultationDetailsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetConsultationDetailsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetConsultationDetailsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetConsultationDetailsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetConsultationDetailsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetConsultationDetailsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id, @JsonKey(name: 'doctor_id')  String? doctorId, @JsonKey(name: 'patient_id')  String? patientId, @JsonKey(name: 'consult_message')  String? consultMessage,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'patient_name')  String? patientName, @JsonKey(name: 'doctor_fname')  String? doctorFirstName, @JsonKey(name: 'doctor_lname')  String? doctorLastName, @JsonKey(name: 'patient_info')  PatientHomeDataModel? patientModel,  List<DoctorsConsultationDetailsModelResponse>? consultationDoctors, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(name: 'can_reply')  bool? canReply, @JsonKey(name: 'file_open')  bool? fileOpen, @JsonKey(name: 'file_open_until')  String? fileOpenUntil, @JsonKey(fromJson: AskedDoctor.listFromJson)  List<AskedDoctor>? asked, @JsonKey(name: 'patient_numbers', fromJson: ConsultationNumbers.fromJson, toJson: ConsultationNumbers.toJsonOrNull)  ConsultationNumbers? patientNumbers, @JsonKey(name: 'has_outcome')  bool? hasOutcome)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetConsultationDetailsModelResponse() when $default != null:
return $default(_that.id,_that.doctorId,_that.patientId,_that.consultMessage,_that.status,_that.createdAt,_that.updatedAt,_that.patientName,_that.doctorFirstName,_that.doctorLastName,_that.patientModel,_that.consultationDoctors,_that.isOpen,_that.canReply,_that.fileOpen,_that.fileOpenUntil,_that.asked,_that.patientNumbers,_that.hasOutcome);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id, @JsonKey(name: 'doctor_id')  String? doctorId, @JsonKey(name: 'patient_id')  String? patientId, @JsonKey(name: 'consult_message')  String? consultMessage,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'patient_name')  String? patientName, @JsonKey(name: 'doctor_fname')  String? doctorFirstName, @JsonKey(name: 'doctor_lname')  String? doctorLastName, @JsonKey(name: 'patient_info')  PatientHomeDataModel? patientModel,  List<DoctorsConsultationDetailsModelResponse>? consultationDoctors, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(name: 'can_reply')  bool? canReply, @JsonKey(name: 'file_open')  bool? fileOpen, @JsonKey(name: 'file_open_until')  String? fileOpenUntil, @JsonKey(fromJson: AskedDoctor.listFromJson)  List<AskedDoctor>? asked, @JsonKey(name: 'patient_numbers', fromJson: ConsultationNumbers.fromJson, toJson: ConsultationNumbers.toJsonOrNull)  ConsultationNumbers? patientNumbers, @JsonKey(name: 'has_outcome')  bool? hasOutcome)  $default,) {final _that = this;
switch (_that) {
case _GetConsultationDetailsModelResponse():
return $default(_that.id,_that.doctorId,_that.patientId,_that.consultMessage,_that.status,_that.createdAt,_that.updatedAt,_that.patientName,_that.doctorFirstName,_that.doctorLastName,_that.patientModel,_that.consultationDoctors,_that.isOpen,_that.canReply,_that.fileOpen,_that.fileOpenUntil,_that.asked,_that.patientNumbers,_that.hasOutcome);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id, @JsonKey(name: 'doctor_id')  String? doctorId, @JsonKey(name: 'patient_id')  String? patientId, @JsonKey(name: 'consult_message')  String? consultMessage,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'patient_name')  String? patientName, @JsonKey(name: 'doctor_fname')  String? doctorFirstName, @JsonKey(name: 'doctor_lname')  String? doctorLastName, @JsonKey(name: 'patient_info')  PatientHomeDataModel? patientModel,  List<DoctorsConsultationDetailsModelResponse>? consultationDoctors, @JsonKey(name: 'is_open')  bool? isOpen, @JsonKey(name: 'can_reply')  bool? canReply, @JsonKey(name: 'file_open')  bool? fileOpen, @JsonKey(name: 'file_open_until')  String? fileOpenUntil, @JsonKey(fromJson: AskedDoctor.listFromJson)  List<AskedDoctor>? asked, @JsonKey(name: 'patient_numbers', fromJson: ConsultationNumbers.fromJson, toJson: ConsultationNumbers.toJsonOrNull)  ConsultationNumbers? patientNumbers, @JsonKey(name: 'has_outcome')  bool? hasOutcome)?  $default,) {final _that = this;
switch (_that) {
case _GetConsultationDetailsModelResponse() when $default != null:
return $default(_that.id,_that.doctorId,_that.patientId,_that.consultMessage,_that.status,_that.createdAt,_that.updatedAt,_that.patientName,_that.doctorFirstName,_that.doctorLastName,_that.patientModel,_that.consultationDoctors,_that.isOpen,_that.canReply,_that.fileOpen,_that.fileOpenUntil,_that.asked,_that.patientNumbers,_that.hasOutcome);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetConsultationDetailsModelResponse implements GetConsultationDetailsModelResponse {
  const _GetConsultationDetailsModelResponse({this.id, @JsonKey(name: 'doctor_id') this.doctorId, @JsonKey(name: 'patient_id') this.patientId, @JsonKey(name: 'consult_message') this.consultMessage, this.status, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'patient_name') this.patientName, @JsonKey(name: 'doctor_fname') this.doctorFirstName, @JsonKey(name: 'doctor_lname') this.doctorLastName, @JsonKey(name: 'patient_info') this.patientModel,  List<DoctorsConsultationDetailsModelResponse>? consultationDoctors, @JsonKey(name: 'is_open') this.isOpen, @JsonKey(name: 'can_reply') this.canReply, @JsonKey(name: 'file_open') this.fileOpen, @JsonKey(name: 'file_open_until') this.fileOpenUntil, @JsonKey(fromJson: AskedDoctor.listFromJson)  List<AskedDoctor>? asked, @JsonKey(name: 'patient_numbers', fromJson: ConsultationNumbers.fromJson, toJson: ConsultationNumbers.toJsonOrNull) this.patientNumbers, @JsonKey(name: 'has_outcome') this.hasOutcome}): _consultationDoctors = consultationDoctors,_asked = asked;
  factory _GetConsultationDetailsModelResponse.fromJson(Map<String, dynamic> json) => _$GetConsultationDetailsModelResponseFromJson(json);

@override final  String? id;
@override@JsonKey(name: 'doctor_id') final  String? doctorId;
@override@JsonKey(name: 'patient_id') final  String? patientId;
@override@JsonKey(name: 'consult_message') final  String? consultMessage;
@override final  String? status;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override@JsonKey(name: 'patient_name') final  String? patientName;
@override@JsonKey(name: 'doctor_fname') final  String? doctorFirstName;
@override@JsonKey(name: 'doctor_lname') final  String? doctorLastName;
@override@JsonKey(name: 'patient_info') final  PatientHomeDataModel? patientModel;
 final  List<DoctorsConsultationDetailsModelResponse>? _consultationDoctors;
@override List<DoctorsConsultationDetailsModelResponse>? get consultationDoctors {
  final value = _consultationDoctors;
  if (value == null) return null;
  if (_consultationDoctors is EqualUnmodifiableListView) return _consultationDoctors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'is_open') final  bool? isOpen;
/// Whether the server takes a reply from this doctor.
@override@JsonKey(name: 'can_reply') final  bool? canReply;
/// Whether the patient's file still opens for this doctor.
@override@JsonKey(name: 'file_open') final  bool? fileOpen;
/// The last day it does, after the consultation closed (yyyy-mm-dd).
@override@JsonKey(name: 'file_open_until') final  String? fileOpenUntil;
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

/// The patient's last numbers and medicines, beside the question.
@override@JsonKey(name: 'patient_numbers', fromJson: ConsultationNumbers.fromJson, toJson: ConsultationNumbers.toJsonOrNull) final  ConsultationNumbers? patientNumbers;
/// Whether an outcome is recorded: its tab is shown only then.
@override@JsonKey(name: 'has_outcome') final  bool? hasOutcome;

/// Create a copy of GetConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetConsultationDetailsModelResponseCopyWith<_GetConsultationDetailsModelResponse> get copyWith => __$GetConsultationDetailsModelResponseCopyWithImpl<_GetConsultationDetailsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetConsultationDetailsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetConsultationDetailsModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.doctorId, doctorId) || other.doctorId == doctorId)&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.consultMessage, consultMessage) || other.consultMessage == consultMessage)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.patientName, patientName) || other.patientName == patientName)&&(identical(other.doctorFirstName, doctorFirstName) || other.doctorFirstName == doctorFirstName)&&(identical(other.doctorLastName, doctorLastName) || other.doctorLastName == doctorLastName)&&(identical(other.patientModel, patientModel) || other.patientModel == patientModel)&&const DeepCollectionEquality().equals(other.consultationDoctors, _consultationDoctors)&&(identical(other.isOpen, isOpen) || other.isOpen == isOpen)&&(identical(other.canReply, canReply) || other.canReply == canReply)&&(identical(other.fileOpen, fileOpen) || other.fileOpen == fileOpen)&&(identical(other.fileOpenUntil, fileOpenUntil) || other.fileOpenUntil == fileOpenUntil)&&const DeepCollectionEquality().equals(other.asked, _asked)&&(identical(other.patientNumbers, patientNumbers) || other.patientNumbers == patientNumbers)&&(identical(other.hasOutcome, hasOutcome) || other.hasOutcome == hasOutcome));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,doctorId,patientId,consultMessage,status,createdAt,updatedAt,patientName,doctorFirstName,doctorLastName,patientModel,const DeepCollectionEquality().hash(_consultationDoctors),isOpen,canReply,fileOpen,fileOpenUntil,const DeepCollectionEquality().hash(_asked),patientNumbers,hasOutcome]);
}

@override
String toString() {
    return 'GetConsultationDetailsModelResponse(id: $id, doctorId: $doctorId, patientId: $patientId, consultMessage: $consultMessage, status: $status, createdAt: $createdAt, updatedAt: $updatedAt, patientName: $patientName, doctorFirstName: $doctorFirstName, doctorLastName: $doctorLastName, patientModel: $patientModel, consultationDoctors: $consultationDoctors, isOpen: $isOpen, canReply: $canReply, fileOpen: $fileOpen, fileOpenUntil: $fileOpenUntil, asked: $asked, patientNumbers: $patientNumbers, hasOutcome: $hasOutcome)';
}


}

/// @nodoc
abstract mixin class _$GetConsultationDetailsModelResponseCopyWith<$Res> implements $GetConsultationDetailsModelResponseCopyWith<$Res> {
  factory _$GetConsultationDetailsModelResponseCopyWith(_GetConsultationDetailsModelResponse value, $Res Function(_GetConsultationDetailsModelResponse) _then) = __$GetConsultationDetailsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? id,@JsonKey(name: 'doctor_id') String? doctorId,@JsonKey(name: 'patient_id') String? patientId,@JsonKey(name: 'consult_message') String? consultMessage, String? status,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'patient_name') String? patientName,@JsonKey(name: 'doctor_fname') String? doctorFirstName,@JsonKey(name: 'doctor_lname') String? doctorLastName,@JsonKey(name: 'patient_info') PatientHomeDataModel? patientModel, List<DoctorsConsultationDetailsModelResponse>? consultationDoctors,@JsonKey(name: 'is_open') bool? isOpen,@JsonKey(name: 'can_reply') bool? canReply,@JsonKey(name: 'file_open') bool? fileOpen,@JsonKey(name: 'file_open_until') String? fileOpenUntil,@JsonKey(fromJson: AskedDoctor.listFromJson) List<AskedDoctor>? asked,@JsonKey(name: 'patient_numbers', fromJson: ConsultationNumbers.fromJson, toJson: ConsultationNumbers.toJsonOrNull) ConsultationNumbers? patientNumbers,@JsonKey(name: 'has_outcome') bool? hasOutcome
});


@override $PatientHomeDataModelCopyWith<$Res>? get patientModel;

}
/// @nodoc
class __$GetConsultationDetailsModelResponseCopyWithImpl<$Res>
    implements _$GetConsultationDetailsModelResponseCopyWith<$Res> {
  __$GetConsultationDetailsModelResponseCopyWithImpl(this._self, this._then);

  final _GetConsultationDetailsModelResponse _self;
  final $Res Function(_GetConsultationDetailsModelResponse) _then;

/// Create a copy of GetConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? doctorId = freezed,Object? patientId = freezed,Object? consultMessage = freezed,Object? status = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? patientName = freezed,Object? doctorFirstName = freezed,Object? doctorLastName = freezed,Object? patientModel = freezed,Object? consultationDoctors = freezed,Object? isOpen = freezed,Object? canReply = freezed,Object? fileOpen = freezed,Object? fileOpenUntil = freezed,Object? asked = freezed,Object? patientNumbers = freezed,Object? hasOutcome = freezed,}) {
  return _then(_GetConsultationDetailsModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as String?,patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as String?,consultMessage: freezed == consultMessage ? _self.consultMessage : consultMessage // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,patientName: freezed == patientName ? _self.patientName : patientName // ignore: cast_nullable_to_non_nullable
as String?,doctorFirstName: freezed == doctorFirstName ? _self.doctorFirstName : doctorFirstName // ignore: cast_nullable_to_non_nullable
as String?,doctorLastName: freezed == doctorLastName ? _self.doctorLastName : doctorLastName // ignore: cast_nullable_to_non_nullable
as String?,patientModel: freezed == patientModel ? _self.patientModel : patientModel // ignore: cast_nullable_to_non_nullable
as PatientHomeDataModel?,consultationDoctors: freezed == consultationDoctors ? _self._consultationDoctors : consultationDoctors // ignore: cast_nullable_to_non_nullable
as List<DoctorsConsultationDetailsModelResponse>?,isOpen: freezed == isOpen ? _self.isOpen : isOpen // ignore: cast_nullable_to_non_nullable
as bool?,canReply: freezed == canReply ? _self.canReply : canReply // ignore: cast_nullable_to_non_nullable
as bool?,fileOpen: freezed == fileOpen ? _self.fileOpen : fileOpen // ignore: cast_nullable_to_non_nullable
as bool?,fileOpenUntil: freezed == fileOpenUntil ? _self.fileOpenUntil : fileOpenUntil // ignore: cast_nullable_to_non_nullable
as String?,asked: freezed == asked ? _self._asked : asked // ignore: cast_nullable_to_non_nullable
as List<AskedDoctor>?,patientNumbers: freezed == patientNumbers ? _self.patientNumbers : patientNumbers // ignore: cast_nullable_to_non_nullable
as ConsultationNumbers?,hasOutcome: freezed == hasOutcome ? _self.hasOutcome : hasOutcome // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of GetConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PatientHomeDataModelCopyWith<$Res>? get patientModel {
    if (_self.patientModel == null) {
    return null;
  }

  return $PatientHomeDataModelCopyWith<$Res>(_self.patientModel!, (value) {
    return _then(_self.copyWith(patientModel: value));
  });
}
}


/// @nodoc
mixin _$DoctorsConsultationDetailsModelResponse {

 String? get id;@JsonKey(name: 'consultation_id') String? get consultationId;@JsonKey(name: 'consult_doctor_id') String? get doctorId;@JsonKey(name: 'consult_doctor_fname') String? get doctorFirstName;@JsonKey(name: 'consult_doctor_lname') String? get doctorLastName;@JsonKey(name: 'consult_doctor_image') String? get doctorImage; String? get workingplace; bool? get isVerified; String? get reply;/// Taken off the consultation; what they wrote stays.
@JsonKey(name: 'is_removed') bool? get isRemoved;/// Joined from an e-mail invitation; their card is not checked yet.
@JsonKey(name: 'is_invited') bool? get isInvited; String? get status;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of DoctorsConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoctorsConsultationDetailsModelResponseCopyWith<DoctorsConsultationDetailsModelResponse> get copyWith => _$DoctorsConsultationDetailsModelResponseCopyWithImpl<DoctorsConsultationDetailsModelResponse>(this as DoctorsConsultationDetailsModelResponse, _$identity);

  /// Serializes this DoctorsConsultationDetailsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoctorsConsultationDetailsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorsConsultationDetailsModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.consultationId, _this.consultationId) || other.consultationId == _this.consultationId)&&(identical(other.doctorId, _this.doctorId) || other.doctorId == _this.doctorId)&&(identical(other.doctorFirstName, _this.doctorFirstName) || other.doctorFirstName == _this.doctorFirstName)&&(identical(other.doctorLastName, _this.doctorLastName) || other.doctorLastName == _this.doctorLastName)&&(identical(other.doctorImage, _this.doctorImage) || other.doctorImage == _this.doctorImage)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace)&&(identical(other.isVerified, _this.isVerified) || other.isVerified == _this.isVerified)&&(identical(other.reply, _this.reply) || other.reply == _this.reply)&&(identical(other.isRemoved, _this.isRemoved) || other.isRemoved == _this.isRemoved)&&(identical(other.isInvited, _this.isInvited) || other.isInvited == _this.isInvited)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoctorsConsultationDetailsModelResponse;
  return Object.hash(runtimeType,_this.id,_this.consultationId,_this.doctorId,_this.doctorFirstName,_this.doctorLastName,_this.doctorImage,_this.workingplace,_this.isVerified,_this.reply,_this.isRemoved,_this.isInvited,_this.status,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as DoctorsConsultationDetailsModelResponse;
  return 'DoctorsConsultationDetailsModelResponse(id: ${_this.id}, consultationId: ${_this.consultationId}, doctorId: ${_this.doctorId}, doctorFirstName: ${_this.doctorFirstName}, doctorLastName: ${_this.doctorLastName}, doctorImage: ${_this.doctorImage}, workingplace: ${_this.workingplace}, isVerified: ${_this.isVerified}, reply: ${_this.reply}, isRemoved: ${_this.isRemoved}, isInvited: ${_this.isInvited}, status: ${_this.status}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DoctorsConsultationDetailsModelResponseCopyWith<$Res>  {
  factory $DoctorsConsultationDetailsModelResponseCopyWith(DoctorsConsultationDetailsModelResponse value, $Res Function(DoctorsConsultationDetailsModelResponse) _then) = _$DoctorsConsultationDetailsModelResponseCopyWithImpl;
@useResult
$Res call({
 String? id,@JsonKey(name: 'consultation_id') String? consultationId,@JsonKey(name: 'consult_doctor_id') String? doctorId,@JsonKey(name: 'consult_doctor_fname') String? doctorFirstName,@JsonKey(name: 'consult_doctor_lname') String? doctorLastName,@JsonKey(name: 'consult_doctor_image') String? doctorImage, String? workingplace, bool? isVerified, String? reply,@JsonKey(name: 'is_removed') bool? isRemoved,@JsonKey(name: 'is_invited') bool? isInvited, String? status,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class _$DoctorsConsultationDetailsModelResponseCopyWithImpl<$Res>
    implements $DoctorsConsultationDetailsModelResponseCopyWith<$Res> {
  _$DoctorsConsultationDetailsModelResponseCopyWithImpl(this._self, this._then);

  final DoctorsConsultationDetailsModelResponse _self;
  final $Res Function(DoctorsConsultationDetailsModelResponse) _then;

/// Create a copy of DoctorsConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? consultationId = freezed,Object? doctorId = freezed,Object? doctorFirstName = freezed,Object? doctorLastName = freezed,Object? doctorImage = freezed,Object? workingplace = freezed,Object? isVerified = freezed,Object? reply = freezed,Object? isRemoved = freezed,Object? isInvited = freezed,Object? status = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(DoctorsConsultationDetailsModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,consultationId: freezed == consultationId ? _self.consultationId : consultationId // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as String?,doctorFirstName: freezed == doctorFirstName ? _self.doctorFirstName : doctorFirstName // ignore: cast_nullable_to_non_nullable
as String?,doctorLastName: freezed == doctorLastName ? _self.doctorLastName : doctorLastName // ignore: cast_nullable_to_non_nullable
as String?,doctorImage: freezed == doctorImage ? _self.doctorImage : doctorImage // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isVerified: freezed == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String?,isRemoved: freezed == isRemoved ? _self.isRemoved : isRemoved // ignore: cast_nullable_to_non_nullable
as bool?,isInvited: freezed == isInvited ? _self.isInvited : isInvited // ignore: cast_nullable_to_non_nullable
as bool?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DoctorsConsultationDetailsModelResponse].
extension DoctorsConsultationDetailsModelResponsePatterns on DoctorsConsultationDetailsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoctorsConsultationDetailsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoctorsConsultationDetailsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoctorsConsultationDetailsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _DoctorsConsultationDetailsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoctorsConsultationDetailsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DoctorsConsultationDetailsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? id, @JsonKey(name: 'consultation_id')  String? consultationId, @JsonKey(name: 'consult_doctor_id')  String? doctorId, @JsonKey(name: 'consult_doctor_fname')  String? doctorFirstName, @JsonKey(name: 'consult_doctor_lname')  String? doctorLastName, @JsonKey(name: 'consult_doctor_image')  String? doctorImage,  String? workingplace,  bool? isVerified,  String? reply, @JsonKey(name: 'is_removed')  bool? isRemoved, @JsonKey(name: 'is_invited')  bool? isInvited,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoctorsConsultationDetailsModelResponse() when $default != null:
return $default(_that.id,_that.consultationId,_that.doctorId,_that.doctorFirstName,_that.doctorLastName,_that.doctorImage,_that.workingplace,_that.isVerified,_that.reply,_that.isRemoved,_that.isInvited,_that.status,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? id, @JsonKey(name: 'consultation_id')  String? consultationId, @JsonKey(name: 'consult_doctor_id')  String? doctorId, @JsonKey(name: 'consult_doctor_fname')  String? doctorFirstName, @JsonKey(name: 'consult_doctor_lname')  String? doctorLastName, @JsonKey(name: 'consult_doctor_image')  String? doctorImage,  String? workingplace,  bool? isVerified,  String? reply, @JsonKey(name: 'is_removed')  bool? isRemoved, @JsonKey(name: 'is_invited')  bool? isInvited,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _DoctorsConsultationDetailsModelResponse():
return $default(_that.id,_that.consultationId,_that.doctorId,_that.doctorFirstName,_that.doctorLastName,_that.doctorImage,_that.workingplace,_that.isVerified,_that.reply,_that.isRemoved,_that.isInvited,_that.status,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? id, @JsonKey(name: 'consultation_id')  String? consultationId, @JsonKey(name: 'consult_doctor_id')  String? doctorId, @JsonKey(name: 'consult_doctor_fname')  String? doctorFirstName, @JsonKey(name: 'consult_doctor_lname')  String? doctorLastName, @JsonKey(name: 'consult_doctor_image')  String? doctorImage,  String? workingplace,  bool? isVerified,  String? reply, @JsonKey(name: 'is_removed')  bool? isRemoved, @JsonKey(name: 'is_invited')  bool? isInvited,  String? status, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _DoctorsConsultationDetailsModelResponse() when $default != null:
return $default(_that.id,_that.consultationId,_that.doctorId,_that.doctorFirstName,_that.doctorLastName,_that.doctorImage,_that.workingplace,_that.isVerified,_that.reply,_that.isRemoved,_that.isInvited,_that.status,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoctorsConsultationDetailsModelResponse implements DoctorsConsultationDetailsModelResponse {
  const _DoctorsConsultationDetailsModelResponse({this.id, @JsonKey(name: 'consultation_id') this.consultationId, @JsonKey(name: 'consult_doctor_id') this.doctorId, @JsonKey(name: 'consult_doctor_fname') this.doctorFirstName, @JsonKey(name: 'consult_doctor_lname') this.doctorLastName, @JsonKey(name: 'consult_doctor_image') this.doctorImage, this.workingplace, this.isVerified, this.reply, @JsonKey(name: 'is_removed') this.isRemoved, @JsonKey(name: 'is_invited') this.isInvited, this.status, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _DoctorsConsultationDetailsModelResponse.fromJson(Map<String, dynamic> json) => _$DoctorsConsultationDetailsModelResponseFromJson(json);

@override final  String? id;
@override@JsonKey(name: 'consultation_id') final  String? consultationId;
@override@JsonKey(name: 'consult_doctor_id') final  String? doctorId;
@override@JsonKey(name: 'consult_doctor_fname') final  String? doctorFirstName;
@override@JsonKey(name: 'consult_doctor_lname') final  String? doctorLastName;
@override@JsonKey(name: 'consult_doctor_image') final  String? doctorImage;
@override final  String? workingplace;
@override final  bool? isVerified;
@override final  String? reply;
/// Taken off the consultation; what they wrote stays.
@override@JsonKey(name: 'is_removed') final  bool? isRemoved;
/// Joined from an e-mail invitation; their card is not checked yet.
@override@JsonKey(name: 'is_invited') final  bool? isInvited;
@override final  String? status;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of DoctorsConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoctorsConsultationDetailsModelResponseCopyWith<_DoctorsConsultationDetailsModelResponse> get copyWith => __$DoctorsConsultationDetailsModelResponseCopyWithImpl<_DoctorsConsultationDetailsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoctorsConsultationDetailsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoctorsConsultationDetailsModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.consultationId, consultationId) || other.consultationId == consultationId)&&(identical(other.doctorId, doctorId) || other.doctorId == doctorId)&&(identical(other.doctorFirstName, doctorFirstName) || other.doctorFirstName == doctorFirstName)&&(identical(other.doctorLastName, doctorLastName) || other.doctorLastName == doctorLastName)&&(identical(other.doctorImage, doctorImage) || other.doctorImage == doctorImage)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified)&&(identical(other.reply, reply) || other.reply == reply)&&(identical(other.isRemoved, isRemoved) || other.isRemoved == isRemoved)&&(identical(other.isInvited, isInvited) || other.isInvited == isInvited)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,consultationId,doctorId,doctorFirstName,doctorLastName,doctorImage,workingplace,isVerified,reply,isRemoved,isInvited,status,createdAt,updatedAt);
}

@override
String toString() {
    return 'DoctorsConsultationDetailsModelResponse(id: $id, consultationId: $consultationId, doctorId: $doctorId, doctorFirstName: $doctorFirstName, doctorLastName: $doctorLastName, doctorImage: $doctorImage, workingplace: $workingplace, isVerified: $isVerified, reply: $reply, isRemoved: $isRemoved, isInvited: $isInvited, status: $status, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DoctorsConsultationDetailsModelResponseCopyWith<$Res> implements $DoctorsConsultationDetailsModelResponseCopyWith<$Res> {
  factory _$DoctorsConsultationDetailsModelResponseCopyWith(_DoctorsConsultationDetailsModelResponse value, $Res Function(_DoctorsConsultationDetailsModelResponse) _then) = __$DoctorsConsultationDetailsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? id,@JsonKey(name: 'consultation_id') String? consultationId,@JsonKey(name: 'consult_doctor_id') String? doctorId,@JsonKey(name: 'consult_doctor_fname') String? doctorFirstName,@JsonKey(name: 'consult_doctor_lname') String? doctorLastName,@JsonKey(name: 'consult_doctor_image') String? doctorImage, String? workingplace, bool? isVerified, String? reply,@JsonKey(name: 'is_removed') bool? isRemoved,@JsonKey(name: 'is_invited') bool? isInvited, String? status,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class __$DoctorsConsultationDetailsModelResponseCopyWithImpl<$Res>
    implements _$DoctorsConsultationDetailsModelResponseCopyWith<$Res> {
  __$DoctorsConsultationDetailsModelResponseCopyWithImpl(this._self, this._then);

  final _DoctorsConsultationDetailsModelResponse _self;
  final $Res Function(_DoctorsConsultationDetailsModelResponse) _then;

/// Create a copy of DoctorsConsultationDetailsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? consultationId = freezed,Object? doctorId = freezed,Object? doctorFirstName = freezed,Object? doctorLastName = freezed,Object? doctorImage = freezed,Object? workingplace = freezed,Object? isVerified = freezed,Object? reply = freezed,Object? isRemoved = freezed,Object? isInvited = freezed,Object? status = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_DoctorsConsultationDetailsModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,consultationId: freezed == consultationId ? _self.consultationId : consultationId // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as String?,doctorFirstName: freezed == doctorFirstName ? _self.doctorFirstName : doctorFirstName // ignore: cast_nullable_to_non_nullable
as String?,doctorLastName: freezed == doctorLastName ? _self.doctorLastName : doctorLastName // ignore: cast_nullable_to_non_nullable
as String?,doctorImage: freezed == doctorImage ? _self.doctorImage : doctorImage // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isVerified: freezed == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool?,reply: freezed == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as String?,isRemoved: freezed == isRemoved ? _self.isRemoved : isRemoved // ignore: cast_nullable_to_non_nullable
as bool?,isInvited: freezed == isInvited ? _self.isInvited : isInvited // ignore: cast_nullable_to_non_nullable
as bool?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
