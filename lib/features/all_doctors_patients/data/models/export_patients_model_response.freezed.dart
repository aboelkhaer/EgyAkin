// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'export_patients_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExportPatientsModelResponse {

 String? get message;@JsonKey(name: 'file_url') String? get fileUrl;@JsonKey(name: 'patient_count') int? get patientCount;/// v4 queued export (202): poll its status for the file.
@JsonKey(name: 'export_id') String? get exportId;
/// Create a copy of ExportPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExportPatientsModelResponseCopyWith<ExportPatientsModelResponse> get copyWith => _$ExportPatientsModelResponseCopyWithImpl<ExportPatientsModelResponse>(this as ExportPatientsModelResponse, _$identity);

  /// Serializes this ExportPatientsModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExportPatientsModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportPatientsModelResponse&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.fileUrl, _this.fileUrl) || other.fileUrl == _this.fileUrl)&&(identical(other.patientCount, _this.patientCount) || other.patientCount == _this.patientCount)&&(identical(other.exportId, _this.exportId) || other.exportId == _this.exportId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExportPatientsModelResponse;
  return Object.hash(runtimeType,_this.message,_this.fileUrl,_this.patientCount,_this.exportId);
}

@override
String toString() {
  final _this = this as ExportPatientsModelResponse;
  return 'ExportPatientsModelResponse(message: ${_this.message}, fileUrl: ${_this.fileUrl}, patientCount: ${_this.patientCount}, exportId: ${_this.exportId})';
}


}

/// @nodoc
abstract mixin class $ExportPatientsModelResponseCopyWith<$Res>  {
  factory $ExportPatientsModelResponseCopyWith(ExportPatientsModelResponse value, $Res Function(ExportPatientsModelResponse) _then) = _$ExportPatientsModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message,@JsonKey(name: 'file_url') String? fileUrl,@JsonKey(name: 'patient_count') int? patientCount,@JsonKey(name: 'export_id') String? exportId
});




}
/// @nodoc
class _$ExportPatientsModelResponseCopyWithImpl<$Res>
    implements $ExportPatientsModelResponseCopyWith<$Res> {
  _$ExportPatientsModelResponseCopyWithImpl(this._self, this._then);

  final ExportPatientsModelResponse _self;
  final $Res Function(ExportPatientsModelResponse) _then;

/// Create a copy of ExportPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? fileUrl = freezed,Object? patientCount = freezed,Object? exportId = freezed,}) {
  return _then(ExportPatientsModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,fileUrl: freezed == fileUrl ? _self.fileUrl : fileUrl // ignore: cast_nullable_to_non_nullable
as String?,patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as int?,exportId: freezed == exportId ? _self.exportId : exportId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ExportPatientsModelResponse].
extension ExportPatientsModelResponsePatterns on ExportPatientsModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExportPatientsModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExportPatientsModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExportPatientsModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ExportPatientsModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExportPatientsModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ExportPatientsModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message, @JsonKey(name: 'file_url')  String? fileUrl, @JsonKey(name: 'patient_count')  int? patientCount, @JsonKey(name: 'export_id')  String? exportId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExportPatientsModelResponse() when $default != null:
return $default(_that.message,_that.fileUrl,_that.patientCount,_that.exportId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message, @JsonKey(name: 'file_url')  String? fileUrl, @JsonKey(name: 'patient_count')  int? patientCount, @JsonKey(name: 'export_id')  String? exportId)  $default,) {final _that = this;
switch (_that) {
case _ExportPatientsModelResponse():
return $default(_that.message,_that.fileUrl,_that.patientCount,_that.exportId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message, @JsonKey(name: 'file_url')  String? fileUrl, @JsonKey(name: 'patient_count')  int? patientCount, @JsonKey(name: 'export_id')  String? exportId)?  $default,) {final _that = this;
switch (_that) {
case _ExportPatientsModelResponse() when $default != null:
return $default(_that.message,_that.fileUrl,_that.patientCount,_that.exportId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExportPatientsModelResponse implements ExportPatientsModelResponse {
  const _ExportPatientsModelResponse({this.message, @JsonKey(name: 'file_url') this.fileUrl, @JsonKey(name: 'patient_count') this.patientCount, @JsonKey(name: 'export_id') this.exportId});
  factory _ExportPatientsModelResponse.fromJson(Map<String, dynamic> json) => _$ExportPatientsModelResponseFromJson(json);

@override final  String? message;
@override@JsonKey(name: 'file_url') final  String? fileUrl;
@override@JsonKey(name: 'patient_count') final  int? patientCount;
/// v4 queued export (202): poll its status for the file.
@override@JsonKey(name: 'export_id') final  String? exportId;

/// Create a copy of ExportPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExportPatientsModelResponseCopyWith<_ExportPatientsModelResponse> get copyWith => __$ExportPatientsModelResponseCopyWithImpl<_ExportPatientsModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExportPatientsModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExportPatientsModelResponse&&(identical(other.message, message) || other.message == message)&&(identical(other.fileUrl, fileUrl) || other.fileUrl == fileUrl)&&(identical(other.patientCount, patientCount) || other.patientCount == patientCount)&&(identical(other.exportId, exportId) || other.exportId == exportId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,fileUrl,patientCount,exportId);
}

@override
String toString() {
    return 'ExportPatientsModelResponse(message: $message, fileUrl: $fileUrl, patientCount: $patientCount, exportId: $exportId)';
}


}

/// @nodoc
abstract mixin class _$ExportPatientsModelResponseCopyWith<$Res> implements $ExportPatientsModelResponseCopyWith<$Res> {
  factory _$ExportPatientsModelResponseCopyWith(_ExportPatientsModelResponse value, $Res Function(_ExportPatientsModelResponse) _then) = __$ExportPatientsModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message,@JsonKey(name: 'file_url') String? fileUrl,@JsonKey(name: 'patient_count') int? patientCount,@JsonKey(name: 'export_id') String? exportId
});




}
/// @nodoc
class __$ExportPatientsModelResponseCopyWithImpl<$Res>
    implements _$ExportPatientsModelResponseCopyWith<$Res> {
  __$ExportPatientsModelResponseCopyWithImpl(this._self, this._then);

  final _ExportPatientsModelResponse _self;
  final $Res Function(_ExportPatientsModelResponse) _then;

/// Create a copy of ExportPatientsModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? fileUrl = freezed,Object? patientCount = freezed,Object? exportId = freezed,}) {
  return _then(_ExportPatientsModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,fileUrl: freezed == fileUrl ? _self.fileUrl : fileUrl // ignore: cast_nullable_to_non_nullable
as String?,patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as int?,exportId: freezed == exportId ? _self.exportId : exportId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
