// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_api_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatEnvelopeModel {

 bool? get value; String? get message; dynamic get data;
/// Create a copy of ChatEnvelopeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatEnvelopeModelCopyWith<ChatEnvelopeModel> get copyWith => _$ChatEnvelopeModelCopyWithImpl<ChatEnvelopeModel>(this as ChatEnvelopeModel, _$identity);

  /// Serializes this ChatEnvelopeModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatEnvelopeModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatEnvelopeModel&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatEnvelopeModel;
  return Object.hash(runtimeType,_this.value,_this.message,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as ChatEnvelopeModel;
  return 'ChatEnvelopeModel(value: ${_this.value}, message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ChatEnvelopeModelCopyWith<$Res>  {
  factory $ChatEnvelopeModelCopyWith(ChatEnvelopeModel value, $Res Function(ChatEnvelopeModel) _then) = _$ChatEnvelopeModelCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, dynamic data
});




}
/// @nodoc
class _$ChatEnvelopeModelCopyWithImpl<$Res>
    implements $ChatEnvelopeModelCopyWith<$Res> {
  _$ChatEnvelopeModelCopyWithImpl(this._self, this._then);

  final ChatEnvelopeModel _self;
  final $Res Function(ChatEnvelopeModel) _then;

/// Create a copy of ChatEnvelopeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(ChatEnvelopeModel(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatEnvelopeModel].
extension ChatEnvelopeModelPatterns on ChatEnvelopeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatEnvelopeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatEnvelopeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatEnvelopeModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatEnvelopeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatEnvelopeModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatEnvelopeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  dynamic data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatEnvelopeModel() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  dynamic data)  $default,) {final _that = this;
switch (_that) {
case _ChatEnvelopeModel():
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  dynamic data)?  $default,) {final _that = this;
switch (_that) {
case _ChatEnvelopeModel() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatEnvelopeModel implements ChatEnvelopeModel {
  const _ChatEnvelopeModel({this.value, this.message, this.data});
  factory _ChatEnvelopeModel.fromJson(Map<String, dynamic> json) => _$ChatEnvelopeModelFromJson(json);

@override final  bool? value;
@override final  String? message;
@override final  dynamic data;

/// Create a copy of ChatEnvelopeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatEnvelopeModelCopyWith<_ChatEnvelopeModel> get copyWith => __$ChatEnvelopeModelCopyWithImpl<_ChatEnvelopeModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatEnvelopeModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatEnvelopeModel&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.data, data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,const DeepCollectionEquality().hash(data));
}

@override
String toString() {
    return 'ChatEnvelopeModel(value: $value, message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$ChatEnvelopeModelCopyWith<$Res> implements $ChatEnvelopeModelCopyWith<$Res> {
  factory _$ChatEnvelopeModelCopyWith(_ChatEnvelopeModel value, $Res Function(_ChatEnvelopeModel) _then) = __$ChatEnvelopeModelCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, dynamic data
});




}
/// @nodoc
class __$ChatEnvelopeModelCopyWithImpl<$Res>
    implements _$ChatEnvelopeModelCopyWith<$Res> {
  __$ChatEnvelopeModelCopyWithImpl(this._self, this._then);

  final _ChatEnvelopeModel _self;
  final $Res Function(_ChatEnvelopeModel) _then;

/// Create a copy of ChatEnvelopeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(_ChatEnvelopeModel(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as dynamic,
  ));
}


}


/// @nodoc
mixin _$ChatUserModel {

 int? get id; String? get name; String? get lname; String? get image; String? get specialty; String? get workingplace;@JsonKey(name: 'isSyndicateCardRequired') String? get isSyndicateCardRequired; String? get role;@JsonKey(name: 'joined_at') String? get joinedAt;@JsonKey(name: 'mute_notifications', fromJson: _flexibleBoolFromJson) bool? get muteNotifications;
/// Create a copy of ChatUserModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<ChatUserModel> get copyWith => _$ChatUserModelCopyWithImpl<ChatUserModel>(this as ChatUserModel, _$identity);

  /// Serializes this ChatUserModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatUserModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatUserModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lname, _this.lname) || other.lname == _this.lname)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.specialty, _this.specialty) || other.specialty == _this.specialty)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace)&&(identical(other.isSyndicateCardRequired, _this.isSyndicateCardRequired) || other.isSyndicateCardRequired == _this.isSyndicateCardRequired)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.muteNotifications, _this.muteNotifications) || other.muteNotifications == _this.muteNotifications));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatUserModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.lname,_this.image,_this.specialty,_this.workingplace,_this.isSyndicateCardRequired,_this.role,_this.joinedAt,_this.muteNotifications);
}

@override
String toString() {
  final _this = this as ChatUserModel;
  return 'ChatUserModel(id: ${_this.id}, name: ${_this.name}, lname: ${_this.lname}, image: ${_this.image}, specialty: ${_this.specialty}, workingplace: ${_this.workingplace}, isSyndicateCardRequired: ${_this.isSyndicateCardRequired}, role: ${_this.role}, joinedAt: ${_this.joinedAt}, muteNotifications: ${_this.muteNotifications})';
}


}

/// @nodoc
abstract mixin class $ChatUserModelCopyWith<$Res>  {
  factory $ChatUserModelCopyWith(ChatUserModel value, $Res Function(ChatUserModel) _then) = _$ChatUserModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, String? lname, String? image, String? specialty, String? workingplace,@JsonKey(name: 'isSyndicateCardRequired') String? isSyndicateCardRequired, String? role,@JsonKey(name: 'joined_at') String? joinedAt,@JsonKey(name: 'mute_notifications', fromJson: _flexibleBoolFromJson) bool? muteNotifications
});




}
/// @nodoc
class _$ChatUserModelCopyWithImpl<$Res>
    implements $ChatUserModelCopyWith<$Res> {
  _$ChatUserModelCopyWithImpl(this._self, this._then);

  final ChatUserModel _self;
  final $Res Function(ChatUserModel) _then;

/// Create a copy of ChatUserModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? lname = freezed,Object? image = freezed,Object? specialty = freezed,Object? workingplace = freezed,Object? isSyndicateCardRequired = freezed,Object? role = freezed,Object? joinedAt = freezed,Object? muteNotifications = freezed,}) {
  return _then(ChatUserModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,lname: freezed == lname ? _self.lname : lname // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as String?,muteNotifications: freezed == muteNotifications ? _self.muteNotifications : muteNotifications // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatUserModel].
extension ChatUserModelPatterns on ChatUserModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatUserModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatUserModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatUserModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatUserModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatUserModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatUserModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  String? lname,  String? image,  String? specialty,  String? workingplace, @JsonKey(name: 'isSyndicateCardRequired')  String? isSyndicateCardRequired,  String? role, @JsonKey(name: 'joined_at')  String? joinedAt, @JsonKey(name: 'mute_notifications', fromJson: _flexibleBoolFromJson)  bool? muteNotifications)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatUserModel() when $default != null:
return $default(_that.id,_that.name,_that.lname,_that.image,_that.specialty,_that.workingplace,_that.isSyndicateCardRequired,_that.role,_that.joinedAt,_that.muteNotifications);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  String? lname,  String? image,  String? specialty,  String? workingplace, @JsonKey(name: 'isSyndicateCardRequired')  String? isSyndicateCardRequired,  String? role, @JsonKey(name: 'joined_at')  String? joinedAt, @JsonKey(name: 'mute_notifications', fromJson: _flexibleBoolFromJson)  bool? muteNotifications)  $default,) {final _that = this;
switch (_that) {
case _ChatUserModel():
return $default(_that.id,_that.name,_that.lname,_that.image,_that.specialty,_that.workingplace,_that.isSyndicateCardRequired,_that.role,_that.joinedAt,_that.muteNotifications);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  String? lname,  String? image,  String? specialty,  String? workingplace, @JsonKey(name: 'isSyndicateCardRequired')  String? isSyndicateCardRequired,  String? role, @JsonKey(name: 'joined_at')  String? joinedAt, @JsonKey(name: 'mute_notifications', fromJson: _flexibleBoolFromJson)  bool? muteNotifications)?  $default,) {final _that = this;
switch (_that) {
case _ChatUserModel() when $default != null:
return $default(_that.id,_that.name,_that.lname,_that.image,_that.specialty,_that.workingplace,_that.isSyndicateCardRequired,_that.role,_that.joinedAt,_that.muteNotifications);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatUserModel implements ChatUserModel {
  const _ChatUserModel({this.id, this.name, this.lname, this.image, this.specialty, this.workingplace, @JsonKey(name: 'isSyndicateCardRequired') this.isSyndicateCardRequired, this.role, @JsonKey(name: 'joined_at') this.joinedAt, @JsonKey(name: 'mute_notifications', fromJson: _flexibleBoolFromJson) this.muteNotifications});
  factory _ChatUserModel.fromJson(Map<String, dynamic> json) => _$ChatUserModelFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  String? lname;
@override final  String? image;
@override final  String? specialty;
@override final  String? workingplace;
@override@JsonKey(name: 'isSyndicateCardRequired') final  String? isSyndicateCardRequired;
@override final  String? role;
@override@JsonKey(name: 'joined_at') final  String? joinedAt;
@override@JsonKey(name: 'mute_notifications', fromJson: _flexibleBoolFromJson) final  bool? muteNotifications;

/// Create a copy of ChatUserModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatUserModelCopyWith<_ChatUserModel> get copyWith => __$ChatUserModelCopyWithImpl<_ChatUserModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatUserModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatUserModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.lname, lname) || other.lname == lname)&&(identical(other.image, image) || other.image == image)&&(identical(other.specialty, specialty) || other.specialty == specialty)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace)&&(identical(other.isSyndicateCardRequired, isSyndicateCardRequired) || other.isSyndicateCardRequired == isSyndicateCardRequired)&&(identical(other.role, role) || other.role == role)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.muteNotifications, muteNotifications) || other.muteNotifications == muteNotifications));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,lname,image,specialty,workingplace,isSyndicateCardRequired,role,joinedAt,muteNotifications);
}

@override
String toString() {
    return 'ChatUserModel(id: $id, name: $name, lname: $lname, image: $image, specialty: $specialty, workingplace: $workingplace, isSyndicateCardRequired: $isSyndicateCardRequired, role: $role, joinedAt: $joinedAt, muteNotifications: $muteNotifications)';
}


}

/// @nodoc
abstract mixin class _$ChatUserModelCopyWith<$Res> implements $ChatUserModelCopyWith<$Res> {
  factory _$ChatUserModelCopyWith(_ChatUserModel value, $Res Function(_ChatUserModel) _then) = __$ChatUserModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, String? lname, String? image, String? specialty, String? workingplace,@JsonKey(name: 'isSyndicateCardRequired') String? isSyndicateCardRequired, String? role,@JsonKey(name: 'joined_at') String? joinedAt,@JsonKey(name: 'mute_notifications', fromJson: _flexibleBoolFromJson) bool? muteNotifications
});




}
/// @nodoc
class __$ChatUserModelCopyWithImpl<$Res>
    implements _$ChatUserModelCopyWith<$Res> {
  __$ChatUserModelCopyWithImpl(this._self, this._then);

  final _ChatUserModel _self;
  final $Res Function(_ChatUserModel) _then;

/// Create a copy of ChatUserModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? lname = freezed,Object? image = freezed,Object? specialty = freezed,Object? workingplace = freezed,Object? isSyndicateCardRequired = freezed,Object? role = freezed,Object? joinedAt = freezed,Object? muteNotifications = freezed,}) {
  return _then(_ChatUserModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,lname: freezed == lname ? _self.lname : lname // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as String?,muteNotifications: freezed == muteNotifications ? _self.muteNotifications : muteNotifications // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$ChatAttachmentModel {

 int? get id; String? get type;@JsonKey(name: 'original_name') String? get originalName;@JsonKey(name: 'mime_type') String? get mimeType;@JsonKey(name: 'size_bytes', fromJson: _flexibleIntFromJson) int? get sizeBytes;@JsonKey(name: 'duration_seconds', fromJson: _flexibleIntFromJson) int? get durationSeconds;@JsonKey(fromJson: _attachmentUrlFromJson) String? get url;
/// Create a copy of ChatAttachmentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatAttachmentModelCopyWith<ChatAttachmentModel> get copyWith => _$ChatAttachmentModelCopyWithImpl<ChatAttachmentModel>(this as ChatAttachmentModel, _$identity);

  /// Serializes this ChatAttachmentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatAttachmentModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatAttachmentModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.originalName, _this.originalName) || other.originalName == _this.originalName)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.durationSeconds, _this.durationSeconds) || other.durationSeconds == _this.durationSeconds)&&(identical(other.url, _this.url) || other.url == _this.url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatAttachmentModel;
  return Object.hash(runtimeType,_this.id,_this.type,_this.originalName,_this.mimeType,_this.sizeBytes,_this.durationSeconds,_this.url);
}

@override
String toString() {
  final _this = this as ChatAttachmentModel;
  return 'ChatAttachmentModel(id: ${_this.id}, type: ${_this.type}, originalName: ${_this.originalName}, mimeType: ${_this.mimeType}, sizeBytes: ${_this.sizeBytes}, durationSeconds: ${_this.durationSeconds}, url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $ChatAttachmentModelCopyWith<$Res>  {
  factory $ChatAttachmentModelCopyWith(ChatAttachmentModel value, $Res Function(ChatAttachmentModel) _then) = _$ChatAttachmentModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? type,@JsonKey(name: 'original_name') String? originalName,@JsonKey(name: 'mime_type') String? mimeType,@JsonKey(name: 'size_bytes', fromJson: _flexibleIntFromJson) int? sizeBytes,@JsonKey(name: 'duration_seconds', fromJson: _flexibleIntFromJson) int? durationSeconds,@JsonKey(fromJson: _attachmentUrlFromJson) String? url
});




}
/// @nodoc
class _$ChatAttachmentModelCopyWithImpl<$Res>
    implements $ChatAttachmentModelCopyWith<$Res> {
  _$ChatAttachmentModelCopyWithImpl(this._self, this._then);

  final ChatAttachmentModel _self;
  final $Res Function(ChatAttachmentModel) _then;

/// Create a copy of ChatAttachmentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? type = freezed,Object? originalName = freezed,Object? mimeType = freezed,Object? sizeBytes = freezed,Object? durationSeconds = freezed,Object? url = freezed,}) {
  return _then(ChatAttachmentModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,originalName: freezed == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String?,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatAttachmentModel].
extension ChatAttachmentModelPatterns on ChatAttachmentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatAttachmentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatAttachmentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatAttachmentModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatAttachmentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatAttachmentModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatAttachmentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? type, @JsonKey(name: 'original_name')  String? originalName, @JsonKey(name: 'mime_type')  String? mimeType, @JsonKey(name: 'size_bytes', fromJson: _flexibleIntFromJson)  int? sizeBytes, @JsonKey(name: 'duration_seconds', fromJson: _flexibleIntFromJson)  int? durationSeconds, @JsonKey(fromJson: _attachmentUrlFromJson)  String? url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatAttachmentModel() when $default != null:
return $default(_that.id,_that.type,_that.originalName,_that.mimeType,_that.sizeBytes,_that.durationSeconds,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? type, @JsonKey(name: 'original_name')  String? originalName, @JsonKey(name: 'mime_type')  String? mimeType, @JsonKey(name: 'size_bytes', fromJson: _flexibleIntFromJson)  int? sizeBytes, @JsonKey(name: 'duration_seconds', fromJson: _flexibleIntFromJson)  int? durationSeconds, @JsonKey(fromJson: _attachmentUrlFromJson)  String? url)  $default,) {final _that = this;
switch (_that) {
case _ChatAttachmentModel():
return $default(_that.id,_that.type,_that.originalName,_that.mimeType,_that.sizeBytes,_that.durationSeconds,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? type, @JsonKey(name: 'original_name')  String? originalName, @JsonKey(name: 'mime_type')  String? mimeType, @JsonKey(name: 'size_bytes', fromJson: _flexibleIntFromJson)  int? sizeBytes, @JsonKey(name: 'duration_seconds', fromJson: _flexibleIntFromJson)  int? durationSeconds, @JsonKey(fromJson: _attachmentUrlFromJson)  String? url)?  $default,) {final _that = this;
switch (_that) {
case _ChatAttachmentModel() when $default != null:
return $default(_that.id,_that.type,_that.originalName,_that.mimeType,_that.sizeBytes,_that.durationSeconds,_that.url);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatAttachmentModel implements ChatAttachmentModel {
  const _ChatAttachmentModel({this.id, this.type, @JsonKey(name: 'original_name') this.originalName, @JsonKey(name: 'mime_type') this.mimeType, @JsonKey(name: 'size_bytes', fromJson: _flexibleIntFromJson) this.sizeBytes, @JsonKey(name: 'duration_seconds', fromJson: _flexibleIntFromJson) this.durationSeconds, @JsonKey(fromJson: _attachmentUrlFromJson) this.url});
  factory _ChatAttachmentModel.fromJson(Map<String, dynamic> json) => _$ChatAttachmentModelFromJson(json);

@override final  int? id;
@override final  String? type;
@override@JsonKey(name: 'original_name') final  String? originalName;
@override@JsonKey(name: 'mime_type') final  String? mimeType;
@override@JsonKey(name: 'size_bytes', fromJson: _flexibleIntFromJson) final  int? sizeBytes;
@override@JsonKey(name: 'duration_seconds', fromJson: _flexibleIntFromJson) final  int? durationSeconds;
@override@JsonKey(fromJson: _attachmentUrlFromJson) final  String? url;

/// Create a copy of ChatAttachmentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatAttachmentModelCopyWith<_ChatAttachmentModel> get copyWith => __$ChatAttachmentModelCopyWithImpl<_ChatAttachmentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatAttachmentModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatAttachmentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.originalName, originalName) || other.originalName == originalName)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.durationSeconds, durationSeconds) || other.durationSeconds == durationSeconds)&&(identical(other.url, url) || other.url == url));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,originalName,mimeType,sizeBytes,durationSeconds,url);
}

@override
String toString() {
    return 'ChatAttachmentModel(id: $id, type: $type, originalName: $originalName, mimeType: $mimeType, sizeBytes: $sizeBytes, durationSeconds: $durationSeconds, url: $url)';
}


}

/// @nodoc
abstract mixin class _$ChatAttachmentModelCopyWith<$Res> implements $ChatAttachmentModelCopyWith<$Res> {
  factory _$ChatAttachmentModelCopyWith(_ChatAttachmentModel value, $Res Function(_ChatAttachmentModel) _then) = __$ChatAttachmentModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? type,@JsonKey(name: 'original_name') String? originalName,@JsonKey(name: 'mime_type') String? mimeType,@JsonKey(name: 'size_bytes', fromJson: _flexibleIntFromJson) int? sizeBytes,@JsonKey(name: 'duration_seconds', fromJson: _flexibleIntFromJson) int? durationSeconds,@JsonKey(fromJson: _attachmentUrlFromJson) String? url
});




}
/// @nodoc
class __$ChatAttachmentModelCopyWithImpl<$Res>
    implements _$ChatAttachmentModelCopyWith<$Res> {
  __$ChatAttachmentModelCopyWithImpl(this._self, this._then);

  final _ChatAttachmentModel _self;
  final $Res Function(_ChatAttachmentModel) _then;

/// Create a copy of ChatAttachmentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? type = freezed,Object? originalName = freezed,Object? mimeType = freezed,Object? sizeBytes = freezed,Object? durationSeconds = freezed,Object? url = freezed,}) {
  return _then(_ChatAttachmentModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,originalName: freezed == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String?,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,sizeBytes: freezed == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int?,durationSeconds: freezed == durationSeconds ? _self.durationSeconds : durationSeconds // ignore: cast_nullable_to_non_nullable
as int?,url: freezed == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ChatReactionModel {

 String? get emoji;@JsonKey(fromJson: _flexibleIntFromJson) int? get count; List<ChatUserModel>? get users;
/// Create a copy of ChatReactionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatReactionModelCopyWith<ChatReactionModel> get copyWith => _$ChatReactionModelCopyWithImpl<ChatReactionModel>(this as ChatReactionModel, _$identity);

  /// Serializes this ChatReactionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatReactionModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatReactionModel&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.count, _this.count) || other.count == _this.count)&&const DeepCollectionEquality().equals(other.users, _this.users));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatReactionModel;
  return Object.hash(runtimeType,_this.emoji,_this.count,const DeepCollectionEquality().hash(_this.users));
}

@override
String toString() {
  final _this = this as ChatReactionModel;
  return 'ChatReactionModel(emoji: ${_this.emoji}, count: ${_this.count}, users: ${_this.users})';
}


}

/// @nodoc
abstract mixin class $ChatReactionModelCopyWith<$Res>  {
  factory $ChatReactionModelCopyWith(ChatReactionModel value, $Res Function(ChatReactionModel) _then) = _$ChatReactionModelCopyWithImpl;
@useResult
$Res call({
 String? emoji,@JsonKey(fromJson: _flexibleIntFromJson) int? count, List<ChatUserModel>? users
});




}
/// @nodoc
class _$ChatReactionModelCopyWithImpl<$Res>
    implements $ChatReactionModelCopyWith<$Res> {
  _$ChatReactionModelCopyWithImpl(this._self, this._then);

  final ChatReactionModel _self;
  final $Res Function(ChatReactionModel) _then;

/// Create a copy of ChatReactionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? emoji = freezed,Object? count = freezed,Object? users = freezed,}) {
  return _then(ChatReactionModel(
emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,users: freezed == users ? _self.users : users // ignore: cast_nullable_to_non_nullable
as List<ChatUserModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatReactionModel].
extension ChatReactionModelPatterns on ChatReactionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatReactionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatReactionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatReactionModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatReactionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatReactionModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatReactionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? emoji, @JsonKey(fromJson: _flexibleIntFromJson)  int? count,  List<ChatUserModel>? users)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatReactionModel() when $default != null:
return $default(_that.emoji,_that.count,_that.users);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? emoji, @JsonKey(fromJson: _flexibleIntFromJson)  int? count,  List<ChatUserModel>? users)  $default,) {final _that = this;
switch (_that) {
case _ChatReactionModel():
return $default(_that.emoji,_that.count,_that.users);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? emoji, @JsonKey(fromJson: _flexibleIntFromJson)  int? count,  List<ChatUserModel>? users)?  $default,) {final _that = this;
switch (_that) {
case _ChatReactionModel() when $default != null:
return $default(_that.emoji,_that.count,_that.users);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatReactionModel implements ChatReactionModel {
  const _ChatReactionModel({this.emoji, @JsonKey(fromJson: _flexibleIntFromJson) this.count,  List<ChatUserModel>? users}): _users = users;
  factory _ChatReactionModel.fromJson(Map<String, dynamic> json) => _$ChatReactionModelFromJson(json);

@override final  String? emoji;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? count;
 final  List<ChatUserModel>? _users;
@override List<ChatUserModel>? get users {
  final value = _users;
  if (value == null) return null;
  if (_users is EqualUnmodifiableListView) return _users;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ChatReactionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatReactionModelCopyWith<_ChatReactionModel> get copyWith => __$ChatReactionModelCopyWithImpl<_ChatReactionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatReactionModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatReactionModel&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.count, count) || other.count == count)&&const DeepCollectionEquality().equals(other.users, _users));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,emoji,count,const DeepCollectionEquality().hash(_users));
}

