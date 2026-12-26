// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_me_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserMeResponse {

 bool? get value; bool? get verified;@JsonKey(fromJson: _flexibleStringFromJson) String? get unreadCount;@JsonKey(fromJson: _flexibleStringFromJson) String? get isSyndicateCardRequired;@JsonKey(name: 'isUserBlocked') bool? get isUserBlocked;@JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) String? get doctorPatientCount;@JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) String? get markedPatientCount;@JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) String? get allPatientCount;@JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) String? get scoreValue;@JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) String? get postsCount;@JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) String? get savedPostsCount;@JsonKey(name: 'app_update_message') dynamic get appUpdateMessage; String? get role;@JsonKey(name: 'user_type') String? get userType;@JsonKey(name: 'permissions_changed') bool? get permissionsChanged;/// v4: why the last syndicate card was not accepted, and the day the
/// account was made.
@JsonKey(name: 'syndicate_card_rejection_reason') String? get syndicateCardRejectionReason;@JsonKey(name: 'member_since') String? get memberSince; List<String>? get permissions; UserMeProfile? get profile;@JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson) List<RegistrationFieldModel>? get profileFields;
/// Create a copy of UserMeResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserMeResponseCopyWith<UserMeResponse> get copyWith => _$UserMeResponseCopyWithImpl<UserMeResponse>(this as UserMeResponse, _$identity);

  /// Serializes this UserMeResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserMeResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserMeResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&(identical(other.isSyndicateCardRequired, _this.isSyndicateCardRequired) || other.isSyndicateCardRequired == _this.isSyndicateCardRequired)&&(identical(other.isUserBlocked, _this.isUserBlocked) || other.isUserBlocked == _this.isUserBlocked)&&(identical(other.doctorPatientCount, _this.doctorPatientCount) || other.doctorPatientCount == _this.doctorPatientCount)&&(identical(other.markedPatientCount, _this.markedPatientCount) || other.markedPatientCount == _this.markedPatientCount)&&(identical(other.allPatientCount, _this.allPatientCount) || other.allPatientCount == _this.allPatientCount)&&(identical(other.scoreValue, _this.scoreValue) || other.scoreValue == _this.scoreValue)&&(identical(other.postsCount, _this.postsCount) || other.postsCount == _this.postsCount)&&(identical(other.savedPostsCount, _this.savedPostsCount) || other.savedPostsCount == _this.savedPostsCount)&&const DeepCollectionEquality().equals(other.appUpdateMessage, _this.appUpdateMessage)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.userType, _this.userType) || other.userType == _this.userType)&&(identical(other.permissionsChanged, _this.permissionsChanged) || other.permissionsChanged == _this.permissionsChanged)&&(identical(other.syndicateCardRejectionReason, _this.syndicateCardRejectionReason) || other.syndicateCardRejectionReason == _this.syndicateCardRejectionReason)&&(identical(other.memberSince, _this.memberSince) || other.memberSince == _this.memberSince)&&const DeepCollectionEquality().equals(other.permissions, _this.permissions)&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&const DeepCollectionEquality().equals(other.profileFields, _this.profileFields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserMeResponse;
  return Object.hashAll([runtimeType,_this.value,_this.verified,_this.unreadCount,_this.isSyndicateCardRequired,_this.isUserBlocked,_this.doctorPatientCount,_this.markedPatientCount,_this.allPatientCount,_this.scoreValue,_this.postsCount,_this.savedPostsCount,const DeepCollectionEquality().hash(_this.appUpdateMessage),_this.role,_this.userType,_this.permissionsChanged,_this.syndicateCardRejectionReason,_this.memberSince,const DeepCollectionEquality().hash(_this.permissions),_this.profile,const DeepCollectionEquality().hash(_this.profileFields)]);
}

@override
String toString() {
  final _this = this as UserMeResponse;
  return 'UserMeResponse(value: ${_this.value}, verified: ${_this.verified}, unreadCount: ${_this.unreadCount}, isSyndicateCardRequired: ${_this.isSyndicateCardRequired}, isUserBlocked: ${_this.isUserBlocked}, doctorPatientCount: ${_this.doctorPatientCount}, markedPatientCount: ${_this.markedPatientCount}, allPatientCount: ${_this.allPatientCount}, scoreValue: ${_this.scoreValue}, postsCount: ${_this.postsCount}, savedPostsCount: ${_this.savedPostsCount}, appUpdateMessage: ${_this.appUpdateMessage}, role: ${_this.role}, userType: ${_this.userType}, permissionsChanged: ${_this.permissionsChanged}, syndicateCardRejectionReason: ${_this.syndicateCardRejectionReason}, memberSince: ${_this.memberSince}, permissions: ${_this.permissions}, profile: ${_this.profile}, profileFields: ${_this.profileFields})';
}


}

