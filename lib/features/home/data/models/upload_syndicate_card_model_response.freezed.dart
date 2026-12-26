// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'upload_syndicate_card_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UploadSyndicateCardModelResponse {

 String? get message;
/// Create a copy of UploadSyndicateCardModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UploadSyndicateCardModelResponseCopyWith<UploadSyndicateCardModelResponse> get copyWith => _$UploadSyndicateCardModelResponseCopyWithImpl<UploadSyndicateCardModelResponse>(this as UploadSyndicateCardModelResponse, _$identity);

  /// Serializes this UploadSyndicateCardModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UploadSyndicateCardModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UploadSyndicateCardModelResponse&&(identical(other.message, _this.message) || other.message == _this.message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UploadSyndicateCardModelResponse;
  return Object.hash(runtimeType,_this.message);
}

@override
String toString() {
  final _this = this as UploadSyndicateCardModelResponse;
  return 'UploadSyndicateCardModelResponse(message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $UploadSyndicateCardModelResponseCopyWith<$Res>  {
  factory $UploadSyndicateCardModelResponseCopyWith(UploadSyndicateCardModelResponse value, $Res Function(UploadSyndicateCardModelResponse) _then) = _$UploadSyndicateCardModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message
});




}
/// @nodoc
class _$UploadSyndicateCardModelResponseCopyWithImpl<$Res>
    implements $UploadSyndicateCardModelResponseCopyWith<$Res> {
  _$UploadSyndicateCardModelResponseCopyWithImpl(this._self, this._then);

  final UploadSyndicateCardModelResponse _self;
  final $Res Function(UploadSyndicateCardModelResponse) _then;

/// Create a copy of UploadSyndicateCardModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,}) {
  return _then(UploadSyndicateCardModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UploadSyndicateCardModelResponse].
extension UploadSyndicateCardModelResponsePatterns on UploadSyndicateCardModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UploadSyndicateCardModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UploadSyndicateCardModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UploadSyndicateCardModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _UploadSyndicateCardModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UploadSyndicateCardModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UploadSyndicateCardModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UploadSyndicateCardModelResponse() when $default != null:
return $default(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message)  $default,) {final _that = this;
switch (_that) {
case _UploadSyndicateCardModelResponse():
return $default(_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message)?  $default,) {final _that = this;
switch (_that) {
case _UploadSyndicateCardModelResponse() when $default != null:
return $default(_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UploadSyndicateCardModelResponse implements UploadSyndicateCardModelResponse {
  const _UploadSyndicateCardModelResponse({this.message});
  factory _UploadSyndicateCardModelResponse.fromJson(Map<String, dynamic> json) => _$UploadSyndicateCardModelResponseFromJson(json);

@override final  String? message;

/// Create a copy of UploadSyndicateCardModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UploadSyndicateCardModelResponseCopyWith<_UploadSyndicateCardModelResponse> get copyWith => __$UploadSyndicateCardModelResponseCopyWithImpl<_UploadSyndicateCardModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UploadSyndicateCardModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UploadSyndicateCardModelResponse&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message);
}

@override
String toString() {
    return 'UploadSyndicateCardModelResponse(message: $message)';
}


}

/// @nodoc
abstract mixin class _$UploadSyndicateCardModelResponseCopyWith<$Res> implements $UploadSyndicateCardModelResponseCopyWith<$Res> {
  factory _$UploadSyndicateCardModelResponseCopyWith(_UploadSyndicateCardModelResponse value, $Res Function(_UploadSyndicateCardModelResponse) _then) = __$UploadSyndicateCardModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message
});




}
/// @nodoc
class __$UploadSyndicateCardModelResponseCopyWithImpl<$Res>
    implements _$UploadSyndicateCardModelResponseCopyWith<$Res> {
  __$UploadSyndicateCardModelResponseCopyWithImpl(this._self, this._then);

  final _UploadSyndicateCardModelResponse _self;
  final $Res Function(_UploadSyndicateCardModelResponse) _then;

/// Create a copy of UploadSyndicateCardModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,}) {
  return _then(_UploadSyndicateCardModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