@override
String toString() {
    return 'ChatReactionModel(emoji: $emoji, count: $count, users: $users)';
}


}

/// @nodoc
abstract mixin class _$ChatReactionModelCopyWith<$Res> implements $ChatReactionModelCopyWith<$Res> {
  factory _$ChatReactionModelCopyWith(_ChatReactionModel value, $Res Function(_ChatReactionModel) _then) = __$ChatReactionModelCopyWithImpl;
@override @useResult
$Res call({
 String? emoji,@JsonKey(fromJson: _flexibleIntFromJson) int? count, List<ChatUserModel>? users
});




}
/// @nodoc
class __$ChatReactionModelCopyWithImpl<$Res>
    implements _$ChatReactionModelCopyWith<$Res> {
  __$ChatReactionModelCopyWithImpl(this._self, this._then);

  final _ChatReactionModel _self;
  final $Res Function(_ChatReactionModel) _then;

/// Create a copy of ChatReactionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? emoji = freezed,Object? count = freezed,Object? users = freezed,}) {
  return _then(_ChatReactionModel(
emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,count: freezed == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int?,users: freezed == users ? _self._users : users // ignore: cast_nullable_to_non_nullable
as List<ChatUserModel>?,
  ));
}


}


/// @nodoc
mixin _$ChatReplyToModel {

 int? get id; String? get type; String? get content;@JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) int? get senderId; ChatUserModel? get sender;
/// Create a copy of ChatReplyToModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatReplyToModelCopyWith<ChatReplyToModel> get copyWith => _$ChatReplyToModelCopyWithImpl<ChatReplyToModel>(this as ChatReplyToModel, _$identity);

  /// Serializes this ChatReplyToModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatReplyToModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatReplyToModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.senderId, _this.senderId) || other.senderId == _this.senderId)&&(identical(other.sender, _this.sender) || other.sender == _this.sender));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatReplyToModel;
  return Object.hash(runtimeType,_this.id,_this.type,_this.content,_this.senderId,_this.sender);
}

@override
String toString() {
  final _this = this as ChatReplyToModel;
  return 'ChatReplyToModel(id: ${_this.id}, type: ${_this.type}, content: ${_this.content}, senderId: ${_this.senderId}, sender: ${_this.sender})';
}


}

/// @nodoc
abstract mixin class $ChatReplyToModelCopyWith<$Res>  {
  factory $ChatReplyToModelCopyWith(ChatReplyToModel value, $Res Function(ChatReplyToModel) _then) = _$ChatReplyToModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? type, String? content,@JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) int? senderId, ChatUserModel? sender
});


$ChatUserModelCopyWith<$Res>? get sender;

}
/// @nodoc
class _$ChatReplyToModelCopyWithImpl<$Res>
    implements $ChatReplyToModelCopyWith<$Res> {
  _$ChatReplyToModelCopyWithImpl(this._self, this._then);

  final ChatReplyToModel _self;
  final $Res Function(ChatReplyToModel) _then;

/// Create a copy of ChatReplyToModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? type = freezed,Object? content = freezed,Object? senderId = freezed,Object? sender = freezed,}) {
  return _then(ChatReplyToModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as int?,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,
  ));
}
/// Create a copy of ChatReplyToModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get sender {
    if (_self.sender == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.sender!, (value) {
    return _then(_self.copyWith(sender: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatReplyToModel].
extension ChatReplyToModelPatterns on ChatReplyToModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatReplyToModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatReplyToModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatReplyToModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatReplyToModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatReplyToModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatReplyToModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? type,  String? content, @JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson)  int? senderId,  ChatUserModel? sender)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatReplyToModel() when $default != null:
return $default(_that.id,_that.type,_that.content,_that.senderId,_that.sender);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? type,  String? content, @JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson)  int? senderId,  ChatUserModel? sender)  $default,) {final _that = this;
switch (_that) {
case _ChatReplyToModel():
return $default(_that.id,_that.type,_that.content,_that.senderId,_that.sender);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? type,  String? content, @JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson)  int? senderId,  ChatUserModel? sender)?  $default,) {final _that = this;
switch (_that) {
case _ChatReplyToModel() when $default != null:
return $default(_that.id,_that.type,_that.content,_that.senderId,_that.sender);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatReplyToModel implements ChatReplyToModel {
  const _ChatReplyToModel({this.id, this.type, this.content, @JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) this.senderId, this.sender});
  factory _ChatReplyToModel.fromJson(Map<String, dynamic> json) => _$ChatReplyToModelFromJson(json);

@override final  int? id;
@override final  String? type;
@override final  String? content;
@override@JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) final  int? senderId;
@override final  ChatUserModel? sender;

/// Create a copy of ChatReplyToModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatReplyToModelCopyWith<_ChatReplyToModel> get copyWith => __$ChatReplyToModelCopyWithImpl<_ChatReplyToModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatReplyToModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatReplyToModel&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.content, content) || other.content == content)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.sender, sender) || other.sender == sender));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,content,senderId,sender);
}

@override
String toString() {
    return 'ChatReplyToModel(id: $id, type: $type, content: $content, senderId: $senderId, sender: $sender)';
}


}

/// @nodoc
abstract mixin class _$ChatReplyToModelCopyWith<$Res> implements $ChatReplyToModelCopyWith<$Res> {
  factory _$ChatReplyToModelCopyWith(_ChatReplyToModel value, $Res Function(_ChatReplyToModel) _then) = __$ChatReplyToModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? type, String? content,@JsonKey(name: 'sender_id', fromJson: _flexibleIntFromJson) int? senderId, ChatUserModel? sender
});


@override $ChatUserModelCopyWith<$Res>? get sender;

}
/// @nodoc
class __$ChatReplyToModelCopyWithImpl<$Res>
    implements _$ChatReplyToModelCopyWith<$Res> {
  __$ChatReplyToModelCopyWithImpl(this._self, this._then);

  final _ChatReplyToModel _self;
  final $Res Function(_ChatReplyToModel) _then;

/// Create a copy of ChatReplyToModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? type = freezed,Object? content = freezed,Object? senderId = freezed,Object? sender = freezed,}) {
  return _then(_ChatReplyToModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,senderId: freezed == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as int?,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,
  ));
}

/// Create a copy of ChatReplyToModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get sender {
    if (_self.sender == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.sender!, (value) {
    return _then(_self.copyWith(sender: value));
  });
}
}


/// @nodoc
mixin _$ChatDeliveryReceiptModel {

 int? get id; String? get name; String? get lname; String? get image; String? get specialty; String? get workingplace;@JsonKey(name: 'isSyndicateCardRequired') String? get isSyndicateCardRequired;@JsonKey(name: 'delivered_at') String? get deliveredAt;@JsonKey(name: 'read_at') String? get readAt;
/// Create a copy of ChatDeliveryReceiptModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatDeliveryReceiptModelCopyWith<ChatDeliveryReceiptModel> get copyWith => _$ChatDeliveryReceiptModelCopyWithImpl<ChatDeliveryReceiptModel>(this as ChatDeliveryReceiptModel, _$identity);

  /// Serializes this ChatDeliveryReceiptModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatDeliveryReceiptModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatDeliveryReceiptModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lname, _this.lname) || other.lname == _this.lname)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.specialty, _this.specialty) || other.specialty == _this.specialty)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace)&&(identical(other.isSyndicateCardRequired, _this.isSyndicateCardRequired) || other.isSyndicateCardRequired == _this.isSyndicateCardRequired)&&(identical(other.deliveredAt, _this.deliveredAt) || other.deliveredAt == _this.deliveredAt)&&(identical(other.readAt, _this.readAt) || other.readAt == _this.readAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatDeliveryReceiptModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.lname,_this.image,_this.specialty,_this.workingplace,_this.isSyndicateCardRequired,_this.deliveredAt,_this.readAt);
}

@override
String toString() {
  final _this = this as ChatDeliveryReceiptModel;
  return 'ChatDeliveryReceiptModel(id: ${_this.id}, name: ${_this.name}, lname: ${_this.lname}, image: ${_this.image}, specialty: ${_this.specialty}, workingplace: ${_this.workingplace}, isSyndicateCardRequired: ${_this.isSyndicateCardRequired}, deliveredAt: ${_this.deliveredAt}, readAt: ${_this.readAt})';
}


}