/// @nodoc
abstract mixin class $UserMeResponseCopyWith<$Res>  {
  factory $UserMeResponseCopyWith(UserMeResponse value, $Res Function(UserMeResponse) _then) = _$UserMeResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, bool? verified,@JsonKey(fromJson: _flexibleStringFromJson) String? unreadCount,@JsonKey(fromJson: _flexibleStringFromJson) String? isSyndicateCardRequired,@JsonKey(name: 'isUserBlocked') bool? isUserBlocked,@JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) String? doctorPatientCount,@JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) String? markedPatientCount,@JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) String? allPatientCount,@JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) String? scoreValue,@JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) String? postsCount,@JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) String? savedPostsCount,@JsonKey(name: 'app_update_message') dynamic appUpdateMessage, String? role,@JsonKey(name: 'user_type') String? userType,@JsonKey(name: 'permissions_changed') bool? permissionsChanged,@JsonKey(name: 'syndicate_card_rejection_reason') String? syndicateCardRejectionReason,@JsonKey(name: 'member_since') String? memberSince, List<String>? permissions, UserMeProfile? profile,@JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson) List<RegistrationFieldModel>? profileFields
});


$UserMeProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class _$UserMeResponseCopyWithImpl<$Res>
    implements $UserMeResponseCopyWith<$Res> {
  _$UserMeResponseCopyWithImpl(this._self, this._then);

  final UserMeResponse _self;
  final $Res Function(UserMeResponse) _then;

/// Create a copy of UserMeResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? verified = freezed,Object? unreadCount = freezed,Object? isSyndicateCardRequired = freezed,Object? isUserBlocked = freezed,Object? doctorPatientCount = freezed,Object? markedPatientCount = freezed,Object? allPatientCount = freezed,Object? scoreValue = freezed,Object? postsCount = freezed,Object? savedPostsCount = freezed,Object? appUpdateMessage = freezed,Object? role = freezed,Object? userType = freezed,Object? permissionsChanged = freezed,Object? syndicateCardRejectionReason = freezed,Object? memberSince = freezed,Object? permissions = freezed,Object? profile = freezed,Object? profileFields = freezed,}) {
  return _then(UserMeResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,verified: freezed == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,isUserBlocked: freezed == isUserBlocked ? _self.isUserBlocked : isUserBlocked // ignore: cast_nullable_to_non_nullable
as bool?,doctorPatientCount: freezed == doctorPatientCount ? _self.doctorPatientCount : doctorPatientCount // ignore: cast_nullable_to_non_nullable
as String?,markedPatientCount: freezed == markedPatientCount ? _self.markedPatientCount : markedPatientCount // ignore: cast_nullable_to_non_nullable
as String?,allPatientCount: freezed == allPatientCount ? _self.allPatientCount : allPatientCount // ignore: cast_nullable_to_non_nullable
as String?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,postsCount: freezed == postsCount ? _self.postsCount : postsCount // ignore: cast_nullable_to_non_nullable
as String?,savedPostsCount: freezed == savedPostsCount ? _self.savedPostsCount : savedPostsCount // ignore: cast_nullable_to_non_nullable
as String?,appUpdateMessage: freezed == appUpdateMessage ? _self.appUpdateMessage : appUpdateMessage // ignore: cast_nullable_to_non_nullable
as dynamic,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,userType: freezed == userType ? _self.userType : userType // ignore: cast_nullable_to_non_nullable
as String?,permissionsChanged: freezed == permissionsChanged ? _self.permissionsChanged : permissionsChanged // ignore: cast_nullable_to_non_nullable
as bool?,syndicateCardRejectionReason: freezed == syndicateCardRejectionReason ? _self.syndicateCardRejectionReason : syndicateCardRejectionReason // ignore: cast_nullable_to_non_nullable
as String?,memberSince: freezed == memberSince ? _self.memberSince : memberSince // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>?,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as UserMeProfile?,profileFields: freezed == profileFields ? _self.profileFields : profileFields // ignore: cast_nullable_to_non_nullable
as List<RegistrationFieldModel>?,
  ));
}
/// Create a copy of UserMeResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserMeProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $UserMeProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [UserMeResponse].
extension UserMeResponsePatterns on UserMeResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserMeResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserMeResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserMeResponse value)  $default,){
final _that = this;
switch (_that) {
case _UserMeResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserMeResponse value)?  $default,){
final _that = this;
switch (_that) {
case _UserMeResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  bool? verified, @JsonKey(fromJson: _flexibleStringFromJson)  String? unreadCount, @JsonKey(fromJson: _flexibleStringFromJson)  String? isSyndicateCardRequired, @JsonKey(name: 'isUserBlocked')  bool? isUserBlocked, @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson)  String? doctorPatientCount, @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson)  String? markedPatientCount, @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson)  String? allPatientCount, @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson)  String? scoreValue, @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson)  String? postsCount, @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson)  String? savedPostsCount, @JsonKey(name: 'app_update_message')  dynamic appUpdateMessage,  String? role, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'permissions_changed')  bool? permissionsChanged, @JsonKey(name: 'syndicate_card_rejection_reason')  String? syndicateCardRejectionReason, @JsonKey(name: 'member_since')  String? memberSince,  List<String>? permissions,  UserMeProfile? profile, @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)  List<RegistrationFieldModel>? profileFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserMeResponse() when $default != null:
return $default(_that.value,_that.verified,_that.unreadCount,_that.isSyndicateCardRequired,_that.isUserBlocked,_that.doctorPatientCount,_that.markedPatientCount,_that.allPatientCount,_that.scoreValue,_that.postsCount,_that.savedPostsCount,_that.appUpdateMessage,_that.role,_that.userType,_that.permissionsChanged,_that.syndicateCardRejectionReason,_that.memberSince,_that.permissions,_that.profile,_that.profileFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  bool? verified, @JsonKey(fromJson: _flexibleStringFromJson)  String? unreadCount, @JsonKey(fromJson: _flexibleStringFromJson)  String? isSyndicateCardRequired, @JsonKey(name: 'isUserBlocked')  bool? isUserBlocked, @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson)  String? doctorPatientCount, @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson)  String? markedPatientCount, @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson)  String? allPatientCount, @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson)  String? scoreValue, @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson)  String? postsCount, @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson)  String? savedPostsCount, @JsonKey(name: 'app_update_message')  dynamic appUpdateMessage,  String? role, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'permissions_changed')  bool? permissionsChanged, @JsonKey(name: 'syndicate_card_rejection_reason')  String? syndicateCardRejectionReason, @JsonKey(name: 'member_since')  String? memberSince,  List<String>? permissions,  UserMeProfile? profile, @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)  List<RegistrationFieldModel>? profileFields)  $default,) {final _that = this;
switch (_that) {
case _UserMeResponse():
return $default(_that.value,_that.verified,_that.unreadCount,_that.isSyndicateCardRequired,_that.isUserBlocked,_that.doctorPatientCount,_that.markedPatientCount,_that.allPatientCount,_that.scoreValue,_that.postsCount,_that.savedPostsCount,_that.appUpdateMessage,_that.role,_that.userType,_that.permissionsChanged,_that.syndicateCardRejectionReason,_that.memberSince,_that.permissions,_that.profile,_that.profileFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  bool? verified, @JsonKey(fromJson: _flexibleStringFromJson)  String? unreadCount, @JsonKey(fromJson: _flexibleStringFromJson)  String? isSyndicateCardRequired, @JsonKey(name: 'isUserBlocked')  bool? isUserBlocked, @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson)  String? doctorPatientCount, @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson)  String? markedPatientCount, @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson)  String? allPatientCount, @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson)  String? scoreValue, @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson)  String? postsCount, @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson)  String? savedPostsCount, @JsonKey(name: 'app_update_message')  dynamic appUpdateMessage,  String? role, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'permissions_changed')  bool? permissionsChanged, @JsonKey(name: 'syndicate_card_rejection_reason')  String? syndicateCardRejectionReason, @JsonKey(name: 'member_since')  String? memberSince,  List<String>? permissions,  UserMeProfile? profile, @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)  List<RegistrationFieldModel>? profileFields)?  $default,) {final _that = this;
switch (_that) {
case _UserMeResponse() when $default != null:
return $default(_that.value,_that.verified,_that.unreadCount,_that.isSyndicateCardRequired,_that.isUserBlocked,_that.doctorPatientCount,_that.markedPatientCount,_that.allPatientCount,_that.scoreValue,_that.postsCount,_that.savedPostsCount,_that.appUpdateMessage,_that.role,_that.userType,_that.permissionsChanged,_that.syndicateCardRejectionReason,_that.memberSince,_that.permissions,_that.profile,_that.profileFields);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserMeResponse implements UserMeResponse {
  const _UserMeResponse({this.value, this.verified, @JsonKey(fromJson: _flexibleStringFromJson) this.unreadCount, @JsonKey(fromJson: _flexibleStringFromJson) this.isSyndicateCardRequired, @JsonKey(name: 'isUserBlocked') this.isUserBlocked, @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) this.doctorPatientCount, @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) this.markedPatientCount, @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) this.allPatientCount, @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) this.scoreValue, @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) this.postsCount, @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) this.savedPostsCount, @JsonKey(name: 'app_update_message') this.appUpdateMessage, this.role, @JsonKey(name: 'user_type') this.userType, @JsonKey(name: 'permissions_changed') this.permissionsChanged, @JsonKey(name: 'syndicate_card_rejection_reason') this.syndicateCardRejectionReason, @JsonKey(name: 'member_since') this.memberSince,  List<String>? permissions, this.profile, @JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson)  List<RegistrationFieldModel>? profileFields}): _permissions = permissions,_profileFields = profileFields;
  factory _UserMeResponse.fromJson(Map<String, dynamic> json) => _$UserMeResponseFromJson(json);

