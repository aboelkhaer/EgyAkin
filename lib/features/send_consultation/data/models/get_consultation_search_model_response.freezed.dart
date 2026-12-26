// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'get_consultation_search_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GetConsultationSearchModelResponse {

 bool? get value; List<DoctorModelInConsultationModelResponse>? get data;
/// Create a copy of GetConsultationSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GetConsultationSearchModelResponseCopyWith<GetConsultationSearchModelResponse> get copyWith => _$GetConsultationSearchModelResponseCopyWithImpl<GetConsultationSearchModelResponse>(this as GetConsultationSearchModelResponse, _$identity);

  /// Serializes this GetConsultationSearchModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as GetConsultationSearchModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GetConsultationSearchModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as GetConsultationSearchModelResponse;
  return Object.hash(runtimeType,_this.value,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as GetConsultationSearchModelResponse;
  return 'GetConsultationSearchModelResponse(value: ${_this.value}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $GetConsultationSearchModelResponseCopyWith<$Res>  {
  factory $GetConsultationSearchModelResponseCopyWith(GetConsultationSearchModelResponse value, $Res Function(GetConsultationSearchModelResponse) _then) = _$GetConsultationSearchModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, List<DoctorModelInConsultationModelResponse>? data
});




}
/// @nodoc
class _$GetConsultationSearchModelResponseCopyWithImpl<$Res>
    implements $GetConsultationSearchModelResponseCopyWith<$Res> {
  _$GetConsultationSearchModelResponseCopyWithImpl(this._self, this._then);

  final GetConsultationSearchModelResponse _self;
  final $Res Function(GetConsultationSearchModelResponse) _then;

/// Create a copy of GetConsultationSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(GetConsultationSearchModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<DoctorModelInConsultationModelResponse>?,
  ));
}

}


/// Adds pattern-matching-related methods to [GetConsultationSearchModelResponse].
extension GetConsultationSearchModelResponsePatterns on GetConsultationSearchModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GetConsultationSearchModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GetConsultationSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GetConsultationSearchModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _GetConsultationSearchModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GetConsultationSearchModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _GetConsultationSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  List<DoctorModelInConsultationModelResponse>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GetConsultationSearchModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  List<DoctorModelInConsultationModelResponse>? data)  $default,) {final _that = this;
switch (_that) {
case _GetConsultationSearchModelResponse():
return $default(_that.value,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  List<DoctorModelInConsultationModelResponse>? data)?  $default,) {final _that = this;
switch (_that) {
case _GetConsultationSearchModelResponse() when $default != null:
return $default(_that.value,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GetConsultationSearchModelResponse implements GetConsultationSearchModelResponse {
  const _GetConsultationSearchModelResponse({this.value,  List<DoctorModelInConsultationModelResponse>? data}): _data = data;
  factory _GetConsultationSearchModelResponse.fromJson(Map<String, dynamic> json) => _$GetConsultationSearchModelResponseFromJson(json);

@override final  bool? value;
 final  List<DoctorModelInConsultationModelResponse>? _data;
@override List<DoctorModelInConsultationModelResponse>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of GetConsultationSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GetConsultationSearchModelResponseCopyWith<_GetConsultationSearchModelResponse> get copyWith => __$GetConsultationSearchModelResponseCopyWithImpl<_GetConsultationSearchModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GetConsultationSearchModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _GetConsultationSearchModelResponse&&(identical(other.value, value) || other.value == value)&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'GetConsultationSearchModelResponse(value: $value, data: $data)';
}


}

/// @nodoc
abstract mixin class _$GetConsultationSearchModelResponseCopyWith<$Res> implements $GetConsultationSearchModelResponseCopyWith<$Res> {
  factory _$GetConsultationSearchModelResponseCopyWith(_GetConsultationSearchModelResponse value, $Res Function(_GetConsultationSearchModelResponse) _then) = __$GetConsultationSearchModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, List<DoctorModelInConsultationModelResponse>? data
});




}
/// @nodoc
class __$GetConsultationSearchModelResponseCopyWithImpl<$Res>
    implements _$GetConsultationSearchModelResponseCopyWith<$Res> {
  __$GetConsultationSearchModelResponseCopyWithImpl(this._self, this._then);

  final _GetConsultationSearchModelResponse _self;
  final $Res Function(_GetConsultationSearchModelResponse) _then;

/// Create a copy of GetConsultationSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? data = freezed,}) {
  return _then(_GetConsultationSearchModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<DoctorModelInConsultationModelResponse>?,
  ));
}


}