/// @nodoc
abstract mixin class $ChatDeliveryReceiptModelCopyWith<$Res>  {
  factory $ChatDeliveryReceiptModelCopyWith(ChatDeliveryReceiptModel value, $Res Function(ChatDeliveryReceiptModel) _then) = _$ChatDeliveryReceiptModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, String? lname, String? image, String? specialty, String? workingplace,@JsonKey(name: 'isSyndicateCardRequired') String? isSyndicateCardRequired,@JsonKey(name: 'delivered_at') String? deliveredAt,@JsonKey(name: 'read_at') String? readAt
});




}
/// @nodoc
class _$ChatDeliveryReceiptModelCopyWithImpl<$Res>
    implements $ChatDeliveryReceiptModelCopyWith<$Res> {
  _$ChatDeliveryReceiptModelCopyWithImpl(this._self, this._then);

  final ChatDeliveryReceiptModel _self;
  final $Res Function(ChatDeliveryReceiptModel) _then;

/// Create a copy of ChatDeliveryReceiptModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? lname = freezed,Object? image = freezed,Object? specialty = freezed,Object? workingplace = freezed,Object? isSyndicateCardRequired = freezed,Object? deliveredAt = freezed,Object? readAt = freezed,}) {
  return _then(ChatDeliveryReceiptModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,lname: freezed == lname ? _self.lname : lname // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as String?,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatDeliveryReceiptModel].
extension ChatDeliveryReceiptModelPatterns on ChatDeliveryReceiptModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatDeliveryReceiptModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatDeliveryReceiptModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatDeliveryReceiptModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatDeliveryReceiptModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatDeliveryReceiptModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatDeliveryReceiptModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  String? lname,  String? image,  String? specialty,  String? workingplace, @JsonKey(name: 'isSyndicateCardRequired')  String? isSyndicateCardRequired, @JsonKey(name: 'delivered_at')  String? deliveredAt, @JsonKey(name: 'read_at')  String? readAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatDeliveryReceiptModel() when $default != null:
return $default(_that.id,_that.name,_that.lname,_that.image,_that.specialty,_that.workingplace,_that.isSyndicateCardRequired,_that.deliveredAt,_that.readAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  String? lname,  String? image,  String? specialty,  String? workingplace, @JsonKey(name: 'isSyndicateCardRequired')  String? isSyndicateCardRequired, @JsonKey(name: 'delivered_at')  String? deliveredAt, @JsonKey(name: 'read_at')  String? readAt)  $default,) {final _that = this;
switch (_that) {
case _ChatDeliveryReceiptModel():
return $default(_that.id,_that.name,_that.lname,_that.image,_that.specialty,_that.workingplace,_that.isSyndicateCardRequired,_that.deliveredAt,_that.readAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  String? lname,  String? image,  String? specialty,  String? workingplace, @JsonKey(name: 'isSyndicateCardRequired')  String? isSyndicateCardRequired, @JsonKey(name: 'delivered_at')  String? deliveredAt, @JsonKey(name: 'read_at')  String? readAt)?  $default,) {final _that = this;
switch (_that) {
case _ChatDeliveryReceiptModel() when $default != null:
return $default(_that.id,_that.name,_that.lname,_that.image,_that.specialty,_that.workingplace,_that.isSyndicateCardRequired,_that.deliveredAt,_that.readAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatDeliveryReceiptModel implements ChatDeliveryReceiptModel {
  const _ChatDeliveryReceiptModel({this.id, this.name, this.lname, this.image, this.specialty, this.workingplace, @JsonKey(name: 'isSyndicateCardRequired') this.isSyndicateCardRequired, @JsonKey(name: 'delivered_at') this.deliveredAt, @JsonKey(name: 'read_at') this.readAt});
  factory _ChatDeliveryReceiptModel.fromJson(Map<String, dynamic> json) => _$ChatDeliveryReceiptModelFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  String? lname;
@override final  String? image;
@override final  String? specialty;
@override final  String? workingplace;
@override@JsonKey(name: 'isSyndicateCardRequired') final  String? isSyndicateCardRequired;
@override@JsonKey(name: 'delivered_at') final  String? deliveredAt;
@override@JsonKey(name: 'read_at') final  String? readAt;

/// Create a copy of ChatDeliveryReceiptModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatDeliveryReceiptModelCopyWith<_ChatDeliveryReceiptModel> get copyWith => __$ChatDeliveryReceiptModelCopyWithImpl<_ChatDeliveryReceiptModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatDeliveryReceiptModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatDeliveryReceiptModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.lname, lname) || other.lname == lname)&&(identical(other.image, image) || other.image == image)&&(identical(other.specialty, specialty) || other.specialty == specialty)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace)&&(identical(other.isSyndicateCardRequired, isSyndicateCardRequired) || other.isSyndicateCardRequired == isSyndicateCardRequired)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt)&&(identical(other.readAt, readAt) || other.readAt == readAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,lname,image,specialty,workingplace,isSyndicateCardRequired,deliveredAt,readAt);
}

@override
String toString() {
    return 'ChatDeliveryReceiptModel(id: $id, name: $name, lname: $lname, image: $image, specialty: $specialty, workingplace: $workingplace, isSyndicateCardRequired: $isSyndicateCardRequired, deliveredAt: $deliveredAt, readAt: $readAt)';
}


}

/// @nodoc
abstract mixin class _$ChatDeliveryReceiptModelCopyWith<$Res> implements $ChatDeliveryReceiptModelCopyWith<$Res> {
  factory _$ChatDeliveryReceiptModelCopyWith(_ChatDeliveryReceiptModel value, $Res Function(_ChatDeliveryReceiptModel) _then) = __$ChatDeliveryReceiptModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, String? lname, String? image, String? specialty, String? workingplace,@JsonKey(name: 'isSyndicateCardRequired') String? isSyndicateCardRequired,@JsonKey(name: 'delivered_at') String? deliveredAt,@JsonKey(name: 'read_at') String? readAt
});




}
/// @nodoc
class __$ChatDeliveryReceiptModelCopyWithImpl<$Res>
    implements _$ChatDeliveryReceiptModelCopyWith<$Res> {
  __$ChatDeliveryReceiptModelCopyWithImpl(this._self, this._then);

  final _ChatDeliveryReceiptModel _self;
  final $Res Function(_ChatDeliveryReceiptModel) _then;

/// Create a copy of ChatDeliveryReceiptModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? lname = freezed,Object? image = freezed,Object? specialty = freezed,Object? workingplace = freezed,Object? isSyndicateCardRequired = freezed,Object? deliveredAt = freezed,Object? readAt = freezed,}) {
  return _then(_ChatDeliveryReceiptModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,lname: freezed == lname ? _self.lname : lname // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as String?,readAt: freezed == readAt ? _self.readAt : readAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$ChatMessageModel {

 int? get id;@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? get conversationId; ChatUserModel? get sender; String? get type;@JsonKey(name: 'system_event') String? get systemEvent; String? get content; List<ChatAttachmentModel>? get attachments;@JsonKey(name: 'reply_to') ChatReplyToModel? get replyTo; List<ChatUserModel>? get reads;@JsonKey(name: 'reads_count', fromJson: _flexibleIntFromJson) int? get readsCount; List<ChatReactionModel>? get reactions; String? get status;@JsonKey(name: 'delivered_to_count', fromJson: _flexibleIntFromJson) int? get deliveredToCount;@JsonKey(name: 'seen_by_count', fromJson: _flexibleIntFromJson) int? get seenByCount; List<ChatDeliveryReceiptModel>? get delivery;@JsonKey(name: 'is_deleted', fromJson: _flexibleBoolFromJson) bool? get isDeleted;@JsonKey(name: 'is_edited', fromJson: _flexibleBoolFromJson) bool? get isEdited;@JsonKey(name: 'is_forwarded', fromJson: _flexibleBoolFromJson) bool? get isForwarded;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;/// Doctors named in [content] (v4 only; live events leave it out).
@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? get mentions;/// I blocked the sender: a group folds this message (v4 only).
@JsonKey(name: 'sender_blocked', fromJson: _flexibleBoolFromJson) bool? get senderBlocked;
/// Create a copy of ChatMessageModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageModelCopyWith<ChatMessageModel> get copyWith => _$ChatMessageModelCopyWithImpl<ChatMessageModel>(this as ChatMessageModel, _$identity);

  /// Serializes this ChatMessageModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatMessageModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.sender, _this.sender) || other.sender == _this.sender)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.systemEvent, _this.systemEvent) || other.systemEvent == _this.systemEvent)&&(identical(other.content, _this.content) || other.content == _this.content)&&const DeepCollectionEquality().equals(other.attachments, _this.attachments)&&(identical(other.replyTo, _this.replyTo) || other.replyTo == _this.replyTo)&&const DeepCollectionEquality().equals(other.reads, _this.reads)&&(identical(other.readsCount, _this.readsCount) || other.readsCount == _this.readsCount)&&const DeepCollectionEquality().equals(other.reactions, _this.reactions)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.deliveredToCount, _this.deliveredToCount) || other.deliveredToCount == _this.deliveredToCount)&&(identical(other.seenByCount, _this.seenByCount) || other.seenByCount == _this.seenByCount)&&const DeepCollectionEquality().equals(other.delivery, _this.delivery)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.isEdited, _this.isEdited) || other.isEdited == _this.isEdited)&&(identical(other.isForwarded, _this.isForwarded) || other.isForwarded == _this.isForwarded)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.mentions, _this.mentions)&&(identical(other.senderBlocked, _this.senderBlocked) || other.senderBlocked == _this.senderBlocked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessageModel;
  return Object.hashAll([runtimeType,_this.id,_this.conversationId,_this.sender,_this.type,_this.systemEvent,_this.content,const DeepCollectionEquality().hash(_this.attachments),_this.replyTo,const DeepCollectionEquality().hash(_this.reads),_this.readsCount,const DeepCollectionEquality().hash(_this.reactions),_this.status,_this.deliveredToCount,_this.seenByCount,const DeepCollectionEquality().hash(_this.delivery),_this.isDeleted,_this.isEdited,_this.isForwarded,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.mentions),_this.senderBlocked]);
}

@override
String toString() {
  final _this = this as ChatMessageModel;
  return 'ChatMessageModel(id: ${_this.id}, conversationId: ${_this.conversationId}, sender: ${_this.sender}, type: ${_this.type}, systemEvent: ${_this.systemEvent}, content: ${_this.content}, attachments: ${_this.attachments}, replyTo: ${_this.replyTo}, reads: ${_this.reads}, readsCount: ${_this.readsCount}, reactions: ${_this.reactions}, status: ${_this.status}, deliveredToCount: ${_this.deliveredToCount}, seenByCount: ${_this.seenByCount}, delivery: ${_this.delivery}, isDeleted: ${_this.isDeleted}, isEdited: ${_this.isEdited}, isForwarded: ${_this.isForwarded}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, mentions: ${_this.mentions}, senderBlocked: ${_this.senderBlocked})';
}


}

/// @nodoc
abstract mixin class $ChatMessageModelCopyWith<$Res>  {
  factory $ChatMessageModelCopyWith(ChatMessageModel value, $Res Function(ChatMessageModel) _then) = _$ChatMessageModelCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? conversationId, ChatUserModel? sender, String? type,@JsonKey(name: 'system_event') String? systemEvent, String? content, List<ChatAttachmentModel>? attachments,@JsonKey(name: 'reply_to') ChatReplyToModel? replyTo, List<ChatUserModel>? reads,@JsonKey(name: 'reads_count', fromJson: _flexibleIntFromJson) int? readsCount, List<ChatReactionModel>? reactions, String? status,@JsonKey(name: 'delivered_to_count', fromJson: _flexibleIntFromJson) int? deliveredToCount,@JsonKey(name: 'seen_by_count', fromJson: _flexibleIntFromJson) int? seenByCount, List<ChatDeliveryReceiptModel>? delivery,@JsonKey(name: 'is_deleted', fromJson: _flexibleBoolFromJson) bool? isDeleted,@JsonKey(name: 'is_edited', fromJson: _flexibleBoolFromJson) bool? isEdited,@JsonKey(name: 'is_forwarded', fromJson: _flexibleBoolFromJson) bool? isForwarded,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? mentions,@JsonKey(name: 'sender_blocked', fromJson: _flexibleBoolFromJson) bool? senderBlocked
});


$ChatUserModelCopyWith<$Res>? get sender;$ChatReplyToModelCopyWith<$Res>? get replyTo;

}
/// @nodoc
class _$ChatMessageModelCopyWithImpl<$Res>
    implements $ChatMessageModelCopyWith<$Res> {
  _$ChatMessageModelCopyWithImpl(this._self, this._then);

  final ChatMessageModel _self;
  final $Res Function(ChatMessageModel) _then;

/// Create a copy of ChatMessageModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? conversationId = freezed,Object? sender = freezed,Object? type = freezed,Object? systemEvent = freezed,Object? content = freezed,Object? attachments = freezed,Object? replyTo = freezed,Object? reads = freezed,Object? readsCount = freezed,Object? reactions = freezed,Object? status = freezed,Object? deliveredToCount = freezed,Object? seenByCount = freezed,Object? delivery = freezed,Object? isDeleted = freezed,Object? isEdited = freezed,Object? isForwarded = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? mentions = freezed,Object? senderBlocked = freezed,}) {
  return _then(ChatMessageModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as int?,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,systemEvent: freezed == systemEvent ? _self.systemEvent : systemEvent // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,attachments: freezed == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<ChatAttachmentModel>?,replyTo: freezed == replyTo ? _self.replyTo : replyTo // ignore: cast_nullable_to_non_nullable
as ChatReplyToModel?,reads: freezed == reads ? _self.reads : reads // ignore: cast_nullable_to_non_nullable
as List<ChatUserModel>?,readsCount: freezed == readsCount ? _self.readsCount : readsCount // ignore: cast_nullable_to_non_nullable
as int?,reactions: freezed == reactions ? _self.reactions : reactions // ignore: cast_nullable_to_non_nullable
as List<ChatReactionModel>?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,deliveredToCount: freezed == deliveredToCount ? _self.deliveredToCount : deliveredToCount // ignore: cast_nullable_to_non_nullable
as int?,seenByCount: freezed == seenByCount ? _self.seenByCount : seenByCount // ignore: cast_nullable_to_non_nullable
as int?,delivery: freezed == delivery ? _self.delivery : delivery // ignore: cast_nullable_to_non_nullable
as List<ChatDeliveryReceiptModel>?,isDeleted: freezed == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool?,isEdited: freezed == isEdited ? _self.isEdited : isEdited // ignore: cast_nullable_to_non_nullable
as bool?,isForwarded: freezed == isForwarded ? _self.isForwarded : isForwarded // ignore: cast_nullable_to_non_nullable
as bool?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,mentions: freezed == mentions ? _self.mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<Mention>?,senderBlocked: freezed == senderBlocked ? _self.senderBlocked : senderBlocked // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of ChatMessageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get sender {
    if (_self.sender == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.sender!, (value) {
    return _then(_self.copyWith(sender: value));
  });
}/// Create a copy of ChatMessageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatReplyToModelCopyWith<$Res>? get replyTo {
    if (_self.replyTo == null) {
    return null;
  }

  return $ChatReplyToModelCopyWith<$Res>(_self.replyTo!, (value) {
    return _then(_self.copyWith(replyTo: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatMessageModel].
extension ChatMessageModelPatterns on ChatMessageModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessageModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessageModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessageModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessageModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessageModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessageModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId,  ChatUserModel? sender,  String? type, @JsonKey(name: 'system_event')  String? systemEvent,  String? content,  List<ChatAttachmentModel>? attachments, @JsonKey(name: 'reply_to')  ChatReplyToModel? replyTo,  List<ChatUserModel>? reads, @JsonKey(name: 'reads_count', fromJson: _flexibleIntFromJson)  int? readsCount,  List<ChatReactionModel>? reactions,  String? status, @JsonKey(name: 'delivered_to_count', fromJson: _flexibleIntFromJson)  int? deliveredToCount, @JsonKey(name: 'seen_by_count', fromJson: _flexibleIntFromJson)  int? seenByCount,  List<ChatDeliveryReceiptModel>? delivery, @JsonKey(name: 'is_deleted', fromJson: _flexibleBoolFromJson)  bool? isDeleted, @JsonKey(name: 'is_edited', fromJson: _flexibleBoolFromJson)  bool? isEdited, @JsonKey(name: 'is_forwarded', fromJson: _flexibleBoolFromJson)  bool? isForwarded, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'sender_blocked', fromJson: _flexibleBoolFromJson)  bool? senderBlocked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageModel() when $default != null:
return $default(_that.id,_that.conversationId,_that.sender,_that.type,_that.systemEvent,_that.content,_that.attachments,_that.replyTo,_that.reads,_that.readsCount,_that.reactions,_that.status,_that.deliveredToCount,_that.seenByCount,_that.delivery,_that.isDeleted,_that.isEdited,_that.isForwarded,_that.createdAt,_that.updatedAt,_that.mentions,_that.senderBlocked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId,  ChatUserModel? sender,  String? type, @JsonKey(name: 'system_event')  String? systemEvent,  String? content,  List<ChatAttachmentModel>? attachments, @JsonKey(name: 'reply_to')  ChatReplyToModel? replyTo,  List<ChatUserModel>? reads, @JsonKey(name: 'reads_count', fromJson: _flexibleIntFromJson)  int? readsCount,  List<ChatReactionModel>? reactions,  String? status, @JsonKey(name: 'delivered_to_count', fromJson: _flexibleIntFromJson)  int? deliveredToCount, @JsonKey(name: 'seen_by_count', fromJson: _flexibleIntFromJson)  int? seenByCount,  List<ChatDeliveryReceiptModel>? delivery, @JsonKey(name: 'is_deleted', fromJson: _flexibleBoolFromJson)  bool? isDeleted, @JsonKey(name: 'is_edited', fromJson: _flexibleBoolFromJson)  bool? isEdited, @JsonKey(name: 'is_forwarded', fromJson: _flexibleBoolFromJson)  bool? isForwarded, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'sender_blocked', fromJson: _flexibleBoolFromJson)  bool? senderBlocked)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageModel():
return $default(_that.id,_that.conversationId,_that.sender,_that.type,_that.systemEvent,_that.content,_that.attachments,_that.replyTo,_that.reads,_that.readsCount,_that.reactions,_that.status,_that.deliveredToCount,_that.seenByCount,_that.delivery,_that.isDeleted,_that.isEdited,_that.isForwarded,_that.createdAt,_that.updatedAt,_that.mentions,_that.senderBlocked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId,  ChatUserModel? sender,  String? type, @JsonKey(name: 'system_event')  String? systemEvent,  String? content,  List<ChatAttachmentModel>? attachments, @JsonKey(name: 'reply_to')  ChatReplyToModel? replyTo,  List<ChatUserModel>? reads, @JsonKey(name: 'reads_count', fromJson: _flexibleIntFromJson)  int? readsCount,  List<ChatReactionModel>? reactions,  String? status, @JsonKey(name: 'delivered_to_count', fromJson: _flexibleIntFromJson)  int? deliveredToCount, @JsonKey(name: 'seen_by_count', fromJson: _flexibleIntFromJson)  int? seenByCount,  List<ChatDeliveryReceiptModel>? delivery, @JsonKey(name: 'is_deleted', fromJson: _flexibleBoolFromJson)  bool? isDeleted, @JsonKey(name: 'is_edited', fromJson: _flexibleBoolFromJson)  bool? isEdited, @JsonKey(name: 'is_forwarded', fromJson: _flexibleBoolFromJson)  bool? isForwarded, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'sender_blocked', fromJson: _flexibleBoolFromJson)  bool? senderBlocked)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageModel() when $default != null:
return $default(_that.id,_that.conversationId,_that.sender,_that.type,_that.systemEvent,_that.content,_that.attachments,_that.replyTo,_that.reads,_that.readsCount,_that.reactions,_that.status,_that.deliveredToCount,_that.seenByCount,_that.delivery,_that.isDeleted,_that.isEdited,_that.isForwarded,_that.createdAt,_that.updatedAt,_that.mentions,_that.senderBlocked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessageModel implements ChatMessageModel {
  const _ChatMessageModel({this.id, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) this.conversationId, this.sender, this.type, @JsonKey(name: 'system_event') this.systemEvent, this.content,  List<ChatAttachmentModel>? attachments, @JsonKey(name: 'reply_to') this.replyTo,  List<ChatUserModel>? reads, @JsonKey(name: 'reads_count', fromJson: _flexibleIntFromJson) this.readsCount,  List<ChatReactionModel>? reactions, this.status, @JsonKey(name: 'delivered_to_count', fromJson: _flexibleIntFromJson) this.deliveredToCount, @JsonKey(name: 'seen_by_count', fromJson: _flexibleIntFromJson) this.seenByCount,  List<ChatDeliveryReceiptModel>? delivery, @JsonKey(name: 'is_deleted', fromJson: _flexibleBoolFromJson) this.isDeleted, @JsonKey(name: 'is_edited', fromJson: _flexibleBoolFromJson) this.isEdited, @JsonKey(name: 'is_forwarded', fromJson: _flexibleBoolFromJson) this.isForwarded, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)  List<Mention>? mentions, @JsonKey(name: 'sender_blocked', fromJson: _flexibleBoolFromJson) this.senderBlocked}): _attachments = attachments,_reads = reads,_reactions = reactions,_delivery = delivery,_mentions = mentions;
  factory _ChatMessageModel.fromJson(Map<String, dynamic> json) => _$ChatMessageModelFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) final  int? conversationId;
