// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_comment_on_post_in_community_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateCommentOnPostInCommunityModelResponse {

 String? get message; CreateCommentOnPostInCommunityDataModelResponse? get data;
/// Create a copy of CreateCommentOnPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateCommentOnPostInCommunityModelResponseCopyWith<CreateCommentOnPostInCommunityModelResponse> get copyWith => _$CreateCommentOnPostInCommunityModelResponseCopyWithImpl<CreateCommentOnPostInCommunityModelResponse>(this as CreateCommentOnPostInCommunityModelResponse, _$identity);

  /// Serializes this CreateCommentOnPostInCommunityModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateCommentOnPostInCommunityModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateCommentOnPostInCommunityModelResponse&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateCommentOnPostInCommunityModelResponse;
  return Object.hash(runtimeType,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as CreateCommentOnPostInCommunityModelResponse;
  return 'CreateCommentOnPostInCommunityModelResponse(message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $CreateCommentOnPostInCommunityModelResponseCopyWith<$Res>  {
  factory $CreateCommentOnPostInCommunityModelResponseCopyWith(CreateCommentOnPostInCommunityModelResponse value, $Res Function(CreateCommentOnPostInCommunityModelResponse) _then) = _$CreateCommentOnPostInCommunityModelResponseCopyWithImpl;
@useResult
$Res call({
 String? message, CreateCommentOnPostInCommunityDataModelResponse? data
});


$CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$CreateCommentOnPostInCommunityModelResponseCopyWithImpl<$Res>
    implements $CreateCommentOnPostInCommunityModelResponseCopyWith<$Res> {
  _$CreateCommentOnPostInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final CreateCommentOnPostInCommunityModelResponse _self;
  final $Res Function(CreateCommentOnPostInCommunityModelResponse) _then;

/// Create a copy of CreateCommentOnPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(CreateCommentOnPostInCommunityModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as CreateCommentOnPostInCommunityDataModelResponse?,
  ));
}
/// Create a copy of CreateCommentOnPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [CreateCommentOnPostInCommunityModelResponse].
extension CreateCommentOnPostInCommunityModelResponsePatterns on CreateCommentOnPostInCommunityModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateCommentOnPostInCommunityModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateCommentOnPostInCommunityModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateCommentOnPostInCommunityModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? message,  CreateCommentOnPostInCommunityDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? message,  CreateCommentOnPostInCommunityDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityModelResponse():
return $default(_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? message,  CreateCommentOnPostInCommunityDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityModelResponse() when $default != null:
return $default(_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateCommentOnPostInCommunityModelResponse implements CreateCommentOnPostInCommunityModelResponse {
  const _CreateCommentOnPostInCommunityModelResponse({this.message, this.data});
  factory _CreateCommentOnPostInCommunityModelResponse.fromJson(Map<String, dynamic> json) => _$CreateCommentOnPostInCommunityModelResponseFromJson(json);

@override final  String? message;
@override final  CreateCommentOnPostInCommunityDataModelResponse? data;

/// Create a copy of CreateCommentOnPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateCommentOnPostInCommunityModelResponseCopyWith<_CreateCommentOnPostInCommunityModelResponse> get copyWith => __$CreateCommentOnPostInCommunityModelResponseCopyWithImpl<_CreateCommentOnPostInCommunityModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateCommentOnPostInCommunityModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateCommentOnPostInCommunityModelResponse&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,message,data);
}

@override
String toString() {
    return 'CreateCommentOnPostInCommunityModelResponse(message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$CreateCommentOnPostInCommunityModelResponseCopyWith<$Res> implements $CreateCommentOnPostInCommunityModelResponseCopyWith<$Res> {
  factory _$CreateCommentOnPostInCommunityModelResponseCopyWith(_CreateCommentOnPostInCommunityModelResponse value, $Res Function(_CreateCommentOnPostInCommunityModelResponse) _then) = __$CreateCommentOnPostInCommunityModelResponseCopyWithImpl;
@override @useResult
$Res call({
 String? message, CreateCommentOnPostInCommunityDataModelResponse? data
});


@override $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$CreateCommentOnPostInCommunityModelResponseCopyWithImpl<$Res>
    implements _$CreateCommentOnPostInCommunityModelResponseCopyWith<$Res> {
  __$CreateCommentOnPostInCommunityModelResponseCopyWithImpl(this._self, this._then);

  final _CreateCommentOnPostInCommunityModelResponse _self;
  final $Res Function(_CreateCommentOnPostInCommunityModelResponse) _then;

/// Create a copy of CreateCommentOnPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = freezed,Object? data = freezed,}) {
  return _then(_CreateCommentOnPostInCommunityModelResponse(
message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as CreateCommentOnPostInCommunityDataModelResponse?,
  ));
}

/// Create a copy of CreateCommentOnPostInCommunityModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$CreateCommentOnPostInCommunityDataModelResponse {

 int? get id; String? get comment;@JsonKey(name: 'doctor_id') int? get doctorId;/// Doctors named in [comment] (v4 only).
@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? get mentions;/// v4 only.
@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? get voiceNote;/// v4 only.
@JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson) List<CommentPicture>? get images;
/// Create a copy of CreateCommentOnPostInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateCommentOnPostInCommunityDataModelResponseCopyWith<CreateCommentOnPostInCommunityDataModelResponse> get copyWith => _$CreateCommentOnPostInCommunityDataModelResponseCopyWithImpl<CreateCommentOnPostInCommunityDataModelResponse>(this as CreateCommentOnPostInCommunityDataModelResponse, _$identity);

  /// Serializes this CreateCommentOnPostInCommunityDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CreateCommentOnPostInCommunityDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateCommentOnPostInCommunityDataModelResponse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.comment, _this.comment) || other.comment == _this.comment)&&(identical(other.doctorId, _this.doctorId) || other.doctorId == _this.doctorId)&&const DeepCollectionEquality().equals(other.mentions, _this.mentions)&&(identical(other.voiceNote, _this.voiceNote) || other.voiceNote == _this.voiceNote)&&const DeepCollectionEquality().equals(other.images, _this.images));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CreateCommentOnPostInCommunityDataModelResponse;
  return Object.hash(runtimeType,_this.id,_this.comment,_this.doctorId,const DeepCollectionEquality().hash(_this.mentions),_this.voiceNote,const DeepCollectionEquality().hash(_this.images));
}

@override
String toString() {
  final _this = this as CreateCommentOnPostInCommunityDataModelResponse;
  return 'CreateCommentOnPostInCommunityDataModelResponse(id: ${_this.id}, comment: ${_this.comment}, doctorId: ${_this.doctorId}, mentions: ${_this.mentions}, voiceNote: ${_this.voiceNote}, images: ${_this.images})';
}


}