@override final  bool? value;
@override final  bool? verified;
@override@JsonKey(fromJson: _flexibleStringFromJson) final  String? unreadCount;
@override@JsonKey(fromJson: _flexibleStringFromJson) final  String? isSyndicateCardRequired;
@override@JsonKey(name: 'isUserBlocked') final  bool? isUserBlocked;
@override@JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) final  String? doctorPatientCount;
@override@JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) final  String? markedPatientCount;
@override@JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) final  String? allPatientCount;
@override@JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) final  String? scoreValue;
@override@JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) final  String? postsCount;
@override@JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) final  String? savedPostsCount;
@override@JsonKey(name: 'app_update_message') final  dynamic appUpdateMessage;
@override final  String? role;
@override@JsonKey(name: 'user_type') final  String? userType;
@override@JsonKey(name: 'permissions_changed') final  bool? permissionsChanged;
/// v4: why the last syndicate card was not accepted, and the day the
/// account was made.
@override@JsonKey(name: 'syndicate_card_rejection_reason') final  String? syndicateCardRejectionReason;
@override@JsonKey(name: 'member_since') final  String? memberSince;
 final  List<String>? _permissions;
@override List<String>? get permissions {
  final value = _permissions;
  if (value == null) return null;
  if (_permissions is EqualUnmodifiableListView) return _permissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  UserMeProfile? profile;
 final  List<RegistrationFieldModel>? _profileFields;
@override@JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson) List<RegistrationFieldModel>? get profileFields {
  final value = _profileFields;
  if (value == null) return null;
  if (_profileFields is EqualUnmodifiableListView) return _profileFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of UserMeResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserMeResponseCopyWith<_UserMeResponse> get copyWith => __$UserMeResponseCopyWithImpl<_UserMeResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserMeResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserMeResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.isSyndicateCardRequired, isSyndicateCardRequired) || other.isSyndicateCardRequired == isSyndicateCardRequired)&&(identical(other.isUserBlocked, isUserBlocked) || other.isUserBlocked == isUserBlocked)&&(identical(other.doctorPatientCount, doctorPatientCount) || other.doctorPatientCount == doctorPatientCount)&&(identical(other.markedPatientCount, markedPatientCount) || other.markedPatientCount == markedPatientCount)&&(identical(other.allPatientCount, allPatientCount) || other.allPatientCount == allPatientCount)&&(identical(other.scoreValue, scoreValue) || other.scoreValue == scoreValue)&&(identical(other.postsCount, postsCount) || other.postsCount == postsCount)&&(identical(other.savedPostsCount, savedPostsCount) || other.savedPostsCount == savedPostsCount)&&const DeepCollectionEquality().equals(other.appUpdateMessage, appUpdateMessage)&&(identical(other.role, role) || other.role == role)&&(identical(other.userType, userType) || other.userType == userType)&&(identical(other.permissionsChanged, permissionsChanged) || other.permissionsChanged == permissionsChanged)&&(identical(other.syndicateCardRejectionReason, syndicateCardRejectionReason) || other.syndicateCardRejectionReason == syndicateCardRejectionReason)&&(identical(other.memberSince, memberSince) || other.memberSince == memberSince)&&const DeepCollectionEquality().equals(other.permissions, _permissions)&&(identical(other.profile, profile) || other.profile == profile)&&const DeepCollectionEquality().equals(other.profileFields, _profileFields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,value,verified,unreadCount,isSyndicateCardRequired,isUserBlocked,doctorPatientCount,markedPatientCount,allPatientCount,scoreValue,postsCount,savedPostsCount,const DeepCollectionEquality().hash(appUpdateMessage),role,userType,permissionsChanged,syndicateCardRejectionReason,memberSince,const DeepCollectionEquality().hash(_permissions),profile,const DeepCollectionEquality().hash(_profileFields)]);
}