@override final  ChatUserModel? sender;
@override final  String? type;
@override@JsonKey(name: 'system_event') final  String? systemEvent;
@override final  String? content;
 final  List<ChatAttachmentModel>? _attachments;
@override List<ChatAttachmentModel>? get attachments {
  final value = _attachments;
  if (value == null) return null;
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'reply_to') final  ChatReplyToModel? replyTo;
 final  List<ChatUserModel>? _reads;
@override List<ChatUserModel>? get reads {
  final value = _reads;
  if (value == null) return null;
  if (_reads is EqualUnmodifiableListView) return _reads;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'reads_count', fromJson: _flexibleIntFromJson) final  int? readsCount;
 final  List<ChatReactionModel>? _reactions;
@override List<ChatReactionModel>? get reactions {
  final value = _reactions;
  if (value == null) return null;
  if (_reactions is EqualUnmodifiableListView) return _reactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  String? status;
@override@JsonKey(name: 'delivered_to_count', fromJson: _flexibleIntFromJson) final  int? deliveredToCount;
@override@JsonKey(name: 'seen_by_count', fromJson: _flexibleIntFromJson) final  int? seenByCount;
 final  List<ChatDeliveryReceiptModel>? _delivery;
@override List<ChatDeliveryReceiptModel>? get delivery {
  final value = _delivery;
  if (value == null) return null;
  if (_delivery is EqualUnmodifiableListView) return _delivery;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'is_deleted', fromJson: _flexibleBoolFromJson) final  bool? isDeleted;
@override@JsonKey(name: 'is_edited', fromJson: _flexibleBoolFromJson) final  bool? isEdited;
@override@JsonKey(name: 'is_forwarded', fromJson: _flexibleBoolFromJson) final  bool? isForwarded;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
/// Doctors named in [content] (v4 only; live events leave it out).
 final  List<Mention>? _mentions;
/// Doctors named in [content] (v4 only; live events leave it out).
@override@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? get mentions {
  final value = _mentions;
  if (value == null) return null;
  if (_mentions is EqualUnmodifiableListView) return _mentions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// I blocked the sender: a group folds this message (v4 only).
@override@JsonKey(name: 'sender_blocked', fromJson: _flexibleBoolFromJson) final  bool? senderBlocked;

/// Create a copy of ChatMessageModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageModelCopyWith<_ChatMessageModel> get copyWith => __$ChatMessageModelCopyWithImpl<_ChatMessageModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageModel&&(identical(other.id, id) || other.id == id)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.sender, sender) || other.sender == sender)&&(identical(other.type, type) || other.type == type)&&(identical(other.systemEvent, systemEvent) || other.systemEvent == systemEvent)&&(identical(other.content, content) || other.content == content)&&const DeepCollectionEquality().equals(other.attachments, _attachments)&&(identical(other.replyTo, replyTo) || other.replyTo == replyTo)&&const DeepCollectionEquality().equals(other.reads, _reads)&&(identical(other.readsCount, readsCount) || other.readsCount == readsCount)&&const DeepCollectionEquality().equals(other.reactions, _reactions)&&(identical(other.status, status) || other.status == status)&&(identical(other.deliveredToCount, deliveredToCount) || other.deliveredToCount == deliveredToCount)&&(identical(other.seenByCount, seenByCount) || other.seenByCount == seenByCount)&&const DeepCollectionEquality().equals(other.delivery, _delivery)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.isEdited, isEdited) || other.isEdited == isEdited)&&(identical(other.isForwarded, isForwarded) || other.isForwarded == isForwarded)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.mentions, _mentions)&&(identical(other.senderBlocked, senderBlocked) || other.senderBlocked == senderBlocked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,conversationId,sender,type,systemEvent,content,const DeepCollectionEquality().hash(_attachments),replyTo,const DeepCollectionEquality().hash(_reads),readsCount,const DeepCollectionEquality().hash(_reactions),status,deliveredToCount,seenByCount,const DeepCollectionEquality().hash(_delivery),isDeleted,isEdited,isForwarded,createdAt,updatedAt,const DeepCollectionEquality().hash(_mentions),senderBlocked]);
}

@override
String toString() {
    return 'ChatMessageModel(id: $id, conversationId: $conversationId, sender: $sender, type: $type, systemEvent: $systemEvent, content: $content, attachments: $attachments, replyTo: $replyTo, reads: $reads, readsCount: $readsCount, reactions: $reactions, status: $status, deliveredToCount: $deliveredToCount, seenByCount: $seenByCount, delivery: $delivery, isDeleted: $isDeleted, isEdited: $isEdited, isForwarded: $isForwarded, createdAt: $createdAt, updatedAt: $updatedAt, mentions: $mentions, senderBlocked: $senderBlocked)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageModelCopyWith<$Res> implements $ChatMessageModelCopyWith<$Res> {
  factory _$ChatMessageModelCopyWith(_ChatMessageModel value, $Res Function(_ChatMessageModel) _then) = __$ChatMessageModelCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? conversationId, ChatUserModel? sender, String? type,@JsonKey(name: 'system_event') String? systemEvent, String? content, List<ChatAttachmentModel>? attachments,@JsonKey(name: 'reply_to') ChatReplyToModel? replyTo, List<ChatUserModel>? reads,@JsonKey(name: 'reads_count', fromJson: _flexibleIntFromJson) int? readsCount, List<ChatReactionModel>? reactions, String? status,@JsonKey(name: 'delivered_to_count', fromJson: _flexibleIntFromJson) int? deliveredToCount,@JsonKey(name: 'seen_by_count', fromJson: _flexibleIntFromJson) int? seenByCount, List<ChatDeliveryReceiptModel>? delivery,@JsonKey(name: 'is_deleted', fromJson: _flexibleBoolFromJson) bool? isDeleted,@JsonKey(name: 'is_edited', fromJson: _flexibleBoolFromJson) bool? isEdited,@JsonKey(name: 'is_forwarded', fromJson: _flexibleBoolFromJson) bool? isForwarded,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson) List<Mention>? mentions,@JsonKey(name: 'sender_blocked', fromJson: _flexibleBoolFromJson) bool? senderBlocked
});


@override $ChatUserModelCopyWith<$Res>? get sender;@override $ChatReplyToModelCopyWith<$Res>? get replyTo;

}
/// @nodoc
class __$ChatMessageModelCopyWithImpl<$Res>
    implements _$ChatMessageModelCopyWith<$Res> {
  __$ChatMessageModelCopyWithImpl(this._self, this._then);

  final _ChatMessageModel _self;
  final $Res Function(_ChatMessageModel) _then;

/// Create a copy of ChatMessageModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? conversationId = freezed,Object? sender = freezed,Object? type = freezed,Object? systemEvent = freezed,Object? content = freezed,Object? attachments = freezed,Object? replyTo = freezed,Object? reads = freezed,Object? readsCount = freezed,Object? reactions = freezed,Object? status = freezed,Object? deliveredToCount = freezed,Object? seenByCount = freezed,Object? delivery = freezed,Object? isDeleted = freezed,Object? isEdited = freezed,Object? isForwarded = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? mentions = freezed,Object? senderBlocked = freezed,}) {
  return _then(_ChatMessageModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as int?,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,systemEvent: freezed == systemEvent ? _self.systemEvent : systemEvent // ignore: cast_nullable_to_non_nullable
as String?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,attachments: freezed == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<ChatAttachmentModel>?,replyTo: freezed == replyTo ? _self.replyTo : replyTo // ignore: cast_nullable_to_non_nullable
as ChatReplyToModel?,reads: freezed == reads ? _self._reads : reads // ignore: cast_nullable_to_non_nullable
as List<ChatUserModel>?,readsCount: freezed == readsCount ? _self.readsCount : readsCount // ignore: cast_nullable_to_non_nullable
as int?,reactions: freezed == reactions ? _self._reactions : reactions // ignore: cast_nullable_to_non_nullable
as List<ChatReactionModel>?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String?,deliveredToCount: freezed == deliveredToCount ? _self.deliveredToCount : deliveredToCount // ignore: cast_nullable_to_non_nullable
as int?,seenByCount: freezed == seenByCount ? _self.seenByCount : seenByCount // ignore: cast_nullable_to_non_nullable
as int?,delivery: freezed == delivery ? _self._delivery : delivery // ignore: cast_nullable_to_non_nullable
as List<ChatDeliveryReceiptModel>?,isDeleted: freezed == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool?,isEdited: freezed == isEdited ? _self.isEdited : isEdited // ignore: cast_nullable_to_non_nullable
as bool?,isForwarded: freezed == isForwarded ? _self.isForwarded : isForwarded // ignore: cast_nullable_to_non_nullable
as bool?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,mentions: freezed == mentions ? _self._mentions : mentions // ignore: cast_nullable_to_non_nullable
as List<Mention>?,senderBlocked: freezed == senderBlocked ? _self.senderBlocked : senderBlocked // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of ChatMessageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get sender {
    if (_self.sender == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.sender!, (value) {
    return _then(_self.copyWith(sender: value));
  });
}/// Create a copy of ChatMessageModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatReplyToModelCopyWith<$Res>? get replyTo {
    if (_self.replyTo == null) {
    return null;
  }

  return $ChatReplyToModelCopyWith<$Res>(_self.replyTo!, (value) {
    return _then(_self.copyWith(replyTo: value));
  });
}
}


/// @nodoc
mixin _$ChatMessagesListModelResponse {

 bool? get value; String? get message; List<ChatMessageModel>? get data;@JsonKey(name: 'has_more', fromJson: _flexibleBoolFromJson) bool? get hasMore;@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? get conversationId;
/// Create a copy of ChatMessagesListModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessagesListModelResponseCopyWith<ChatMessagesListModelResponse> get copyWith => _$ChatMessagesListModelResponseCopyWithImpl<ChatMessagesListModelResponse>(this as ChatMessagesListModelResponse, _$identity);

  /// Serializes this ChatMessagesListModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatMessagesListModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessagesListModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.data, _this.data)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessagesListModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,const DeepCollectionEquality().hash(_this.data),_this.hasMore,_this.conversationId);
}

@override
String toString() {
  final _this = this as ChatMessagesListModelResponse;
  return 'ChatMessagesListModelResponse(value: ${_this.value}, message: ${_this.message}, data: ${_this.data}, hasMore: ${_this.hasMore}, conversationId: ${_this.conversationId})';
}


}

/// @nodoc
abstract mixin class $ChatMessagesListModelResponseCopyWith<$Res>  {
  factory $ChatMessagesListModelResponseCopyWith(ChatMessagesListModelResponse value, $Res Function(ChatMessagesListModelResponse) _then) = _$ChatMessagesListModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, List<ChatMessageModel>? data,@JsonKey(name: 'has_more', fromJson: _flexibleBoolFromJson) bool? hasMore,@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? conversationId
});




}
/// @nodoc
class _$ChatMessagesListModelResponseCopyWithImpl<$Res>
    implements $ChatMessagesListModelResponseCopyWith<$Res> {
  _$ChatMessagesListModelResponseCopyWithImpl(this._self, this._then);

  final ChatMessagesListModelResponse _self;
  final $Res Function(ChatMessagesListModelResponse) _then;

/// Create a copy of ChatMessagesListModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,Object? hasMore = freezed,Object? conversationId = freezed,}) {
  return _then(ChatMessagesListModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<ChatMessageModel>?,hasMore: freezed == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool?,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessagesListModelResponse].
extension ChatMessagesListModelResponsePatterns on ChatMessagesListModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessagesListModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessagesListModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessagesListModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessagesListModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessagesListModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessagesListModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  List<ChatMessageModel>? data, @JsonKey(name: 'has_more', fromJson: _flexibleBoolFromJson)  bool? hasMore, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessagesListModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data,_that.hasMore,_that.conversationId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  List<ChatMessageModel>? data, @JsonKey(name: 'has_more', fromJson: _flexibleBoolFromJson)  bool? hasMore, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId)  $default,) {final _that = this;
switch (_that) {
case _ChatMessagesListModelResponse():
return $default(_that.value,_that.message,_that.data,_that.hasMore,_that.conversationId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  List<ChatMessageModel>? data, @JsonKey(name: 'has_more', fromJson: _flexibleBoolFromJson)  bool? hasMore, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessagesListModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data,_that.hasMore,_that.conversationId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessagesListModelResponse implements ChatMessagesListModelResponse {
  const _ChatMessagesListModelResponse({this.value, this.message,  List<ChatMessageModel>? data, @JsonKey(name: 'has_more', fromJson: _flexibleBoolFromJson) this.hasMore, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) this.conversationId}): _data = data;
  factory _ChatMessagesListModelResponse.fromJson(Map<String, dynamic> json) => _$ChatMessagesListModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
 final  List<ChatMessageModel>? _data;
@override List<ChatMessageModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'has_more', fromJson: _flexibleBoolFromJson) final  bool? hasMore;
@override@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) final  int? conversationId;

/// Create a copy of ChatMessagesListModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessagesListModelResponseCopyWith<_ChatMessagesListModelResponse> get copyWith => __$ChatMessagesListModelResponseCopyWithImpl<_ChatMessagesListModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessagesListModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessagesListModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.data, _data)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,const DeepCollectionEquality().hash(_data),hasMore,conversationId);
}