/// @nodoc
mixin _$DoctorModelInConsultationModelResponse {

@JsonKey(fromJson: _parseId) int? get id;@JsonKey(name: 'name') String? get firstName;@JsonKey(name: 'lname') String? get lastName; String? get email; String? get phone; String? get specialty; String? get workingplace; String? get governorate; String? get image;@JsonKey(name: 'syndicate_card') String? get syndicateCard; String? get isSyndicateCardRequired;@JsonKey(name: 'patients_count') String? get patientsCount; String? get score; String? get role; String? get status; String? get isVerified;/// Joined from an e-mail invitation; their card is not checked yet.
@JsonKey(name: 'is_invited') bool? get isInvited;/// The open consultation this doctor already has about the patient.
@JsonKey(name: 'open_consultation_id', fromJson: _parseId) int? get openConsultationId;@JsonKey(name: 'asked_at') String? get askedAt;/// One of us asked the other before (only in the list of colleagues).
@JsonKey(name: 'consulted_before') bool? get consultedBefore;
/// Create a copy of DoctorModelInConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DoctorModelInConsultationModelResponseCopyWith<DoctorModelInConsultationModelResponse> get copyWith => _$DoctorModelInConsultationModelResponseCopyWithImpl<DoctorModelInConsultationModelResponse>(this as DoctorModelInConsultationModelResponse, _$identity);

  /// Serializes this DoctorModelInConsultationModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DoctorModelInConsultationModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DoctorModelInConsultationModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.specialty, _this.specialty) || other.specialty == _this.specialty)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.syndicateCard, _this.syndicateCard) || other.syndicateCard == _this.syndicateCard)&&(identical(other.isSyndicateCardRequired, _this.isSyndicateCardRequired) || other.isSyndicateCardRequired == _this.isSyndicateCardRequired)&&(identical(other.patientsCount, _this.patientsCount) || other.patientsCount == _this.patientsCount)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.isVerified, _this.isVerified) || other.isVerified == _this.isVerified)&&(identical(other.isInvited, _this.isInvited) || other.isInvited == _this.isInvited)&&(identical(other.openConsultationId, _this.openConsultationId) || other.openConsultationId == _this.openConsultationId)&&(identical(other.askedAt, _this.askedAt) || other.askedAt == _this.askedAt)&&(identical(other.consultedBefore, _this.consultedBefore) || other.consultedBefore == _this.consultedBefore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DoctorModelInConsultationModelResponse;
  return Object.hashAll([runtimeType,_this.id,_this.firstName,_this.lastName,_this.email,_this.phone,_this.specialty,_this.workingplace,_this.governorate,_this.image,_this.syndicateCard,_this.isSyndicateCardRequired,_this.patientsCount,_this.score,_this.role,_this.status,_this.isVerified,_this.isInvited,_this.openConsultationId,_this.askedAt,_this.consultedBefore]);
}

@override
String toString() {
  final _this = this as DoctorModelInConsultationModelResponse;
  return 'DoctorModelInConsultationModelResponse(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, email: ${_this.email}, phone: ${_this.phone}, specialty: ${_this.specialty}, workingplace: ${_this.workingplace}, governorate: ${_this.governorate}, image: ${_this.image}, syndicateCard: ${_this.syndicateCard}, isSyndicateCardRequired: ${_this.isSyndicateCardRequired}, patientsCount: ${_this.patientsCount}, score: ${_this.score}, role: ${_this.role}, status: ${_this.status}, isVerified: ${_this.isVerified}, isInvited: ${_this.isInvited}, openConsultationId: ${_this.openConsultationId}, askedAt: ${_this.askedAt}, consultedBefore: ${_this.consultedBefore})';
}


}