@override
String toString() {
    return 'UserMeResponse(value: $value, verified: $verified, unreadCount: $unreadCount, isSyndicateCardRequired: $isSyndicateCardRequired, isUserBlocked: $isUserBlocked, doctorPatientCount: $doctorPatientCount, markedPatientCount: $markedPatientCount, allPatientCount: $allPatientCount, scoreValue: $scoreValue, postsCount: $postsCount, savedPostsCount: $savedPostsCount, appUpdateMessage: $appUpdateMessage, role: $role, userType: $userType, permissionsChanged: $permissionsChanged, syndicateCardRejectionReason: $syndicateCardRejectionReason, memberSince: $memberSince, permissions: $permissions, profile: $profile, profileFields: $profileFields)';
}


}

/// @nodoc
abstract mixin class _$UserMeResponseCopyWith<$Res> implements $UserMeResponseCopyWith<$Res> {
  factory _$UserMeResponseCopyWith(_UserMeResponse value, $Res Function(_UserMeResponse) _then) = __$UserMeResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, bool? verified,@JsonKey(fromJson: _flexibleStringFromJson) String? unreadCount,@JsonKey(fromJson: _flexibleStringFromJson) String? isSyndicateCardRequired,@JsonKey(name: 'isUserBlocked') bool? isUserBlocked,@JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) String? doctorPatientCount,@JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) String? markedPatientCount,@JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) String? allPatientCount,@JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) String? scoreValue,@JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) String? postsCount,@JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) String? savedPostsCount,@JsonKey(name: 'app_update_message') dynamic appUpdateMessage, String? role,@JsonKey(name: 'user_type') String? userType,@JsonKey(name: 'permissions_changed') bool? permissionsChanged,@JsonKey(name: 'syndicate_card_rejection_reason') String? syndicateCardRejectionReason,@JsonKey(name: 'member_since') String? memberSince, List<String>? permissions, UserMeProfile? profile,@JsonKey(name: 'profile_fields', fromJson: profileFieldsFromJson) List<RegistrationFieldModel>? profileFields
});