@override
String toString() {
    return 'ChatMessagesListModelResponse(value: $value, message: $message, data: $data, hasMore: $hasMore, conversationId: $conversationId)';
}


}

/// @nodoc
abstract mixin class _$ChatMessagesListModelResponseCopyWith<$Res> implements $ChatMessagesListModelResponseCopyWith<$Res> {
  factory _$ChatMessagesListModelResponseCopyWith(_ChatMessagesListModelResponse value, $Res Function(_ChatMessagesListModelResponse) _then) = __$ChatMessagesListModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, List<ChatMessageModel>? data,@JsonKey(name: 'has_more', fromJson: _flexibleBoolFromJson) bool? hasMore,@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? conversationId
});




}
/// @nodoc
class __$ChatMessagesListModelResponseCopyWithImpl<$Res>
    implements _$ChatMessagesListModelResponseCopyWith<$Res> {
  __$ChatMessagesListModelResponseCopyWithImpl(this._self, this._then);

  final _ChatMessagesListModelResponse _self;
  final $Res Function(_ChatMessagesListModelResponse) _then;

/// Create a copy of ChatMessagesListModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,Object? hasMore = freezed,Object? conversationId = freezed,}) {
  return _then(_ChatMessagesListModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<ChatMessageModel>?,hasMore: freezed == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool?,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ChatMessageEnvelopeModelResponse {

 bool? get value; String? get message; ChatMessageModel? get data;
/// Create a copy of ChatMessageEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageEnvelopeModelResponseCopyWith<ChatMessageEnvelopeModelResponse> get copyWith => _$ChatMessageEnvelopeModelResponseCopyWithImpl<ChatMessageEnvelopeModelResponse>(this as ChatMessageEnvelopeModelResponse, _$identity);

  /// Serializes this ChatMessageEnvelopeModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatMessageEnvelopeModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageEnvelopeModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessageEnvelopeModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as ChatMessageEnvelopeModelResponse;
  return 'ChatMessageEnvelopeModelResponse(value: ${_this.value}, message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ChatMessageEnvelopeModelResponseCopyWith<$Res>  {
  factory $ChatMessageEnvelopeModelResponseCopyWith(ChatMessageEnvelopeModelResponse value, $Res Function(ChatMessageEnvelopeModelResponse) _then) = _$ChatMessageEnvelopeModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, ChatMessageModel? data
});


$ChatMessageModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$ChatMessageEnvelopeModelResponseCopyWithImpl<$Res>
    implements $ChatMessageEnvelopeModelResponseCopyWith<$Res> {
  _$ChatMessageEnvelopeModelResponseCopyWithImpl(this._self, this._then);

  final ChatMessageEnvelopeModelResponse _self;
  final $Res Function(ChatMessageEnvelopeModelResponse) _then;

/// Create a copy of ChatMessageEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(ChatMessageEnvelopeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChatMessageModel?,
  ));
}
/// Create a copy of ChatMessageEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $ChatMessageModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatMessageEnvelopeModelResponse].
extension ChatMessageEnvelopeModelResponsePatterns on ChatMessageEnvelopeModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessageEnvelopeModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessageEnvelopeModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessageEnvelopeModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessageEnvelopeModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessageEnvelopeModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessageEnvelopeModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  ChatMessageModel? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageEnvelopeModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  ChatMessageModel? data)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageEnvelopeModelResponse():
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  ChatMessageModel? data)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageEnvelopeModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessageEnvelopeModelResponse implements ChatMessageEnvelopeModelResponse {
  const _ChatMessageEnvelopeModelResponse({this.value, this.message, this.data});
  factory _ChatMessageEnvelopeModelResponse.fromJson(Map<String, dynamic> json) => _$ChatMessageEnvelopeModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
@override final  ChatMessageModel? data;

/// Create a copy of ChatMessageEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageEnvelopeModelResponseCopyWith<_ChatMessageEnvelopeModelResponse> get copyWith => __$ChatMessageEnvelopeModelResponseCopyWithImpl<_ChatMessageEnvelopeModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageEnvelopeModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageEnvelopeModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,data);
}

@override
String toString() {
    return 'ChatMessageEnvelopeModelResponse(value: $value, message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageEnvelopeModelResponseCopyWith<$Res> implements $ChatMessageEnvelopeModelResponseCopyWith<$Res> {
  factory _$ChatMessageEnvelopeModelResponseCopyWith(_ChatMessageEnvelopeModelResponse value, $Res Function(_ChatMessageEnvelopeModelResponse) _then) = __$ChatMessageEnvelopeModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, ChatMessageModel? data
});


@override $ChatMessageModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$ChatMessageEnvelopeModelResponseCopyWithImpl<$Res>
    implements _$ChatMessageEnvelopeModelResponseCopyWith<$Res> {
  __$ChatMessageEnvelopeModelResponseCopyWithImpl(this._self, this._then);

  final _ChatMessageEnvelopeModelResponse _self;
  final $Res Function(_ChatMessageEnvelopeModelResponse) _then;

/// Create a copy of ChatMessageEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(_ChatMessageEnvelopeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChatMessageModel?,
  ));
}

/// Create a copy of ChatMessageEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $ChatMessageModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$ChatReactionsEnvelopeModelResponse {

 bool? get value; String? get message; ChatReactionsDataModel? get data;
/// Create a copy of ChatReactionsEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatReactionsEnvelopeModelResponseCopyWith<ChatReactionsEnvelopeModelResponse> get copyWith => _$ChatReactionsEnvelopeModelResponseCopyWithImpl<ChatReactionsEnvelopeModelResponse>(this as ChatReactionsEnvelopeModelResponse, _$identity);

  /// Serializes this ChatReactionsEnvelopeModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatReactionsEnvelopeModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatReactionsEnvelopeModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatReactionsEnvelopeModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as ChatReactionsEnvelopeModelResponse;
  return 'ChatReactionsEnvelopeModelResponse(value: ${_this.value}, message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ChatReactionsEnvelopeModelResponseCopyWith<$Res>  {
  factory $ChatReactionsEnvelopeModelResponseCopyWith(ChatReactionsEnvelopeModelResponse value, $Res Function(ChatReactionsEnvelopeModelResponse) _then) = _$ChatReactionsEnvelopeModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, ChatReactionsDataModel? data
});


$ChatReactionsDataModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$ChatReactionsEnvelopeModelResponseCopyWithImpl<$Res>
    implements $ChatReactionsEnvelopeModelResponseCopyWith<$Res> {
  _$ChatReactionsEnvelopeModelResponseCopyWithImpl(this._self, this._then);

  final ChatReactionsEnvelopeModelResponse _self;
  final $Res Function(ChatReactionsEnvelopeModelResponse) _then;

/// Create a copy of ChatReactionsEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(ChatReactionsEnvelopeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChatReactionsDataModel?,
  ));
}
/// Create a copy of ChatReactionsEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatReactionsDataModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $ChatReactionsDataModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatReactionsEnvelopeModelResponse].
extension ChatReactionsEnvelopeModelResponsePatterns on ChatReactionsEnvelopeModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatReactionsEnvelopeModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatReactionsEnvelopeModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatReactionsEnvelopeModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChatReactionsEnvelopeModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatReactionsEnvelopeModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChatReactionsEnvelopeModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  ChatReactionsDataModel? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatReactionsEnvelopeModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  ChatReactionsDataModel? data)  $default,) {final _that = this;
switch (_that) {
case _ChatReactionsEnvelopeModelResponse():
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  ChatReactionsDataModel? data)?  $default,) {final _that = this;
switch (_that) {
case _ChatReactionsEnvelopeModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatReactionsEnvelopeModelResponse implements ChatReactionsEnvelopeModelResponse {
  const _ChatReactionsEnvelopeModelResponse({this.value, this.message, this.data});
  factory _ChatReactionsEnvelopeModelResponse.fromJson(Map<String, dynamic> json) => _$ChatReactionsEnvelopeModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
@override final  ChatReactionsDataModel? data;

/// Create a copy of ChatReactionsEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatReactionsEnvelopeModelResponseCopyWith<_ChatReactionsEnvelopeModelResponse> get copyWith => __$ChatReactionsEnvelopeModelResponseCopyWithImpl<_ChatReactionsEnvelopeModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatReactionsEnvelopeModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatReactionsEnvelopeModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,data);
}

@override
String toString() {
    return 'ChatReactionsEnvelopeModelResponse(value: $value, message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$ChatReactionsEnvelopeModelResponseCopyWith<$Res> implements $ChatReactionsEnvelopeModelResponseCopyWith<$Res> {
  factory _$ChatReactionsEnvelopeModelResponseCopyWith(_ChatReactionsEnvelopeModelResponse value, $Res Function(_ChatReactionsEnvelopeModelResponse) _then) = __$ChatReactionsEnvelopeModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, ChatReactionsDataModel? data
});


@override $ChatReactionsDataModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$ChatReactionsEnvelopeModelResponseCopyWithImpl<$Res>
    implements _$ChatReactionsEnvelopeModelResponseCopyWith<$Res> {
  __$ChatReactionsEnvelopeModelResponseCopyWithImpl(this._self, this._then);

  final _ChatReactionsEnvelopeModelResponse _self;
  final $Res Function(_ChatReactionsEnvelopeModelResponse) _then;

/// Create a copy of ChatReactionsEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(_ChatReactionsEnvelopeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChatReactionsDataModel?,
  ));
}

/// Create a copy of ChatReactionsEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatReactionsDataModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $ChatReactionsDataModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$ChatReactionsDataModel {

 List<ChatReactionModel>? get reactions;
/// Create a copy of ChatReactionsDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatReactionsDataModelCopyWith<ChatReactionsDataModel> get copyWith => _$ChatReactionsDataModelCopyWithImpl<ChatReactionsDataModel>(this as ChatReactionsDataModel, _$identity);

  /// Serializes this ChatReactionsDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatReactionsDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatReactionsDataModel&&const DeepCollectionEquality().equals(other.reactions, _this.reactions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatReactionsDataModel;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.reactions));
}

@override
String toString() {
  final _this = this as ChatReactionsDataModel;
  return 'ChatReactionsDataModel(reactions: ${_this.reactions})';
}


}

/// @nodoc
abstract mixin class $ChatReactionsDataModelCopyWith<$Res>  {
  factory $ChatReactionsDataModelCopyWith(ChatReactionsDataModel value, $Res Function(ChatReactionsDataModel) _then) = _$ChatReactionsDataModelCopyWithImpl;
@useResult
$Res call({
 List<ChatReactionModel>? reactions
});




}
/// @nodoc
class _$ChatReactionsDataModelCopyWithImpl<$Res>
    implements $ChatReactionsDataModelCopyWith<$Res> {
  _$ChatReactionsDataModelCopyWithImpl(this._self, this._then);

  final ChatReactionsDataModel _self;
  final $Res Function(ChatReactionsDataModel) _then;

/// Create a copy of ChatReactionsDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reactions = freezed,}) {
  return _then(ChatReactionsDataModel(
reactions: freezed == reactions ? _self.reactions : reactions // ignore: cast_nullable_to_non_nullable
as List<ChatReactionModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatReactionsDataModel].
extension ChatReactionsDataModelPatterns on ChatReactionsDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatReactionsDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatReactionsDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatReactionsDataModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatReactionsDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatReactionsDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatReactionsDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatReactionModel>? reactions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatReactionsDataModel() when $default != null:
return $default(_that.reactions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatReactionModel>? reactions)  $default,) {final _that = this;
switch (_that) {
case _ChatReactionsDataModel():
return $default(_that.reactions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatReactionModel>? reactions)?  $default,) {final _that = this;
switch (_that) {
case _ChatReactionsDataModel() when $default != null:
return $default(_that.reactions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatReactionsDataModel implements ChatReactionsDataModel {
  const _ChatReactionsDataModel({ List<ChatReactionModel>? reactions}): _reactions = reactions;
  factory _ChatReactionsDataModel.fromJson(Map<String, dynamic> json) => _$ChatReactionsDataModelFromJson(json);

 final  List<ChatReactionModel>? _reactions;
@override List<ChatReactionModel>? get reactions {
  final value = _reactions;
  if (value == null) return null;
  if (_reactions is EqualUnmodifiableListView) return _reactions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ChatReactionsDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatReactionsDataModelCopyWith<_ChatReactionsDataModel> get copyWith => __$ChatReactionsDataModelCopyWithImpl<_ChatReactionsDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatReactionsDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatReactionsDataModel&&const DeepCollectionEquality().equals(other.reactions, _reactions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_reactions));
}

@override
String toString() {
    return 'ChatReactionsDataModel(reactions: $reactions)';
}


}

/// @nodoc
abstract mixin class _$ChatReactionsDataModelCopyWith<$Res> implements $ChatReactionsDataModelCopyWith<$Res> {
  factory _$ChatReactionsDataModelCopyWith(_ChatReactionsDataModel value, $Res Function(_ChatReactionsDataModel) _then) = __$ChatReactionsDataModelCopyWithImpl;
@override @useResult
$Res call({
 List<ChatReactionModel>? reactions
});




}
/// @nodoc
class __$ChatReactionsDataModelCopyWithImpl<$Res>
    implements _$ChatReactionsDataModelCopyWith<$Res> {
  __$ChatReactionsDataModelCopyWithImpl(this._self, this._then);

  final _ChatReactionsDataModel _self;
  final $Res Function(_ChatReactionsDataModel) _then;

/// Create a copy of ChatReactionsDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reactions = freezed,}) {
  return _then(_ChatReactionsDataModel(
reactions: freezed == reactions ? _self._reactions : reactions // ignore: cast_nullable_to_non_nullable
as List<ChatReactionModel>?,
  ));
}


}


/// @nodoc
mixin _$ChatUsersSearchModelResponse {

 bool? get value; String? get message; List<ChatUserModel>? get data;
/// Create a copy of ChatUsersSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatUsersSearchModelResponseCopyWith<ChatUsersSearchModelResponse> get copyWith => _$ChatUsersSearchModelResponseCopyWithImpl<ChatUsersSearchModelResponse>(this as ChatUsersSearchModelResponse, _$identity);

  /// Serializes this ChatUsersSearchModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatUsersSearchModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatUsersSearchModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&const DeepCollectionEquality().equals(other.data, _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatUsersSearchModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,const DeepCollectionEquality().hash(_this.data));
}

@override
String toString() {
  final _this = this as ChatUsersSearchModelResponse;
  return 'ChatUsersSearchModelResponse(value: ${_this.value}, message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ChatUsersSearchModelResponseCopyWith<$Res>  {
  factory $ChatUsersSearchModelResponseCopyWith(ChatUsersSearchModelResponse value, $Res Function(ChatUsersSearchModelResponse) _then) = _$ChatUsersSearchModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, List<ChatUserModel>? data
});




}
/// @nodoc
class _$ChatUsersSearchModelResponseCopyWithImpl<$Res>
    implements $ChatUsersSearchModelResponseCopyWith<$Res> {
  _$ChatUsersSearchModelResponseCopyWithImpl(this._self, this._then);

  final ChatUsersSearchModelResponse _self;
  final $Res Function(ChatUsersSearchModelResponse) _then;

/// Create a copy of ChatUsersSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(ChatUsersSearchModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<ChatUserModel>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatUsersSearchModelResponse].
extension ChatUsersSearchModelResponsePatterns on ChatUsersSearchModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatUsersSearchModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatUsersSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatUsersSearchModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChatUsersSearchModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatUsersSearchModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChatUsersSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  List<ChatUserModel>? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatUsersSearchModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  List<ChatUserModel>? data)  $default,) {final _that = this;
switch (_that) {
case _ChatUsersSearchModelResponse():
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  List<ChatUserModel>? data)?  $default,) {final _that = this;
switch (_that) {
case _ChatUsersSearchModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatUsersSearchModelResponse implements ChatUsersSearchModelResponse {
  const _ChatUsersSearchModelResponse({this.value, this.message,  List<ChatUserModel>? data}): _data = data;
  factory _ChatUsersSearchModelResponse.fromJson(Map<String, dynamic> json) => _$ChatUsersSearchModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
 final  List<ChatUserModel>? _data;
@override List<ChatUserModel>? get data {
  final value = _data;
  if (value == null) return null;
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ChatUsersSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatUsersSearchModelResponseCopyWith<_ChatUsersSearchModelResponse> get copyWith => __$ChatUsersSearchModelResponseCopyWithImpl<_ChatUsersSearchModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatUsersSearchModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatUsersSearchModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.data, _data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,const DeepCollectionEquality().hash(_data));
}

@override
String toString() {
    return 'ChatUsersSearchModelResponse(value: $value, message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$ChatUsersSearchModelResponseCopyWith<$Res> implements $ChatUsersSearchModelResponseCopyWith<$Res> {
  factory _$ChatUsersSearchModelResponseCopyWith(_ChatUsersSearchModelResponse value, $Res Function(_ChatUsersSearchModelResponse) _then) = __$ChatUsersSearchModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, List<ChatUserModel>? data
});




}
/// @nodoc
class __$ChatUsersSearchModelResponseCopyWithImpl<$Res>
    implements _$ChatUsersSearchModelResponseCopyWith<$Res> {
  __$ChatUsersSearchModelResponseCopyWithImpl(this._self, this._then);

  final _ChatUsersSearchModelResponse _self;
  final $Res Function(_ChatUsersSearchModelResponse) _then;

/// Create a copy of ChatUsersSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(_ChatUsersSearchModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<ChatUserModel>?,
  ));
}


}