/// @nodoc
abstract mixin class $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res>  {
  factory $CreateCommentOnPostInCommunityDataModelResponseCopyWith(CreateCommentOnPostInCommunityDataModelResponse value, $Res Function(CreateCommentOnPostInCommunityDataModelResponse) _then) = _$CreateCommentOnPostInCommunityDataModelResponseCopyWithImpl;
@useResult
$Res call({
 int? id, String? comment,@JsonKey(name: 'doctor_id') int? doctorId,@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? mentions,@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? voiceNote,@JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson) List<CommentPicture>? images
});




}
/// @nodoc
class _$CreateCommentOnPostInCommunityDataModelResponseCopyWithImpl<$Res>
    implements $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res> {
  _$CreateCommentOnPostInCommunityDataModelResponseCopyWithImpl(this._self, this._then);

  final CreateCommentOnPostInCommunityDataModelResponse _self;
  final $Res Function(CreateCommentOnPostInCommunityDataModelResponse) _then;

/// Create a copy of CreateCommentOnPostInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? comment = freezed,Object? doctorId = freezed,Object? mentions = freezed,Object? voiceNote = freezed,Object? images = freezed,}) {
  return _then(CreateCommentOnPostInCommunityDataModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as int?,mentions: freezed == mentions ? _self.mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<Mention>?,voiceNote: freezed == voiceNote ? _self.voiceNote : voiceNote // ignore: cast_nullable_to_non_nullable
as VoiceNote?,images: freezed == images ? _self.images : images // ignore: cast_nullable_to_non_nullable
as List<CommentPicture>?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateCommentOnPostInCommunityDataModelResponse].
extension CreateCommentOnPostInCommunityDataModelResponsePatterns on CreateCommentOnPostInCommunityDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateCommentOnPostInCommunityDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateCommentOnPostInCommunityDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateCommentOnPostInCommunityDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? comment, @JsonKey(name: 'doctor_id')  int? doctorId, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote, @JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson)  List<CommentPicture>? images)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityDataModelResponse() when $default != null:
return $default(_that.id,_that.comment,_that.doctorId,_that.mentions,_that.voiceNote,_that.images);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? comment, @JsonKey(name: 'doctor_id')  int? doctorId, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote, @JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson)  List<CommentPicture>? images)  $default,) {final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityDataModelResponse():
return $default(_that.id,_that.comment,_that.doctorId,_that.mentions,_that.voiceNote,_that.images);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? comment, @JsonKey(name: 'doctor_id')  int? doctorId, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson)  VoiceNote? voiceNote, @JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson)  List<CommentPicture>? images)?  $default,) {final _that = this;
switch (_that) {
case _CreateCommentOnPostInCommunityDataModelResponse() when $default != null:
return $default(_that.id,_that.comment,_that.doctorId,_that.mentions,_that.voiceNote,_that.images);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateCommentOnPostInCommunityDataModelResponse implements CreateCommentOnPostInCommunityDataModelResponse {
  const _CreateCommentOnPostInCommunityDataModelResponse({this.id, this.comment, @JsonKey(name: 'doctor_id') this.doctorId, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) this.voiceNote, @JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson)  List<CommentPicture>? images}): _mentions = mentions,_images = images;
  factory _CreateCommentOnPostInCommunityDataModelResponse.fromJson(Map<String, dynamic> json) => _$CreateCommentOnPostInCommunityDataModelResponseFromJson(json);

@override final  int? id;
@override final  String? comment;
@override@JsonKey(name: 'doctor_id') final  int? doctorId;
/// Doctors named in [comment] (v4 only).
 final  List<Mention>? _mentions;
/// Doctors named in [comment] (v4 only).
@override@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? get mentions {
  final value = _mentions;
  if (value == null) return null;
  if (_mentions is EqualUnmodifiableListView) return _mentions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// v4 only.
@override@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) final  VoiceNote? voiceNote;
/// v4 only.
 final  List<CommentPicture>? _images;
/// v4 only.
@override@JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson) List<CommentPicture>? get images {
  final value = _images;
  if (value == null) return null;
  if (_images is EqualUnmodifiableListView) return _images;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of CreateCommentOnPostInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateCommentOnPostInCommunityDataModelResponseCopyWith<_CreateCommentOnPostInCommunityDataModelResponse> get copyWith => __$CreateCommentOnPostInCommunityDataModelResponseCopyWithImpl<_CreateCommentOnPostInCommunityDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateCommentOnPostInCommunityDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateCommentOnPostInCommunityDataModelResponse&&(identical(other.id, id) || other.id == id)&&(identical(other.comment, comment) || other.comment == comment)&&(identical(other.doctorId, doctorId) || other.doctorId == doctorId)&&const DeepCollectionEquality().equals(other.mentions, _mentions)&&(identical(other.voiceNote, voiceNote) || other.voiceNote == voiceNote)&&const DeepCollectionEquality().equals(other.images, _images));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,comment,doctorId,const DeepCollectionEquality().hash(_mentions),voiceNote,const DeepCollectionEquality().hash(_images));
}