@override $UserMeProfileCopyWith<$Res>? get profile;

}
/// @nodoc
class __$UserMeResponseCopyWithImpl<$Res>
    implements _$UserMeResponseCopyWith<$Res> {
  __$UserMeResponseCopyWithImpl(this._self, this._then);

  final _UserMeResponse _self;
  final $Res Function(_UserMeResponse) _then;

/// Create a copy of UserMeResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? verified = freezed,Object? unreadCount = freezed,Object? isSyndicateCardRequired = freezed,Object? isUserBlocked = freezed,Object? doctorPatientCount = freezed,Object? markedPatientCount = freezed,Object? allPatientCount = freezed,Object? scoreValue = freezed,Object? postsCount = freezed,Object? savedPostsCount = freezed,Object? appUpdateMessage = freezed,Object? role = freezed,Object? userType = freezed,Object? permissionsChanged = freezed,Object? syndicateCardRejectionReason = freezed,Object? memberSince = freezed,Object? permissions = freezed,Object? profile = freezed,Object? profileFields = freezed,}) {
  return _then(_UserMeResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,verified: freezed == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,isUserBlocked: freezed == isUserBlocked ? _self.isUserBlocked : isUserBlocked // ignore: cast_nullable_to_non_nullable
as bool?,doctorPatientCount: freezed == doctorPatientCount ? _self.doctorPatientCount : doctorPatientCount // ignore: cast_nullable_to_non_nullable
as String?,markedPatientCount: freezed == markedPatientCount ? _self.markedPatientCount : markedPatientCount // ignore: cast_nullable_to_non_nullable
as String?,allPatientCount: freezed == allPatientCount ? _self.allPatientCount : allPatientCount // ignore: cast_nullable_to_non_nullable
as String?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,postsCount: freezed == postsCount ? _self.postsCount : postsCount // ignore: cast_nullable_to_non_nullable
as String?,savedPostsCount: freezed == savedPostsCount ? _self.savedPostsCount : savedPostsCount // ignore: cast_nullable_to_non_nullable
as String?,appUpdateMessage: freezed == appUpdateMessage ? _self.appUpdateMessage : appUpdateMessage // ignore: cast_nullable_to_non_nullable
as dynamic,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,userType: freezed == userType ? _self.userType : userType // ignore: cast_nullable_to_non_nullable
as String?,permissionsChanged: freezed == permissionsChanged ? _self.permissionsChanged : permissionsChanged // ignore: cast_nullable_to_non_nullable
as bool?,syndicateCardRejectionReason: freezed == syndicateCardRejectionReason ? _self.syndicateCardRejectionReason : syndicateCardRejectionReason // ignore: cast_nullable_to_non_nullable
as String?,memberSince: freezed == memberSince ? _self.memberSince : memberSince // ignore: cast_nullable_to_non_nullable
as String?,permissions: freezed == permissions ? _self._permissions : permissions // ignore: cast_nullable_to_non_nullable
as List<String>?,profile: freezed == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as UserMeProfile?,profileFields: freezed == profileFields ? _self._profileFields : profileFields // ignore: cast_nullable_to_non_nullable
as List<RegistrationFieldModel>?,
  ));
}