/// @nodoc
mixin _$ChatPaginatorMeta {

@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) int? get currentPage;@JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) int? get perPage;@JsonKey(fromJson: _flexibleIntFromJson) int? get total;@JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) int? get lastPage;
/// Create a copy of ChatPaginatorMeta
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatPaginatorMetaCopyWith<ChatPaginatorMeta> get copyWith => _$ChatPaginatorMetaCopyWithImpl<ChatPaginatorMeta>(this as ChatPaginatorMeta, _$identity);

  /// Serializes this ChatPaginatorMeta to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatPaginatorMeta;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatPaginatorMeta&&(identical(other.currentPage, _this.currentPage) || other.currentPage == _this.currentPage)&&(identical(other.perPage, _this.perPage) || other.perPage == _this.perPage)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.lastPage, _this.lastPage) || other.lastPage == _this.lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatPaginatorMeta;
  return Object.hash(runtimeType,_this.currentPage,_this.perPage,_this.total,_this.lastPage);
}

@override
String toString() {
  final _this = this as ChatPaginatorMeta;
  return 'ChatPaginatorMeta(currentPage: ${_this.currentPage}, perPage: ${_this.perPage}, total: ${_this.total}, lastPage: ${_this.lastPage})';
}


}

/// @nodoc
abstract mixin class $ChatPaginatorMetaCopyWith<$Res>  {
  factory $ChatPaginatorMetaCopyWith(ChatPaginatorMeta value, $Res Function(ChatPaginatorMeta) _then) = _$ChatPaginatorMetaCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) int? currentPage,@JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) int? perPage,@JsonKey(fromJson: _flexibleIntFromJson) int? total,@JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) int? lastPage
});




}
/// @nodoc
class _$ChatPaginatorMetaCopyWithImpl<$Res>
    implements $ChatPaginatorMetaCopyWith<$Res> {
  _$ChatPaginatorMetaCopyWithImpl(this._self, this._then);

  final ChatPaginatorMeta _self;
  final $Res Function(ChatPaginatorMeta) _then;

/// Create a copy of ChatPaginatorMeta
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentPage = freezed,Object? perPage = freezed,Object? total = freezed,Object? lastPage = freezed,}) {
  return _then(ChatPaginatorMeta(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatPaginatorMeta].
extension ChatPaginatorMetaPatterns on ChatPaginatorMeta {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatPaginatorMeta value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatPaginatorMeta() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatPaginatorMeta value)  $default,){
final _that = this;
switch (_that) {
case _ChatPaginatorMeta():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatPaginatorMeta value)?  $default,){
final _that = this;
switch (_that) {
case _ChatPaginatorMeta() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson)  int? currentPage, @JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson)  int? perPage, @JsonKey(fromJson: _flexibleIntFromJson)  int? total, @JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson)  int? lastPage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatPaginatorMeta() when $default != null:
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson)  int? currentPage, @JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson)  int? perPage, @JsonKey(fromJson: _flexibleIntFromJson)  int? total, @JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson)  int? lastPage)  $default,) {final _that = this;
switch (_that) {
case _ChatPaginatorMeta():
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson)  int? currentPage, @JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson)  int? perPage, @JsonKey(fromJson: _flexibleIntFromJson)  int? total, @JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson)  int? lastPage)?  $default,) {final _that = this;
switch (_that) {
case _ChatPaginatorMeta() when $default != null:
return $default(_that.currentPage,_that.perPage,_that.total,_that.lastPage);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatPaginatorMeta implements ChatPaginatorMeta {
  const _ChatPaginatorMeta({@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) this.currentPage, @JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) this.perPage, @JsonKey(fromJson: _flexibleIntFromJson) this.total, @JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) this.lastPage});
  factory _ChatPaginatorMeta.fromJson(Map<String, dynamic> json) => _$ChatPaginatorMetaFromJson(json);

@override@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) final  int? currentPage;
@override@JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) final  int? perPage;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? total;
@override@JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) final  int? lastPage;

/// Create a copy of ChatPaginatorMeta
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatPaginatorMetaCopyWith<_ChatPaginatorMeta> get copyWith => __$ChatPaginatorMetaCopyWithImpl<_ChatPaginatorMeta>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatPaginatorMetaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatPaginatorMeta&&(identical(other.currentPage, currentPage) || other.currentPage == currentPage)&&(identical(other.perPage, perPage) || other.perPage == perPage)&&(identical(other.total, total) || other.total == total)&&(identical(other.lastPage, lastPage) || other.lastPage == lastPage));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currentPage,perPage,total,lastPage);
}

@override
String toString() {
    return 'ChatPaginatorMeta(currentPage: $currentPage, perPage: $perPage, total: $total, lastPage: $lastPage)';
}


}

/// @nodoc
abstract mixin class _$ChatPaginatorMetaCopyWith<$Res> implements $ChatPaginatorMetaCopyWith<$Res> {
  factory _$ChatPaginatorMetaCopyWith(_ChatPaginatorMeta value, $Res Function(_ChatPaginatorMeta) _then) = __$ChatPaginatorMetaCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'current_page', fromJson: _flexibleIntFromJson) int? currentPage,@JsonKey(name: 'per_page', fromJson: _flexibleIntFromJson) int? perPage,@JsonKey(fromJson: _flexibleIntFromJson) int? total,@JsonKey(name: 'last_page', fromJson: _flexibleIntFromJson) int? lastPage
});




}
/// @nodoc
class __$ChatPaginatorMetaCopyWithImpl<$Res>
    implements _$ChatPaginatorMetaCopyWith<$Res> {
  __$ChatPaginatorMetaCopyWithImpl(this._self, this._then);

  final _ChatPaginatorMeta _self;
  final $Res Function(_ChatPaginatorMeta) _then;

/// Create a copy of ChatPaginatorMeta
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentPage = freezed,Object? perPage = freezed,Object? total = freezed,Object? lastPage = freezed,}) {
  return _then(_ChatPaginatorMeta(
currentPage: freezed == currentPage ? _self.currentPage : currentPage // ignore: cast_nullable_to_non_nullable
as int?,perPage: freezed == perPage ? _self.perPage : perPage // ignore: cast_nullable_to_non_nullable
as int?,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,lastPage: freezed == lastPage ? _self.lastPage : lastPage // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ChatMessageSearchHit {

@JsonKey(name: 'message_id', fromJson: _flexibleIntFromJson) int? get messageId;@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? get conversationId;@JsonKey(name: 'chat_type') String? get chatType;@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? get contextId;@JsonKey(name: 'conversation_title') String? get conversationTitle; ChatUserModel? get sender; String? get content;@JsonKey(name: 'created_at') String? get createdAt;/// Its files whose names match what was searched for (v4 only).
@JsonKey(name: 'file_names') List<String>? get fileNames;
/// Create a copy of ChatMessageSearchHit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageSearchHitCopyWith<ChatMessageSearchHit> get copyWith => _$ChatMessageSearchHitCopyWithImpl<ChatMessageSearchHit>(this as ChatMessageSearchHit, _$identity);

  /// Serializes this ChatMessageSearchHit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatMessageSearchHit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageSearchHit&&(identical(other.messageId, _this.messageId) || other.messageId == _this.messageId)&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.chatType, _this.chatType) || other.chatType == _this.chatType)&&(identical(other.contextId, _this.contextId) || other.contextId == _this.contextId)&&(identical(other.conversationTitle, _this.conversationTitle) || other.conversationTitle == _this.conversationTitle)&&(identical(other.sender, _this.sender) || other.sender == _this.sender)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.fileNames, _this.fileNames));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatMessageSearchHit;
  return Object.hash(runtimeType,_this.messageId,_this.conversationId,_this.chatType,_this.contextId,_this.conversationTitle,_this.sender,_this.content,_this.createdAt,const DeepCollectionEquality().hash(_this.fileNames));
}

@override
String toString() {
  final _this = this as ChatMessageSearchHit;
  return 'ChatMessageSearchHit(messageId: ${_this.messageId}, conversationId: ${_this.conversationId}, chatType: ${_this.chatType}, contextId: ${_this.contextId}, conversationTitle: ${_this.conversationTitle}, sender: ${_this.sender}, content: ${_this.content}, createdAt: ${_this.createdAt}, fileNames: ${_this.fileNames})';
}


}

/// @nodoc
abstract mixin class $ChatMessageSearchHitCopyWith<$Res>  {
  factory $ChatMessageSearchHitCopyWith(ChatMessageSearchHit value, $Res Function(ChatMessageSearchHit) _then) = _$ChatMessageSearchHitCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'message_id', fromJson: _flexibleIntFromJson) int? messageId,@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? conversationId,@JsonKey(name: 'chat_type') String? chatType,@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? contextId,@JsonKey(name: 'conversation_title') String? conversationTitle, ChatUserModel? sender, String? content,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'file_names') List<String>? fileNames
});


$ChatUserModelCopyWith<$Res>? get sender;

}
/// @nodoc
class _$ChatMessageSearchHitCopyWithImpl<$Res>
    implements $ChatMessageSearchHitCopyWith<$Res> {
  _$ChatMessageSearchHitCopyWithImpl(this._self, this._then);

  final ChatMessageSearchHit _self;
  final $Res Function(ChatMessageSearchHit) _then;

/// Create a copy of ChatMessageSearchHit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messageId = freezed,Object? conversationId = freezed,Object? chatType = freezed,Object? contextId = freezed,Object? conversationTitle = freezed,Object? sender = freezed,Object? content = freezed,Object? createdAt = freezed,Object? fileNames = freezed,}) {
  return _then(ChatMessageSearchHit(
messageId: freezed == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as int?,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as int?,chatType: freezed == chatType ? _self.chatType : chatType // ignore: cast_nullable_to_non_nullable
as String?,contextId: freezed == contextId ? _self.contextId : contextId // ignore: cast_nullable_to_non_nullable
as int?,conversationTitle: freezed == conversationTitle ? _self.conversationTitle : conversationTitle // ignore: cast_nullable_to_non_nullable
as String?,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,fileNames: freezed == fileNames ? _self.fileNames : fileNames // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}
/// Create a copy of ChatMessageSearchHit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get sender {
    if (_self.sender == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.sender!, (value) {
    return _then(_self.copyWith(sender: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatMessageSearchHit].
extension ChatMessageSearchHitPatterns on ChatMessageSearchHit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessageSearchHit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessageSearchHit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessageSearchHit value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessageSearchHit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessageSearchHit value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessageSearchHit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'message_id', fromJson: _flexibleIntFromJson)  int? messageId, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId, @JsonKey(name: 'chat_type')  String? chatType, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId, @JsonKey(name: 'conversation_title')  String? conversationTitle,  ChatUserModel? sender,  String? content, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'file_names')  List<String>? fileNames)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageSearchHit() when $default != null:
return $default(_that.messageId,_that.conversationId,_that.chatType,_that.contextId,_that.conversationTitle,_that.sender,_that.content,_that.createdAt,_that.fileNames);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'message_id', fromJson: _flexibleIntFromJson)  int? messageId, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId, @JsonKey(name: 'chat_type')  String? chatType, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId, @JsonKey(name: 'conversation_title')  String? conversationTitle,  ChatUserModel? sender,  String? content, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'file_names')  List<String>? fileNames)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageSearchHit():
return $default(_that.messageId,_that.conversationId,_that.chatType,_that.contextId,_that.conversationTitle,_that.sender,_that.content,_that.createdAt,_that.fileNames);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'message_id', fromJson: _flexibleIntFromJson)  int? messageId, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson)  int? conversationId, @JsonKey(name: 'chat_type')  String? chatType, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId, @JsonKey(name: 'conversation_title')  String? conversationTitle,  ChatUserModel? sender,  String? content, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'file_names')  List<String>? fileNames)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageSearchHit() when $default != null:
return $default(_that.messageId,_that.conversationId,_that.chatType,_that.contextId,_that.conversationTitle,_that.sender,_that.content,_that.createdAt,_that.fileNames);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessageSearchHit implements ChatMessageSearchHit {
  const _ChatMessageSearchHit({@JsonKey(name: 'message_id', fromJson: _flexibleIntFromJson) this.messageId, @JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) this.conversationId, @JsonKey(name: 'chat_type') this.chatType, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) this.contextId, @JsonKey(name: 'conversation_title') this.conversationTitle, this.sender, this.content, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'file_names')  List<String>? fileNames}): _fileNames = fileNames;
  factory _ChatMessageSearchHit.fromJson(Map<String, dynamic> json) => _$ChatMessageSearchHitFromJson(json);

@override@JsonKey(name: 'message_id', fromJson: _flexibleIntFromJson) final  int? messageId;
@override@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) final  int? conversationId;
@override@JsonKey(name: 'chat_type') final  String? chatType;
@override@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) final  int? contextId;
@override@JsonKey(name: 'conversation_title') final  String? conversationTitle;
@override final  ChatUserModel? sender;
@override final  String? content;
@override@JsonKey(name: 'created_at') final  String? createdAt;
/// Its files whose names match what was searched for (v4 only).
 final  List<String>? _fileNames;
/// Its files whose names match what was searched for (v4 only).
@override@JsonKey(name: 'file_names') List<String>? get fileNames {
  final value = _fileNames;
  if (value == null) return null;
  if (_fileNames is EqualUnmodifiableListView) return _fileNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ChatMessageSearchHit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageSearchHitCopyWith<_ChatMessageSearchHit> get copyWith => __$ChatMessageSearchHitCopyWithImpl<_ChatMessageSearchHit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageSearchHitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageSearchHit&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.chatType, chatType) || other.chatType == chatType)&&(identical(other.contextId, contextId) || other.contextId == contextId)&&(identical(other.conversationTitle, conversationTitle) || other.conversationTitle == conversationTitle)&&(identical(other.sender, sender) || other.sender == sender)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.fileNames, _fileNames));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,messageId,conversationId,chatType,contextId,conversationTitle,sender,content,createdAt,const DeepCollectionEquality().hash(_fileNames));
}

