// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'download_patient_report_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DownloadPatientReportModelResponse {

@JsonKey(name: 'pdf_url') String? get pdfUrl;
/// Create a copy of DownloadPatientReportModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DownloadPatientReportModelResponseCopyWith<DownloadPatientReportModelResponse> get copyWith => _$DownloadPatientReportModelResponseCopyWithImpl<DownloadPatientReportModelResponse>(this as DownloadPatientReportModelResponse, _$identity);

  /// Serializes this DownloadPatientReportModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DownloadPatientReportModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DownloadPatientReportModelResponse&&(identical(other.pdfUrl, _this.pdfUrl) || other.pdfUrl == _this.pdfUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DownloadPatientReportModelResponse;
  return Object.hash(runtimeType,_this.pdfUrl);
}

@override
String toString() {
  final _this = this as DownloadPatientReportModelResponse;
  return 'DownloadPatientReportModelResponse(pdfUrl: ${_this.pdfUrl})';
}


}

/// @nodoc
abstract mixin class $DownloadPatientReportModelResponseCopyWith<$Res>  {
  factory $DownloadPatientReportModelResponseCopyWith(DownloadPatientReportModelResponse value, $Res Function(DownloadPatientReportModelResponse) _then) = _$DownloadPatientReportModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'pdf_url') String? pdfUrl
});




}
/// @nodoc
class _$DownloadPatientReportModelResponseCopyWithImpl<$Res>
    implements $DownloadPatientReportModelResponseCopyWith<$Res> {
  _$DownloadPatientReportModelResponseCopyWithImpl(this._self, this._then);

  final DownloadPatientReportModelResponse _self;
  final $Res Function(DownloadPatientReportModelResponse) _then;

/// Create a copy of DownloadPatientReportModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pdfUrl = freezed,}) {
  return _then(DownloadPatientReportModelResponse(
pdfUrl: freezed == pdfUrl ? _self.pdfUrl : pdfUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DownloadPatientReportModelResponse].
extension DownloadPatientReportModelResponsePatterns on DownloadPatientReportModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DownloadPatientReportModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DownloadPatientReportModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DownloadPatientReportModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _DownloadPatientReportModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DownloadPatientReportModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _DownloadPatientReportModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'pdf_url')  String? pdfUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DownloadPatientReportModelResponse() when $default != null:
return $default(_that.pdfUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'pdf_url')  String? pdfUrl)  $default,) {final _that = this;
switch (_that) {
case _DownloadPatientReportModelResponse():
return $default(_that.pdfUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'pdf_url')  String? pdfUrl)?  $default,) {final _that = this;
switch (_that) {
case _DownloadPatientReportModelResponse() when $default != null:
return $default(_that.pdfUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DownloadPatientReportModelResponse implements DownloadPatientReportModelResponse {
  const _DownloadPatientReportModelResponse({@JsonKey(name: 'pdf_url') this.pdfUrl});
  factory _DownloadPatientReportModelResponse.fromJson(Map<String, dynamic> json) => _$DownloadPatientReportModelResponseFromJson(json);

@override@JsonKey(name: 'pdf_url') final  String? pdfUrl;

/// Create a copy of DownloadPatientReportModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DownloadPatientReportModelResponseCopyWith<_DownloadPatientReportModelResponse> get copyWith => __$DownloadPatientReportModelResponseCopyWithImpl<_DownloadPatientReportModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DownloadPatientReportModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DownloadPatientReportModelResponse&&(identical(other.pdfUrl, pdfUrl) || other.pdfUrl == pdfUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,pdfUrl);
}

@override
String toString() {
    return 'DownloadPatientReportModelResponse(pdfUrl: $pdfUrl)';
}


}

/// @nodoc
abstract mixin class _$DownloadPatientReportModelResponseCopyWith<$Res> implements $DownloadPatientReportModelResponseCopyWith<$Res> {
  factory _$DownloadPatientReportModelResponseCopyWith(_DownloadPatientReportModelResponse value, $Res Function(_DownloadPatientReportModelResponse) _then) = __$DownloadPatientReportModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'pdf_url') String? pdfUrl
});




}
/// @nodoc
class __$DownloadPatientReportModelResponseCopyWithImpl<$Res>
    implements _$DownloadPatientReportModelResponseCopyWith<$Res> {
  __$DownloadPatientReportModelResponseCopyWithImpl(this._self, this._then);

  final _DownloadPatientReportModelResponse _self;
  final $Res Function(_DownloadPatientReportModelResponse) _then;

/// Create a copy of DownloadPatientReportModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pdfUrl = freezed,}) {
  return _then(_DownloadPatientReportModelResponse(
pdfUrl: freezed == pdfUrl ? _self.pdfUrl : pdfUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