/// Create a copy of UserMeResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserMeProfileCopyWith<$Res>? get profile {
    if (_self.profile == null) {
    return null;
  }

  return $UserMeProfileCopyWith<$Res>(_self.profile!, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// @nodoc
mixin _$UserMeProfile {

 int? get id; String? get name; String? get lname; String? get email; String? get image; String? get avatar; String? get age; String? get gender;@JsonKey(name: 'birth_date') String? get birthDate; String? get phone; String? get specialty; String? get workingplace; String? get job; String? get highestdegree;@JsonKey(name: 'registration_number') String? get registrationNumber;@JsonKey(name: 'syndicate_card') String? get syndicateCard; String? get locale; String? get version;@JsonKey(name: 'profile_completed') bool? get profileCompleted;@JsonKey(name: 'email_verified_at') String? get emailVerifiedAt;@JsonKey(name: 'phone_verified_at') String? get phoneVerifiedAt;@JsonKey(name: 'social_verified_at') String? get socialVerifiedAt;@JsonKey(name: 'created_at') String? get createdAt;@JsonKey(name: 'updated_at') String? get updatedAt;
/// Create a copy of UserMeProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserMeProfileCopyWith<UserMeProfile> get copyWith => _$UserMeProfileCopyWithImpl<UserMeProfile>(this as UserMeProfile, _$identity);

  /// Serializes this UserMeProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UserMeProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserMeProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.lname, _this.lname) || other.lname == _this.lname)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.specialty, _this.specialty) || other.specialty == _this.specialty)&&(identical(other.workingplace, _this.workingplace) || other.workingplace == _this.workingplace)&&(identical(other.job, _this.job) || other.job == _this.job)&&(identical(other.highestdegree, _this.highestdegree) || other.highestdegree == _this.highestdegree)&&(identical(other.registrationNumber, _this.registrationNumber) || other.registrationNumber == _this.registrationNumber)&&(identical(other.syndicateCard, _this.syndicateCard) || other.syndicateCard == _this.syndicateCard)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.profileCompleted, _this.profileCompleted) || other.profileCompleted == _this.profileCompleted)&&(identical(other.emailVerifiedAt, _this.emailVerifiedAt) || other.emailVerifiedAt == _this.emailVerifiedAt)&&(identical(other.phoneVerifiedAt, _this.phoneVerifiedAt) || other.phoneVerifiedAt == _this.phoneVerifiedAt)&&(identical(other.socialVerifiedAt, _this.socialVerifiedAt) || other.socialVerifiedAt == _this.socialVerifiedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UserMeProfile;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.lname,_this.email,_this.image,_this.avatar,_this.age,_this.gender,_this.birthDate,_this.phone,_this.specialty,_this.workingplace,_this.job,_this.highestdegree,_this.registrationNumber,_this.syndicateCard,_this.locale,_this.version,_this.profileCompleted,_this.emailVerifiedAt,_this.phoneVerifiedAt,_this.socialVerifiedAt,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as UserMeProfile;
  return 'UserMeProfile(id: ${_this.id}, name: ${_this.name}, lname: ${_this.lname}, email: ${_this.email}, image: ${_this.image}, avatar: ${_this.avatar}, age: ${_this.age}, gender: ${_this.gender}, birthDate: ${_this.birthDate}, phone: ${_this.phone}, specialty: ${_this.specialty}, workingplace: ${_this.workingplace}, job: ${_this.job}, highestdegree: ${_this.highestdegree}, registrationNumber: ${_this.registrationNumber}, syndicateCard: ${_this.syndicateCard}, locale: ${_this.locale}, version: ${_this.version}, profileCompleted: ${_this.profileCompleted}, emailVerifiedAt: ${_this.emailVerifiedAt}, phoneVerifiedAt: ${_this.phoneVerifiedAt}, socialVerifiedAt: ${_this.socialVerifiedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $UserMeProfileCopyWith<$Res>  {
  factory $UserMeProfileCopyWith(UserMeProfile value, $Res Function(UserMeProfile) _then) = _$UserMeProfileCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, String? lname, String? email, String? image, String? avatar, String? age, String? gender,@JsonKey(name: 'birth_date') String? birthDate, String? phone, String? specialty, String? workingplace, String? job, String? highestdegree,@JsonKey(name: 'registration_number') String? registrationNumber,@JsonKey(name: 'syndicate_card') String? syndicateCard, String? locale, String? version,@JsonKey(name: 'profile_completed') bool? profileCompleted,@JsonKey(name: 'email_verified_at') String? emailVerifiedAt,@JsonKey(name: 'phone_verified_at') String? phoneVerifiedAt,@JsonKey(name: 'social_verified_at') String? socialVerifiedAt,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class _$UserMeProfileCopyWithImpl<$Res>
    implements $UserMeProfileCopyWith<$Res> {
  _$UserMeProfileCopyWithImpl(this._self, this._then);

  final UserMeProfile _self;
  final $Res Function(UserMeProfile) _then;

/// Create a copy of UserMeProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? lname = freezed,Object? email = freezed,Object? image = freezed,Object? avatar = freezed,Object? age = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? phone = freezed,Object? specialty = freezed,Object? workingplace = freezed,Object? job = freezed,Object? highestdegree = freezed,Object? registrationNumber = freezed,Object? syndicateCard = freezed,Object? locale = freezed,Object? version = freezed,Object? profileCompleted = freezed,Object? emailVerifiedAt = freezed,Object? phoneVerifiedAt = freezed,Object? socialVerifiedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(UserMeProfile(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,lname: freezed == lname ? _self.lname : lname // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,highestdegree: freezed == highestdegree ? _self.highestdegree : highestdegree // ignore: cast_nullable_to_non_nullable
as String?,registrationNumber: freezed == registrationNumber ? _self.registrationNumber : registrationNumber // ignore: cast_nullable_to_non_nullable
as String?,syndicateCard: freezed == syndicateCard ? _self.syndicateCard : syndicateCard // ignore: cast_nullable_to_non_nullable
as String?,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,profileCompleted: freezed == profileCompleted ? _self.profileCompleted : profileCompleted // ignore: cast_nullable_to_non_nullable
as bool?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,phoneVerifiedAt: freezed == phoneVerifiedAt ? _self.phoneVerifiedAt : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,socialVerifiedAt: freezed == socialVerifiedAt ? _self.socialVerifiedAt : socialVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UserMeProfile].
extension UserMeProfilePatterns on UserMeProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserMeProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserMeProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserMeProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserMeProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserMeProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserMeProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  String? lname,  String? email,  String? image,  String? avatar,  String? age,  String? gender, @JsonKey(name: 'birth_date')  String? birthDate,  String? phone,  String? specialty,  String? workingplace,  String? job,  String? highestdegree, @JsonKey(name: 'registration_number')  String? registrationNumber, @JsonKey(name: 'syndicate_card')  String? syndicateCard,  String? locale,  String? version, @JsonKey(name: 'profile_completed')  bool? profileCompleted, @JsonKey(name: 'email_verified_at')  String? emailVerifiedAt, @JsonKey(name: 'phone_verified_at')  String? phoneVerifiedAt, @JsonKey(name: 'social_verified_at')  String? socialVerifiedAt, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserMeProfile() when $default != null:
return $default(_that.id,_that.name,_that.lname,_that.email,_that.image,_that.avatar,_that.age,_that.gender,_that.birthDate,_that.phone,_that.specialty,_that.workingplace,_that.job,_that.highestdegree,_that.registrationNumber,_that.syndicateCard,_that.locale,_that.version,_that.profileCompleted,_that.emailVerifiedAt,_that.phoneVerifiedAt,_that.socialVerifiedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  String? lname,  String? email,  String? image,  String? avatar,  String? age,  String? gender, @JsonKey(name: 'birth_date')  String? birthDate,  String? phone,  String? specialty,  String? workingplace,  String? job,  String? highestdegree, @JsonKey(name: 'registration_number')  String? registrationNumber, @JsonKey(name: 'syndicate_card')  String? syndicateCard,  String? locale,  String? version, @JsonKey(name: 'profile_completed')  bool? profileCompleted, @JsonKey(name: 'email_verified_at')  String? emailVerifiedAt, @JsonKey(name: 'phone_verified_at')  String? phoneVerifiedAt, @JsonKey(name: 'social_verified_at')  String? socialVerifiedAt, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _UserMeProfile():
return $default(_that.id,_that.name,_that.lname,_that.email,_that.image,_that.avatar,_that.age,_that.gender,_that.birthDate,_that.phone,_that.specialty,_that.workingplace,_that.job,_that.highestdegree,_that.registrationNumber,_that.syndicateCard,_that.locale,_that.version,_that.profileCompleted,_that.emailVerifiedAt,_that.phoneVerifiedAt,_that.socialVerifiedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  String? lname,  String? email,  String? image,  String? avatar,  String? age,  String? gender, @JsonKey(name: 'birth_date')  String? birthDate,  String? phone,  String? specialty,  String? workingplace,  String? job,  String? highestdegree, @JsonKey(name: 'registration_number')  String? registrationNumber, @JsonKey(name: 'syndicate_card')  String? syndicateCard,  String? locale,  String? version, @JsonKey(name: 'profile_completed')  bool? profileCompleted, @JsonKey(name: 'email_verified_at')  String? emailVerifiedAt, @JsonKey(name: 'phone_verified_at')  String? phoneVerifiedAt, @JsonKey(name: 'social_verified_at')  String? socialVerifiedAt, @JsonKey(name: 'created_at')  String? createdAt, @JsonKey(name: 'updated_at')  String? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _UserMeProfile() when $default != null:
return $default(_that.id,_that.name,_that.lname,_that.email,_that.image,_that.avatar,_that.age,_that.gender,_that.birthDate,_that.phone,_that.specialty,_that.workingplace,_that.job,_that.highestdegree,_that.registrationNumber,_that.syndicateCard,_that.locale,_that.version,_that.profileCompleted,_that.emailVerifiedAt,_that.phoneVerifiedAt,_that.socialVerifiedAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserMeProfile implements UserMeProfile {
  const _UserMeProfile({this.id, this.name, this.lname, this.email, this.image, this.avatar, this.age, this.gender, @JsonKey(name: 'birth_date') this.birthDate, this.phone, this.specialty, this.workingplace, this.job, this.highestdegree, @JsonKey(name: 'registration_number') this.registrationNumber, @JsonKey(name: 'syndicate_card') this.syndicateCard, this.locale, this.version, @JsonKey(name: 'profile_completed') this.profileCompleted, @JsonKey(name: 'email_verified_at') this.emailVerifiedAt, @JsonKey(name: 'phone_verified_at') this.phoneVerifiedAt, @JsonKey(name: 'social_verified_at') this.socialVerifiedAt, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt});
  factory _UserMeProfile.fromJson(Map<String, dynamic> json) => _$UserMeProfileFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  String? lname;
@override final  String? email;
@override final  String? image;
@override final  String? avatar;
@override final  String? age;
@override final  String? gender;
@override@JsonKey(name: 'birth_date') final  String? birthDate;
@override final  String? phone;
@override final  String? specialty;
@override final  String? workingplace;
@override final  String? job;
@override final  String? highestdegree;
@override@JsonKey(name: 'registration_number') final  String? registrationNumber;
@override@JsonKey(name: 'syndicate_card') final  String? syndicateCard;
@override final  String? locale;
@override final  String? version;
@override@JsonKey(name: 'profile_completed') final  bool? profileCompleted;
@override@JsonKey(name: 'email_verified_at') final  String? emailVerifiedAt;
@override@JsonKey(name: 'phone_verified_at') final  String? phoneVerifiedAt;
@override@JsonKey(name: 'social_verified_at') final  String? socialVerifiedAt;
@override@JsonKey(name: 'created_at') final  String? createdAt;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;

/// Create a copy of UserMeProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserMeProfileCopyWith<_UserMeProfile> get copyWith => __$UserMeProfileCopyWithImpl<_UserMeProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserMeProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserMeProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.lname, lname) || other.lname == lname)&&(identical(other.email, email) || other.email == email)&&(identical(other.image, image) || other.image == image)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.age, age) || other.age == age)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.specialty, specialty) || other.specialty == specialty)&&(identical(other.workingplace, workingplace) || other.workingplace == workingplace)&&(identical(other.job, job) || other.job == job)&&(identical(other.highestdegree, highestdegree) || other.highestdegree == highestdegree)&&(identical(other.registrationNumber, registrationNumber) || other.registrationNumber == registrationNumber)&&(identical(other.syndicateCard, syndicateCard) || other.syndicateCard == syndicateCard)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.version, version) || other.version == version)&&(identical(other.profileCompleted, profileCompleted) || other.profileCompleted == profileCompleted)&&(identical(other.emailVerifiedAt, emailVerifiedAt) || other.emailVerifiedAt == emailVerifiedAt)&&(identical(other.phoneVerifiedAt, phoneVerifiedAt) || other.phoneVerifiedAt == phoneVerifiedAt)&&(identical(other.socialVerifiedAt, socialVerifiedAt) || other.socialVerifiedAt == socialVerifiedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,lname,email,image,avatar,age,gender,birthDate,phone,specialty,workingplace,job,highestdegree,registrationNumber,syndicateCard,locale,version,profileCompleted,emailVerifiedAt,phoneVerifiedAt,socialVerifiedAt,createdAt,updatedAt]);
}

@override
String toString() {
    return 'UserMeProfile(id: $id, name: $name, lname: $lname, email: $email, image: $image, avatar: $avatar, age: $age, gender: $gender, birthDate: $birthDate, phone: $phone, specialty: $specialty, workingplace: $workingplace, job: $job, highestdegree: $highestdegree, registrationNumber: $registrationNumber, syndicateCard: $syndicateCard, locale: $locale, version: $version, profileCompleted: $profileCompleted, emailVerifiedAt: $emailVerifiedAt, phoneVerifiedAt: $phoneVerifiedAt, socialVerifiedAt: $socialVerifiedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$UserMeProfileCopyWith<$Res> implements $UserMeProfileCopyWith<$Res> {
  factory _$UserMeProfileCopyWith(_UserMeProfile value, $Res Function(_UserMeProfile) _then) = __$UserMeProfileCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, String? lname, String? email, String? image, String? avatar, String? age, String? gender,@JsonKey(name: 'birth_date') String? birthDate, String? phone, String? specialty, String? workingplace, String? job, String? highestdegree,@JsonKey(name: 'registration_number') String? registrationNumber,@JsonKey(name: 'syndicate_card') String? syndicateCard, String? locale, String? version,@JsonKey(name: 'profile_completed') bool? profileCompleted,@JsonKey(name: 'email_verified_at') String? emailVerifiedAt,@JsonKey(name: 'phone_verified_at') String? phoneVerifiedAt,@JsonKey(name: 'social_verified_at') String? socialVerifiedAt,@JsonKey(name: 'created_at') String? createdAt,@JsonKey(name: 'updated_at') String? updatedAt
});




}
/// @nodoc
class __$UserMeProfileCopyWithImpl<$Res>
    implements _$UserMeProfileCopyWith<$Res> {
  __$UserMeProfileCopyWithImpl(this._self, this._then);

  final _UserMeProfile _self;
  final $Res Function(_UserMeProfile) _then;

/// Create a copy of UserMeProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? lname = freezed,Object? email = freezed,Object? image = freezed,Object? avatar = freezed,Object? age = freezed,Object? gender = freezed,Object? birthDate = freezed,Object? phone = freezed,Object? specialty = freezed,Object? workingplace = freezed,Object? job = freezed,Object? highestdegree = freezed,Object? registrationNumber = freezed,Object? syndicateCard = freezed,Object? locale = freezed,Object? version = freezed,Object? profileCompleted = freezed,Object? emailVerifiedAt = freezed,Object? phoneVerifiedAt = freezed,Object? socialVerifiedAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_UserMeProfile(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,lname: freezed == lname ? _self.lname : lname // ignore: cast_nullable_to_non_nullable
as String?,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,specialty: freezed == specialty ? _self.specialty : specialty // ignore: cast_nullable_to_non_nullable
as String?,workingplace: freezed == workingplace ? _self.workingplace : workingplace // ignore: cast_nullable_to_non_nullable
as String?,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,highestdegree: freezed == highestdegree ? _self.highestdegree : highestdegree // ignore: cast_nullable_to_non_nullable
as String?,registrationNumber: freezed == registrationNumber ? _self.registrationNumber : registrationNumber // ignore: cast_nullable_to_non_nullable
as String?,syndicateCard: freezed == syndicateCard ? _self.syndicateCard : syndicateCard // ignore: cast_nullable_to_non_nullable
as String?,locale: freezed == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String?,version: freezed == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String?,profileCompleted: freezed == profileCompleted ? _self.profileCompleted : profileCompleted // ignore: cast_nullable_to_non_nullable
as bool?,emailVerifiedAt: freezed == emailVerifiedAt ? _self.emailVerifiedAt : emailVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,phoneVerifiedAt: freezed == phoneVerifiedAt ? _self.phoneVerifiedAt : phoneVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,socialVerifiedAt: freezed == socialVerifiedAt ? _self.socialVerifiedAt : socialVerifiedAt // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