@override
String toString() {
    return 'ChatMessageSearchHit(messageId: $messageId, conversationId: $conversationId, chatType: $chatType, contextId: $contextId, conversationTitle: $conversationTitle, sender: $sender, content: $content, createdAt: $createdAt, fileNames: $fileNames)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageSearchHitCopyWith<$Res> implements $ChatMessageSearchHitCopyWith<$Res> {
  factory _$ChatMessageSearchHitCopyWith(_ChatMessageSearchHit value, $Res Function(_ChatMessageSearchHit) _then) = __$ChatMessageSearchHitCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'message_id', fromJson: _flexibleIntFromJson) int? messageId,@JsonKey(name: 'conversation_id', fromJson: _flexibleIntFromJson) int? conversationId,@JsonKey(name: 'chat_type') String? chatType,@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? contextId,@JsonKey(name: 'conversation_title') String? conversationTitle, ChatUserModel? sender, String? content,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'file_names') List<String>? fileNames
});


@override $ChatUserModelCopyWith<$Res>? get sender;

}
/// @nodoc
class __$ChatMessageSearchHitCopyWithImpl<$Res>
    implements _$ChatMessageSearchHitCopyWith<$Res> {
  __$ChatMessageSearchHitCopyWithImpl(this._self, this._then);

  final _ChatMessageSearchHit _self;
  final $Res Function(_ChatMessageSearchHit) _then;

/// Create a copy of ChatMessageSearchHit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messageId = freezed,Object? conversationId = freezed,Object? chatType = freezed,Object? contextId = freezed,Object? conversationTitle = freezed,Object? sender = freezed,Object? content = freezed,Object? createdAt = freezed,Object? fileNames = freezed,}) {
  return _then(_ChatMessageSearchHit(
messageId: freezed == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as int?,conversationId: freezed == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as int?,chatType: freezed == chatType ? _self.chatType : chatType // ignore: cast_nullable_to_non_nullable
as String?,contextId: freezed == contextId ? _self.contextId : contextId // ignore: cast_nullable_to_non_nullable
as int?,conversationTitle: freezed == conversationTitle ? _self.conversationTitle : conversationTitle // ignore: cast_nullable_to_non_nullable
as String?,sender: freezed == sender ? _self.sender : sender // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,fileNames: freezed == fileNames ? _self._fileNames : fileNames // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

/// Create a copy of ChatMessageSearchHit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get sender {
    if (_self.sender == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.sender!, (value) {
    return _then(_self.copyWith(sender: value));
  });
}
}

/// @nodoc
mixin _$ChatMessageSearchData {

 List<ChatMessageSearchHit>? get items; ChatPaginatorMeta? get meta;
/// Create a copy of ChatMessageSearchData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageSearchDataCopyWith<ChatMessageSearchData> get copyWith => _$ChatMessageSearchDataCopyWithImpl<ChatMessageSearchData>(this as ChatMessageSearchData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChatMessageSearchData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageSearchData&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.meta, _this.meta) || other.meta == _this.meta));
}


@override
int get hashCode {
  final _this = this as ChatMessageSearchData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.meta);
}

@override
String toString() {
  final _this = this as ChatMessageSearchData;
  return 'ChatMessageSearchData(items: ${_this.items}, meta: ${_this.meta})';
}


}

/// @nodoc
abstract mixin class $ChatMessageSearchDataCopyWith<$Res>  {
  factory $ChatMessageSearchDataCopyWith(ChatMessageSearchData value, $Res Function(ChatMessageSearchData) _then) = _$ChatMessageSearchDataCopyWithImpl;
@useResult
$Res call({
 List<ChatMessageSearchHit>? items, ChatPaginatorMeta? meta
});


$ChatPaginatorMetaCopyWith<$Res>? get meta;

}
/// @nodoc
class _$ChatMessageSearchDataCopyWithImpl<$Res>
    implements $ChatMessageSearchDataCopyWith<$Res> {
  _$ChatMessageSearchDataCopyWithImpl(this._self, this._then);

  final ChatMessageSearchData _self;
  final $Res Function(ChatMessageSearchData) _then;

/// Create a copy of ChatMessageSearchData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = freezed,Object? meta = freezed,}) {
  return _then(ChatMessageSearchData(
items: freezed == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ChatMessageSearchHit>?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as ChatPaginatorMeta?,
  ));
}
/// Create a copy of ChatMessageSearchData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatPaginatorMetaCopyWith<$Res>? get meta {
    if (_self.meta == null) {
    return null;
  }

  return $ChatPaginatorMetaCopyWith<$Res>(_self.meta!, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatMessageSearchData].
extension ChatMessageSearchDataPatterns on ChatMessageSearchData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessageSearchData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessageSearchData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessageSearchData value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessageSearchData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessageSearchData value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessageSearchData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatMessageSearchHit>? items,  ChatPaginatorMeta? meta)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageSearchData() when $default != null:
return $default(_that.items,_that.meta);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatMessageSearchHit>? items,  ChatPaginatorMeta? meta)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageSearchData():
return $default(_that.items,_that.meta);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatMessageSearchHit>? items,  ChatPaginatorMeta? meta)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageSearchData() when $default != null:
return $default(_that.items,_that.meta);case _:
  return null;

}
}

}

/// @nodoc


class _ChatMessageSearchData implements ChatMessageSearchData {
  const _ChatMessageSearchData({ List<ChatMessageSearchHit>? items, this.meta}): _items = items;
  

 final  List<ChatMessageSearchHit>? _items;
@override List<ChatMessageSearchHit>? get items {
  final value = _items;
  if (value == null) return null;
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  ChatPaginatorMeta? meta;

/// Create a copy of ChatMessageSearchData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageSearchDataCopyWith<_ChatMessageSearchData> get copyWith => __$ChatMessageSearchDataCopyWithImpl<_ChatMessageSearchData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageSearchData&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.meta, meta) || other.meta == meta));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),meta);
}

@override
String toString() {
    return 'ChatMessageSearchData(items: $items, meta: $meta)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageSearchDataCopyWith<$Res> implements $ChatMessageSearchDataCopyWith<$Res> {
  factory _$ChatMessageSearchDataCopyWith(_ChatMessageSearchData value, $Res Function(_ChatMessageSearchData) _then) = __$ChatMessageSearchDataCopyWithImpl;
@override @useResult
$Res call({
 List<ChatMessageSearchHit>? items, ChatPaginatorMeta? meta
});


@override $ChatPaginatorMetaCopyWith<$Res>? get meta;

}
/// @nodoc
class __$ChatMessageSearchDataCopyWithImpl<$Res>
    implements _$ChatMessageSearchDataCopyWith<$Res> {
  __$ChatMessageSearchDataCopyWithImpl(this._self, this._then);

  final _ChatMessageSearchData _self;
  final $Res Function(_ChatMessageSearchData) _then;

/// Create a copy of ChatMessageSearchData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = freezed,Object? meta = freezed,}) {
  return _then(_ChatMessageSearchData(
items: freezed == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ChatMessageSearchHit>?,meta: freezed == meta ? _self.meta : meta // ignore: cast_nullable_to_non_nullable
as ChatPaginatorMeta?,
  ));
}

/// Create a copy of ChatMessageSearchData
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatPaginatorMetaCopyWith<$Res>? get meta {
    if (_self.meta == null) {
    return null;
  }

  return $ChatPaginatorMetaCopyWith<$Res>(_self.meta!, (value) {
    return _then(_self.copyWith(meta: value));
  });
}
}

/// @nodoc
mixin _$ChatMessageSearchModelResponse {

 bool? get value; String? get message; ChatMessageSearchData? get data;
/// Create a copy of ChatMessageSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageSearchModelResponseCopyWith<ChatMessageSearchModelResponse> get copyWith => _$ChatMessageSearchModelResponseCopyWithImpl<ChatMessageSearchModelResponse>(this as ChatMessageSearchModelResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChatMessageSearchModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessageSearchModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as ChatMessageSearchModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as ChatMessageSearchModelResponse;
  return 'ChatMessageSearchModelResponse(value: ${_this.value}, message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ChatMessageSearchModelResponseCopyWith<$Res>  {
  factory $ChatMessageSearchModelResponseCopyWith(ChatMessageSearchModelResponse value, $Res Function(ChatMessageSearchModelResponse) _then) = _$ChatMessageSearchModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, ChatMessageSearchData? data
});


$ChatMessageSearchDataCopyWith<$Res>? get data;

}
/// @nodoc
class _$ChatMessageSearchModelResponseCopyWithImpl<$Res>
    implements $ChatMessageSearchModelResponseCopyWith<$Res> {
  _$ChatMessageSearchModelResponseCopyWithImpl(this._self, this._then);

  final ChatMessageSearchModelResponse _self;
  final $Res Function(ChatMessageSearchModelResponse) _then;

/// Create a copy of ChatMessageSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(ChatMessageSearchModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChatMessageSearchData?,
  ));
}
/// Create a copy of ChatMessageSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageSearchDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $ChatMessageSearchDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatMessageSearchModelResponse].
extension ChatMessageSearchModelResponsePatterns on ChatMessageSearchModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessageSearchModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessageSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessageSearchModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessageSearchModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessageSearchModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessageSearchModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  ChatMessageSearchData? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessageSearchModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  ChatMessageSearchData? data)  $default,) {final _that = this;
switch (_that) {
case _ChatMessageSearchModelResponse():
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  ChatMessageSearchData? data)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessageSearchModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc


class _ChatMessageSearchModelResponse implements ChatMessageSearchModelResponse {
  const _ChatMessageSearchModelResponse({this.value, this.message, this.data});
  

@override final  bool? value;
@override final  String? message;
@override final  ChatMessageSearchData? data;

/// Create a copy of ChatMessageSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageSearchModelResponseCopyWith<_ChatMessageSearchModelResponse> get copyWith => __$ChatMessageSearchModelResponseCopyWithImpl<_ChatMessageSearchModelResponse>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessageSearchModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value,message,data);
}

@override
String toString() {
    return 'ChatMessageSearchModelResponse(value: $value, message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageSearchModelResponseCopyWith<$Res> implements $ChatMessageSearchModelResponseCopyWith<$Res> {
  factory _$ChatMessageSearchModelResponseCopyWith(_ChatMessageSearchModelResponse value, $Res Function(_ChatMessageSearchModelResponse) _then) = __$ChatMessageSearchModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, ChatMessageSearchData? data
});


@override $ChatMessageSearchDataCopyWith<$Res>? get data;

}
/// @nodoc
class __$ChatMessageSearchModelResponseCopyWithImpl<$Res>
    implements _$ChatMessageSearchModelResponseCopyWith<$Res> {
  __$ChatMessageSearchModelResponseCopyWithImpl(this._self, this._then);

  final _ChatMessageSearchModelResponse _self;
  final $Res Function(_ChatMessageSearchModelResponse) _then;

/// Create a copy of ChatMessageSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(_ChatMessageSearchModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChatMessageSearchData?,
  ));
}

/// Create a copy of ChatMessageSearchModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageSearchDataCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $ChatMessageSearchDataCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$ChatConversationModel {

 int? get id; String? get type;@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? get contextId; String? get name; String? get description; String? get image;@JsonKey(name: 'created_by', fromJson: _flexibleIntFromJson) int? get createdBy; ChatUserModel? get creator;@JsonKey(name: 'my_role') String? get myRole; List<ChatUserModel>? get participants;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of ChatConversationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatConversationModelCopyWith<ChatConversationModel> get copyWith => _$ChatConversationModelCopyWithImpl<ChatConversationModel>(this as ChatConversationModel, _$identity);

  /// Serializes this ChatConversationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatConversationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatConversationModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.contextId, _this.contextId) || other.contextId == _this.contextId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.createdBy, _this.createdBy) || other.createdBy == _this.createdBy)&&(identical(other.creator, _this.creator) || other.creator == _this.creator)&&(identical(other.myRole, _this.myRole) || other.myRole == _this.myRole)&&const DeepCollectionEquality().equals(other.participants, _this.participants)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatConversationModel;
  return Object.hash(runtimeType,_this.id,_this.type,_this.contextId,_this.name,_this.description,_this.image,_this.createdBy,_this.creator,_this.myRole,const DeepCollectionEquality().hash(_this.participants),_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as ChatConversationModel;
  return 'ChatConversationModel(id: ${_this.id}, type: ${_this.type}, contextId: ${_this.contextId}, name: ${_this.name}, description: ${_this.description}, image: ${_this.image}, createdBy: ${_this.createdBy}, creator: ${_this.creator}, myRole: ${_this.myRole}, participants: ${_this.participants}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ChatConversationModelCopyWith<$Res>  {
  factory $ChatConversationModelCopyWith(ChatConversationModel value, $Res Function(ChatConversationModel) _then) = _$ChatConversationModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? type,@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? contextId, String? name, String? description, String? image,@JsonKey(name: 'created_by', fromJson: _flexibleIntFromJson) int? createdBy, ChatUserModel? creator,@JsonKey(name: 'my_role') String? myRole, List<ChatUserModel>? participants,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});