@override
String toString() {
    return 'CreateCommentOnPostInCommunityDataModelResponse(id: $id, comment: $comment, doctorId: $doctorId, mentions: $mentions, voiceNote: $voiceNote, images: $images)';
}


}

/// @nodoc
abstract mixin class _$CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res> implements $CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res> {
  factory _$CreateCommentOnPostInCommunityDataModelResponseCopyWith(_CreateCommentOnPostInCommunityDataModelResponse value, $Res Function(_CreateCommentOnPostInCommunityDataModelResponse) _then) = __$CreateCommentOnPostInCommunityDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? comment,@JsonKey(name: 'doctor_id') int? doctorId,@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? mentions,@JsonKey(name: 'voice_note', fromJson: VoiceNote.fromJson, toJson: VoiceNote.toJson) VoiceNote? voiceNote,@JsonKey(fromJson: CommentPicture.listFromJson, toJson: CommentPicture.listToJson) List<CommentPicture>? images
});




}
/// @nodoc
class __$CreateCommentOnPostInCommunityDataModelResponseCopyWithImpl<$Res>
    implements _$CreateCommentOnPostInCommunityDataModelResponseCopyWith<$Res> {
  __$CreateCommentOnPostInCommunityDataModelResponseCopyWithImpl(this._self, this._then);

  final _CreateCommentOnPostInCommunityDataModelResponse _self;
  final $Res Function(_CreateCommentOnPostInCommunityDataModelResponse) _then;

/// Create a copy of CreateCommentOnPostInCommunityDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? comment = freezed,Object? doctorId = freezed,Object? mentions = freezed,Object? voiceNote = freezed,Object? images = freezed,}) {
  return _then(_CreateCommentOnPostInCommunityDataModelResponse(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,comment: freezed == comment ? _self.comment : comment // ignore: cast_nullable_to_non_nullable
as String?,doctorId: freezed == doctorId ? _self.doctorId : doctorId // ignore: cast_nullable_to_non_nullable
as int?,mentions: freezed == mentions ? _self._mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<Mention>?,voiceNote: freezed == voiceNote ? _self.voiceNote : voiceNote // ignore: cast_nullable_to_non_nullable
as VoiceNote?,images: freezed == images ? _self._images : images // ignore: cast_nullable_to_non_nullable
as List<CommentPicture>?,
  ));
}


}

// dart format on