/// @nodoc
abstract mixin class $DoctorModelInConsultationModelResponseCopyWith<$Res>  {
  factory $DoctorModelInConsultationModelResponseCopyWith(DoctorModelInConsultationModelResponse value, $Res Function(DoctorModelInConsultationModelResponse) _then) = _$DoctorModelInConsultationModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _parseId) int? id,@JsonKey(name: 'name') String? firstName,@JsonKey(name: 'lname') String? lastName, String? email, String? phone, String? specialty, String? workingplace, String? governorate, String? image,@JsonKey(name: 'syndicate_card') String? syndicateCard, String? isSyndicateCardRequired,@JsonKey(name: 'patients_count') String? patientsCount, String? score, String? role, String? status, String? isVerified,@JsonKey(name: 'is_invited') bool? isInvited,@JsonKey(name: 'open_consultation_id', fromJson: _parseId) int? openConsultationId,@JsonKey(name: 'asked_at') String? askedAt,@JsonKey(name: 'consulted_before') bool? consultedBefore
});




}
/// @nodoc
class _$DoctorModelInConsultationModelResponseCopyWithImpl<$Res>
    implements $DoctorModelInConsultationModelResponseCopyWith<$Res> {
  _$DoctorModelInConsultationModelResponseCopyWithImpl(this._self, this._then);

  final DoctorModelInConsultationModelResponse _self;
  final $Res Function(DoctorModelInConsultationModelResponse) _then;

/// Create a copy of DoctorModelInConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? email = freezed,Object? phone = freezed,Object? specialty = freezed,Object? workingplace = freezed,Object? governorate = freezed,Object? image = freezed,Object? syndicateCard = freezed,Object? isSyndicateCardRequired = freezed,Object? patientsCount = freezed,Object? score = freezed,Object? role = freezed,Object? status = freezed,Object? isVerified = freezed,Object? isInvited = freezed,Object? openConsultationId = freezed,Object? askedAt = freezed,Object? consultedBefore = freezed,}) {
  return _then(DoctorModelInConsultationModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,syndicateCard: freezed == syndicateCard ? _self.syndicateCard : syndicateCard // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,patientsCount: freezed == patientsCount ? _self.patientsCount : patientsCount // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,isVerified: freezed == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as String?,isInvited: freezed == isInvited ? _self.isInvited : isInvited // ignore: cast_nullable_to_non_nullable
as bool?,openConsultationId: freezed == openConsultationId ? _self.openConsultationId : openConsultationId // ignore: cast_nullable_to_non_nullable
as int?,askedAt: freezed == askedAt ? _self.askedAt : askedAt // ignore: cast_nullable_to_non_nullable
as String?,consultedBefore: freezed == consultedBefore ? _self.consultedBefore : consultedBefore // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [DoctorModelInConsultationModelResponse].
extension DoctorModelInConsultationModelResponsePatterns on DoctorModelInConsultationModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DoctorModelInConsultationModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DoctorModelInConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DoctorModelInConsultationModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _DoctorModelInConsultationModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DoctorModelInConsultationModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DoctorModelInConsultationModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseId)  int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? email,  String? phone,  String? specialty,  String? workingplace,  String? governorate,  String? image, @JsonKey(name: 'syndicate_card')  String? syndicateCard,  String? isSyndicateCardRequired, @JsonKey(name: 'patients_count')  String? patientsCount,  String? score,  String? role,  String? status,  String? isVerified, @JsonKey(name: 'is_invited')  bool? isInvited, @JsonKey(name: 'open_consultation_id', fromJson: _parseId)  int? openConsultationId, @JsonKey(name: 'asked_at')  String? askedAt, @JsonKey(name: 'consulted_before')  bool? consultedBefore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DoctorModelInConsultationModelResponse() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.specialty,_that.workingplace,_that.governorate,_that.image,_that.syndicateCard,_that.isSyndicateCardRequired,_that.patientsCount,_that.score,_that.role,_that.status,_that.isVerified,_that.isInvited,_that.openConsultationId,_that.askedAt,_that.consultedBefore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _parseId)  int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? email,  String? phone,  String? specialty,  String? workingplace,  String? governorate,  String? image, @JsonKey(name: 'syndicate_card')  String? syndicateCard,  String? isSyndicateCardRequired, @JsonKey(name: 'patients_count')  String? patientsCount,  String? score,  String? role,  String? status,  String? isVerified, @JsonKey(name: 'is_invited')  bool? isInvited, @JsonKey(name: 'open_consultation_id', fromJson: _parseId)  int? openConsultationId, @JsonKey(name: 'asked_at')  String? askedAt, @JsonKey(name: 'consulted_before')  bool? consultedBefore)  $default,) {final _that = this;
switch (_that) {
case _DoctorModelInConsultationModelResponse():
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.specialty,_that.workingplace,_that.governorate,_that.image,_that.syndicateCard,_that.isSyndicateCardRequired,_that.patientsCount,_that.score,_that.role,_that.status,_that.isVerified,_that.isInvited,_that.openConsultationId,_that.askedAt,_that.consultedBefore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _parseId)  int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? email,  String? phone,  String? specialty,  String? workingplace,  String? governorate,  String? image, @JsonKey(name: 'syndicate_card')  String? syndicateCard,  String? isSyndicateCardRequired, @JsonKey(name: 'patients_count')  String? patientsCount,  String? score,  String? role,  String? status,  String? isVerified, @JsonKey(name: 'is_invited')  bool? isInvited, @JsonKey(name: 'open_consultation_id', fromJson: _parseId)  int? openConsultationId, @JsonKey(name: 'asked_at')  String? askedAt, @JsonKey(name: 'consulted_before')  bool? consultedBefore)?  $default,) {final _that = this;
switch (_that) {
case _DoctorModelInConsultationModelResponse() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.email,_that.phone,_that.specialty,_that.workingplace,_that.governorate,_that.image,_that.syndicateCard,_that.isSyndicateCardRequired,_that.patientsCount,_that.score,_that.role,_that.status,_that.isVerified,_that.isInvited,_that.openConsultationId,_that.askedAt,_that.consultedBefore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DoctorModelInConsultationModelResponse implements DoctorModelInConsultationModelResponse {
  const _DoctorModelInConsultationModelResponse({@JsonKey(fromJson: _parseId) this.id, @JsonKey(name: 'name') this.firstName, @JsonKey(name: 'lname') this.lastName, this.email, this.phone, this.specialty, this.workingplace, this.governorate, this.image, @JsonKey(name: 'syndicate_card') this.syndicateCard, this.isSyndicateCardRequired, @JsonKey(name: 'patients_count') this.patientsCount, this.score, this.role, this.status, this.isVerified, @JsonKey(name: 'is_invited') this.isInvited, @JsonKey(name: 'open_consultation_id', fromJson: _parseId) this.openConsultationId, @JsonKey(name: 'asked_at') this.askedAt, @JsonKey(name: 'consulted_before') this.consultedBefore});
  factory _DoctorModelInConsultationModelResponse.fromJson(Map<String, dynamic> json) => _$DoctorModelInConsultationModelResponseFromJson(json);

@override@JsonKey(fromJson: _parseId) final  int? id;
@override@JsonKey(name: 'name') final  String? firstName;
@override@JsonKey(name: 'lname') final  String? lastName;
@override final  String? email;
@override final  String? phone;
@override final  String? specialty;
@override final  String? workingplace;
@override final  String? governorate;
@override final  String? image;
@override@JsonKey(name: 'syndicate_card') final  String? syndicateCard;
@override final  String? isSyndicateCardRequired;
@override@JsonKey(name: 'patients_count') final  String? patientsCount;
@override final  String? score;
@override final  String? role;
@override final  String? status;
@override final  String? isVerified;
/// Joined from an e-mail invitation; their card is not checked yet.
@override@JsonKey(name: 'is_invited') final  bool? isInvited;
/// The open consultation this doctor already has about the patient.
@override@JsonKey(name: 'open_consultation_id', fromJson: _parseId) final  int? openConsultationId;
@override@JsonKey(name: 'asked_at') final  String? askedAt;
/// One of us asked the other before (only in the list of colleagues).
@override@JsonKey(name: 'consulted_before') final  bool? consultedBefore;

/// Create a copy of DoctorModelInConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DoctorModelInConsultationModelResponseCopyWith<_DoctorModelInConsultationModelResponse> get copyWith => __$DoctorModelInConsultationModelResponseCopyWithImpl<_DoctorModelInConsultationModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DoctorModelInConsultationModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DoctorModelInConsultationModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.specialty, specialty) || other.specialty == specialty)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.image, image) || other.image == image)&&(identical(other.syndicateCard, syndicateCard) || other.syndicateCard == syndicateCard)&&(identical(other.isSyndicateCardRequired, isSyndicateCardRequired) || other.isSyndicateCardRequired == isSyndicateCardRequired)&&(identical(other.patientsCount, patientsCount) || other.patientsCount == patientsCount)&&(identical(other.score, score) || other.score == score)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified)&&(identical(other.isInvited, isInvited) || other.isInvited == isInvited)&&(identical(other.openConsultationId, openConsultationId) || other.openConsultationId == openConsultationId)&&(identical(other.askedAt, askedAt) || other.askedAt == askedAt)&&(identical(other.consultedBefore, consultedBefore) || other.consultedBefore == consultedBefore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,firstName,lastName,email,phone,specialty,workingplace,governorate,image,syndicateCard,isSyndicateCardRequired,patientsCount,score,role,status,isVerified,isInvited,openConsultationId,askedAt,consultedBefore]);
}

@override
String toString() {
    return 'DoctorModelInConsultationModelResponse(id: $id, firstName: $firstName, lastName: $lastName, email: $email, phone: $phone, specialty: $specialty, workingplace: $workingplace, governorate: $governorate, image: $image, syndicateCard: $syndicateCard, isSyndicateCardRequired: $isSyndicateCardRequired, patientsCount: $patientsCount, score: $score, role: $role, status: $status, isVerified: $isVerified, isInvited: $isInvited, openConsultationId: $openConsultationId, askedAt: $askedAt, consultedBefore: $consultedBefore)';
}


}

/// @nodoc
abstract mixin class _$DoctorModelInConsultationModelResponseCopyWith<$Res> implements $DoctorModelInConsultationModelResponseCopyWith<$Res> {
  factory _$DoctorModelInConsultationModelResponseCopyWith(_DoctorModelInConsultationModelResponse value, $Res Function(_DoctorModelInConsultationModelResponse) _then) = __$DoctorModelInConsultationModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _parseId) int? id,@JsonKey(name: 'name') String? firstName,@JsonKey(name: 'lname') String? lastName, String? email, String? phone, String? specialty, String? workingplace, String? governorate, String? image,@JsonKey(name: 'syndicate_card') String? syndicateCard, String? isSyndicateCardRequired,@JsonKey(name: 'patients_count') String? patientsCount, String? score, String? role, String? status, String? isVerified,@JsonKey(name: 'is_invited') bool? isInvited,@JsonKey(name: 'open_consultation_id', fromJson: _parseId) int? openConsultationId,@JsonKey(name: 'asked_at') String? askedAt,@JsonKey(name: 'consulted_before') bool? consultedBefore
});




}
/// @nodoc
class __$DoctorModelInConsultationModelResponseCopyWithImpl<$Res>
    implements _$DoctorModelInConsultationModelResponseCopyWith<$Res> {
  __$DoctorModelInConsultationModelResponseCopyWithImpl(this._self, this._then);

  final _DoctorModelInConsultationModelResponse _self;
  final $Res Function(_DoctorModelInConsultationModelResponse) _then;

/// Create a copy of DoctorModelInConsultationModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? email = freezed,Object? phone = freezed,Object? specialty = freezed,Object? workingplace = freezed,Object? governorate = freezed,Object? image = freezed,Object? syndicateCard = freezed,Object? isSyndicateCardRequired = freezed,Object? patientsCount = freezed,Object? score = freezed,Object? role = freezed,Object? status = freezed,Object? isVerified = freezed,Object? isInvited = freezed,Object? openConsultationId = freezed,Object? askedAt = freezed,Object? consultedBefore = freezed,}) {
  return _then(_DoctorModelInConsultationModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,syndicateCard: freezed == syndicateCard ? _self.syndicateCard : syndicateCard // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,patientsCount: freezed == patientsCount ? _self.patientsCount : patientsCount // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,isVerified: freezed == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as String?,isInvited: freezed == isInvited ? _self.isInvited : isInvited // ignore: cast_nullable_to_non_nullable
as bool?,openConsultationId: freezed == openConsultationId ? _self.openConsultationId : openConsultationId // ignore: cast_nullable_to_non_nullable
as int?,askedAt: freezed == askedAt ? _self.askedAt : askedAt // ignore: cast_nullable_to_non_nullable
as String?,consultedBefore: freezed == consultedBefore ? _self.consultedBefore : consultedBefore // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