$ChatUserModelCopyWith<$Res>? get creator;

}
/// @nodoc
class _$ChatConversationModelCopyWithImpl<$Res>
    implements $ChatConversationModelCopyWith<$Res> {
  _$ChatConversationModelCopyWithImpl(this._self, this._then);

  final ChatConversationModel _self;
  final $Res Function(ChatConversationModel) _then;

/// Create a copy of ChatConversationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? type = freezed,Object? contextId = freezed,Object? name = freezed,Object? description = freezed,Object? image = freezed,Object? createdBy = freezed,Object? creator = freezed,Object? myRole = freezed,Object? participants = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(ChatConversationModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,contextId: freezed == contextId ? _self.contextId : contextId // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int?,creator: freezed == creator ? _self.creator : creator // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,participants: freezed == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<ChatUserModel>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ChatConversationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get creator {
    if (_self.creator == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.creator!, (value) {
    return _then(_self.copyWith(creator: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatConversationModel].
extension ChatConversationModelPatterns on ChatConversationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatConversationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatConversationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatConversationModel value)  $default,){
final _that = this;
switch (_that) {
case _ChatConversationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatConversationModel value)?  $default,){
final _that = this;
switch (_that) {
case _ChatConversationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? type, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId,  String? name,  String? description,  String? image, @JsonKey(name: 'created_by', fromJson: _flexibleIntFromJson)  int? createdBy,  ChatUserModel? creator, @JsonKey(name: 'my_role')  String? myRole,  List<ChatUserModel>? participants, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatConversationModel() when $default != null:
return $default(_that.id,_that.type,_that.contextId,_that.name,_that.description,_that.image,_that.createdBy,_that.creator,_that.myRole,_that.participants,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? type, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId,  String? name,  String? description,  String? image, @JsonKey(name: 'created_by', fromJson: _flexibleIntFromJson)  int? createdBy,  ChatUserModel? creator, @JsonKey(name: 'my_role')  String? myRole,  List<ChatUserModel>? participants, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _ChatConversationModel():
return $default(_that.id,_that.type,_that.contextId,_that.name,_that.description,_that.image,_that.createdBy,_that.creator,_that.myRole,_that.participants,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? type, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson)  int? contextId,  String? name,  String? description,  String? image, @JsonKey(name: 'created_by', fromJson: _flexibleIntFromJson)  int? createdBy,  ChatUserModel? creator, @JsonKey(name: 'my_role')  String? myRole,  List<ChatUserModel>? participants, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _ChatConversationModel() when $default != null:
return $default(_that.id,_that.type,_that.contextId,_that.name,_that.description,_that.image,_that.createdBy,_that.creator,_that.myRole,_that.participants,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatConversationModel implements ChatConversationModel {
  const _ChatConversationModel({this.id, this.type, @JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) this.contextId, this.name, this.description, this.image, @JsonKey(name: 'created_by', fromJson: _flexibleIntFromJson) this.createdBy, this.creator, @JsonKey(name: 'my_role') this.myRole,  List<ChatUserModel>? participants, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _participants = participants;
  factory _ChatConversationModel.fromJson(Map<String, dynamic> json) => _$ChatConversationModelFromJson(json);

@override final  int? id;
@override final  String? type;
@override@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) final  int? contextId;
@override final  String? name;
@override final  String? description;
@override final  String? image;
@override@JsonKey(name: 'created_by', fromJson: _flexibleIntFromJson) final  int? createdBy;
@override final  ChatUserModel? creator;
@override@JsonKey(name: 'my_role') final  String? myRole;
 final  List<ChatUserModel>? _participants;
@override List<ChatUserModel>? get participants {
  final value = _participants;
  if (value == null) return null;
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of ChatConversationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatConversationModelCopyWith<_ChatConversationModel> get copyWith => __$ChatConversationModelCopyWithImpl<_ChatConversationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatConversationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatConversationModel&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.contextId, contextId) || other.contextId == contextId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.creator, creator) || other.creator == creator)&&(identical(other.myRole, myRole) || other.myRole == myRole)&&const DeepCollectionEquality().equals(other.participants, _participants)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,type,contextId,name,description,image,createdBy,creator,myRole,const DeepCollectionEquality().hash(_participants),createdAt,updatedAt);
}

@override
String toString() {
    return 'ChatConversationModel(id: $id, type: $type, contextId: $contextId, name: $name, description: $description, image: $image, createdBy: $createdBy, creator: $creator, myRole: $myRole, participants: $participants, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ChatConversationModelCopyWith<$Res> implements $ChatConversationModelCopyWith<$Res> {
  factory _$ChatConversationModelCopyWith(_ChatConversationModel value, $Res Function(_ChatConversationModel) _then) = __$ChatConversationModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? type,@JsonKey(name: 'context_id', fromJson: _flexibleIntFromJson) int? contextId, String? name, String? description, String? image,@JsonKey(name: 'created_by', fromJson: _flexibleIntFromJson) int? createdBy, ChatUserModel? creator,@JsonKey(name: 'my_role') String? myRole, List<ChatUserModel>? participants,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});


@override $ChatUserModelCopyWith<$Res>? get creator;

}
/// @nodoc
class __$ChatConversationModelCopyWithImpl<$Res>
    implements _$ChatConversationModelCopyWith<$Res> {
  __$ChatConversationModelCopyWithImpl(this._self, this._then);

  final _ChatConversationModel _self;
  final $Res Function(_ChatConversationModel) _then;

/// Create a copy of ChatConversationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? type = freezed,Object? contextId = freezed,Object? name = freezed,Object? description = freezed,Object? image = freezed,Object? createdBy = freezed,Object? creator = freezed,Object? myRole = freezed,Object? participants = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_ChatConversationModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String?,contextId: freezed == contextId ? _self.contextId : contextId // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as int?,creator: freezed == creator ? _self.creator : creator // ignore: cast_nullable_to_non_nullable
as ChatUserModel?,myRole: freezed == myRole ? _self.myRole : myRole // ignore: cast_nullable_to_non_nullable
as String?,participants: freezed == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<ChatUserModel>?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ChatConversationModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatUserModelCopyWith<$Res>? get creator {
    if (_self.creator == null) {
    return null;
  }

  return $ChatUserModelCopyWith<$Res>(_self.creator!, (value) {
    return _then(_self.copyWith(creator: value));
  });
}
}


/// @nodoc
mixin _$ChatConversationEnvelopeModelResponse {

 bool? get value; String? get message; ChatConversationModel? get data;
/// Create a copy of ChatConversationEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatConversationEnvelopeModelResponseCopyWith<ChatConversationEnvelopeModelResponse> get copyWith => _$ChatConversationEnvelopeModelResponseCopyWithImpl<ChatConversationEnvelopeModelResponse>(this as ChatConversationEnvelopeModelResponse, _$identity);

  /// Serializes this ChatConversationEnvelopeModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChatConversationEnvelopeModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatConversationEnvelopeModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChatConversationEnvelopeModelResponse;
  return Object.hash(runtimeType,_this.value,_this.message,_this.data);
}

@override
String toString() {
  final _this = this as ChatConversationEnvelopeModelResponse;
  return 'ChatConversationEnvelopeModelResponse(value: ${_this.value}, message: ${_this.message}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ChatConversationEnvelopeModelResponseCopyWith<$Res>  {
  factory $ChatConversationEnvelopeModelResponseCopyWith(ChatConversationEnvelopeModelResponse value, $Res Function(ChatConversationEnvelopeModelResponse) _then) = _$ChatConversationEnvelopeModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, String? message, ChatConversationModel? data
});


$ChatConversationModelCopyWith<$Res>? get data;

}
/// @nodoc
class _$ChatConversationEnvelopeModelResponseCopyWithImpl<$Res>
    implements $ChatConversationEnvelopeModelResponseCopyWith<$Res> {
  _$ChatConversationEnvelopeModelResponseCopyWithImpl(this._self, this._then);

  final ChatConversationEnvelopeModelResponse _self;
  final $Res Function(ChatConversationEnvelopeModelResponse) _then;

/// Create a copy of ChatConversationEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(ChatConversationEnvelopeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChatConversationModel?,
  ));
}
/// Create a copy of ChatConversationEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatConversationModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $ChatConversationModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChatConversationEnvelopeModelResponse].
extension ChatConversationEnvelopeModelResponsePatterns on ChatConversationEnvelopeModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatConversationEnvelopeModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatConversationEnvelopeModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatConversationEnvelopeModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _ChatConversationEnvelopeModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatConversationEnvelopeModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _ChatConversationEnvelopeModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  String? message,  ChatConversationModel? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatConversationEnvelopeModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  String? message,  ChatConversationModel? data)  $default,) {final _that = this;
switch (_that) {
case _ChatConversationEnvelopeModelResponse():
return $default(_that.value,_that.message,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  String? message,  ChatConversationModel? data)?  $default,) {final _that = this;
switch (_that) {
case _ChatConversationEnvelopeModelResponse() when $default != null:
return $default(_that.value,_that.message,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatConversationEnvelopeModelResponse implements ChatConversationEnvelopeModelResponse {
  const _ChatConversationEnvelopeModelResponse({this.value, this.message, this.data});
  factory _ChatConversationEnvelopeModelResponse.fromJson(Map<String, dynamic> json) => _$ChatConversationEnvelopeModelResponseFromJson(json);

@override final  bool? value;
@override final  String? message;
@override final  ChatConversationModel? data;

/// Create a copy of ChatConversationEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatConversationEnvelopeModelResponseCopyWith<_ChatConversationEnvelopeModelResponse> get copyWith => __$ChatConversationEnvelopeModelResponseCopyWithImpl<_ChatConversationEnvelopeModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatConversationEnvelopeModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatConversationEnvelopeModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.message, message) || other.message == message)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,message,data);
}

@override
String toString() {
    return 'ChatConversationEnvelopeModelResponse(value: $value, message: $message, data: $data)';
}


}

/// @nodoc
abstract mixin class _$ChatConversationEnvelopeModelResponseCopyWith<$Res> implements $ChatConversationEnvelopeModelResponseCopyWith<$Res> {
  factory _$ChatConversationEnvelopeModelResponseCopyWith(_ChatConversationEnvelopeModelResponse value, $Res Function(_ChatConversationEnvelopeModelResponse) _then) = __$ChatConversationEnvelopeModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, String? message, ChatConversationModel? data
});


@override $ChatConversationModelCopyWith<$Res>? get data;

}
/// @nodoc
class __$ChatConversationEnvelopeModelResponseCopyWithImpl<$Res>
    implements _$ChatConversationEnvelopeModelResponseCopyWith<$Res> {
  __$ChatConversationEnvelopeModelResponseCopyWithImpl(this._self, this._then);

  final _ChatConversationEnvelopeModelResponse _self;
  final $Res Function(_ChatConversationEnvelopeModelResponse) _then;

/// Create a copy of ChatConversationEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? message = freezed,Object? data = freezed,}) {
  return _then(_ChatConversationEnvelopeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ChatConversationModel?,
  ));
}

/// Create a copy of ChatConversationEnvelopeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatConversationModelCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $ChatConversationModelCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$AblyTokenRequestModel {

 String? get keyName;@JsonKey(fromJson: _flexibleIntFromJson) int? get ttl; String? get capability; String? get clientId;@JsonKey(fromJson: _flexibleIntFromJson) int? get timestamp; String? get nonce; String? get mac;
/// Create a copy of AblyTokenRequestModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AblyTokenRequestModelCopyWith<AblyTokenRequestModel> get copyWith => _$AblyTokenRequestModelCopyWithImpl<AblyTokenRequestModel>(this as AblyTokenRequestModel, _$identity);

  /// Serializes this AblyTokenRequestModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AblyTokenRequestModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AblyTokenRequestModel&&(identical(other.keyName, _this.keyName) || other.keyName == _this.keyName)&&(identical(other.ttl, _this.ttl) || other.ttl == _this.ttl)&&(identical(other.capability, _this.capability) || other.capability == _this.capability)&&(identical(other.clientId, _this.clientId) || other.clientId == _this.clientId)&&(identical(other.timestamp, _this.timestamp) || other.timestamp == _this.timestamp)&&(identical(other.nonce, _this.nonce) || other.nonce == _this.nonce)&&(identical(other.mac, _this.mac) || other.mac == _this.mac));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AblyTokenRequestModel;
  return Object.hash(runtimeType,_this.keyName,_this.ttl,_this.capability,_this.clientId,_this.timestamp,_this.nonce,_this.mac);
}

@override
String toString() {
  final _this = this as AblyTokenRequestModel;
  return 'AblyTokenRequestModel(keyName: ${_this.keyName}, ttl: ${_this.ttl}, capability: ${_this.capability}, clientId: ${_this.clientId}, timestamp: ${_this.timestamp}, nonce: ${_this.nonce}, mac: ${_this.mac})';
}


}

/// @nodoc
abstract mixin class $AblyTokenRequestModelCopyWith<$Res>  {
  factory $AblyTokenRequestModelCopyWith(AblyTokenRequestModel value, $Res Function(AblyTokenRequestModel) _then) = _$AblyTokenRequestModelCopyWithImpl;
@useResult
$Res call({
 String? keyName,@JsonKey(fromJson: _flexibleIntFromJson) int? ttl, String? capability, String? clientId,@JsonKey(fromJson: _flexibleIntFromJson) int? timestamp, String? nonce, String? mac
});




}
/// @nodoc
class _$AblyTokenRequestModelCopyWithImpl<$Res>
    implements $AblyTokenRequestModelCopyWith<$Res> {
  _$AblyTokenRequestModelCopyWithImpl(this._self, this._then);

  final AblyTokenRequestModel _self;
  final $Res Function(AblyTokenRequestModel) _then;

/// Create a copy of AblyTokenRequestModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? keyName = freezed,Object? ttl = freezed,Object? capability = freezed,Object? clientId = freezed,Object? timestamp = freezed,Object? nonce = freezed,Object? mac = freezed,}) {
  return _then(AblyTokenRequestModel(
keyName: freezed == keyName ? _self.keyName : keyName // ignore: cast_nullable_to_non_nullable
as String?,ttl: freezed == ttl ? _self.ttl : ttl // ignore: cast_nullable_to_non_nullable
as int?,capability: freezed == capability ? _self.capability : capability // ignore: cast_nullable_to_non_nullable
as String?,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,timestamp: freezed == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as int?,nonce: freezed == nonce ? _self.nonce : nonce // ignore: cast_nullable_to_non_nullable
as String?,mac: freezed == mac ? _self.mac : mac // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AblyTokenRequestModel].
extension AblyTokenRequestModelPatterns on AblyTokenRequestModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AblyTokenRequestModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AblyTokenRequestModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AblyTokenRequestModel value)  $default,){
final _that = this;
switch (_that) {
case _AblyTokenRequestModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AblyTokenRequestModel value)?  $default,){
final _that = this;
switch (_that) {
case _AblyTokenRequestModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? keyName, @JsonKey(fromJson: _flexibleIntFromJson)  int? ttl,  String? capability,  String? clientId, @JsonKey(fromJson: _flexibleIntFromJson)  int? timestamp,  String? nonce,  String? mac)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AblyTokenRequestModel() when $default != null:
return $default(_that.keyName,_that.ttl,_that.capability,_that.clientId,_that.timestamp,_that.nonce,_that.mac);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? keyName, @JsonKey(fromJson: _flexibleIntFromJson)  int? ttl,  String? capability,  String? clientId, @JsonKey(fromJson: _flexibleIntFromJson)  int? timestamp,  String? nonce,  String? mac)  $default,) {final _that = this;
switch (_that) {
case _AblyTokenRequestModel():
return $default(_that.keyName,_that.ttl,_that.capability,_that.clientId,_that.timestamp,_that.nonce,_that.mac);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? keyName, @JsonKey(fromJson: _flexibleIntFromJson)  int? ttl,  String? capability,  String? clientId, @JsonKey(fromJson: _flexibleIntFromJson)  int? timestamp,  String? nonce,  String? mac)?  $default,) {final _that = this;
switch (_that) {
case _AblyTokenRequestModel() when $default != null:
return $default(_that.keyName,_that.ttl,_that.capability,_that.clientId,_that.timestamp,_that.nonce,_that.mac);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AblyTokenRequestModel implements AblyTokenRequestModel {
  const _AblyTokenRequestModel({this.keyName, @JsonKey(fromJson: _flexibleIntFromJson) this.ttl, this.capability, this.clientId, @JsonKey(fromJson: _flexibleIntFromJson) this.timestamp, this.nonce, this.mac});
  factory _AblyTokenRequestModel.fromJson(Map<String, dynamic> json) => _$AblyTokenRequestModelFromJson(json);

@override final  String? keyName;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? ttl;
@override final  String? capability;
@override final  String? clientId;
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? timestamp;
@override final  String? nonce;
@override final  String? mac;

/// Create a copy of AblyTokenRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AblyTokenRequestModelCopyWith<_AblyTokenRequestModel> get copyWith => __$AblyTokenRequestModelCopyWithImpl<_AblyTokenRequestModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AblyTokenRequestModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AblyTokenRequestModel&&(identical(other.keyName, keyName) || other.keyName == keyName)&&(identical(other.ttl, ttl) || other.ttl == ttl)&&(identical(other.capability, capability) || other.capability == capability)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.nonce, nonce) || other.nonce == nonce)&&(identical(other.mac, mac) || other.mac == mac));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,keyName,ttl,capability,clientId,timestamp,nonce,mac);
}

@override
String toString() {
    return 'AblyTokenRequestModel(keyName: $keyName, ttl: $ttl, capability: $capability, clientId: $clientId, timestamp: $timestamp, nonce: $nonce, mac: $mac)';
}


}

/// @nodoc
abstract mixin class _$AblyTokenRequestModelCopyWith<$Res> implements $AblyTokenRequestModelCopyWith<$Res> {
  factory _$AblyTokenRequestModelCopyWith(_AblyTokenRequestModel value, $Res Function(_AblyTokenRequestModel) _then) = __$AblyTokenRequestModelCopyWithImpl;
@override @useResult
$Res call({
 String? keyName,@JsonKey(fromJson: _flexibleIntFromJson) int? ttl, String? capability, String? clientId,@JsonKey(fromJson: _flexibleIntFromJson) int? timestamp, String? nonce, String? mac
});




}
/// @nodoc
class __$AblyTokenRequestModelCopyWithImpl<$Res>
    implements _$AblyTokenRequestModelCopyWith<$Res> {
  __$AblyTokenRequestModelCopyWithImpl(this._self, this._then);

  final _AblyTokenRequestModel _self;
  final $Res Function(_AblyTokenRequestModel) _then;

/// Create a copy of AblyTokenRequestModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? keyName = freezed,Object? ttl = freezed,Object? capability = freezed,Object? clientId = freezed,Object? timestamp = freezed,Object? nonce = freezed,Object? mac = freezed,}) {
  return _then(_AblyTokenRequestModel(
keyName: freezed == keyName ? _self.keyName : keyName // ignore: cast_nullable_to_non_nullable
as String?,ttl: freezed == ttl ? _self.ttl : ttl // ignore: cast_nullable_to_non_nullable
as int?,capability: freezed == capability ? _self.capability : capability // ignore: cast_nullable_to_non_nullable
as String?,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,timestamp: freezed == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as int?,nonce: freezed == nonce ? _self.nonce : nonce // ignore: cast_nullable_to_non_nullable
as String?,mac: freezed == mac ? _self.mac : mac // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
