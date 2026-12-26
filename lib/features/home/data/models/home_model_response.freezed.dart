// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_model_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeModelResponse {

 bool? get value; bool? get verified;@JsonKey(fromJson: _flexibleStringFromJson) String? get unreadCount;@JsonKey(fromJson: _flexibleStringFromJson) String? get isSyndicateCardRequired;@JsonKey(name: 'app_update_message') dynamic get appUpdateMessage;@JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) String? get doctorPatientCount;@JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) String? get allPatientCount;@JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) String? get scoreValue;@JsonKey(name: 'role') String? get role;@JsonKey(name: 'user_type') String? get userType;@JsonKey(name: 'permissions_changed') bool? get permissionsChanged;@JsonKey(name: 'isUserBlocked') bool? get isUserBlocked;@JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) String? get postsCount;@JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) String? get savedPosts;@JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) String? get markedPatientsCount;@JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson) String? get pendingOutcomeCount;@JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson) String? get draftCount;@JsonKey(name: 'research_insights') ResearchInsightsModel? get researchInsights;/// v4: the team limited the account to reading its patients.
@JsonKey(fromJson: _flexibleBoolFromJson) bool? get limited;/// v4: enters cases for a supervising doctor.
@JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson) bool? get dataAssistant;/// v4: why the team did not accept the last syndicate card.
@JsonKey(name: 'syndicate_card_rejection_reason') String? get syndicateCardRejectionReason;/// v4: the day the account was made (yyyy-mm-dd).
@JsonKey(name: 'member_since') String? get memberSince;/// v4: my cases with a critical alert, one row for each case.
@JsonKey(name: 'critical_cases') List<CriticalCaseModel>? get criticalCases;/// v4: every case behind the short lists of [data].
@JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) int? get followUpDueCount;@JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson) int? get pendingConsultationCount; HomeDataModelResponse? get data;
/// Create a copy of HomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeModelResponseCopyWith<HomeModelResponse> get copyWith => _$HomeModelResponseCopyWithImpl<HomeModelResponse>(this as HomeModelResponse, _$identity);

  /// Serializes this HomeModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HomeModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeModelResponse&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.unreadCount, _this.unreadCount) || other.unreadCount == _this.unreadCount)&&(identical(other.isSyndicateCardRequired, _this.isSyndicateCardRequired) || other.isSyndicateCardRequired == _this.isSyndicateCardRequired)&&const DeepCollectionEquality().equals(other.appUpdateMessage, _this.appUpdateMessage)&&(identical(other.doctorPatientCount, _this.doctorPatientCount) || other.doctorPatientCount == _this.doctorPatientCount)&&(identical(other.allPatientCount, _this.allPatientCount) || other.allPatientCount == _this.allPatientCount)&&(identical(other.scoreValue, _this.scoreValue) || other.scoreValue == _this.scoreValue)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.userType, _this.userType) || other.userType == _this.userType)&&(identical(other.permissionsChanged, _this.permissionsChanged) || other.permissionsChanged == _this.permissionsChanged)&&(identical(other.isUserBlocked, _this.isUserBlocked) || other.isUserBlocked == _this.isUserBlocked)&&(identical(other.postsCount, _this.postsCount) || other.postsCount == _this.postsCount)&&(identical(other.savedPosts, _this.savedPosts) || other.savedPosts == _this.savedPosts)&&(identical(other.markedPatientsCount, _this.markedPatientsCount) || other.markedPatientsCount == _this.markedPatientsCount)&&(identical(other.pendingOutcomeCount, _this.pendingOutcomeCount) || other.pendingOutcomeCount == _this.pendingOutcomeCount)&&(identical(other.draftCount, _this.draftCount) || other.draftCount == _this.draftCount)&&(identical(other.researchInsights, _this.researchInsights) || other.researchInsights == _this.researchInsights)&&(identical(other.limited, _this.limited) || other.limited == _this.limited)&&(identical(other.dataAssistant, _this.dataAssistant) || other.dataAssistant == _this.dataAssistant)&&(identical(other.syndicateCardRejectionReason, _this.syndicateCardRejectionReason) || other.syndicateCardRejectionReason == _this.syndicateCardRejectionReason)&&(identical(other.memberSince, _this.memberSince) || other.memberSince == _this.memberSince)&&const DeepCollectionEquality().equals(other.criticalCases, _this.criticalCases)&&(identical(other.followUpDueCount, _this.followUpDueCount) || other.followUpDueCount == _this.followUpDueCount)&&(identical(other.pendingConsultationCount, _this.pendingConsultationCount) || other.pendingConsultationCount == _this.pendingConsultationCount)&&(identical(other.data, _this.data) || other.data == _this.data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HomeModelResponse;
  return Object.hashAll([runtimeType,_this.value,_this.verified,_this.unreadCount,_this.isSyndicateCardRequired,const DeepCollectionEquality().hash(_this.appUpdateMessage),_this.doctorPatientCount,_this.allPatientCount,_this.scoreValue,_this.role,_this.userType,_this.permissionsChanged,_this.isUserBlocked,_this.postsCount,_this.savedPosts,_this.markedPatientsCount,_this.pendingOutcomeCount,_this.draftCount,_this.researchInsights,_this.limited,_this.dataAssistant,_this.syndicateCardRejectionReason,_this.memberSince,const DeepCollectionEquality().hash(_this.criticalCases),_this.followUpDueCount,_this.pendingConsultationCount,_this.data]);
}

@override
String toString() {
  final _this = this as HomeModelResponse;
  return 'HomeModelResponse(value: ${_this.value}, verified: ${_this.verified}, unreadCount: ${_this.unreadCount}, isSyndicateCardRequired: ${_this.isSyndicateCardRequired}, appUpdateMessage: ${_this.appUpdateMessage}, doctorPatientCount: ${_this.doctorPatientCount}, allPatientCount: ${_this.allPatientCount}, scoreValue: ${_this.scoreValue}, role: ${_this.role}, userType: ${_this.userType}, permissionsChanged: ${_this.permissionsChanged}, isUserBlocked: ${_this.isUserBlocked}, postsCount: ${_this.postsCount}, savedPosts: ${_this.savedPosts}, markedPatientsCount: ${_this.markedPatientsCount}, pendingOutcomeCount: ${_this.pendingOutcomeCount}, draftCount: ${_this.draftCount}, researchInsights: ${_this.researchInsights}, limited: ${_this.limited}, dataAssistant: ${_this.dataAssistant}, syndicateCardRejectionReason: ${_this.syndicateCardRejectionReason}, memberSince: ${_this.memberSince}, criticalCases: ${_this.criticalCases}, followUpDueCount: ${_this.followUpDueCount}, pendingConsultationCount: ${_this.pendingConsultationCount}, data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $HomeModelResponseCopyWith<$Res>  {
  factory $HomeModelResponseCopyWith(HomeModelResponse value, $Res Function(HomeModelResponse) _then) = _$HomeModelResponseCopyWithImpl;
@useResult
$Res call({
 bool? value, bool? verified,@JsonKey(fromJson: _flexibleStringFromJson) String? unreadCount,@JsonKey(fromJson: _flexibleStringFromJson) String? isSyndicateCardRequired,@JsonKey(name: 'app_update_message') dynamic appUpdateMessage,@JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) String? doctorPatientCount,@JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) String? allPatientCount,@JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) String? scoreValue,@JsonKey(name: 'role') String? role,@JsonKey(name: 'user_type') String? userType,@JsonKey(name: 'permissions_changed') bool? permissionsChanged,@JsonKey(name: 'isUserBlocked') bool? isUserBlocked,@JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) String? postsCount,@JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) String? savedPosts,@JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) String? markedPatientsCount,@JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson) String? pendingOutcomeCount,@JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson) String? draftCount,@JsonKey(name: 'research_insights') ResearchInsightsModel? researchInsights,@JsonKey(fromJson: _flexibleBoolFromJson) bool? limited,@JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson) bool? dataAssistant,@JsonKey(name: 'syndicate_card_rejection_reason') String? syndicateCardRejectionReason,@JsonKey(name: 'member_since') String? memberSince,@JsonKey(name: 'critical_cases') List<CriticalCaseModel>? criticalCases,@JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) int? followUpDueCount,@JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson) int? pendingConsultationCount, HomeDataModelResponse? data
});


$ResearchInsightsModelCopyWith<$Res>? get researchInsights;$HomeDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class _$HomeModelResponseCopyWithImpl<$Res>
    implements $HomeModelResponseCopyWith<$Res> {
  _$HomeModelResponseCopyWithImpl(this._self, this._then);

  final HomeModelResponse _self;
  final $Res Function(HomeModelResponse) _then;

/// Create a copy of HomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = freezed,Object? verified = freezed,Object? unreadCount = freezed,Object? isSyndicateCardRequired = freezed,Object? appUpdateMessage = freezed,Object? doctorPatientCount = freezed,Object? allPatientCount = freezed,Object? scoreValue = freezed,Object? role = freezed,Object? userType = freezed,Object? permissionsChanged = freezed,Object? isUserBlocked = freezed,Object? postsCount = freezed,Object? savedPosts = freezed,Object? markedPatientsCount = freezed,Object? pendingOutcomeCount = freezed,Object? draftCount = freezed,Object? researchInsights = freezed,Object? limited = freezed,Object? dataAssistant = freezed,Object? syndicateCardRejectionReason = freezed,Object? memberSince = freezed,Object? criticalCases = freezed,Object? followUpDueCount = freezed,Object? pendingConsultationCount = freezed,Object? data = freezed,}) {
  return _then(HomeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,verified: freezed == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,appUpdateMessage: freezed == appUpdateMessage ? _self.appUpdateMessage : appUpdateMessage // ignore: cast_nullable_to_non_nullable
as dynamic,doctorPatientCount: freezed == doctorPatientCount ? _self.doctorPatientCount : doctorPatientCount // ignore: cast_nullable_to_non_nullable
as String?,allPatientCount: freezed == allPatientCount ? _self.allPatientCount : allPatientCount // ignore: cast_nullable_to_non_nullable
as String?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,userType: freezed == userType ? _self.userType : userType // ignore: cast_nullable_to_non_nullable
as String?,permissionsChanged: freezed == permissionsChanged ? _self.permissionsChanged : permissionsChanged // ignore: cast_nullable_to_non_nullable
as bool?,isUserBlocked: freezed == isUserBlocked ? _self.isUserBlocked : isUserBlocked // ignore: cast_nullable_to_non_nullable
as bool?,postsCount: freezed == postsCount ? _self.postsCount : postsCount // ignore: cast_nullable_to_non_nullable
as String?,savedPosts: freezed == savedPosts ? _self.savedPosts : savedPosts // ignore: cast_nullable_to_non_nullable
as String?,markedPatientsCount: freezed == markedPatientsCount ? _self.markedPatientsCount : markedPatientsCount // ignore: cast_nullable_to_non_nullable
as String?,pendingOutcomeCount: freezed == pendingOutcomeCount ? _self.pendingOutcomeCount : pendingOutcomeCount // ignore: cast_nullable_to_non_nullable
as String?,draftCount: freezed == draftCount ? _self.draftCount : draftCount // ignore: cast_nullable_to_non_nullable
as String?,researchInsights: freezed == researchInsights ? _self.researchInsights : researchInsights // ignore: cast_nullable_to_non_nullable
as ResearchInsightsModel?,limited: freezed == limited ? _self.limited : limited // ignore: cast_nullable_to_non_nullable
as bool?,dataAssistant: freezed == dataAssistant ? _self.dataAssistant : dataAssistant // ignore: cast_nullable_to_non_nullable
as bool?,syndicateCardRejectionReason: freezed == syndicateCardRejectionReason ? _self.syndicateCardRejectionReason : syndicateCardRejectionReason // ignore: cast_nullable_to_non_nullable
as String?,memberSince: freezed == memberSince ? _self.memberSince : memberSince // ignore: cast_nullable_to_non_nullable
as String?,criticalCases: freezed == criticalCases ? _self.criticalCases : criticalCases // ignore: cast_nullable_to_non_nullable
as List<CriticalCaseModel>?,followUpDueCount: freezed == followUpDueCount ? _self.followUpDueCount : followUpDueCount // ignore: cast_nullable_to_non_nullable
as int?,pendingConsultationCount: freezed == pendingConsultationCount ? _self.pendingConsultationCount : pendingConsultationCount // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as HomeDataModelResponse?,
  ));
}
/// Create a copy of HomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ResearchInsightsModelCopyWith<$Res>? get researchInsights {
    if (_self.researchInsights == null) {
    return null;
  }

  return $ResearchInsightsModelCopyWith<$Res>(_self.researchInsights!, (value) {
    return _then(_self.copyWith(researchInsights: value));
  });
}/// Create a copy of HomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $HomeDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeModelResponse].
extension HomeModelResponsePatterns on HomeModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _HomeModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _HomeModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool? value,  bool? verified, @JsonKey(fromJson: _flexibleStringFromJson)  String? unreadCount, @JsonKey(fromJson: _flexibleStringFromJson)  String? isSyndicateCardRequired, @JsonKey(name: 'app_update_message')  dynamic appUpdateMessage, @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson)  String? doctorPatientCount, @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson)  String? allPatientCount, @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson)  String? scoreValue, @JsonKey(name: 'role')  String? role, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'permissions_changed')  bool? permissionsChanged, @JsonKey(name: 'isUserBlocked')  bool? isUserBlocked, @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson)  String? postsCount, @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson)  String? savedPosts, @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson)  String? markedPatientsCount, @JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson)  String? pendingOutcomeCount, @JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson)  String? draftCount, @JsonKey(name: 'research_insights')  ResearchInsightsModel? researchInsights, @JsonKey(fromJson: _flexibleBoolFromJson)  bool? limited, @JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson)  bool? dataAssistant, @JsonKey(name: 'syndicate_card_rejection_reason')  String? syndicateCardRejectionReason, @JsonKey(name: 'member_since')  String? memberSince, @JsonKey(name: 'critical_cases')  List<CriticalCaseModel>? criticalCases, @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson)  int? followUpDueCount, @JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson)  int? pendingConsultationCount,  HomeDataModelResponse? data)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeModelResponse() when $default != null:
return $default(_that.value,_that.verified,_that.unreadCount,_that.isSyndicateCardRequired,_that.appUpdateMessage,_that.doctorPatientCount,_that.allPatientCount,_that.scoreValue,_that.role,_that.userType,_that.permissionsChanged,_that.isUserBlocked,_that.postsCount,_that.savedPosts,_that.markedPatientsCount,_that.pendingOutcomeCount,_that.draftCount,_that.researchInsights,_that.limited,_that.dataAssistant,_that.syndicateCardRejectionReason,_that.memberSince,_that.criticalCases,_that.followUpDueCount,_that.pendingConsultationCount,_that.data);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool? value,  bool? verified, @JsonKey(fromJson: _flexibleStringFromJson)  String? unreadCount, @JsonKey(fromJson: _flexibleStringFromJson)  String? isSyndicateCardRequired, @JsonKey(name: 'app_update_message')  dynamic appUpdateMessage, @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson)  String? doctorPatientCount, @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson)  String? allPatientCount, @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson)  String? scoreValue, @JsonKey(name: 'role')  String? role, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'permissions_changed')  bool? permissionsChanged, @JsonKey(name: 'isUserBlocked')  bool? isUserBlocked, @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson)  String? postsCount, @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson)  String? savedPosts, @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson)  String? markedPatientsCount, @JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson)  String? pendingOutcomeCount, @JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson)  String? draftCount, @JsonKey(name: 'research_insights')  ResearchInsightsModel? researchInsights, @JsonKey(fromJson: _flexibleBoolFromJson)  bool? limited, @JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson)  bool? dataAssistant, @JsonKey(name: 'syndicate_card_rejection_reason')  String? syndicateCardRejectionReason, @JsonKey(name: 'member_since')  String? memberSince, @JsonKey(name: 'critical_cases')  List<CriticalCaseModel>? criticalCases, @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson)  int? followUpDueCount, @JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson)  int? pendingConsultationCount,  HomeDataModelResponse? data)  $default,) {final _that = this;
switch (_that) {
case _HomeModelResponse():
return $default(_that.value,_that.verified,_that.unreadCount,_that.isSyndicateCardRequired,_that.appUpdateMessage,_that.doctorPatientCount,_that.allPatientCount,_that.scoreValue,_that.role,_that.userType,_that.permissionsChanged,_that.isUserBlocked,_that.postsCount,_that.savedPosts,_that.markedPatientsCount,_that.pendingOutcomeCount,_that.draftCount,_that.researchInsights,_that.limited,_that.dataAssistant,_that.syndicateCardRejectionReason,_that.memberSince,_that.criticalCases,_that.followUpDueCount,_that.pendingConsultationCount,_that.data);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool? value,  bool? verified, @JsonKey(fromJson: _flexibleStringFromJson)  String? unreadCount, @JsonKey(fromJson: _flexibleStringFromJson)  String? isSyndicateCardRequired, @JsonKey(name: 'app_update_message')  dynamic appUpdateMessage, @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson)  String? doctorPatientCount, @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson)  String? allPatientCount, @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson)  String? scoreValue, @JsonKey(name: 'role')  String? role, @JsonKey(name: 'user_type')  String? userType, @JsonKey(name: 'permissions_changed')  bool? permissionsChanged, @JsonKey(name: 'isUserBlocked')  bool? isUserBlocked, @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson)  String? postsCount, @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson)  String? savedPosts, @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson)  String? markedPatientsCount, @JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson)  String? pendingOutcomeCount, @JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson)  String? draftCount, @JsonKey(name: 'research_insights')  ResearchInsightsModel? researchInsights, @JsonKey(fromJson: _flexibleBoolFromJson)  bool? limited, @JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson)  bool? dataAssistant, @JsonKey(name: 'syndicate_card_rejection_reason')  String? syndicateCardRejectionReason, @JsonKey(name: 'member_since')  String? memberSince, @JsonKey(name: 'critical_cases')  List<CriticalCaseModel>? criticalCases, @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson)  int? followUpDueCount, @JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson)  int? pendingConsultationCount,  HomeDataModelResponse? data)?  $default,) {final _that = this;
switch (_that) {
case _HomeModelResponse() when $default != null:
return $default(_that.value,_that.verified,_that.unreadCount,_that.isSyndicateCardRequired,_that.appUpdateMessage,_that.doctorPatientCount,_that.allPatientCount,_that.scoreValue,_that.role,_that.userType,_that.permissionsChanged,_that.isUserBlocked,_that.postsCount,_that.savedPosts,_that.markedPatientsCount,_that.pendingOutcomeCount,_that.draftCount,_that.researchInsights,_that.limited,_that.dataAssistant,_that.syndicateCardRejectionReason,_that.memberSince,_that.criticalCases,_that.followUpDueCount,_that.pendingConsultationCount,_that.data);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeModelResponse implements HomeModelResponse {
  const _HomeModelResponse({this.value, this.verified, @JsonKey(fromJson: _flexibleStringFromJson) this.unreadCount, @JsonKey(fromJson: _flexibleStringFromJson) this.isSyndicateCardRequired, @JsonKey(name: 'app_update_message') this.appUpdateMessage, @JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) this.doctorPatientCount, @JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) this.allPatientCount, @JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) this.scoreValue, @JsonKey(name: 'role') this.role, @JsonKey(name: 'user_type') this.userType, @JsonKey(name: 'permissions_changed') this.permissionsChanged, @JsonKey(name: 'isUserBlocked') this.isUserBlocked, @JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) this.postsCount, @JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) this.savedPosts, @JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) this.markedPatientsCount, @JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson) this.pendingOutcomeCount, @JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson) this.draftCount, @JsonKey(name: 'research_insights') this.researchInsights, @JsonKey(fromJson: _flexibleBoolFromJson) this.limited, @JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson) this.dataAssistant, @JsonKey(name: 'syndicate_card_rejection_reason') this.syndicateCardRejectionReason, @JsonKey(name: 'member_since') this.memberSince, @JsonKey(name: 'critical_cases')  List<CriticalCaseModel>? criticalCases, @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) this.followUpDueCount, @JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson) this.pendingConsultationCount, this.data}): _criticalCases = criticalCases;
  factory _HomeModelResponse.fromJson(Map<String, dynamic> json) => _$HomeModelResponseFromJson(json);

@override final  bool? value;
@override final  bool? verified;
@override@JsonKey(fromJson: _flexibleStringFromJson) final  String? unreadCount;
@override@JsonKey(fromJson: _flexibleStringFromJson) final  String? isSyndicateCardRequired;
@override@JsonKey(name: 'app_update_message') final  dynamic appUpdateMessage;
@override@JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) final  String? doctorPatientCount;
@override@JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) final  String? allPatientCount;
@override@JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) final  String? scoreValue;
@override@JsonKey(name: 'role') final  String? role;
@override@JsonKey(name: 'user_type') final  String? userType;
@override@JsonKey(name: 'permissions_changed') final  bool? permissionsChanged;
@override@JsonKey(name: 'isUserBlocked') final  bool? isUserBlocked;
@override@JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) final  String? postsCount;
@override@JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) final  String? savedPosts;
@override@JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) final  String? markedPatientsCount;
@override@JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson) final  String? pendingOutcomeCount;
@override@JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson) final  String? draftCount;
@override@JsonKey(name: 'research_insights') final  ResearchInsightsModel? researchInsights;
/// v4: the team limited the account to reading its patients.
@override@JsonKey(fromJson: _flexibleBoolFromJson) final  bool? limited;
/// v4: enters cases for a supervising doctor.
@override@JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson) final  bool? dataAssistant;
/// v4: why the team did not accept the last syndicate card.
@override@JsonKey(name: 'syndicate_card_rejection_reason') final  String? syndicateCardRejectionReason;
/// v4: the day the account was made (yyyy-mm-dd).
@override@JsonKey(name: 'member_since') final  String? memberSince;
/// v4: my cases with a critical alert, one row for each case.
 final  List<CriticalCaseModel>? _criticalCases;
/// v4: my cases with a critical alert, one row for each case.
@override@JsonKey(name: 'critical_cases') List<CriticalCaseModel>? get criticalCases {
  final value = _criticalCases;
  if (value == null) return null;
  if (_criticalCases is EqualUnmodifiableListView) return _criticalCases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// v4: every case behind the short lists of [data].
@override@JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) final  int? followUpDueCount;
@override@JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson) final  int? pendingConsultationCount;
@override final  HomeDataModelResponse? data;

/// Create a copy of HomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeModelResponseCopyWith<_HomeModelResponse> get copyWith => __$HomeModelResponseCopyWithImpl<_HomeModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeModelResponse&&(identical(other.value, value) || other.value == value)&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.isSyndicateCardRequired, isSyndicateCardRequired) || other.isSyndicateCardRequired == isSyndicateCardRequired)&&const DeepCollectionEquality().equals(other.appUpdateMessage, appUpdateMessage)&&(identical(other.doctorPatientCount, doctorPatientCount) || other.doctorPatientCount == doctorPatientCount)&&(identical(other.allPatientCount, allPatientCount) || other.allPatientCount == allPatientCount)&&(identical(other.scoreValue, scoreValue) || other.scoreValue == scoreValue)&&(identical(other.role, role) || other.role == role)&&(identical(other.userType, userType) || other.userType == userType)&&(identical(other.permissionsChanged, permissionsChanged) || other.permissionsChanged == permissionsChanged)&&(identical(other.isUserBlocked, isUserBlocked) || other.isUserBlocked == isUserBlocked)&&(identical(other.postsCount, postsCount) || other.postsCount == postsCount)&&(identical(other.savedPosts, savedPosts) || other.savedPosts == savedPosts)&&(identical(other.markedPatientsCount, markedPatientsCount) || other.markedPatientsCount == markedPatientsCount)&&(identical(other.pendingOutcomeCount, pendingOutcomeCount) || other.pendingOutcomeCount == pendingOutcomeCount)&&(identical(other.draftCount, draftCount) || other.draftCount == draftCount)&&(identical(other.researchInsights, researchInsights) || other.researchInsights == researchInsights)&&(identical(other.limited, limited) || other.limited == limited)&&(identical(other.dataAssistant, dataAssistant) || other.dataAssistant == dataAssistant)&&(identical(other.syndicateCardRejectionReason, syndicateCardRejectionReason) || other.syndicateCardRejectionReason == syndicateCardRejectionReason)&&(identical(other.memberSince, memberSince) || other.memberSince == memberSince)&&const DeepCollectionEquality().equals(other.criticalCases, _criticalCases)&&(identical(other.followUpDueCount, followUpDueCount) || other.followUpDueCount == followUpDueCount)&&(identical(other.pendingConsultationCount, pendingConsultationCount) || other.pendingConsultationCount == pendingConsultationCount)&&(identical(other.data, data) || other.data == data));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,value,verified,unreadCount,isSyndicateCardRequired,const DeepCollectionEquality().hash(appUpdateMessage),doctorPatientCount,allPatientCount,scoreValue,role,userType,permissionsChanged,isUserBlocked,postsCount,savedPosts,markedPatientsCount,pendingOutcomeCount,draftCount,researchInsights,limited,dataAssistant,syndicateCardRejectionReason,memberSince,const DeepCollectionEquality().hash(_criticalCases),followUpDueCount,pendingConsultationCount,data]);
}

@override
String toString() {
    return 'HomeModelResponse(value: $value, verified: $verified, unreadCount: $unreadCount, isSyndicateCardRequired: $isSyndicateCardRequired, appUpdateMessage: $appUpdateMessage, doctorPatientCount: $doctorPatientCount, allPatientCount: $allPatientCount, scoreValue: $scoreValue, role: $role, userType: $userType, permissionsChanged: $permissionsChanged, isUserBlocked: $isUserBlocked, postsCount: $postsCount, savedPosts: $savedPosts, markedPatientsCount: $markedPatientsCount, pendingOutcomeCount: $pendingOutcomeCount, draftCount: $draftCount, researchInsights: $researchInsights, limited: $limited, dataAssistant: $dataAssistant, syndicateCardRejectionReason: $syndicateCardRejectionReason, memberSince: $memberSince, criticalCases: $criticalCases, followUpDueCount: $followUpDueCount, pendingConsultationCount: $pendingConsultationCount, data: $data)';
}


}

/// @nodoc
abstract mixin class _$HomeModelResponseCopyWith<$Res> implements $HomeModelResponseCopyWith<$Res> {
  factory _$HomeModelResponseCopyWith(_HomeModelResponse value, $Res Function(_HomeModelResponse) _then) = __$HomeModelResponseCopyWithImpl;
@override @useResult
$Res call({
 bool? value, bool? verified,@JsonKey(fromJson: _flexibleStringFromJson) String? unreadCount,@JsonKey(fromJson: _flexibleStringFromJson) String? isSyndicateCardRequired,@JsonKey(name: 'app_update_message') dynamic appUpdateMessage,@JsonKey(name: 'doctor_patient_count', fromJson: _flexibleStringFromJson) String? doctorPatientCount,@JsonKey(name: 'all_patient_count', fromJson: _flexibleStringFromJson) String? allPatientCount,@JsonKey(name: 'score_value', fromJson: _flexibleStringFromJson) String? scoreValue,@JsonKey(name: 'role') String? role,@JsonKey(name: 'user_type') String? userType,@JsonKey(name: 'permissions_changed') bool? permissionsChanged,@JsonKey(name: 'isUserBlocked') bool? isUserBlocked,@JsonKey(name: 'posts_count', fromJson: _flexibleStringFromJson) String? postsCount,@JsonKey(name: 'saved_posts_count', fromJson: _flexibleStringFromJson) String? savedPosts,@JsonKey(name: 'marked_patient_count', fromJson: _flexibleStringFromJson) String? markedPatientsCount,@JsonKey(name: 'pending_outcome_count', fromJson: _flexibleStringFromJson) String? pendingOutcomeCount,@JsonKey(name: 'draft_count', fromJson: _flexibleStringFromJson) String? draftCount,@JsonKey(name: 'research_insights') ResearchInsightsModel? researchInsights,@JsonKey(fromJson: _flexibleBoolFromJson) bool? limited,@JsonKey(name: 'data_assistant', fromJson: _flexibleBoolFromJson) bool? dataAssistant,@JsonKey(name: 'syndicate_card_rejection_reason') String? syndicateCardRejectionReason,@JsonKey(name: 'member_since') String? memberSince,@JsonKey(name: 'critical_cases') List<CriticalCaseModel>? criticalCases,@JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) int? followUpDueCount,@JsonKey(name: 'pending_consultation_count', fromJson: _flexibleIntFromJson) int? pendingConsultationCount, HomeDataModelResponse? data
});


@override $ResearchInsightsModelCopyWith<$Res>? get researchInsights;@override $HomeDataModelResponseCopyWith<$Res>? get data;

}
/// @nodoc
class __$HomeModelResponseCopyWithImpl<$Res>
    implements _$HomeModelResponseCopyWith<$Res> {
  __$HomeModelResponseCopyWithImpl(this._self, this._then);

  final _HomeModelResponse _self;
  final $Res Function(_HomeModelResponse) _then;

/// Create a copy of HomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = freezed,Object? verified = freezed,Object? unreadCount = freezed,Object? isSyndicateCardRequired = freezed,Object? appUpdateMessage = freezed,Object? doctorPatientCount = freezed,Object? allPatientCount = freezed,Object? scoreValue = freezed,Object? role = freezed,Object? userType = freezed,Object? permissionsChanged = freezed,Object? isUserBlocked = freezed,Object? postsCount = freezed,Object? savedPosts = freezed,Object? markedPatientsCount = freezed,Object? pendingOutcomeCount = freezed,Object? draftCount = freezed,Object? researchInsights = freezed,Object? limited = freezed,Object? dataAssistant = freezed,Object? syndicateCardRejectionReason = freezed,Object? memberSince = freezed,Object? criticalCases = freezed,Object? followUpDueCount = freezed,Object? pendingConsultationCount = freezed,Object? data = freezed,}) {
  return _then(_HomeModelResponse(
value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as bool?,verified: freezed == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,appUpdateMessage: freezed == appUpdateMessage ? _self.appUpdateMessage : appUpdateMessage // ignore: cast_nullable_to_non_nullable
as dynamic,doctorPatientCount: freezed == doctorPatientCount ? _self.doctorPatientCount : doctorPatientCount // ignore: cast_nullable_to_non_nullable
as String?,allPatientCount: freezed == allPatientCount ? _self.allPatientCount : allPatientCount // ignore: cast_nullable_to_non_nullable
as String?,scoreValue: freezed == scoreValue ? _self.scoreValue : scoreValue // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,userType: freezed == userType ? _self.userType : userType // ignore: cast_nullable_to_non_nullable
as String?,permissionsChanged: freezed == permissionsChanged ? _self.permissionsChanged : permissionsChanged // ignore: cast_nullable_to_non_nullable
as bool?,isUserBlocked: freezed == isUserBlocked ? _self.isUserBlocked : isUserBlocked // ignore: cast_nullable_to_non_nullable
as bool?,postsCount: freezed == postsCount ? _self.postsCount : postsCount // ignore: cast_nullable_to_non_nullable
as String?,savedPosts: freezed == savedPosts ? _self.savedPosts : savedPosts // ignore: cast_nullable_to_non_nullable
as String?,markedPatientsCount: freezed == markedPatientsCount ? _self.markedPatientsCount : markedPatientsCount // ignore: cast_nullable_to_non_nullable
as String?,pendingOutcomeCount: freezed == pendingOutcomeCount ? _self.pendingOutcomeCount : pendingOutcomeCount // ignore: cast_nullable_to_non_nullable
as String?,draftCount: freezed == draftCount ? _self.draftCount : draftCount // ignore: cast_nullable_to_non_nullable
as String?,researchInsights: freezed == researchInsights ? _self.researchInsights : researchInsights // ignore: cast_nullable_to_non_nullable
as ResearchInsightsModel?,limited: freezed == limited ? _self.limited : limited // ignore: cast_nullable_to_non_nullable
as bool?,dataAssistant: freezed == dataAssistant ? _self.dataAssistant : dataAssistant // ignore: cast_nullable_to_non_nullable
as bool?,syndicateCardRejectionReason: freezed == syndicateCardRejectionReason ? _self.syndicateCardRejectionReason : syndicateCardRejectionReason // ignore: cast_nullable_to_non_nullable
as String?,memberSince: freezed == memberSince ? _self.memberSince : memberSince // ignore: cast_nullable_to_non_nullable
as String?,criticalCases: freezed == criticalCases ? _self._criticalCases : criticalCases // ignore: cast_nullable_to_non_nullable
as List<CriticalCaseModel>?,followUpDueCount: freezed == followUpDueCount ? _self.followUpDueCount : followUpDueCount // ignore: cast_nullable_to_non_nullable
as int?,pendingConsultationCount: freezed == pendingConsultationCount ? _self.pendingConsultationCount : pendingConsultationCount // ignore: cast_nullable_to_non_nullable
as int?,data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as HomeDataModelResponse?,
  ));
}

/// Create a copy of HomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ResearchInsightsModelCopyWith<$Res>? get researchInsights {
    if (_self.researchInsights == null) {
    return null;
  }

  return $ResearchInsightsModelCopyWith<$Res>(_self.researchInsights!, (value) {
    return _then(_self.copyWith(researchInsights: value));
  });
}/// Create a copy of HomeModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeDataModelResponseCopyWith<$Res>? get data {
    if (_self.data == null) {
    return null;
  }

  return $HomeDataModelResponseCopyWith<$Res>(_self.data!, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// @nodoc
mixin _$CriticalCaseModel {

@JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson) int? get patientId; String? get name; String? get title; String? get message;/// How many more critical alerts the case has.
@JsonKey(fromJson: _flexibleIntFromJson) int? get more;
/// Create a copy of CriticalCaseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CriticalCaseModelCopyWith<CriticalCaseModel> get copyWith => _$CriticalCaseModelCopyWithImpl<CriticalCaseModel>(this as CriticalCaseModel, _$identity);

  /// Serializes this CriticalCaseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CriticalCaseModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CriticalCaseModel&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.more, _this.more) || other.more == _this.more));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CriticalCaseModel;
  return Object.hash(runtimeType,_this.patientId,_this.name,_this.title,_this.message,_this.more);
}

@override
String toString() {
  final _this = this as CriticalCaseModel;
  return 'CriticalCaseModel(patientId: ${_this.patientId}, name: ${_this.name}, title: ${_this.title}, message: ${_this.message}, more: ${_this.more})';
}


}

/// @nodoc
abstract mixin class $CriticalCaseModelCopyWith<$Res>  {
  factory $CriticalCaseModelCopyWith(CriticalCaseModel value, $Res Function(CriticalCaseModel) _then) = _$CriticalCaseModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson) int? patientId, String? name, String? title, String? message,@JsonKey(fromJson: _flexibleIntFromJson) int? more
});




}
/// @nodoc
class _$CriticalCaseModelCopyWithImpl<$Res>
    implements $CriticalCaseModelCopyWith<$Res> {
  _$CriticalCaseModelCopyWithImpl(this._self, this._then);

  final CriticalCaseModel _self;
  final $Res Function(CriticalCaseModel) _then;

/// Create a copy of CriticalCaseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientId = freezed,Object? name = freezed,Object? title = freezed,Object? message = freezed,Object? more = freezed,}) {
  return _then(CriticalCaseModel(
patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,more: freezed == more ? _self.more : more // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [CriticalCaseModel].
extension CriticalCaseModelPatterns on CriticalCaseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CriticalCaseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CriticalCaseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CriticalCaseModel value)  $default,){
final _that = this;
switch (_that) {
case _CriticalCaseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CriticalCaseModel value)?  $default,){
final _that = this;
switch (_that) {
case _CriticalCaseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson)  int? patientId,  String? name,  String? title,  String? message, @JsonKey(fromJson: _flexibleIntFromJson)  int? more)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CriticalCaseModel() when $default != null:
return $default(_that.patientId,_that.name,_that.title,_that.message,_that.more);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson)  int? patientId,  String? name,  String? title,  String? message, @JsonKey(fromJson: _flexibleIntFromJson)  int? more)  $default,) {final _that = this;
switch (_that) {
case _CriticalCaseModel():
return $default(_that.patientId,_that.name,_that.title,_that.message,_that.more);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson)  int? patientId,  String? name,  String? title,  String? message, @JsonKey(fromJson: _flexibleIntFromJson)  int? more)?  $default,) {final _that = this;
switch (_that) {
case _CriticalCaseModel() when $default != null:
return $default(_that.patientId,_that.name,_that.title,_that.message,_that.more);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CriticalCaseModel implements CriticalCaseModel {
  const _CriticalCaseModel({@JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson) this.patientId, this.name, this.title, this.message, @JsonKey(fromJson: _flexibleIntFromJson) this.more});
  factory _CriticalCaseModel.fromJson(Map<String, dynamic> json) => _$CriticalCaseModelFromJson(json);

@override@JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson) final  int? patientId;
@override final  String? name;
@override final  String? title;
@override final  String? message;
/// How many more critical alerts the case has.
@override@JsonKey(fromJson: _flexibleIntFromJson) final  int? more;

/// Create a copy of CriticalCaseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CriticalCaseModelCopyWith<_CriticalCaseModel> get copyWith => __$CriticalCaseModelCopyWithImpl<_CriticalCaseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CriticalCaseModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CriticalCaseModel&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.name, name) || other.name == name)&&(identical(other.title, title) || other.title == title)&&(identical(other.message, message) || other.message == message)&&(identical(other.more, more) || other.more == more));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,patientId,name,title,message,more);
}

@override
String toString() {
    return 'CriticalCaseModel(patientId: $patientId, name: $name, title: $title, message: $message, more: $more)';
}


}

/// @nodoc
abstract mixin class _$CriticalCaseModelCopyWith<$Res> implements $CriticalCaseModelCopyWith<$Res> {
  factory _$CriticalCaseModelCopyWith(_CriticalCaseModel value, $Res Function(_CriticalCaseModel) _then) = __$CriticalCaseModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'patient_id', fromJson: _flexibleIntFromJson) int? patientId, String? name, String? title, String? message,@JsonKey(fromJson: _flexibleIntFromJson) int? more
});




}
/// @nodoc
class __$CriticalCaseModelCopyWithImpl<$Res>
    implements _$CriticalCaseModelCopyWith<$Res> {
  __$CriticalCaseModelCopyWithImpl(this._self, this._then);

  final _CriticalCaseModel _self;
  final $Res Function(_CriticalCaseModel) _then;

/// Create a copy of CriticalCaseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientId = freezed,Object? name = freezed,Object? title = freezed,Object? message = freezed,Object? more = freezed,}) {
  return _then(_CriticalCaseModel(
patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,more: freezed == more ? _self.more : more // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$HomeDataModelResponse {

@JsonKey(name: 'all_patients') List<PatientHomeDataModel>? get allPatients;@JsonKey(name: 'current_patient') List<PatientHomeDataModel>? get currentPatients; List<DoctorModel>? get topDoctors; List<DoctorModel>? get pendingSyndicateCard; List<PostModel>? get posts;@JsonKey(name: 'feed_posts') List<PostCommunityModel>? get feeds;@JsonKey(name: 'trending_hashtags') List<TrendModel>? get trendsHashtags;@JsonKey(name: 'latest_groups') List<GroupModel>? get latestGroups;@JsonKey(name: 'pending_outcomes') List<PatientHomeDataModel>? get pendingOutcomes;/// Dedicated draft patients when the API provides them; otherwise derive
/// from [currentPatients] where submit_status is not true.
@JsonKey(name: 'drafts') List<PatientHomeDataModel>? get drafts;@JsonKey(name: 'pending_consultations') List<GetCurrentDoctorConsultationModelResponse>? get pendingConsultations; List<HomeActivityModel>? get activity;@JsonKey(name: 'week_recap') WeekRecapModel? get weekRecap;@JsonKey(name: 'research_insights') ResearchInsightsModel? get researchInsights;/// v4: cases whose 3-month follow-up is due (absent on v3).
@JsonKey(name: 'follow_up_due') List<PatientHomeDataModel>? get followUpDue;@JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) int? get followUpDueCount;
/// Create a copy of HomeDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeDataModelResponseCopyWith<HomeDataModelResponse> get copyWith => _$HomeDataModelResponseCopyWithImpl<HomeDataModelResponse>(this as HomeDataModelResponse, _$identity);

  /// Serializes this HomeDataModelResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HomeDataModelResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeDataModelResponse&&const DeepCollectionEquality().equals(other.allPatients, _this.allPatients)&&const DeepCollectionEquality().equals(other.currentPatients, _this.currentPatients)&&const DeepCollectionEquality().equals(other.topDoctors, _this.topDoctors)&&const DeepCollectionEquality().equals(other.pendingSyndicateCard, _this.pendingSyndicateCard)&&const DeepCollectionEquality().equals(other.posts, _this.posts)&&const DeepCollectionEquality().equals(other.feeds, _this.feeds)&&const DeepCollectionEquality().equals(other.trendsHashtags, _this.trendsHashtags)&&const DeepCollectionEquality().equals(other.latestGroups, _this.latestGroups)&&const DeepCollectionEquality().equals(other.pendingOutcomes, _this.pendingOutcomes)&&const DeepCollectionEquality().equals(other.drafts, _this.drafts)&&const DeepCollectionEquality().equals(other.pendingConsultations, _this.pendingConsultations)&&const DeepCollectionEquality().equals(other.activity, _this.activity)&&(identical(other.weekRecap, _this.weekRecap) || other.weekRecap == _this.weekRecap)&&(identical(other.researchInsights, _this.researchInsights) || other.researchInsights == _this.researchInsights)&&const DeepCollectionEquality().equals(other.followUpDue, _this.followUpDue)&&(identical(other.followUpDueCount, _this.followUpDueCount) || other.followUpDueCount == _this.followUpDueCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HomeDataModelResponse;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.allPatients),const DeepCollectionEquality().hash(_this.currentPatients),const DeepCollectionEquality().hash(_this.topDoctors),const DeepCollectionEquality().hash(_this.pendingSyndicateCard),const DeepCollectionEquality().hash(_this.posts),const DeepCollectionEquality().hash(_this.feeds),const DeepCollectionEquality().hash(_this.trendsHashtags),const DeepCollectionEquality().hash(_this.latestGroups),const DeepCollectionEquality().hash(_this.pendingOutcomes),const DeepCollectionEquality().hash(_this.drafts),const DeepCollectionEquality().hash(_this.pendingConsultations),const DeepCollectionEquality().hash(_this.activity),_this.weekRecap,_this.researchInsights,const DeepCollectionEquality().hash(_this.followUpDue),_this.followUpDueCount);
}

@override
String toString() {
  final _this = this as HomeDataModelResponse;
  return 'HomeDataModelResponse(allPatients: ${_this.allPatients}, currentPatients: ${_this.currentPatients}, topDoctors: ${_this.topDoctors}, pendingSyndicateCard: ${_this.pendingSyndicateCard}, posts: ${_this.posts}, feeds: ${_this.feeds}, trendsHashtags: ${_this.trendsHashtags}, latestGroups: ${_this.latestGroups}, pendingOutcomes: ${_this.pendingOutcomes}, drafts: ${_this.drafts}, pendingConsultations: ${_this.pendingConsultations}, activity: ${_this.activity}, weekRecap: ${_this.weekRecap}, researchInsights: ${_this.researchInsights}, followUpDue: ${_this.followUpDue}, followUpDueCount: ${_this.followUpDueCount})';
}


}

/// @nodoc
abstract mixin class $HomeDataModelResponseCopyWith<$Res>  {
  factory $HomeDataModelResponseCopyWith(HomeDataModelResponse value, $Res Function(HomeDataModelResponse) _then) = _$HomeDataModelResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'all_patients') List<PatientHomeDataModel>? allPatients,@JsonKey(name: 'current_patient') List<PatientHomeDataModel>? currentPatients, List<DoctorModel>? topDoctors, List<DoctorModel>? pendingSyndicateCard, List<PostModel>? posts,@JsonKey(name: 'feed_posts') List<PostCommunityModel>? feeds,@JsonKey(name: 'trending_hashtags') List<TrendModel>? trendsHashtags,@JsonKey(name: 'latest_groups') List<GroupModel>? latestGroups,@JsonKey(name: 'pending_outcomes') List<PatientHomeDataModel>? pendingOutcomes,@JsonKey(name: 'drafts') List<PatientHomeDataModel>? drafts,@JsonKey(name: 'pending_consultations') List<GetCurrentDoctorConsultationModelResponse>? pendingConsultations, List<HomeActivityModel>? activity,@JsonKey(name: 'week_recap') WeekRecapModel? weekRecap,@JsonKey(name: 'research_insights') ResearchInsightsModel? researchInsights,@JsonKey(name: 'follow_up_due') List<PatientHomeDataModel>? followUpDue,@JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) int? followUpDueCount
});


$WeekRecapModelCopyWith<$Res>? get weekRecap;$ResearchInsightsModelCopyWith<$Res>? get researchInsights;

}
/// @nodoc
class _$HomeDataModelResponseCopyWithImpl<$Res>
    implements $HomeDataModelResponseCopyWith<$Res> {
  _$HomeDataModelResponseCopyWithImpl(this._self, this._then);

  final HomeDataModelResponse _self;
  final $Res Function(HomeDataModelResponse) _then;

/// Create a copy of HomeDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? allPatients = freezed,Object? currentPatients = freezed,Object? topDoctors = freezed,Object? pendingSyndicateCard = freezed,Object? posts = freezed,Object? feeds = freezed,Object? trendsHashtags = freezed,Object? latestGroups = freezed,Object? pendingOutcomes = freezed,Object? drafts = freezed,Object? pendingConsultations = freezed,Object? activity = freezed,Object? weekRecap = freezed,Object? researchInsights = freezed,Object? followUpDue = freezed,Object? followUpDueCount = freezed,}) {
  return _then(HomeDataModelResponse(
allPatients: freezed == allPatients ? _self.allPatients : allPatients // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,currentPatients: freezed == currentPatients ? _self.currentPatients : currentPatients // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,topDoctors: freezed == topDoctors ? _self.topDoctors : topDoctors // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,pendingSyndicateCard: freezed == pendingSyndicateCard ? _self.pendingSyndicateCard : pendingSyndicateCard // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,posts: freezed == posts ? _self.posts : posts // ignore: cast_nullable_to_non_nullable
as List<PostModel>?,feeds: freezed == feeds ? _self.feeds : feeds // ignore: cast_nullable_to_non_nullable
as List<PostCommunityModel>?,trendsHashtags: freezed == trendsHashtags ? _self.trendsHashtags : trendsHashtags // ignore: cast_nullable_to_non_nullable
as List<TrendModel>?,latestGroups: freezed == latestGroups ? _self.latestGroups : latestGroups // ignore: cast_nullable_to_non_nullable
as List<GroupModel>?,pendingOutcomes: freezed == pendingOutcomes ? _self.pendingOutcomes : pendingOutcomes // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,drafts: freezed == drafts ? _self.drafts : drafts // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,pendingConsultations: freezed == pendingConsultations ? _self.pendingConsultations : pendingConsultations // ignore: cast_nullable_to_non_nullable
as List<GetCurrentDoctorConsultationModelResponse>?,activity: freezed == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as List<HomeActivityModel>?,weekRecap: freezed == weekRecap ? _self.weekRecap : weekRecap // ignore: cast_nullable_to_non_nullable
as WeekRecapModel?,researchInsights: freezed == researchInsights ? _self.researchInsights : researchInsights // ignore: cast_nullable_to_non_nullable
as ResearchInsightsModel?,followUpDue: freezed == followUpDue ? _self.followUpDue : followUpDue // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,followUpDueCount: freezed == followUpDueCount ? _self.followUpDueCount : followUpDueCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of HomeDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeekRecapModelCopyWith<$Res>? get weekRecap {
    if (_self.weekRecap == null) {
    return null;
  }

  return $WeekRecapModelCopyWith<$Res>(_self.weekRecap!, (value) {
    return _then(_self.copyWith(weekRecap: value));
  });
}/// Create a copy of HomeDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ResearchInsightsModelCopyWith<$Res>? get researchInsights {
    if (_self.researchInsights == null) {
    return null;
  }

  return $ResearchInsightsModelCopyWith<$Res>(_self.researchInsights!, (value) {
    return _then(_self.copyWith(researchInsights: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeDataModelResponse].
extension HomeDataModelResponsePatterns on HomeDataModelResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeDataModelResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeDataModelResponse value)  $default,){
final _that = this;
switch (_that) {
case _HomeDataModelResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeDataModelResponse value)?  $default,){
final _that = this;
switch (_that) {
case _HomeDataModelResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'all_patients')  List<PatientHomeDataModel>? allPatients, @JsonKey(name: 'current_patient')  List<PatientHomeDataModel>? currentPatients,  List<DoctorModel>? topDoctors,  List<DoctorModel>? pendingSyndicateCard,  List<PostModel>? posts, @JsonKey(name: 'feed_posts')  List<PostCommunityModel>? feeds, @JsonKey(name: 'trending_hashtags')  List<TrendModel>? trendsHashtags, @JsonKey(name: 'latest_groups')  List<GroupModel>? latestGroups, @JsonKey(name: 'pending_outcomes')  List<PatientHomeDataModel>? pendingOutcomes, @JsonKey(name: 'drafts')  List<PatientHomeDataModel>? drafts, @JsonKey(name: 'pending_consultations')  List<GetCurrentDoctorConsultationModelResponse>? pendingConsultations,  List<HomeActivityModel>? activity, @JsonKey(name: 'week_recap')  WeekRecapModel? weekRecap, @JsonKey(name: 'research_insights')  ResearchInsightsModel? researchInsights, @JsonKey(name: 'follow_up_due')  List<PatientHomeDataModel>? followUpDue, @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson)  int? followUpDueCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeDataModelResponse() when $default != null:
return $default(_that.allPatients,_that.currentPatients,_that.topDoctors,_that.pendingSyndicateCard,_that.posts,_that.feeds,_that.trendsHashtags,_that.latestGroups,_that.pendingOutcomes,_that.drafts,_that.pendingConsultations,_that.activity,_that.weekRecap,_that.researchInsights,_that.followUpDue,_that.followUpDueCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'all_patients')  List<PatientHomeDataModel>? allPatients, @JsonKey(name: 'current_patient')  List<PatientHomeDataModel>? currentPatients,  List<DoctorModel>? topDoctors,  List<DoctorModel>? pendingSyndicateCard,  List<PostModel>? posts, @JsonKey(name: 'feed_posts')  List<PostCommunityModel>? feeds, @JsonKey(name: 'trending_hashtags')  List<TrendModel>? trendsHashtags, @JsonKey(name: 'latest_groups')  List<GroupModel>? latestGroups, @JsonKey(name: 'pending_outcomes')  List<PatientHomeDataModel>? pendingOutcomes, @JsonKey(name: 'drafts')  List<PatientHomeDataModel>? drafts, @JsonKey(name: 'pending_consultations')  List<GetCurrentDoctorConsultationModelResponse>? pendingConsultations,  List<HomeActivityModel>? activity, @JsonKey(name: 'week_recap')  WeekRecapModel? weekRecap, @JsonKey(name: 'research_insights')  ResearchInsightsModel? researchInsights, @JsonKey(name: 'follow_up_due')  List<PatientHomeDataModel>? followUpDue, @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson)  int? followUpDueCount)  $default,) {final _that = this;
switch (_that) {
case _HomeDataModelResponse():
return $default(_that.allPatients,_that.currentPatients,_that.topDoctors,_that.pendingSyndicateCard,_that.posts,_that.feeds,_that.trendsHashtags,_that.latestGroups,_that.pendingOutcomes,_that.drafts,_that.pendingConsultations,_that.activity,_that.weekRecap,_that.researchInsights,_that.followUpDue,_that.followUpDueCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'all_patients')  List<PatientHomeDataModel>? allPatients, @JsonKey(name: 'current_patient')  List<PatientHomeDataModel>? currentPatients,  List<DoctorModel>? topDoctors,  List<DoctorModel>? pendingSyndicateCard,  List<PostModel>? posts, @JsonKey(name: 'feed_posts')  List<PostCommunityModel>? feeds, @JsonKey(name: 'trending_hashtags')  List<TrendModel>? trendsHashtags, @JsonKey(name: 'latest_groups')  List<GroupModel>? latestGroups, @JsonKey(name: 'pending_outcomes')  List<PatientHomeDataModel>? pendingOutcomes, @JsonKey(name: 'drafts')  List<PatientHomeDataModel>? drafts, @JsonKey(name: 'pending_consultations')  List<GetCurrentDoctorConsultationModelResponse>? pendingConsultations,  List<HomeActivityModel>? activity, @JsonKey(name: 'week_recap')  WeekRecapModel? weekRecap, @JsonKey(name: 'research_insights')  ResearchInsightsModel? researchInsights, @JsonKey(name: 'follow_up_due')  List<PatientHomeDataModel>? followUpDue, @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson)  int? followUpDueCount)?  $default,) {final _that = this;
switch (_that) {
case _HomeDataModelResponse() when $default != null:
return $default(_that.allPatients,_that.currentPatients,_that.topDoctors,_that.pendingSyndicateCard,_that.posts,_that.feeds,_that.trendsHashtags,_that.latestGroups,_that.pendingOutcomes,_that.drafts,_that.pendingConsultations,_that.activity,_that.weekRecap,_that.researchInsights,_that.followUpDue,_that.followUpDueCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeDataModelResponse implements HomeDataModelResponse {
  const _HomeDataModelResponse({@JsonKey(name: 'all_patients')  List<PatientHomeDataModel>? allPatients, @JsonKey(name: 'current_patient')  List<PatientHomeDataModel>? currentPatients,  List<DoctorModel>? topDoctors,  List<DoctorModel>? pendingSyndicateCard,  List<PostModel>? posts, @JsonKey(name: 'feed_posts')  List<PostCommunityModel>? feeds, @JsonKey(name: 'trending_hashtags')  List<TrendModel>? trendsHashtags, @JsonKey(name: 'latest_groups')  List<GroupModel>? latestGroups, @JsonKey(name: 'pending_outcomes')  List<PatientHomeDataModel>? pendingOutcomes, @JsonKey(name: 'drafts')  List<PatientHomeDataModel>? drafts, @JsonKey(name: 'pending_consultations')  List<GetCurrentDoctorConsultationModelResponse>? pendingConsultations,  List<HomeActivityModel>? activity, @JsonKey(name: 'week_recap') this.weekRecap, @JsonKey(name: 'research_insights') this.researchInsights, @JsonKey(name: 'follow_up_due')  List<PatientHomeDataModel>? followUpDue, @JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) this.followUpDueCount}): _allPatients = allPatients,_currentPatients = currentPatients,_topDoctors = topDoctors,_pendingSyndicateCard = pendingSyndicateCard,_posts = posts,_feeds = feeds,_trendsHashtags = trendsHashtags,_latestGroups = latestGroups,_pendingOutcomes = pendingOutcomes,_drafts = drafts,_pendingConsultations = pendingConsultations,_activity = activity,_followUpDue = followUpDue;
  factory _HomeDataModelResponse.fromJson(Map<String, dynamic> json) => _$HomeDataModelResponseFromJson(json);

 final  List<PatientHomeDataModel>? _allPatients;
@override@JsonKey(name: 'all_patients') List<PatientHomeDataModel>? get allPatients {
  final value = _allPatients;
  if (value == null) return null;
  if (_allPatients is EqualUnmodifiableListView) return _allPatients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PatientHomeDataModel>? _currentPatients;
@override@JsonKey(name: 'current_patient') List<PatientHomeDataModel>? get currentPatients {
  final value = _currentPatients;
  if (value == null) return null;
  if (_currentPatients is EqualUnmodifiableListView) return _currentPatients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<DoctorModel>? _topDoctors;
@override List<DoctorModel>? get topDoctors {
  final value = _topDoctors;
  if (value == null) return null;
  if (_topDoctors is EqualUnmodifiableListView) return _topDoctors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<DoctorModel>? _pendingSyndicateCard;
@override List<DoctorModel>? get pendingSyndicateCard {
  final value = _pendingSyndicateCard;
  if (value == null) return null;
  if (_pendingSyndicateCard is EqualUnmodifiableListView) return _pendingSyndicateCard;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PostModel>? _posts;
@override List<PostModel>? get posts {
  final value = _posts;
  if (value == null) return null;
  if (_posts is EqualUnmodifiableListView) return _posts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PostCommunityModel>? _feeds;
@override@JsonKey(name: 'feed_posts') List<PostCommunityModel>? get feeds {
  final value = _feeds;
  if (value == null) return null;
  if (_feeds is EqualUnmodifiableListView) return _feeds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<TrendModel>? _trendsHashtags;
@override@JsonKey(name: 'trending_hashtags') List<TrendModel>? get trendsHashtags {
  final value = _trendsHashtags;
  if (value == null) return null;
  if (_trendsHashtags is EqualUnmodifiableListView) return _trendsHashtags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<GroupModel>? _latestGroups;
@override@JsonKey(name: 'latest_groups') List<GroupModel>? get latestGroups {
  final value = _latestGroups;
  if (value == null) return null;
  if (_latestGroups is EqualUnmodifiableListView) return _latestGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<PatientHomeDataModel>? _pendingOutcomes;
@override@JsonKey(name: 'pending_outcomes') List<PatientHomeDataModel>? get pendingOutcomes {
  final value = _pendingOutcomes;
  if (value == null) return null;
  if (_pendingOutcomes is EqualUnmodifiableListView) return _pendingOutcomes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Dedicated draft patients when the API provides them; otherwise derive
/// from [currentPatients] where submit_status is not true.
 final  List<PatientHomeDataModel>? _drafts;
/// Dedicated draft patients when the API provides them; otherwise derive
/// from [currentPatients] where submit_status is not true.
@override@JsonKey(name: 'drafts') List<PatientHomeDataModel>? get drafts {
  final value = _drafts;
  if (value == null) return null;
  if (_drafts is EqualUnmodifiableListView) return _drafts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<GetCurrentDoctorConsultationModelResponse>? _pendingConsultations;
@override@JsonKey(name: 'pending_consultations') List<GetCurrentDoctorConsultationModelResponse>? get pendingConsultations {
  final value = _pendingConsultations;
  if (value == null) return null;
  if (_pendingConsultations is EqualUnmodifiableListView) return _pendingConsultations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<HomeActivityModel>? _activity;
@override List<HomeActivityModel>? get activity {
  final value = _activity;
  if (value == null) return null;
  if (_activity is EqualUnmodifiableListView) return _activity;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'week_recap') final  WeekRecapModel? weekRecap;
@override@JsonKey(name: 'research_insights') final  ResearchInsightsModel? researchInsights;
/// v4: cases whose 3-month follow-up is due (absent on v3).
 final  List<PatientHomeDataModel>? _followUpDue;
/// v4: cases whose 3-month follow-up is due (absent on v3).
@override@JsonKey(name: 'follow_up_due') List<PatientHomeDataModel>? get followUpDue {
  final value = _followUpDue;
  if (value == null) return null;
  if (_followUpDue is EqualUnmodifiableListView) return _followUpDue;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) final  int? followUpDueCount;

/// Create a copy of HomeDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeDataModelResponseCopyWith<_HomeDataModelResponse> get copyWith => __$HomeDataModelResponseCopyWithImpl<_HomeDataModelResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeDataModelResponseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeDataModelResponse&&const DeepCollectionEquality().equals(other.allPatients, _allPatients)&&const DeepCollectionEquality().equals(other.currentPatients, _currentPatients)&&const DeepCollectionEquality().equals(other.topDoctors, _topDoctors)&&const DeepCollectionEquality().equals(other.pendingSyndicateCard, _pendingSyndicateCard)&&const DeepCollectionEquality().equals(other.posts, _posts)&&const DeepCollectionEquality().equals(other.feeds, _feeds)&&const DeepCollectionEquality().equals(other.trendsHashtags, _trendsHashtags)&&const DeepCollectionEquality().equals(other.latestGroups, _latestGroups)&&const DeepCollectionEquality().equals(other.pendingOutcomes, _pendingOutcomes)&&const DeepCollectionEquality().equals(other.drafts, _drafts)&&const DeepCollectionEquality().equals(other.pendingConsultations, _pendingConsultations)&&const DeepCollectionEquality().equals(other.activity, _activity)&&(identical(other.weekRecap, weekRecap) || other.weekRecap == weekRecap)&&(identical(other.researchInsights, researchInsights) || other.researchInsights == researchInsights)&&const DeepCollectionEquality().equals(other.followUpDue, _followUpDue)&&(identical(other.followUpDueCount, followUpDueCount) || other.followUpDueCount == followUpDueCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_allPatients),const DeepCollectionEquality().hash(_currentPatients),const DeepCollectionEquality().hash(_topDoctors),const DeepCollectionEquality().hash(_pendingSyndicateCard),const DeepCollectionEquality().hash(_posts),const DeepCollectionEquality().hash(_feeds),const DeepCollectionEquality().hash(_trendsHashtags),const DeepCollectionEquality().hash(_latestGroups),const DeepCollectionEquality().hash(_pendingOutcomes),const DeepCollectionEquality().hash(_drafts),const DeepCollectionEquality().hash(_pendingConsultations),const DeepCollectionEquality().hash(_activity),weekRecap,researchInsights,const DeepCollectionEquality().hash(_followUpDue),followUpDueCount);
}

@override
String toString() {
    return 'HomeDataModelResponse(allPatients: $allPatients, currentPatients: $currentPatients, topDoctors: $topDoctors, pendingSyndicateCard: $pendingSyndicateCard, posts: $posts, feeds: $feeds, trendsHashtags: $trendsHashtags, latestGroups: $latestGroups, pendingOutcomes: $pendingOutcomes, drafts: $drafts, pendingConsultations: $pendingConsultations, activity: $activity, weekRecap: $weekRecap, researchInsights: $researchInsights, followUpDue: $followUpDue, followUpDueCount: $followUpDueCount)';
}


}

/// @nodoc
abstract mixin class _$HomeDataModelResponseCopyWith<$Res> implements $HomeDataModelResponseCopyWith<$Res> {
  factory _$HomeDataModelResponseCopyWith(_HomeDataModelResponse value, $Res Function(_HomeDataModelResponse) _then) = __$HomeDataModelResponseCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'all_patients') List<PatientHomeDataModel>? allPatients,@JsonKey(name: 'current_patient') List<PatientHomeDataModel>? currentPatients, List<DoctorModel>? topDoctors, List<DoctorModel>? pendingSyndicateCard, List<PostModel>? posts,@JsonKey(name: 'feed_posts') List<PostCommunityModel>? feeds,@JsonKey(name: 'trending_hashtags') List<TrendModel>? trendsHashtags,@JsonKey(name: 'latest_groups') List<GroupModel>? latestGroups,@JsonKey(name: 'pending_outcomes') List<PatientHomeDataModel>? pendingOutcomes,@JsonKey(name: 'drafts') List<PatientHomeDataModel>? drafts,@JsonKey(name: 'pending_consultations') List<GetCurrentDoctorConsultationModelResponse>? pendingConsultations, List<HomeActivityModel>? activity,@JsonKey(name: 'week_recap') WeekRecapModel? weekRecap,@JsonKey(name: 'research_insights') ResearchInsightsModel? researchInsights,@JsonKey(name: 'follow_up_due') List<PatientHomeDataModel>? followUpDue,@JsonKey(name: 'follow_up_due_count', fromJson: _flexibleIntFromJson) int? followUpDueCount
});


@override $WeekRecapModelCopyWith<$Res>? get weekRecap;@override $ResearchInsightsModelCopyWith<$Res>? get researchInsights;

}
/// @nodoc
class __$HomeDataModelResponseCopyWithImpl<$Res>
    implements _$HomeDataModelResponseCopyWith<$Res> {
  __$HomeDataModelResponseCopyWithImpl(this._self, this._then);

  final _HomeDataModelResponse _self;
  final $Res Function(_HomeDataModelResponse) _then;

/// Create a copy of HomeDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? allPatients = freezed,Object? currentPatients = freezed,Object? topDoctors = freezed,Object? pendingSyndicateCard = freezed,Object? posts = freezed,Object? feeds = freezed,Object? trendsHashtags = freezed,Object? latestGroups = freezed,Object? pendingOutcomes = freezed,Object? drafts = freezed,Object? pendingConsultations = freezed,Object? activity = freezed,Object? weekRecap = freezed,Object? researchInsights = freezed,Object? followUpDue = freezed,Object? followUpDueCount = freezed,}) {
  return _then(_HomeDataModelResponse(
allPatients: freezed == allPatients ? _self._allPatients : allPatients // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,currentPatients: freezed == currentPatients ? _self._currentPatients : currentPatients // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,topDoctors: freezed == topDoctors ? _self._topDoctors : topDoctors // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,pendingSyndicateCard: freezed == pendingSyndicateCard ? _self._pendingSyndicateCard : pendingSyndicateCard // ignore: cast_nullable_to_non_nullable
as List<DoctorModel>?,posts: freezed == posts ? _self._posts : posts // ignore: cast_nullable_to_non_nullable
as List<PostModel>?,feeds: freezed == feeds ? _self._feeds : feeds // ignore: cast_nullable_to_non_nullable
as List<PostCommunityModel>?,trendsHashtags: freezed == trendsHashtags ? _self._trendsHashtags : trendsHashtags // ignore: cast_nullable_to_non_nullable
as List<TrendModel>?,latestGroups: freezed == latestGroups ? _self._latestGroups : latestGroups // ignore: cast_nullable_to_non_nullable
as List<GroupModel>?,pendingOutcomes: freezed == pendingOutcomes ? _self._pendingOutcomes : pendingOutcomes // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,drafts: freezed == drafts ? _self._drafts : drafts // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,pendingConsultations: freezed == pendingConsultations ? _self._pendingConsultations : pendingConsultations // ignore: cast_nullable_to_non_nullable
as List<GetCurrentDoctorConsultationModelResponse>?,activity: freezed == activity ? _self._activity : activity // ignore: cast_nullable_to_non_nullable
as List<HomeActivityModel>?,weekRecap: freezed == weekRecap ? _self.weekRecap : weekRecap // ignore: cast_nullable_to_non_nullable
as WeekRecapModel?,researchInsights: freezed == researchInsights ? _self.researchInsights : researchInsights // ignore: cast_nullable_to_non_nullable
as ResearchInsightsModel?,followUpDue: freezed == followUpDue ? _self._followUpDue : followUpDue // ignore: cast_nullable_to_non_nullable
as List<PatientHomeDataModel>?,followUpDueCount: freezed == followUpDueCount ? _self.followUpDueCount : followUpDueCount // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of HomeDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WeekRecapModelCopyWith<$Res>? get weekRecap {
    if (_self.weekRecap == null) {
    return null;
  }

  return $WeekRecapModelCopyWith<$Res>(_self.weekRecap!, (value) {
    return _then(_self.copyWith(weekRecap: value));
  });
}/// Create a copy of HomeDataModelResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ResearchInsightsModelCopyWith<$Res>? get researchInsights {
    if (_self.researchInsights == null) {
    return null;
  }

  return $ResearchInsightsModelCopyWith<$Res>(_self.researchInsights!, (value) {
    return _then(_self.copyWith(researchInsights: value));
  });
}
}


/// @nodoc
mixin _$ResearchInsightsModel {

 ResearchPopulationModel? get population;@JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson) num? get akiIncidencePct;@JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson) num? get akiIncidenceDeltaPct;@JsonKey(name: 'most_common_cause') String? get mostCommonCause;@JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson) num? get mostCommonCausePct;@JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson) num? get avgEgfrAtAdmission;@JsonKey(name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson) num? get avgEgfrAtAdmissionDelta;@JsonKey(name: 'computed_at') String? get computedAt;
/// Create a copy of ResearchInsightsModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResearchInsightsModelCopyWith<ResearchInsightsModel> get copyWith => _$ResearchInsightsModelCopyWithImpl<ResearchInsightsModel>(this as ResearchInsightsModel, _$identity);

  /// Serializes this ResearchInsightsModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ResearchInsightsModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResearchInsightsModel&&(identical(other.population, _this.population) || other.population == _this.population)&&(identical(other.akiIncidencePct, _this.akiIncidencePct) || other.akiIncidencePct == _this.akiIncidencePct)&&(identical(other.akiIncidenceDeltaPct, _this.akiIncidenceDeltaPct) || other.akiIncidenceDeltaPct == _this.akiIncidenceDeltaPct)&&(identical(other.mostCommonCause, _this.mostCommonCause) || other.mostCommonCause == _this.mostCommonCause)&&(identical(other.mostCommonCausePct, _this.mostCommonCausePct) || other.mostCommonCausePct == _this.mostCommonCausePct)&&(identical(other.avgEgfrAtAdmission, _this.avgEgfrAtAdmission) || other.avgEgfrAtAdmission == _this.avgEgfrAtAdmission)&&(identical(other.avgEgfrAtAdmissionDelta, _this.avgEgfrAtAdmissionDelta) || other.avgEgfrAtAdmissionDelta == _this.avgEgfrAtAdmissionDelta)&&(identical(other.computedAt, _this.computedAt) || other.computedAt == _this.computedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ResearchInsightsModel;
  return Object.hash(runtimeType,_this.population,_this.akiIncidencePct,_this.akiIncidenceDeltaPct,_this.mostCommonCause,_this.mostCommonCausePct,_this.avgEgfrAtAdmission,_this.avgEgfrAtAdmissionDelta,_this.computedAt);
}

@override
String toString() {
  final _this = this as ResearchInsightsModel;
  return 'ResearchInsightsModel(population: ${_this.population}, akiIncidencePct: ${_this.akiIncidencePct}, akiIncidenceDeltaPct: ${_this.akiIncidenceDeltaPct}, mostCommonCause: ${_this.mostCommonCause}, mostCommonCausePct: ${_this.mostCommonCausePct}, avgEgfrAtAdmission: ${_this.avgEgfrAtAdmission}, avgEgfrAtAdmissionDelta: ${_this.avgEgfrAtAdmissionDelta}, computedAt: ${_this.computedAt})';
}


}

/// @nodoc
abstract mixin class $ResearchInsightsModelCopyWith<$Res>  {
  factory $ResearchInsightsModelCopyWith(ResearchInsightsModel value, $Res Function(ResearchInsightsModel) _then) = _$ResearchInsightsModelCopyWithImpl;
@useResult
$Res call({
 ResearchPopulationModel? population,@JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson) num? akiIncidencePct,@JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson) num? akiIncidenceDeltaPct,@JsonKey(name: 'most_common_cause') String? mostCommonCause,@JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson) num? mostCommonCausePct,@JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson) num? avgEgfrAtAdmission,@JsonKey(name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson) num? avgEgfrAtAdmissionDelta,@JsonKey(name: 'computed_at') String? computedAt
});


$ResearchPopulationModelCopyWith<$Res>? get population;

}
/// @nodoc
class _$ResearchInsightsModelCopyWithImpl<$Res>
    implements $ResearchInsightsModelCopyWith<$Res> {
  _$ResearchInsightsModelCopyWithImpl(this._self, this._then);

  final ResearchInsightsModel _self;
  final $Res Function(ResearchInsightsModel) _then;

/// Create a copy of ResearchInsightsModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? population = freezed,Object? akiIncidencePct = freezed,Object? akiIncidenceDeltaPct = freezed,Object? mostCommonCause = freezed,Object? mostCommonCausePct = freezed,Object? avgEgfrAtAdmission = freezed,Object? avgEgfrAtAdmissionDelta = freezed,Object? computedAt = freezed,}) {
  return _then(ResearchInsightsModel(
population: freezed == population ? _self.population : population // ignore: cast_nullable_to_non_nullable
as ResearchPopulationModel?,akiIncidencePct: freezed == akiIncidencePct ? _self.akiIncidencePct : akiIncidencePct // ignore: cast_nullable_to_non_nullable
as num?,akiIncidenceDeltaPct: freezed == akiIncidenceDeltaPct ? _self.akiIncidenceDeltaPct : akiIncidenceDeltaPct // ignore: cast_nullable_to_non_nullable
as num?,mostCommonCause: freezed == mostCommonCause ? _self.mostCommonCause : mostCommonCause // ignore: cast_nullable_to_non_nullable
as String?,mostCommonCausePct: freezed == mostCommonCausePct ? _self.mostCommonCausePct : mostCommonCausePct // ignore: cast_nullable_to_non_nullable
as num?,avgEgfrAtAdmission: freezed == avgEgfrAtAdmission ? _self.avgEgfrAtAdmission : avgEgfrAtAdmission // ignore: cast_nullable_to_non_nullable
as num?,avgEgfrAtAdmissionDelta: freezed == avgEgfrAtAdmissionDelta ? _self.avgEgfrAtAdmissionDelta : avgEgfrAtAdmissionDelta // ignore: cast_nullable_to_non_nullable
as num?,computedAt: freezed == computedAt ? _self.computedAt : computedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of ResearchInsightsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ResearchPopulationModelCopyWith<$Res>? get population {
    if (_self.population == null) {
    return null;
  }

  return $ResearchPopulationModelCopyWith<$Res>(_self.population!, (value) {
    return _then(_self.copyWith(population: value));
  });
}
}


/// Adds pattern-matching-related methods to [ResearchInsightsModel].
extension ResearchInsightsModelPatterns on ResearchInsightsModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResearchInsightsModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResearchInsightsModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResearchInsightsModel value)  $default,){
final _that = this;
switch (_that) {
case _ResearchInsightsModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResearchInsightsModel value)?  $default,){
final _that = this;
switch (_that) {
case _ResearchInsightsModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ResearchPopulationModel? population, @JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson)  num? akiIncidencePct, @JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson)  num? akiIncidenceDeltaPct, @JsonKey(name: 'most_common_cause')  String? mostCommonCause, @JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson)  num? mostCommonCausePct, @JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson)  num? avgEgfrAtAdmission, @JsonKey(name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson)  num? avgEgfrAtAdmissionDelta, @JsonKey(name: 'computed_at')  String? computedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResearchInsightsModel() when $default != null:
return $default(_that.population,_that.akiIncidencePct,_that.akiIncidenceDeltaPct,_that.mostCommonCause,_that.mostCommonCausePct,_that.avgEgfrAtAdmission,_that.avgEgfrAtAdmissionDelta,_that.computedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ResearchPopulationModel? population, @JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson)  num? akiIncidencePct, @JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson)  num? akiIncidenceDeltaPct, @JsonKey(name: 'most_common_cause')  String? mostCommonCause, @JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson)  num? mostCommonCausePct, @JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson)  num? avgEgfrAtAdmission, @JsonKey(name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson)  num? avgEgfrAtAdmissionDelta, @JsonKey(name: 'computed_at')  String? computedAt)  $default,) {final _that = this;
switch (_that) {
case _ResearchInsightsModel():
return $default(_that.population,_that.akiIncidencePct,_that.akiIncidenceDeltaPct,_that.mostCommonCause,_that.mostCommonCausePct,_that.avgEgfrAtAdmission,_that.avgEgfrAtAdmissionDelta,_that.computedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ResearchPopulationModel? population, @JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson)  num? akiIncidencePct, @JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson)  num? akiIncidenceDeltaPct, @JsonKey(name: 'most_common_cause')  String? mostCommonCause, @JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson)  num? mostCommonCausePct, @JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson)  num? avgEgfrAtAdmission, @JsonKey(name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson)  num? avgEgfrAtAdmissionDelta, @JsonKey(name: 'computed_at')  String? computedAt)?  $default,) {final _that = this;
switch (_that) {
case _ResearchInsightsModel() when $default != null:
return $default(_that.population,_that.akiIncidencePct,_that.akiIncidenceDeltaPct,_that.mostCommonCause,_that.mostCommonCausePct,_that.avgEgfrAtAdmission,_that.avgEgfrAtAdmissionDelta,_that.computedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResearchInsightsModel implements ResearchInsightsModel {
  const _ResearchInsightsModel({this.population, @JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson) this.akiIncidencePct, @JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson) this.akiIncidenceDeltaPct, @JsonKey(name: 'most_common_cause') this.mostCommonCause, @JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson) this.mostCommonCausePct, @JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson) this.avgEgfrAtAdmission, @JsonKey(name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson) this.avgEgfrAtAdmissionDelta, @JsonKey(name: 'computed_at') this.computedAt});
  factory _ResearchInsightsModel.fromJson(Map<String, dynamic> json) => _$ResearchInsightsModelFromJson(json);

@override final  ResearchPopulationModel? population;
@override@JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson) final  num? akiIncidencePct;
@override@JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson) final  num? akiIncidenceDeltaPct;
@override@JsonKey(name: 'most_common_cause') final  String? mostCommonCause;
@override@JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson) final  num? mostCommonCausePct;
@override@JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson) final  num? avgEgfrAtAdmission;
@override@JsonKey(name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson) final  num? avgEgfrAtAdmissionDelta;
@override@JsonKey(name: 'computed_at') final  String? computedAt;

/// Create a copy of ResearchInsightsModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResearchInsightsModelCopyWith<_ResearchInsightsModel> get copyWith => __$ResearchInsightsModelCopyWithImpl<_ResearchInsightsModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResearchInsightsModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResearchInsightsModel&&(identical(other.population, population) || other.population == population)&&(identical(other.akiIncidencePct, akiIncidencePct) || other.akiIncidencePct == akiIncidencePct)&&(identical(other.akiIncidenceDeltaPct, akiIncidenceDeltaPct) || other.akiIncidenceDeltaPct == akiIncidenceDeltaPct)&&(identical(other.mostCommonCause, mostCommonCause) || other.mostCommonCause == mostCommonCause)&&(identical(other.mostCommonCausePct, mostCommonCausePct) || other.mostCommonCausePct == mostCommonCausePct)&&(identical(other.avgEgfrAtAdmission, avgEgfrAtAdmission) || other.avgEgfrAtAdmission == avgEgfrAtAdmission)&&(identical(other.avgEgfrAtAdmissionDelta, avgEgfrAtAdmissionDelta) || other.avgEgfrAtAdmissionDelta == avgEgfrAtAdmissionDelta)&&(identical(other.computedAt, computedAt) || other.computedAt == computedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,population,akiIncidencePct,akiIncidenceDeltaPct,mostCommonCause,mostCommonCausePct,avgEgfrAtAdmission,avgEgfrAtAdmissionDelta,computedAt);
}

@override
String toString() {
    return 'ResearchInsightsModel(population: $population, akiIncidencePct: $akiIncidencePct, akiIncidenceDeltaPct: $akiIncidenceDeltaPct, mostCommonCause: $mostCommonCause, mostCommonCausePct: $mostCommonCausePct, avgEgfrAtAdmission: $avgEgfrAtAdmission, avgEgfrAtAdmissionDelta: $avgEgfrAtAdmissionDelta, computedAt: $computedAt)';
}


}

/// @nodoc
abstract mixin class _$ResearchInsightsModelCopyWith<$Res> implements $ResearchInsightsModelCopyWith<$Res> {
  factory _$ResearchInsightsModelCopyWith(_ResearchInsightsModel value, $Res Function(_ResearchInsightsModel) _then) = __$ResearchInsightsModelCopyWithImpl;
@override @useResult
$Res call({
 ResearchPopulationModel? population,@JsonKey(name: 'aki_incidence_pct', fromJson: _flexibleNumFromJson) num? akiIncidencePct,@JsonKey(name: 'aki_incidence_delta_pct', fromJson: _flexibleNumFromJson) num? akiIncidenceDeltaPct,@JsonKey(name: 'most_common_cause') String? mostCommonCause,@JsonKey(name: 'most_common_cause_pct', fromJson: _flexibleNumFromJson) num? mostCommonCausePct,@JsonKey(name: 'avg_egfr_at_admission', fromJson: _flexibleNumFromJson) num? avgEgfrAtAdmission,@JsonKey(name: 'avg_egfr_at_admission_delta', fromJson: _flexibleNumFromJson) num? avgEgfrAtAdmissionDelta,@JsonKey(name: 'computed_at') String? computedAt
});


@override $ResearchPopulationModelCopyWith<$Res>? get population;

}
/// @nodoc
class __$ResearchInsightsModelCopyWithImpl<$Res>
    implements _$ResearchInsightsModelCopyWith<$Res> {
  __$ResearchInsightsModelCopyWithImpl(this._self, this._then);

  final _ResearchInsightsModel _self;
  final $Res Function(_ResearchInsightsModel) _then;

/// Create a copy of ResearchInsightsModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? population = freezed,Object? akiIncidencePct = freezed,Object? akiIncidenceDeltaPct = freezed,Object? mostCommonCause = freezed,Object? mostCommonCausePct = freezed,Object? avgEgfrAtAdmission = freezed,Object? avgEgfrAtAdmissionDelta = freezed,Object? computedAt = freezed,}) {
  return _then(_ResearchInsightsModel(
population: freezed == population ? _self.population : population // ignore: cast_nullable_to_non_nullable
as ResearchPopulationModel?,akiIncidencePct: freezed == akiIncidencePct ? _self.akiIncidencePct : akiIncidencePct // ignore: cast_nullable_to_non_nullable
as num?,akiIncidenceDeltaPct: freezed == akiIncidenceDeltaPct ? _self.akiIncidenceDeltaPct : akiIncidenceDeltaPct // ignore: cast_nullable_to_non_nullable
as num?,mostCommonCause: freezed == mostCommonCause ? _self.mostCommonCause : mostCommonCause // ignore: cast_nullable_to_non_nullable
as String?,mostCommonCausePct: freezed == mostCommonCausePct ? _self.mostCommonCausePct : mostCommonCausePct // ignore: cast_nullable_to_non_nullable
as num?,avgEgfrAtAdmission: freezed == avgEgfrAtAdmission ? _self.avgEgfrAtAdmission : avgEgfrAtAdmission // ignore: cast_nullable_to_non_nullable
as num?,avgEgfrAtAdmissionDelta: freezed == avgEgfrAtAdmissionDelta ? _self.avgEgfrAtAdmissionDelta : avgEgfrAtAdmissionDelta // ignore: cast_nullable_to_non_nullable
as num?,computedAt: freezed == computedAt ? _self.computedAt : computedAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of ResearchInsightsModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ResearchPopulationModelCopyWith<$Res>? get population {
    if (_self.population == null) {
    return null;
  }

  return $ResearchPopulationModelCopyWith<$Res>(_self.population!, (value) {
    return _then(_self.copyWith(population: value));
  });
}
}


/// @nodoc
mixin _$ResearchPopulationModel {

@JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson) num? get patientCount;@JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson) num? get hospitalCount;
/// Create a copy of ResearchPopulationModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResearchPopulationModelCopyWith<ResearchPopulationModel> get copyWith => _$ResearchPopulationModelCopyWithImpl<ResearchPopulationModel>(this as ResearchPopulationModel, _$identity);

  /// Serializes this ResearchPopulationModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ResearchPopulationModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResearchPopulationModel&&(identical(other.patientCount, _this.patientCount) || other.patientCount == _this.patientCount)&&(identical(other.hospitalCount, _this.hospitalCount) || other.hospitalCount == _this.hospitalCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ResearchPopulationModel;
  return Object.hash(runtimeType,_this.patientCount,_this.hospitalCount);
}

@override
String toString() {
  final _this = this as ResearchPopulationModel;
  return 'ResearchPopulationModel(patientCount: ${_this.patientCount}, hospitalCount: ${_this.hospitalCount})';
}


}

/// @nodoc
abstract mixin class $ResearchPopulationModelCopyWith<$Res>  {
  factory $ResearchPopulationModelCopyWith(ResearchPopulationModel value, $Res Function(ResearchPopulationModel) _then) = _$ResearchPopulationModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson) num? patientCount,@JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson) num? hospitalCount
});




}
/// @nodoc
class _$ResearchPopulationModelCopyWithImpl<$Res>
    implements $ResearchPopulationModelCopyWith<$Res> {
  _$ResearchPopulationModelCopyWithImpl(this._self, this._then);

  final ResearchPopulationModel _self;
  final $Res Function(ResearchPopulationModel) _then;

/// Create a copy of ResearchPopulationModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientCount = freezed,Object? hospitalCount = freezed,}) {
  return _then(ResearchPopulationModel(
patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as num?,hospitalCount: freezed == hospitalCount ? _self.hospitalCount : hospitalCount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}

}


/// Adds pattern-matching-related methods to [ResearchPopulationModel].
extension ResearchPopulationModelPatterns on ResearchPopulationModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResearchPopulationModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResearchPopulationModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResearchPopulationModel value)  $default,){
final _that = this;
switch (_that) {
case _ResearchPopulationModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResearchPopulationModel value)?  $default,){
final _that = this;
switch (_that) {
case _ResearchPopulationModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson)  num? patientCount, @JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson)  num? hospitalCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResearchPopulationModel() when $default != null:
return $default(_that.patientCount,_that.hospitalCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson)  num? patientCount, @JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson)  num? hospitalCount)  $default,) {final _that = this;
switch (_that) {
case _ResearchPopulationModel():
return $default(_that.patientCount,_that.hospitalCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson)  num? patientCount, @JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson)  num? hospitalCount)?  $default,) {final _that = this;
switch (_that) {
case _ResearchPopulationModel() when $default != null:
return $default(_that.patientCount,_that.hospitalCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ResearchPopulationModel implements ResearchPopulationModel {
  const _ResearchPopulationModel({@JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson) this.patientCount, @JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson) this.hospitalCount});
  factory _ResearchPopulationModel.fromJson(Map<String, dynamic> json) => _$ResearchPopulationModelFromJson(json);

@override@JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson) final  num? patientCount;
@override@JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson) final  num? hospitalCount;

/// Create a copy of ResearchPopulationModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResearchPopulationModelCopyWith<_ResearchPopulationModel> get copyWith => __$ResearchPopulationModelCopyWithImpl<_ResearchPopulationModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ResearchPopulationModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResearchPopulationModel&&(identical(other.patientCount, patientCount) || other.patientCount == patientCount)&&(identical(other.hospitalCount, hospitalCount) || other.hospitalCount == hospitalCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,patientCount,hospitalCount);
}

@override
String toString() {
    return 'ResearchPopulationModel(patientCount: $patientCount, hospitalCount: $hospitalCount)';
}


}

/// @nodoc
abstract mixin class _$ResearchPopulationModelCopyWith<$Res> implements $ResearchPopulationModelCopyWith<$Res> {
  factory _$ResearchPopulationModelCopyWith(_ResearchPopulationModel value, $Res Function(_ResearchPopulationModel) _then) = __$ResearchPopulationModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'patient_count', fromJson: _flexibleNumFromJson) num? patientCount,@JsonKey(name: 'hospital_count', fromJson: _flexibleNumFromJson) num? hospitalCount
});




}
/// @nodoc
class __$ResearchPopulationModelCopyWithImpl<$Res>
    implements _$ResearchPopulationModelCopyWith<$Res> {
  __$ResearchPopulationModelCopyWithImpl(this._self, this._then);

  final _ResearchPopulationModel _self;
  final $Res Function(_ResearchPopulationModel) _then;

/// Create a copy of ResearchPopulationModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientCount = freezed,Object? hospitalCount = freezed,}) {
  return _then(_ResearchPopulationModel(
patientCount: freezed == patientCount ? _self.patientCount : patientCount // ignore: cast_nullable_to_non_nullable
as num?,hospitalCount: freezed == hospitalCount ? _self.hospitalCount : hospitalCount // ignore: cast_nullable_to_non_nullable
as num?,
  ));
}


}


/// @nodoc
mixin _$WeekRecapModel {

 String? get from; String? get to;@JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson) int? get patientsAdded;@JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson) int? get allPatientsAdded;@JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson) int? get outcomesSubmitted;@JsonKey(name: 'points_earned', readValue: _readPointsEarned, fromJson: _flexibleIntFromJson) int? get pointsEarned;
/// Create a copy of WeekRecapModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WeekRecapModelCopyWith<WeekRecapModel> get copyWith => _$WeekRecapModelCopyWithImpl<WeekRecapModel>(this as WeekRecapModel, _$identity);

  /// Serializes this WeekRecapModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WeekRecapModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WeekRecapModel&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.patientsAdded, _this.patientsAdded) || other.patientsAdded == _this.patientsAdded)&&(identical(other.allPatientsAdded, _this.allPatientsAdded) || other.allPatientsAdded == _this.allPatientsAdded)&&(identical(other.outcomesSubmitted, _this.outcomesSubmitted) || other.outcomesSubmitted == _this.outcomesSubmitted)&&(identical(other.pointsEarned, _this.pointsEarned) || other.pointsEarned == _this.pointsEarned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WeekRecapModel;
  return Object.hash(runtimeType,_this.from,_this.to,_this.patientsAdded,_this.allPatientsAdded,_this.outcomesSubmitted,_this.pointsEarned);
}

@override
String toString() {
  final _this = this as WeekRecapModel;
  return 'WeekRecapModel(from: ${_this.from}, to: ${_this.to}, patientsAdded: ${_this.patientsAdded}, allPatientsAdded: ${_this.allPatientsAdded}, outcomesSubmitted: ${_this.outcomesSubmitted}, pointsEarned: ${_this.pointsEarned})';
}


}

/// @nodoc
abstract mixin class $WeekRecapModelCopyWith<$Res>  {
  factory $WeekRecapModelCopyWith(WeekRecapModel value, $Res Function(WeekRecapModel) _then) = _$WeekRecapModelCopyWithImpl;
@useResult
$Res call({
 String? from, String? to,@JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson) int? patientsAdded,@JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson) int? allPatientsAdded,@JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson) int? outcomesSubmitted,@JsonKey(name: 'points_earned', readValue: _readPointsEarned, fromJson: _flexibleIntFromJson) int? pointsEarned
});




}
/// @nodoc
class _$WeekRecapModelCopyWithImpl<$Res>
    implements $WeekRecapModelCopyWith<$Res> {
  _$WeekRecapModelCopyWithImpl(this._self, this._then);

  final WeekRecapModel _self;
  final $Res Function(WeekRecapModel) _then;

/// Create a copy of WeekRecapModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = freezed,Object? to = freezed,Object? patientsAdded = freezed,Object? allPatientsAdded = freezed,Object? outcomesSubmitted = freezed,Object? pointsEarned = freezed,}) {
  return _then(WeekRecapModel(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String?,patientsAdded: freezed == patientsAdded ? _self.patientsAdded : patientsAdded // ignore: cast_nullable_to_non_nullable
as int?,allPatientsAdded: freezed == allPatientsAdded ? _self.allPatientsAdded : allPatientsAdded // ignore: cast_nullable_to_non_nullable
as int?,outcomesSubmitted: freezed == outcomesSubmitted ? _self.outcomesSubmitted : outcomesSubmitted // ignore: cast_nullable_to_non_nullable
as int?,pointsEarned: freezed == pointsEarned ? _self.pointsEarned : pointsEarned // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [WeekRecapModel].
extension WeekRecapModelPatterns on WeekRecapModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WeekRecapModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WeekRecapModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WeekRecapModel value)  $default,){
final _that = this;
switch (_that) {
case _WeekRecapModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WeekRecapModel value)?  $default,){
final _that = this;
switch (_that) {
case _WeekRecapModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? from,  String? to, @JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson)  int? patientsAdded, @JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson)  int? allPatientsAdded, @JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson)  int? outcomesSubmitted, @JsonKey(name: 'points_earned', readValue: _readPointsEarned, fromJson: _flexibleIntFromJson)  int? pointsEarned)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WeekRecapModel() when $default != null:
return $default(_that.from,_that.to,_that.patientsAdded,_that.allPatientsAdded,_that.outcomesSubmitted,_that.pointsEarned);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? from,  String? to, @JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson)  int? patientsAdded, @JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson)  int? allPatientsAdded, @JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson)  int? outcomesSubmitted, @JsonKey(name: 'points_earned', readValue: _readPointsEarned, fromJson: _flexibleIntFromJson)  int? pointsEarned)  $default,) {final _that = this;
switch (_that) {
case _WeekRecapModel():
return $default(_that.from,_that.to,_that.patientsAdded,_that.allPatientsAdded,_that.outcomesSubmitted,_that.pointsEarned);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? from,  String? to, @JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson)  int? patientsAdded, @JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson)  int? allPatientsAdded, @JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson)  int? outcomesSubmitted, @JsonKey(name: 'points_earned', readValue: _readPointsEarned, fromJson: _flexibleIntFromJson)  int? pointsEarned)?  $default,) {final _that = this;
switch (_that) {
case _WeekRecapModel() when $default != null:
return $default(_that.from,_that.to,_that.patientsAdded,_that.allPatientsAdded,_that.outcomesSubmitted,_that.pointsEarned);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WeekRecapModel implements WeekRecapModel {
  const _WeekRecapModel({this.from, this.to, @JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson) this.patientsAdded, @JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson) this.allPatientsAdded, @JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson) this.outcomesSubmitted, @JsonKey(name: 'points_earned', readValue: _readPointsEarned, fromJson: _flexibleIntFromJson) this.pointsEarned});
  factory _WeekRecapModel.fromJson(Map<String, dynamic> json) => _$WeekRecapModelFromJson(json);

@override final  String? from;
@override final  String? to;
@override@JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson) final  int? patientsAdded;
@override@JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson) final  int? allPatientsAdded;
@override@JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson) final  int? outcomesSubmitted;
@override@JsonKey(name: 'points_earned', readValue: _readPointsEarned, fromJson: _flexibleIntFromJson) final  int? pointsEarned;

/// Create a copy of WeekRecapModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WeekRecapModelCopyWith<_WeekRecapModel> get copyWith => __$WeekRecapModelCopyWithImpl<_WeekRecapModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WeekRecapModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WeekRecapModel&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.patientsAdded, patientsAdded) || other.patientsAdded == patientsAdded)&&(identical(other.allPatientsAdded, allPatientsAdded) || other.allPatientsAdded == allPatientsAdded)&&(identical(other.outcomesSubmitted, outcomesSubmitted) || other.outcomesSubmitted == outcomesSubmitted)&&(identical(other.pointsEarned, pointsEarned) || other.pointsEarned == pointsEarned));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,from,to,patientsAdded,allPatientsAdded,outcomesSubmitted,pointsEarned);
}

@override
String toString() {
    return 'WeekRecapModel(from: $from, to: $to, patientsAdded: $patientsAdded, allPatientsAdded: $allPatientsAdded, outcomesSubmitted: $outcomesSubmitted, pointsEarned: $pointsEarned)';
}


}

/// @nodoc
abstract mixin class _$WeekRecapModelCopyWith<$Res> implements $WeekRecapModelCopyWith<$Res> {
  factory _$WeekRecapModelCopyWith(_WeekRecapModel value, $Res Function(_WeekRecapModel) _then) = __$WeekRecapModelCopyWithImpl;
@override @useResult
$Res call({
 String? from, String? to,@JsonKey(name: 'patients_added', fromJson: _flexibleIntFromJson) int? patientsAdded,@JsonKey(name: 'all_patients_added', fromJson: _flexibleIntFromJson) int? allPatientsAdded,@JsonKey(name: 'outcomes_submitted', fromJson: _flexibleIntFromJson) int? outcomesSubmitted,@JsonKey(name: 'points_earned', readValue: _readPointsEarned, fromJson: _flexibleIntFromJson) int? pointsEarned
});




}
/// @nodoc
class __$WeekRecapModelCopyWithImpl<$Res>
    implements _$WeekRecapModelCopyWith<$Res> {
  __$WeekRecapModelCopyWithImpl(this._self, this._then);

  final _WeekRecapModel _self;
  final $Res Function(_WeekRecapModel) _then;

/// Create a copy of WeekRecapModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = freezed,Object? to = freezed,Object? patientsAdded = freezed,Object? allPatientsAdded = freezed,Object? outcomesSubmitted = freezed,Object? pointsEarned = freezed,}) {
  return _then(_WeekRecapModel(
from: freezed == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String?,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String?,patientsAdded: freezed == patientsAdded ? _self.patientsAdded : patientsAdded // ignore: cast_nullable_to_non_nullable
as int?,allPatientsAdded: freezed == allPatientsAdded ? _self.allPatientsAdded : allPatientsAdded // ignore: cast_nullable_to_non_nullable
as int?,outcomesSubmitted: freezed == outcomesSubmitted ? _self.outcomesSubmitted : outcomesSubmitted // ignore: cast_nullable_to_non_nullable
as int?,pointsEarned: freezed == pointsEarned ? _self.pointsEarned : pointsEarned // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PatientHomeDataModel {

 int? get id; String? get name; String? get hospital;@JsonKey(fromJson: _flexibleNumFromJson) num? get age;@JsonKey(fromJson: _flexibleNumFromJson) num? get egfr;@JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson) num? get egfrPrevious;@JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson) num? get egfrDelta;/// v4: the day of the last eGFR, and its creatinine (mg/dL).
@JsonKey(name: 'egfr_date') String? get egfrDate;@JsonKey(fromJson: _flexibleNumFromJson) num? get creatinine;/// v4 consultations: `male` / `female`, and the registries with their
/// recorded stage ("CKD · G4").
 String? get gender; List<String>? get registries;@JsonKey(fromJson: _flexibleNumFromJson) num? get bmi;@JsonKey(name: 'updated_at') String? get updatedAt; DoctorModel? get doctor; SectionHomeDataModel? get sections;@JsonKey(name: 'sections_completed') int? get sectionsCompleted;@JsonKey(name: 'sections_total') int? get sectionsTotal;@JsonKey(name: 'sections_last_updated_at') String? get sectionsLastUpdatedAt;@JsonKey(name: 'next_section') NextSectionModel? get nextSection;/// v4 completeness (absent on v3, so nothing new shows there).
@JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson) int? get missingCount;@JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson) bool? get minimumComplete;@JsonKey(name: 'percent', fromJson: _flexibleNumFromJson) num? get completenessPercent;@JsonKey(name: 'follow_up_date') String? get followUpDate;@JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson) bool? get followUpDue;
/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatientHomeDataModelCopyWith<PatientHomeDataModel> get copyWith => _$PatientHomeDataModelCopyWithImpl<PatientHomeDataModel>(this as PatientHomeDataModel, _$identity);

  /// Serializes this PatientHomeDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PatientHomeDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PatientHomeDataModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.hospital, _this.hospital) || other.hospital == _this.hospital)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.egfr, _this.egfr) || other.egfr == _this.egfr)&&(identical(other.egfrPrevious, _this.egfrPrevious) || other.egfrPrevious == _this.egfrPrevious)&&(identical(other.egfrDelta, _this.egfrDelta) || other.egfrDelta == _this.egfrDelta)&&(identical(other.egfrDate, _this.egfrDate) || other.egfrDate == _this.egfrDate)&&(identical(other.creatinine, _this.creatinine) || other.creatinine == _this.creatinine)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&const DeepCollectionEquality().equals(other.registries, _this.registries)&&(identical(other.bmi, _this.bmi) || other.bmi == _this.bmi)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.doctor, _this.doctor) || other.doctor == _this.doctor)&&(identical(other.sections, _this.sections) || other.sections == _this.sections)&&(identical(other.sectionsCompleted, _this.sectionsCompleted) || other.sectionsCompleted == _this.sectionsCompleted)&&(identical(other.sectionsTotal, _this.sectionsTotal) || other.sectionsTotal == _this.sectionsTotal)&&(identical(other.sectionsLastUpdatedAt, _this.sectionsLastUpdatedAt) || other.sectionsLastUpdatedAt == _this.sectionsLastUpdatedAt)&&(identical(other.nextSection, _this.nextSection) || other.nextSection == _this.nextSection)&&(identical(other.missingCount, _this.missingCount) || other.missingCount == _this.missingCount)&&(identical(other.minimumComplete, _this.minimumComplete) || other.minimumComplete == _this.minimumComplete)&&(identical(other.completenessPercent, _this.completenessPercent) || other.completenessPercent == _this.completenessPercent)&&(identical(other.followUpDate, _this.followUpDate) || other.followUpDate == _this.followUpDate)&&(identical(other.followUpDue, _this.followUpDue) || other.followUpDue == _this.followUpDue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PatientHomeDataModel;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.hospital,_this.age,_this.egfr,_this.egfrPrevious,_this.egfrDelta,_this.egfrDate,_this.creatinine,_this.gender,const DeepCollectionEquality().hash(_this.registries),_this.bmi,_this.updatedAt,_this.doctor,_this.sections,_this.sectionsCompleted,_this.sectionsTotal,_this.sectionsLastUpdatedAt,_this.nextSection,_this.missingCount,_this.minimumComplete,_this.completenessPercent,_this.followUpDate,_this.followUpDue]);
}

@override
String toString() {
  final _this = this as PatientHomeDataModel;
  return 'PatientHomeDataModel(id: ${_this.id}, name: ${_this.name}, hospital: ${_this.hospital}, age: ${_this.age}, egfr: ${_this.egfr}, egfrPrevious: ${_this.egfrPrevious}, egfrDelta: ${_this.egfrDelta}, egfrDate: ${_this.egfrDate}, creatinine: ${_this.creatinine}, gender: ${_this.gender}, registries: ${_this.registries}, bmi: ${_this.bmi}, updatedAt: ${_this.updatedAt}, doctor: ${_this.doctor}, sections: ${_this.sections}, sectionsCompleted: ${_this.sectionsCompleted}, sectionsTotal: ${_this.sectionsTotal}, sectionsLastUpdatedAt: ${_this.sectionsLastUpdatedAt}, nextSection: ${_this.nextSection}, missingCount: ${_this.missingCount}, minimumComplete: ${_this.minimumComplete}, completenessPercent: ${_this.completenessPercent}, followUpDate: ${_this.followUpDate}, followUpDue: ${_this.followUpDue})';
}


}

/// @nodoc
abstract mixin class $PatientHomeDataModelCopyWith<$Res>  {
  factory $PatientHomeDataModelCopyWith(PatientHomeDataModel value, $Res Function(PatientHomeDataModel) _then) = _$PatientHomeDataModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? name, String? hospital,@JsonKey(fromJson: _flexibleNumFromJson) num? age,@JsonKey(fromJson: _flexibleNumFromJson) num? egfr,@JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson) num? egfrPrevious,@JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson) num? egfrDelta,@JsonKey(name: 'egfr_date') String? egfrDate,@JsonKey(fromJson: _flexibleNumFromJson) num? creatinine, String? gender, List<String>? registries,@JsonKey(fromJson: _flexibleNumFromJson) num? bmi,@JsonKey(name: 'updated_at') String? updatedAt, DoctorModel? doctor, SectionHomeDataModel? sections,@JsonKey(name: 'sections_completed') int? sectionsCompleted,@JsonKey(name: 'sections_total') int? sectionsTotal,@JsonKey(name: 'sections_last_updated_at') String? sectionsLastUpdatedAt,@JsonKey(name: 'next_section') NextSectionModel? nextSection,@JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson) int? missingCount,@JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson) bool? minimumComplete,@JsonKey(name: 'percent', fromJson: _flexibleNumFromJson) num? completenessPercent,@JsonKey(name: 'follow_up_date') String? followUpDate,@JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson) bool? followUpDue
});


$DoctorModelCopyWith<$Res>? get doctor;$SectionHomeDataModelCopyWith<$Res>? get sections;$NextSectionModelCopyWith<$Res>? get nextSection;

}
/// @nodoc
class _$PatientHomeDataModelCopyWithImpl<$Res>
    implements $PatientHomeDataModelCopyWith<$Res> {
  _$PatientHomeDataModelCopyWithImpl(this._self, this._then);

  final PatientHomeDataModel _self;
  final $Res Function(PatientHomeDataModel) _then;

/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,Object? hospital = freezed,Object? age = freezed,Object? egfr = freezed,Object? egfrPrevious = freezed,Object? egfrDelta = freezed,Object? egfrDate = freezed,Object? creatinine = freezed,Object? gender = freezed,Object? registries = freezed,Object? bmi = freezed,Object? updatedAt = freezed,Object? doctor = freezed,Object? sections = freezed,Object? sectionsCompleted = freezed,Object? sectionsTotal = freezed,Object? sectionsLastUpdatedAt = freezed,Object? nextSection = freezed,Object? missingCount = freezed,Object? minimumComplete = freezed,Object? completenessPercent = freezed,Object? followUpDate = freezed,Object? followUpDue = freezed,}) {
  return _then(PatientHomeDataModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,hospital: freezed == hospital ? _self.hospital : hospital // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as num?,egfr: freezed == egfr ? _self.egfr : egfr // ignore: cast_nullable_to_non_nullable
as num?,egfrPrevious: freezed == egfrPrevious ? _self.egfrPrevious : egfrPrevious // ignore: cast_nullable_to_non_nullable
as num?,egfrDelta: freezed == egfrDelta ? _self.egfrDelta : egfrDelta // ignore: cast_nullable_to_non_nullable
as num?,egfrDate: freezed == egfrDate ? _self.egfrDate : egfrDate // ignore: cast_nullable_to_non_nullable
as String?,creatinine: freezed == creatinine ? _self.creatinine : creatinine // ignore: cast_nullable_to_non_nullable
as num?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,registries: freezed == registries ? _self.registries : registries // ignore: cast_nullable_to_non_nullable
as List<String>?,bmi: freezed == bmi ? _self.bmi : bmi // ignore: cast_nullable_to_non_nullable
as num?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,sections: freezed == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as SectionHomeDataModel?,sectionsCompleted: freezed == sectionsCompleted ? _self.sectionsCompleted : sectionsCompleted // ignore: cast_nullable_to_non_nullable
as int?,sectionsTotal: freezed == sectionsTotal ? _self.sectionsTotal : sectionsTotal // ignore: cast_nullable_to_non_nullable
as int?,sectionsLastUpdatedAt: freezed == sectionsLastUpdatedAt ? _self.sectionsLastUpdatedAt : sectionsLastUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,nextSection: freezed == nextSection ? _self.nextSection : nextSection // ignore: cast_nullable_to_non_nullable
as NextSectionModel?,missingCount: freezed == missingCount ? _self.missingCount : missingCount // ignore: cast_nullable_to_non_nullable
as int?,minimumComplete: freezed == minimumComplete ? _self.minimumComplete : minimumComplete // ignore: cast_nullable_to_non_nullable
as bool?,completenessPercent: freezed == completenessPercent ? _self.completenessPercent : completenessPercent // ignore: cast_nullable_to_non_nullable
as num?,followUpDate: freezed == followUpDate ? _self.followUpDate : followUpDate // ignore: cast_nullable_to_non_nullable
as String?,followUpDue: freezed == followUpDue ? _self.followUpDue : followUpDue // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get doctor {
    if (_self.doctor == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.doctor!, (value) {
    return _then(_self.copyWith(doctor: value));
  });
}/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SectionHomeDataModelCopyWith<$Res>? get sections {
    if (_self.sections == null) {
    return null;
  }

  return $SectionHomeDataModelCopyWith<$Res>(_self.sections!, (value) {
    return _then(_self.copyWith(sections: value));
  });
}/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NextSectionModelCopyWith<$Res>? get nextSection {
    if (_self.nextSection == null) {
    return null;
  }

  return $NextSectionModelCopyWith<$Res>(_self.nextSection!, (value) {
    return _then(_self.copyWith(nextSection: value));
  });
}
}


/// Adds pattern-matching-related methods to [PatientHomeDataModel].
extension PatientHomeDataModelPatterns on PatientHomeDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PatientHomeDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PatientHomeDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PatientHomeDataModel value)  $default,){
final _that = this;
switch (_that) {
case _PatientHomeDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PatientHomeDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _PatientHomeDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name,  String? hospital, @JsonKey(fromJson: _flexibleNumFromJson)  num? age, @JsonKey(fromJson: _flexibleNumFromJson)  num? egfr, @JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson)  num? egfrPrevious, @JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson)  num? egfrDelta, @JsonKey(name: 'egfr_date')  String? egfrDate, @JsonKey(fromJson: _flexibleNumFromJson)  num? creatinine,  String? gender,  List<String>? registries, @JsonKey(fromJson: _flexibleNumFromJson)  num? bmi, @JsonKey(name: 'updated_at')  String? updatedAt,  DoctorModel? doctor,  SectionHomeDataModel? sections, @JsonKey(name: 'sections_completed')  int? sectionsCompleted, @JsonKey(name: 'sections_total')  int? sectionsTotal, @JsonKey(name: 'sections_last_updated_at')  String? sectionsLastUpdatedAt, @JsonKey(name: 'next_section')  NextSectionModel? nextSection, @JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson)  int? missingCount, @JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson)  bool? minimumComplete, @JsonKey(name: 'percent', fromJson: _flexibleNumFromJson)  num? completenessPercent, @JsonKey(name: 'follow_up_date')  String? followUpDate, @JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson)  bool? followUpDue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PatientHomeDataModel() when $default != null:
return $default(_that.id,_that.name,_that.hospital,_that.age,_that.egfr,_that.egfrPrevious,_that.egfrDelta,_that.egfrDate,_that.creatinine,_that.gender,_that.registries,_that.bmi,_that.updatedAt,_that.doctor,_that.sections,_that.sectionsCompleted,_that.sectionsTotal,_that.sectionsLastUpdatedAt,_that.nextSection,_that.missingCount,_that.minimumComplete,_that.completenessPercent,_that.followUpDate,_that.followUpDue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name,  String? hospital, @JsonKey(fromJson: _flexibleNumFromJson)  num? age, @JsonKey(fromJson: _flexibleNumFromJson)  num? egfr, @JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson)  num? egfrPrevious, @JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson)  num? egfrDelta, @JsonKey(name: 'egfr_date')  String? egfrDate, @JsonKey(fromJson: _flexibleNumFromJson)  num? creatinine,  String? gender,  List<String>? registries, @JsonKey(fromJson: _flexibleNumFromJson)  num? bmi, @JsonKey(name: 'updated_at')  String? updatedAt,  DoctorModel? doctor,  SectionHomeDataModel? sections, @JsonKey(name: 'sections_completed')  int? sectionsCompleted, @JsonKey(name: 'sections_total')  int? sectionsTotal, @JsonKey(name: 'sections_last_updated_at')  String? sectionsLastUpdatedAt, @JsonKey(name: 'next_section')  NextSectionModel? nextSection, @JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson)  int? missingCount, @JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson)  bool? minimumComplete, @JsonKey(name: 'percent', fromJson: _flexibleNumFromJson)  num? completenessPercent, @JsonKey(name: 'follow_up_date')  String? followUpDate, @JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson)  bool? followUpDue)  $default,) {final _that = this;
switch (_that) {
case _PatientHomeDataModel():
return $default(_that.id,_that.name,_that.hospital,_that.age,_that.egfr,_that.egfrPrevious,_that.egfrDelta,_that.egfrDate,_that.creatinine,_that.gender,_that.registries,_that.bmi,_that.updatedAt,_that.doctor,_that.sections,_that.sectionsCompleted,_that.sectionsTotal,_that.sectionsLastUpdatedAt,_that.nextSection,_that.missingCount,_that.minimumComplete,_that.completenessPercent,_that.followUpDate,_that.followUpDue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name,  String? hospital, @JsonKey(fromJson: _flexibleNumFromJson)  num? age, @JsonKey(fromJson: _flexibleNumFromJson)  num? egfr, @JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson)  num? egfrPrevious, @JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson)  num? egfrDelta, @JsonKey(name: 'egfr_date')  String? egfrDate, @JsonKey(fromJson: _flexibleNumFromJson)  num? creatinine,  String? gender,  List<String>? registries, @JsonKey(fromJson: _flexibleNumFromJson)  num? bmi, @JsonKey(name: 'updated_at')  String? updatedAt,  DoctorModel? doctor,  SectionHomeDataModel? sections, @JsonKey(name: 'sections_completed')  int? sectionsCompleted, @JsonKey(name: 'sections_total')  int? sectionsTotal, @JsonKey(name: 'sections_last_updated_at')  String? sectionsLastUpdatedAt, @JsonKey(name: 'next_section')  NextSectionModel? nextSection, @JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson)  int? missingCount, @JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson)  bool? minimumComplete, @JsonKey(name: 'percent', fromJson: _flexibleNumFromJson)  num? completenessPercent, @JsonKey(name: 'follow_up_date')  String? followUpDate, @JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson)  bool? followUpDue)?  $default,) {final _that = this;
switch (_that) {
case _PatientHomeDataModel() when $default != null:
return $default(_that.id,_that.name,_that.hospital,_that.age,_that.egfr,_that.egfrPrevious,_that.egfrDelta,_that.egfrDate,_that.creatinine,_that.gender,_that.registries,_that.bmi,_that.updatedAt,_that.doctor,_that.sections,_that.sectionsCompleted,_that.sectionsTotal,_that.sectionsLastUpdatedAt,_that.nextSection,_that.missingCount,_that.minimumComplete,_that.completenessPercent,_that.followUpDate,_that.followUpDue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PatientHomeDataModel implements PatientHomeDataModel {
  const _PatientHomeDataModel({this.id, this.name, this.hospital, @JsonKey(fromJson: _flexibleNumFromJson) this.age, @JsonKey(fromJson: _flexibleNumFromJson) this.egfr, @JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson) this.egfrPrevious, @JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson) this.egfrDelta, @JsonKey(name: 'egfr_date') this.egfrDate, @JsonKey(fromJson: _flexibleNumFromJson) this.creatinine, this.gender,  List<String>? registries, @JsonKey(fromJson: _flexibleNumFromJson) this.bmi, @JsonKey(name: 'updated_at') this.updatedAt, this.doctor, this.sections, @JsonKey(name: 'sections_completed') this.sectionsCompleted, @JsonKey(name: 'sections_total') this.sectionsTotal, @JsonKey(name: 'sections_last_updated_at') this.sectionsLastUpdatedAt, @JsonKey(name: 'next_section') this.nextSection, @JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson) this.missingCount, @JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson) this.minimumComplete, @JsonKey(name: 'percent', fromJson: _flexibleNumFromJson) this.completenessPercent, @JsonKey(name: 'follow_up_date') this.followUpDate, @JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson) this.followUpDue}): _registries = registries;
  factory _PatientHomeDataModel.fromJson(Map<String, dynamic> json) => _$PatientHomeDataModelFromJson(json);

@override final  int? id;
@override final  String? name;
@override final  String? hospital;
@override@JsonKey(fromJson: _flexibleNumFromJson) final  num? age;
@override@JsonKey(fromJson: _flexibleNumFromJson) final  num? egfr;
@override@JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson) final  num? egfrPrevious;
@override@JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson) final  num? egfrDelta;
/// v4: the day of the last eGFR, and its creatinine (mg/dL).
@override@JsonKey(name: 'egfr_date') final  String? egfrDate;
@override@JsonKey(fromJson: _flexibleNumFromJson) final  num? creatinine;
/// v4 consultations: `male` / `female`, and the registries with their
/// recorded stage ("CKD · G4").
@override final  String? gender;
 final  List<String>? _registries;
@override List<String>? get registries {
  final value = _registries;
  if (value == null) return null;
  if (_registries is EqualUnmodifiableListView) return _registries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(fromJson: _flexibleNumFromJson) final  num? bmi;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override final  DoctorModel? doctor;
@override final  SectionHomeDataModel? sections;
@override@JsonKey(name: 'sections_completed') final  int? sectionsCompleted;
@override@JsonKey(name: 'sections_total') final  int? sectionsTotal;
@override@JsonKey(name: 'sections_last_updated_at') final  String? sectionsLastUpdatedAt;
@override@JsonKey(name: 'next_section') final  NextSectionModel? nextSection;
/// v4 completeness (absent on v3, so nothing new shows there).
@override@JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson) final  int? missingCount;
@override@JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson) final  bool? minimumComplete;
@override@JsonKey(name: 'percent', fromJson: _flexibleNumFromJson) final  num? completenessPercent;
@override@JsonKey(name: 'follow_up_date') final  String? followUpDate;
@override@JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson) final  bool? followUpDue;

/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PatientHomeDataModelCopyWith<_PatientHomeDataModel> get copyWith => __$PatientHomeDataModelCopyWithImpl<_PatientHomeDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatientHomeDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PatientHomeDataModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.hospital, hospital) || other.hospital == hospital)&&(identical(other.age, age) || other.age == age)&&(identical(other.egfr, egfr) || other.egfr == egfr)&&(identical(other.egfrPrevious, egfrPrevious) || other.egfrPrevious == egfrPrevious)&&(identical(other.egfrDelta, egfrDelta) || other.egfrDelta == egfrDelta)&&(identical(other.egfrDate, egfrDate) || other.egfrDate == egfrDate)&&(identical(other.creatinine, creatinine) || other.creatinine == creatinine)&&(identical(other.gender, gender) || other.gender == gender)&&const DeepCollectionEquality().equals(other.registries, _registries)&&(identical(other.bmi, bmi) || other.bmi == bmi)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.doctor, doctor) || other.doctor == doctor)&&(identical(other.sections, sections) || other.sections == sections)&&(identical(other.sectionsCompleted, sectionsCompleted) || other.sectionsCompleted == sectionsCompleted)&&(identical(other.sectionsTotal, sectionsTotal) || other.sectionsTotal == sectionsTotal)&&(identical(other.sectionsLastUpdatedAt, sectionsLastUpdatedAt) || other.sectionsLastUpdatedAt == sectionsLastUpdatedAt)&&(identical(other.nextSection, nextSection) || other.nextSection == nextSection)&&(identical(other.missingCount, missingCount) || other.missingCount == missingCount)&&(identical(other.minimumComplete, minimumComplete) || other.minimumComplete == minimumComplete)&&(identical(other.completenessPercent, completenessPercent) || other.completenessPercent == completenessPercent)&&(identical(other.followUpDate, followUpDate) || other.followUpDate == followUpDate)&&(identical(other.followUpDue, followUpDue) || other.followUpDue == followUpDue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,hospital,age,egfr,egfrPrevious,egfrDelta,egfrDate,creatinine,gender,const DeepCollectionEquality().hash(_registries),bmi,updatedAt,doctor,sections,sectionsCompleted,sectionsTotal,sectionsLastUpdatedAt,nextSection,missingCount,minimumComplete,completenessPercent,followUpDate,followUpDue]);
}

@override
String toString() {
    return 'PatientHomeDataModel(id: $id, name: $name, hospital: $hospital, age: $age, egfr: $egfr, egfrPrevious: $egfrPrevious, egfrDelta: $egfrDelta, egfrDate: $egfrDate, creatinine: $creatinine, gender: $gender, registries: $registries, bmi: $bmi, updatedAt: $updatedAt, doctor: $doctor, sections: $sections, sectionsCompleted: $sectionsCompleted, sectionsTotal: $sectionsTotal, sectionsLastUpdatedAt: $sectionsLastUpdatedAt, nextSection: $nextSection, missingCount: $missingCount, minimumComplete: $minimumComplete, completenessPercent: $completenessPercent, followUpDate: $followUpDate, followUpDue: $followUpDue)';
}


}

/// @nodoc
abstract mixin class _$PatientHomeDataModelCopyWith<$Res> implements $PatientHomeDataModelCopyWith<$Res> {
  factory _$PatientHomeDataModelCopyWith(_PatientHomeDataModel value, $Res Function(_PatientHomeDataModel) _then) = __$PatientHomeDataModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name, String? hospital,@JsonKey(fromJson: _flexibleNumFromJson) num? age,@JsonKey(fromJson: _flexibleNumFromJson) num? egfr,@JsonKey(name: 'egfr_previous', fromJson: _flexibleNumFromJson) num? egfrPrevious,@JsonKey(name: 'egfr_delta', fromJson: _flexibleNumFromJson) num? egfrDelta,@JsonKey(name: 'egfr_date') String? egfrDate,@JsonKey(fromJson: _flexibleNumFromJson) num? creatinine, String? gender, List<String>? registries,@JsonKey(fromJson: _flexibleNumFromJson) num? bmi,@JsonKey(name: 'updated_at') String? updatedAt, DoctorModel? doctor, SectionHomeDataModel? sections,@JsonKey(name: 'sections_completed') int? sectionsCompleted,@JsonKey(name: 'sections_total') int? sectionsTotal,@JsonKey(name: 'sections_last_updated_at') String? sectionsLastUpdatedAt,@JsonKey(name: 'next_section') NextSectionModel? nextSection,@JsonKey(name: 'missing_count', fromJson: _flexibleIntFromJson) int? missingCount,@JsonKey(name: 'minimum_complete', fromJson: _flexibleBoolFromJson) bool? minimumComplete,@JsonKey(name: 'percent', fromJson: _flexibleNumFromJson) num? completenessPercent,@JsonKey(name: 'follow_up_date') String? followUpDate,@JsonKey(name: 'follow_up_due', fromJson: _flexibleBoolFromJson) bool? followUpDue
});


@override $DoctorModelCopyWith<$Res>? get doctor;@override $SectionHomeDataModelCopyWith<$Res>? get sections;@override $NextSectionModelCopyWith<$Res>? get nextSection;

}
/// @nodoc
class __$PatientHomeDataModelCopyWithImpl<$Res>
    implements _$PatientHomeDataModelCopyWith<$Res> {
  __$PatientHomeDataModelCopyWithImpl(this._self, this._then);

  final _PatientHomeDataModel _self;
  final $Res Function(_PatientHomeDataModel) _then;

/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,Object? hospital = freezed,Object? age = freezed,Object? egfr = freezed,Object? egfrPrevious = freezed,Object? egfrDelta = freezed,Object? egfrDate = freezed,Object? creatinine = freezed,Object? gender = freezed,Object? registries = freezed,Object? bmi = freezed,Object? updatedAt = freezed,Object? doctor = freezed,Object? sections = freezed,Object? sectionsCompleted = freezed,Object? sectionsTotal = freezed,Object? sectionsLastUpdatedAt = freezed,Object? nextSection = freezed,Object? missingCount = freezed,Object? minimumComplete = freezed,Object? completenessPercent = freezed,Object? followUpDate = freezed,Object? followUpDue = freezed,}) {
  return _then(_PatientHomeDataModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,hospital: freezed == hospital ? _self.hospital : hospital // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as num?,egfr: freezed == egfr ? _self.egfr : egfr // ignore: cast_nullable_to_non_nullable
as num?,egfrPrevious: freezed == egfrPrevious ? _self.egfrPrevious : egfrPrevious // ignore: cast_nullable_to_non_nullable
as num?,egfrDelta: freezed == egfrDelta ? _self.egfrDelta : egfrDelta // ignore: cast_nullable_to_non_nullable
as num?,egfrDate: freezed == egfrDate ? _self.egfrDate : egfrDate // ignore: cast_nullable_to_non_nullable
as String?,creatinine: freezed == creatinine ? _self.creatinine : creatinine // ignore: cast_nullable_to_non_nullable
as num?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,registries: freezed == registries ? _self._registries : registries // ignore: cast_nullable_to_non_nullable
as List<String>?,bmi: freezed == bmi ? _self.bmi : bmi // ignore: cast_nullable_to_non_nullable
as num?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,doctor: freezed == doctor ? _self.doctor : doctor // ignore: cast_nullable_to_non_nullable
as DoctorModel?,sections: freezed == sections ? _self.sections : sections // ignore: cast_nullable_to_non_nullable
as SectionHomeDataModel?,sectionsCompleted: freezed == sectionsCompleted ? _self.sectionsCompleted : sectionsCompleted // ignore: cast_nullable_to_non_nullable
as int?,sectionsTotal: freezed == sectionsTotal ? _self.sectionsTotal : sectionsTotal // ignore: cast_nullable_to_non_nullable
as int?,sectionsLastUpdatedAt: freezed == sectionsLastUpdatedAt ? _self.sectionsLastUpdatedAt : sectionsLastUpdatedAt // ignore: cast_nullable_to_non_nullable
as String?,nextSection: freezed == nextSection ? _self.nextSection : nextSection // ignore: cast_nullable_to_non_nullable
as NextSectionModel?,missingCount: freezed == missingCount ? _self.missingCount : missingCount // ignore: cast_nullable_to_non_nullable
as int?,minimumComplete: freezed == minimumComplete ? _self.minimumComplete : minimumComplete // ignore: cast_nullable_to_non_nullable
as bool?,completenessPercent: freezed == completenessPercent ? _self.completenessPercent : completenessPercent // ignore: cast_nullable_to_non_nullable
as num?,followUpDate: freezed == followUpDate ? _self.followUpDate : followUpDate // ignore: cast_nullable_to_non_nullable
as String?,followUpDue: freezed == followUpDue ? _self.followUpDue : followUpDue // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DoctorModelCopyWith<$Res>? get doctor {
    if (_self.doctor == null) {
    return null;
  }

  return $DoctorModelCopyWith<$Res>(_self.doctor!, (value) {
    return _then(_self.copyWith(doctor: value));
  });
}/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SectionHomeDataModelCopyWith<$Res>? get sections {
    if (_self.sections == null) {
    return null;
  }

  return $SectionHomeDataModelCopyWith<$Res>(_self.sections!, (value) {
    return _then(_self.copyWith(sections: value));
  });
}/// Create a copy of PatientHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NextSectionModelCopyWith<$Res>? get nextSection {
    if (_self.nextSection == null) {
    return null;
  }

  return $NextSectionModelCopyWith<$Res>(_self.nextSection!, (value) {
    return _then(_self.copyWith(nextSection: value));
  });
}
}


/// @nodoc
mixin _$NextSectionModel {

 int? get id; String? get name;
/// Create a copy of NextSectionModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NextSectionModelCopyWith<NextSectionModel> get copyWith => _$NextSectionModelCopyWithImpl<NextSectionModel>(this as NextSectionModel, _$identity);

  /// Serializes this NextSectionModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NextSectionModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NextSectionModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NextSectionModel;
  return Object.hash(runtimeType,_this.id,_this.name);
}

@override
String toString() {
  final _this = this as NextSectionModel;
  return 'NextSectionModel(id: ${_this.id}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $NextSectionModelCopyWith<$Res>  {
  factory $NextSectionModelCopyWith(NextSectionModel value, $Res Function(NextSectionModel) _then) = _$NextSectionModelCopyWithImpl;
@useResult
$Res call({
 int? id, String? name
});




}
/// @nodoc
class _$NextSectionModelCopyWithImpl<$Res>
    implements $NextSectionModelCopyWith<$Res> {
  _$NextSectionModelCopyWithImpl(this._self, this._then);

  final NextSectionModel _self;
  final $Res Function(NextSectionModel) _then;

/// Create a copy of NextSectionModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? name = freezed,}) {
  return _then(NextSectionModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NextSectionModel].
extension NextSectionModelPatterns on NextSectionModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NextSectionModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NextSectionModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NextSectionModel value)  $default,){
final _that = this;
switch (_that) {
case _NextSectionModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NextSectionModel value)?  $default,){
final _that = this;
switch (_that) {
case _NextSectionModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NextSectionModel() when $default != null:
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  String? name)  $default,) {final _that = this;
switch (_that) {
case _NextSectionModel():
return $default(_that.id,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  String? name)?  $default,) {final _that = this;
switch (_that) {
case _NextSectionModel() when $default != null:
return $default(_that.id,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NextSectionModel implements NextSectionModel {
  const _NextSectionModel({this.id, this.name});
  factory _NextSectionModel.fromJson(Map<String, dynamic> json) => _$NextSectionModelFromJson(json);

@override final  int? id;
@override final  String? name;

/// Create a copy of NextSectionModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NextSectionModelCopyWith<_NextSectionModel> get copyWith => __$NextSectionModelCopyWithImpl<_NextSectionModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NextSectionModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NextSectionModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name);
}

@override
String toString() {
    return 'NextSectionModel(id: $id, name: $name)';
}


}

/// @nodoc
abstract mixin class _$NextSectionModelCopyWith<$Res> implements $NextSectionModelCopyWith<$Res> {
  factory _$NextSectionModelCopyWith(_NextSectionModel value, $Res Function(_NextSectionModel) _then) = __$NextSectionModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, String? name
});




}
/// @nodoc
class __$NextSectionModelCopyWithImpl<$Res>
    implements _$NextSectionModelCopyWith<$Res> {
  __$NextSectionModelCopyWithImpl(this._self, this._then);

  final _NextSectionModel _self;
  final $Res Function(_NextSectionModel) _then;

/// Create a copy of NextSectionModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? name = freezed,}) {
  return _then(_NextSectionModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$SectionHomeDataModel {

@JsonKey(name: 'patient_id') int? get patientId;@JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson) bool? get submitStatus;@JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson) bool? get outcomeStatus;/// v4: `draft`, `submitted` or `follow_up_due`; null from an older server.
@JsonKey(name: 'case_status') String? get caseStatus;/// v4: submitted without its outcome.
@JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson) bool? get outcomeMissing;
/// Create a copy of SectionHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SectionHomeDataModelCopyWith<SectionHomeDataModel> get copyWith => _$SectionHomeDataModelCopyWithImpl<SectionHomeDataModel>(this as SectionHomeDataModel, _$identity);

  /// Serializes this SectionHomeDataModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SectionHomeDataModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SectionHomeDataModel&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.submitStatus, _this.submitStatus) || other.submitStatus == _this.submitStatus)&&(identical(other.outcomeStatus, _this.outcomeStatus) || other.outcomeStatus == _this.outcomeStatus)&&(identical(other.caseStatus, _this.caseStatus) || other.caseStatus == _this.caseStatus)&&(identical(other.outcomeMissing, _this.outcomeMissing) || other.outcomeMissing == _this.outcomeMissing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SectionHomeDataModel;
  return Object.hash(runtimeType,_this.patientId,_this.submitStatus,_this.outcomeStatus,_this.caseStatus,_this.outcomeMissing);
}

@override
String toString() {
  final _this = this as SectionHomeDataModel;
  return 'SectionHomeDataModel(patientId: ${_this.patientId}, submitStatus: ${_this.submitStatus}, outcomeStatus: ${_this.outcomeStatus}, caseStatus: ${_this.caseStatus}, outcomeMissing: ${_this.outcomeMissing})';
}


}

/// @nodoc
abstract mixin class $SectionHomeDataModelCopyWith<$Res>  {
  factory $SectionHomeDataModelCopyWith(SectionHomeDataModel value, $Res Function(SectionHomeDataModel) _then) = _$SectionHomeDataModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'patient_id') int? patientId,@JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson) bool? submitStatus,@JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson) bool? outcomeStatus,@JsonKey(name: 'case_status') String? caseStatus,@JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson) bool? outcomeMissing
});




}
/// @nodoc
class _$SectionHomeDataModelCopyWithImpl<$Res>
    implements $SectionHomeDataModelCopyWith<$Res> {
  _$SectionHomeDataModelCopyWithImpl(this._self, this._then);

  final SectionHomeDataModel _self;
  final $Res Function(SectionHomeDataModel) _then;

/// Create a copy of SectionHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientId = freezed,Object? submitStatus = freezed,Object? outcomeStatus = freezed,Object? caseStatus = freezed,Object? outcomeMissing = freezed,}) {
  return _then(SectionHomeDataModel(
patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,submitStatus: freezed == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as bool?,outcomeStatus: freezed == outcomeStatus ? _self.outcomeStatus : outcomeStatus // ignore: cast_nullable_to_non_nullable
as bool?,caseStatus: freezed == caseStatus ? _self.caseStatus : caseStatus // ignore: cast_nullable_to_non_nullable
as String?,outcomeMissing: freezed == outcomeMissing ? _self.outcomeMissing : outcomeMissing // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [SectionHomeDataModel].
extension SectionHomeDataModelPatterns on SectionHomeDataModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SectionHomeDataModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SectionHomeDataModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SectionHomeDataModel value)  $default,){
final _that = this;
switch (_that) {
case _SectionHomeDataModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SectionHomeDataModel value)?  $default,){
final _that = this;
switch (_that) {
case _SectionHomeDataModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson)  bool? submitStatus, @JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson)  bool? outcomeStatus, @JsonKey(name: 'case_status')  String? caseStatus, @JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson)  bool? outcomeMissing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SectionHomeDataModel() when $default != null:
return $default(_that.patientId,_that.submitStatus,_that.outcomeStatus,_that.caseStatus,_that.outcomeMissing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson)  bool? submitStatus, @JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson)  bool? outcomeStatus, @JsonKey(name: 'case_status')  String? caseStatus, @JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson)  bool? outcomeMissing)  $default,) {final _that = this;
switch (_that) {
case _SectionHomeDataModel():
return $default(_that.patientId,_that.submitStatus,_that.outcomeStatus,_that.caseStatus,_that.outcomeMissing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson)  bool? submitStatus, @JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson)  bool? outcomeStatus, @JsonKey(name: 'case_status')  String? caseStatus, @JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson)  bool? outcomeMissing)?  $default,) {final _that = this;
switch (_that) {
case _SectionHomeDataModel() when $default != null:
return $default(_that.patientId,_that.submitStatus,_that.outcomeStatus,_that.caseStatus,_that.outcomeMissing);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SectionHomeDataModel implements SectionHomeDataModel {
  const _SectionHomeDataModel({@JsonKey(name: 'patient_id') this.patientId, @JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson) this.submitStatus, @JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson) this.outcomeStatus, @JsonKey(name: 'case_status') this.caseStatus, @JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson) this.outcomeMissing});
  factory _SectionHomeDataModel.fromJson(Map<String, dynamic> json) => _$SectionHomeDataModelFromJson(json);

@override@JsonKey(name: 'patient_id') final  int? patientId;
@override@JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson) final  bool? submitStatus;
@override@JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson) final  bool? outcomeStatus;
/// v4: `draft`, `submitted` or `follow_up_due`; null from an older server.
@override@JsonKey(name: 'case_status') final  String? caseStatus;
/// v4: submitted without its outcome.
@override@JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson) final  bool? outcomeMissing;

/// Create a copy of SectionHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SectionHomeDataModelCopyWith<_SectionHomeDataModel> get copyWith => __$SectionHomeDataModelCopyWithImpl<_SectionHomeDataModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SectionHomeDataModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SectionHomeDataModel&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.submitStatus, submitStatus) || other.submitStatus == submitStatus)&&(identical(other.outcomeStatus, outcomeStatus) || other.outcomeStatus == outcomeStatus)&&(identical(other.caseStatus, caseStatus) || other.caseStatus == caseStatus)&&(identical(other.outcomeMissing, outcomeMissing) || other.outcomeMissing == outcomeMissing));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,patientId,submitStatus,outcomeStatus,caseStatus,outcomeMissing);
}

@override
String toString() {
    return 'SectionHomeDataModel(patientId: $patientId, submitStatus: $submitStatus, outcomeStatus: $outcomeStatus, caseStatus: $caseStatus, outcomeMissing: $outcomeMissing)';
}


}

/// @nodoc
abstract mixin class _$SectionHomeDataModelCopyWith<$Res> implements $SectionHomeDataModelCopyWith<$Res> {
  factory _$SectionHomeDataModelCopyWith(_SectionHomeDataModel value, $Res Function(_SectionHomeDataModel) _then) = __$SectionHomeDataModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'patient_id') int? patientId,@JsonKey(name: 'submit_status', fromJson: _flexibleBoolFromJson) bool? submitStatus,@JsonKey(name: 'outcome_status', fromJson: _flexibleBoolFromJson) bool? outcomeStatus,@JsonKey(name: 'case_status') String? caseStatus,@JsonKey(name: 'outcome_missing', fromJson: _flexibleBoolFromJson) bool? outcomeMissing
});




}
/// @nodoc
class __$SectionHomeDataModelCopyWithImpl<$Res>
    implements _$SectionHomeDataModelCopyWith<$Res> {
  __$SectionHomeDataModelCopyWithImpl(this._self, this._then);

  final _SectionHomeDataModel _self;
  final $Res Function(_SectionHomeDataModel) _then;

/// Create a copy of SectionHomeDataModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientId = freezed,Object? submitStatus = freezed,Object? outcomeStatus = freezed,Object? caseStatus = freezed,Object? outcomeMissing = freezed,}) {
  return _then(_SectionHomeDataModel(
patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,submitStatus: freezed == submitStatus ? _self.submitStatus : submitStatus // ignore: cast_nullable_to_non_nullable
as bool?,outcomeStatus: freezed == outcomeStatus ? _self.outcomeStatus : outcomeStatus // ignore: cast_nullable_to_non_nullable
as bool?,caseStatus: freezed == caseStatus ? _self.caseStatus : caseStatus // ignore: cast_nullable_to_non_nullable
as String?,outcomeMissing: freezed == outcomeMissing ? _self.outcomeMissing : outcomeMissing // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}


/// @nodoc
mixin _$HomeActivityModel {

 int? get id; HomeActivityActorModel? get actor; String? get verb; HomeActivityTargetModel? get target; String? get at; bool? get read;
/// Create a copy of HomeActivityModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeActivityModelCopyWith<HomeActivityModel> get copyWith => _$HomeActivityModelCopyWithImpl<HomeActivityModel>(this as HomeActivityModel, _$identity);

  /// Serializes this HomeActivityModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HomeActivityModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeActivityModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.actor, _this.actor) || other.actor == _this.actor)&&(identical(other.verb, _this.verb) || other.verb == _this.verb)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.read, _this.read) || other.read == _this.read));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HomeActivityModel;
  return Object.hash(runtimeType,_this.id,_this.actor,_this.verb,_this.target,_this.at,_this.read);
}

@override
String toString() {
  final _this = this as HomeActivityModel;
  return 'HomeActivityModel(id: ${_this.id}, actor: ${_this.actor}, verb: ${_this.verb}, target: ${_this.target}, at: ${_this.at}, read: ${_this.read})';
}


}

/// @nodoc
abstract mixin class $HomeActivityModelCopyWith<$Res>  {
  factory $HomeActivityModelCopyWith(HomeActivityModel value, $Res Function(HomeActivityModel) _then) = _$HomeActivityModelCopyWithImpl;
@useResult
$Res call({
 int? id, HomeActivityActorModel? actor, String? verb, HomeActivityTargetModel? target, String? at, bool? read
});


$HomeActivityActorModelCopyWith<$Res>? get actor;$HomeActivityTargetModelCopyWith<$Res>? get target;

}
/// @nodoc
class _$HomeActivityModelCopyWithImpl<$Res>
    implements $HomeActivityModelCopyWith<$Res> {
  _$HomeActivityModelCopyWithImpl(this._self, this._then);

  final HomeActivityModel _self;
  final $Res Function(HomeActivityModel) _then;

/// Create a copy of HomeActivityModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? actor = freezed,Object? verb = freezed,Object? target = freezed,Object? at = freezed,Object? read = freezed,}) {
  return _then(HomeActivityModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,actor: freezed == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as HomeActivityActorModel?,verb: freezed == verb ? _self.verb : verb // ignore: cast_nullable_to_non_nullable
as String?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as HomeActivityTargetModel?,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as String?,read: freezed == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}
/// Create a copy of HomeActivityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeActivityActorModelCopyWith<$Res>? get actor {
    if (_self.actor == null) {
    return null;
  }

  return $HomeActivityActorModelCopyWith<$Res>(_self.actor!, (value) {
    return _then(_self.copyWith(actor: value));
  });
}/// Create a copy of HomeActivityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeActivityTargetModelCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $HomeActivityTargetModelCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// Adds pattern-matching-related methods to [HomeActivityModel].
extension HomeActivityModelPatterns on HomeActivityModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeActivityModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeActivityModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeActivityModel value)  $default,){
final _that = this;
switch (_that) {
case _HomeActivityModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeActivityModel value)?  $default,){
final _that = this;
switch (_that) {
case _HomeActivityModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id,  HomeActivityActorModel? actor,  String? verb,  HomeActivityTargetModel? target,  String? at,  bool? read)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeActivityModel() when $default != null:
return $default(_that.id,_that.actor,_that.verb,_that.target,_that.at,_that.read);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id,  HomeActivityActorModel? actor,  String? verb,  HomeActivityTargetModel? target,  String? at,  bool? read)  $default,) {final _that = this;
switch (_that) {
case _HomeActivityModel():
return $default(_that.id,_that.actor,_that.verb,_that.target,_that.at,_that.read);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id,  HomeActivityActorModel? actor,  String? verb,  HomeActivityTargetModel? target,  String? at,  bool? read)?  $default,) {final _that = this;
switch (_that) {
case _HomeActivityModel() when $default != null:
return $default(_that.id,_that.actor,_that.verb,_that.target,_that.at,_that.read);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeActivityModel implements HomeActivityModel {
  const _HomeActivityModel({this.id, this.actor, this.verb, this.target, this.at, this.read});
  factory _HomeActivityModel.fromJson(Map<String, dynamic> json) => _$HomeActivityModelFromJson(json);

@override final  int? id;
@override final  HomeActivityActorModel? actor;
@override final  String? verb;
@override final  HomeActivityTargetModel? target;
@override final  String? at;
@override final  bool? read;

/// Create a copy of HomeActivityModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeActivityModelCopyWith<_HomeActivityModel> get copyWith => __$HomeActivityModelCopyWithImpl<_HomeActivityModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeActivityModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeActivityModel&&(identical(other.id, id) || other.id == id)&&(identical(other.actor, actor) || other.actor == actor)&&(identical(other.verb, verb) || other.verb == verb)&&(identical(other.target, target) || other.target == target)&&(identical(other.at, at) || other.at == at)&&(identical(other.read, read) || other.read == read));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,actor,verb,target,at,read);
}

@override
String toString() {
    return 'HomeActivityModel(id: $id, actor: $actor, verb: $verb, target: $target, at: $at, read: $read)';
}


}

/// @nodoc
abstract mixin class _$HomeActivityModelCopyWith<$Res> implements $HomeActivityModelCopyWith<$Res> {
  factory _$HomeActivityModelCopyWith(_HomeActivityModel value, $Res Function(_HomeActivityModel) _then) = __$HomeActivityModelCopyWithImpl;
@override @useResult
$Res call({
 int? id, HomeActivityActorModel? actor, String? verb, HomeActivityTargetModel? target, String? at, bool? read
});


@override $HomeActivityActorModelCopyWith<$Res>? get actor;@override $HomeActivityTargetModelCopyWith<$Res>? get target;

}
/// @nodoc
class __$HomeActivityModelCopyWithImpl<$Res>
    implements _$HomeActivityModelCopyWith<$Res> {
  __$HomeActivityModelCopyWithImpl(this._self, this._then);

  final _HomeActivityModel _self;
  final $Res Function(_HomeActivityModel) _then;

/// Create a copy of HomeActivityModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? actor = freezed,Object? verb = freezed,Object? target = freezed,Object? at = freezed,Object? read = freezed,}) {
  return _then(_HomeActivityModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,actor: freezed == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as HomeActivityActorModel?,verb: freezed == verb ? _self.verb : verb // ignore: cast_nullable_to_non_nullable
as String?,target: freezed == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as HomeActivityTargetModel?,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as String?,read: freezed == read ? _self.read : read // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

/// Create a copy of HomeActivityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeActivityActorModelCopyWith<$Res>? get actor {
    if (_self.actor == null) {
    return null;
  }

  return $HomeActivityActorModelCopyWith<$Res>(_self.actor!, (value) {
    return _then(_self.copyWith(actor: value));
  });
}/// Create a copy of HomeActivityModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HomeActivityTargetModelCopyWith<$Res>? get target {
    if (_self.target == null) {
    return null;
  }

  return $HomeActivityTargetModelCopyWith<$Res>(_self.target!, (value) {
    return _then(_self.copyWith(target: value));
  });
}
}


/// @nodoc
mixin _$HomeActivityActorModel {

 int? get id;@JsonKey(name: 'name') String? get firstName;@JsonKey(name: 'lname') String? get lastName; String? get image; String? get avatar; String? get isSyndicateCardRequired;
/// Create a copy of HomeActivityActorModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeActivityActorModelCopyWith<HomeActivityActorModel> get copyWith => _$HomeActivityActorModelCopyWithImpl<HomeActivityActorModel>(this as HomeActivityActorModel, _$identity);

  /// Serializes this HomeActivityActorModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HomeActivityActorModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeActivityActorModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.lastName, _this.lastName) || other.lastName == _this.lastName)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.avatar, _this.avatar) || other.avatar == _this.avatar)&&(identical(other.isSyndicateCardRequired, _this.isSyndicateCardRequired) || other.isSyndicateCardRequired == _this.isSyndicateCardRequired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HomeActivityActorModel;
  return Object.hash(runtimeType,_this.id,_this.firstName,_this.lastName,_this.image,_this.avatar,_this.isSyndicateCardRequired);
}

@override
String toString() {
  final _this = this as HomeActivityActorModel;
  return 'HomeActivityActorModel(id: ${_this.id}, firstName: ${_this.firstName}, lastName: ${_this.lastName}, image: ${_this.image}, avatar: ${_this.avatar}, isSyndicateCardRequired: ${_this.isSyndicateCardRequired})';
}


}

/// @nodoc
abstract mixin class $HomeActivityActorModelCopyWith<$Res>  {
  factory $HomeActivityActorModelCopyWith(HomeActivityActorModel value, $Res Function(HomeActivityActorModel) _then) = _$HomeActivityActorModelCopyWithImpl;
@useResult
$Res call({
 int? id,@JsonKey(name: 'name') String? firstName,@JsonKey(name: 'lname') String? lastName, String? image, String? avatar, String? isSyndicateCardRequired
});




}
/// @nodoc
class _$HomeActivityActorModelCopyWithImpl<$Res>
    implements $HomeActivityActorModelCopyWith<$Res> {
  _$HomeActivityActorModelCopyWithImpl(this._self, this._then);

  final HomeActivityActorModel _self;
  final $Res Function(HomeActivityActorModel) _then;

/// Create a copy of HomeActivityActorModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? image = freezed,Object? avatar = freezed,Object? isSyndicateCardRequired = freezed,}) {
  return _then(HomeActivityActorModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeActivityActorModel].
extension HomeActivityActorModelPatterns on HomeActivityActorModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeActivityActorModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeActivityActorModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeActivityActorModel value)  $default,){
final _that = this;
switch (_that) {
case _HomeActivityActorModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeActivityActorModel value)?  $default,){
final _that = this;
switch (_that) {
case _HomeActivityActorModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? image,  String? avatar,  String? isSyndicateCardRequired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeActivityActorModel() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.image,_that.avatar,_that.isSyndicateCardRequired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? image,  String? avatar,  String? isSyndicateCardRequired)  $default,) {final _that = this;
switch (_that) {
case _HomeActivityActorModel():
return $default(_that.id,_that.firstName,_that.lastName,_that.image,_that.avatar,_that.isSyndicateCardRequired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? id, @JsonKey(name: 'name')  String? firstName, @JsonKey(name: 'lname')  String? lastName,  String? image,  String? avatar,  String? isSyndicateCardRequired)?  $default,) {final _that = this;
switch (_that) {
case _HomeActivityActorModel() when $default != null:
return $default(_that.id,_that.firstName,_that.lastName,_that.image,_that.avatar,_that.isSyndicateCardRequired);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeActivityActorModel implements HomeActivityActorModel {
  const _HomeActivityActorModel({this.id, @JsonKey(name: 'name') this.firstName, @JsonKey(name: 'lname') this.lastName, this.image, this.avatar, this.isSyndicateCardRequired});
  factory _HomeActivityActorModel.fromJson(Map<String, dynamic> json) => _$HomeActivityActorModelFromJson(json);

@override final  int? id;
@override@JsonKey(name: 'name') final  String? firstName;
@override@JsonKey(name: 'lname') final  String? lastName;
@override final  String? image;
@override final  String? avatar;
@override final  String? isSyndicateCardRequired;

/// Create a copy of HomeActivityActorModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeActivityActorModelCopyWith<_HomeActivityActorModel> get copyWith => __$HomeActivityActorModelCopyWithImpl<_HomeActivityActorModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeActivityActorModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeActivityActorModel&&(identical(other.id, id) || other.id == id)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.lastName, lastName) || other.lastName == lastName)&&(identical(other.image, image) || other.image == image)&&(identical(other.avatar, avatar) || other.avatar == avatar)&&(identical(other.isSyndicateCardRequired, isSyndicateCardRequired) || other.isSyndicateCardRequired == isSyndicateCardRequired));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,firstName,lastName,image,avatar,isSyndicateCardRequired);
}

@override
String toString() {
    return 'HomeActivityActorModel(id: $id, firstName: $firstName, lastName: $lastName, image: $image, avatar: $avatar, isSyndicateCardRequired: $isSyndicateCardRequired)';
}


}

/// @nodoc
abstract mixin class _$HomeActivityActorModelCopyWith<$Res> implements $HomeActivityActorModelCopyWith<$Res> {
  factory _$HomeActivityActorModelCopyWith(_HomeActivityActorModel value, $Res Function(_HomeActivityActorModel) _then) = __$HomeActivityActorModelCopyWithImpl;
@override @useResult
$Res call({
 int? id,@JsonKey(name: 'name') String? firstName,@JsonKey(name: 'lname') String? lastName, String? image, String? avatar, String? isSyndicateCardRequired
});




}
/// @nodoc
class __$HomeActivityActorModelCopyWithImpl<$Res>
    implements _$HomeActivityActorModelCopyWith<$Res> {
  __$HomeActivityActorModelCopyWithImpl(this._self, this._then);

  final _HomeActivityActorModel _self;
  final $Res Function(_HomeActivityActorModel) _then;

/// Create a copy of HomeActivityActorModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = freezed,Object? firstName = freezed,Object? lastName = freezed,Object? image = freezed,Object? avatar = freezed,Object? isSyndicateCardRequired = freezed,}) {
  return _then(_HomeActivityActorModel(
id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int?,firstName: freezed == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String?,lastName: freezed == lastName ? _self.lastName : lastName // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,avatar: freezed == avatar ? _self.avatar : avatar // ignore: cast_nullable_to_non_nullable
as String?,isSyndicateCardRequired: freezed == isSyndicateCardRequired ? _self.isSyndicateCardRequired : isSyndicateCardRequired // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$HomeActivityTargetModel {

@JsonKey(name: 'patient_id') int? get patientId;@JsonKey(name: 'type_id') int? get typeId; String? get content;@JsonKey(name: 'localization_key') String? get localizationKey;@JsonKey(name: 'localization_params') Map<String, dynamic>? get localizationParams;
/// Create a copy of HomeActivityTargetModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeActivityTargetModelCopyWith<HomeActivityTargetModel> get copyWith => _$HomeActivityTargetModelCopyWithImpl<HomeActivityTargetModel>(this as HomeActivityTargetModel, _$identity);

  /// Serializes this HomeActivityTargetModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HomeActivityTargetModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeActivityTargetModel&&(identical(other.patientId, _this.patientId) || other.patientId == _this.patientId)&&(identical(other.typeId, _this.typeId) || other.typeId == _this.typeId)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.localizationKey, _this.localizationKey) || other.localizationKey == _this.localizationKey)&&const DeepCollectionEquality().equals(other.localizationParams, _this.localizationParams));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HomeActivityTargetModel;
  return Object.hash(runtimeType,_this.patientId,_this.typeId,_this.content,_this.localizationKey,const DeepCollectionEquality().hash(_this.localizationParams));
}

@override
String toString() {
  final _this = this as HomeActivityTargetModel;
  return 'HomeActivityTargetModel(patientId: ${_this.patientId}, typeId: ${_this.typeId}, content: ${_this.content}, localizationKey: ${_this.localizationKey}, localizationParams: ${_this.localizationParams})';
}


}

/// @nodoc
abstract mixin class $HomeActivityTargetModelCopyWith<$Res>  {
  factory $HomeActivityTargetModelCopyWith(HomeActivityTargetModel value, $Res Function(HomeActivityTargetModel) _then) = _$HomeActivityTargetModelCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'patient_id') int? patientId,@JsonKey(name: 'type_id') int? typeId, String? content,@JsonKey(name: 'localization_key') String? localizationKey,@JsonKey(name: 'localization_params') Map<String, dynamic>? localizationParams
});




}
/// @nodoc
class _$HomeActivityTargetModelCopyWithImpl<$Res>
    implements $HomeActivityTargetModelCopyWith<$Res> {
  _$HomeActivityTargetModelCopyWithImpl(this._self, this._then);

  final HomeActivityTargetModel _self;
  final $Res Function(HomeActivityTargetModel) _then;

/// Create a copy of HomeActivityTargetModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? patientId = freezed,Object? typeId = freezed,Object? content = freezed,Object? localizationKey = freezed,Object? localizationParams = freezed,}) {
  return _then(HomeActivityTargetModel(
patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,typeId: freezed == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as int?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,localizationKey: freezed == localizationKey ? _self.localizationKey : localizationKey // ignore: cast_nullable_to_non_nullable
as String?,localizationParams: freezed == localizationParams ? _self.localizationParams : localizationParams // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeActivityTargetModel].
extension HomeActivityTargetModelPatterns on HomeActivityTargetModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeActivityTargetModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeActivityTargetModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeActivityTargetModel value)  $default,){
final _that = this;
switch (_that) {
case _HomeActivityTargetModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeActivityTargetModel value)?  $default,){
final _that = this;
switch (_that) {
case _HomeActivityTargetModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'type_id')  int? typeId,  String? content, @JsonKey(name: 'localization_key')  String? localizationKey, @JsonKey(name: 'localization_params')  Map<String, dynamic>? localizationParams)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeActivityTargetModel() when $default != null:
return $default(_that.patientId,_that.typeId,_that.content,_that.localizationKey,_that.localizationParams);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'type_id')  int? typeId,  String? content, @JsonKey(name: 'localization_key')  String? localizationKey, @JsonKey(name: 'localization_params')  Map<String, dynamic>? localizationParams)  $default,) {final _that = this;
switch (_that) {
case _HomeActivityTargetModel():
return $default(_that.patientId,_that.typeId,_that.content,_that.localizationKey,_that.localizationParams);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'patient_id')  int? patientId, @JsonKey(name: 'type_id')  int? typeId,  String? content, @JsonKey(name: 'localization_key')  String? localizationKey, @JsonKey(name: 'localization_params')  Map<String, dynamic>? localizationParams)?  $default,) {final _that = this;
switch (_that) {
case _HomeActivityTargetModel() when $default != null:
return $default(_that.patientId,_that.typeId,_that.content,_that.localizationKey,_that.localizationParams);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeActivityTargetModel implements HomeActivityTargetModel {
  const _HomeActivityTargetModel({@JsonKey(name: 'patient_id') this.patientId, @JsonKey(name: 'type_id') this.typeId, this.content, @JsonKey(name: 'localization_key') this.localizationKey, @JsonKey(name: 'localization_params')  Map<String, dynamic>? localizationParams}): _localizationParams = localizationParams;
  factory _HomeActivityTargetModel.fromJson(Map<String, dynamic> json) => _$HomeActivityTargetModelFromJson(json);

@override@JsonKey(name: 'patient_id') final  int? patientId;
@override@JsonKey(name: 'type_id') final  int? typeId;
@override final  String? content;
@override@JsonKey(name: 'localization_key') final  String? localizationKey;
 final  Map<String, dynamic>? _localizationParams;
@override@JsonKey(name: 'localization_params') Map<String, dynamic>? get localizationParams {
  final value = _localizationParams;
  if (value == null) return null;
  if (_localizationParams is EqualUnmodifiableMapView) return _localizationParams;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}


/// Create a copy of HomeActivityTargetModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeActivityTargetModelCopyWith<_HomeActivityTargetModel> get copyWith => __$HomeActivityTargetModelCopyWithImpl<_HomeActivityTargetModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeActivityTargetModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeActivityTargetModel&&(identical(other.patientId, patientId) || other.patientId == patientId)&&(identical(other.typeId, typeId) || other.typeId == typeId)&&(identical(other.content, content) || other.content == content)&&(identical(other.localizationKey, localizationKey) || other.localizationKey == localizationKey)&&const DeepCollectionEquality().equals(other.localizationParams, _localizationParams));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,patientId,typeId,content,localizationKey,const DeepCollectionEquality().hash(_localizationParams));
}

@override
String toString() {
    return 'HomeActivityTargetModel(patientId: $patientId, typeId: $typeId, content: $content, localizationKey: $localizationKey, localizationParams: $localizationParams)';
}


}

/// @nodoc
abstract mixin class _$HomeActivityTargetModelCopyWith<$Res> implements $HomeActivityTargetModelCopyWith<$Res> {
  factory _$HomeActivityTargetModelCopyWith(_HomeActivityTargetModel value, $Res Function(_HomeActivityTargetModel) _then) = __$HomeActivityTargetModelCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'patient_id') int? patientId,@JsonKey(name: 'type_id') int? typeId, String? content,@JsonKey(name: 'localization_key') String? localizationKey,@JsonKey(name: 'localization_params') Map<String, dynamic>? localizationParams
});




}
/// @nodoc
class __$HomeActivityTargetModelCopyWithImpl<$Res>
    implements _$HomeActivityTargetModelCopyWith<$Res> {
  __$HomeActivityTargetModelCopyWithImpl(this._self, this._then);

  final _HomeActivityTargetModel _self;
  final $Res Function(_HomeActivityTargetModel) _then;

/// Create a copy of HomeActivityTargetModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? patientId = freezed,Object? typeId = freezed,Object? content = freezed,Object? localizationKey = freezed,Object? localizationParams = freezed,}) {
  return _then(_HomeActivityTargetModel(
patientId: freezed == patientId ? _self.patientId : patientId // ignore: cast_nullable_to_non_nullable
as int?,typeId: freezed == typeId ? _self.typeId : typeId // ignore: cast_nullable_to_non_nullable
as int?,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,localizationKey: freezed == localizationKey ? _self.localizationKey : localizationKey // ignore: cast_nullable_to_non_nullable
as String?,localizationParams: freezed == localizationParams ? _self._localizationParams : localizationParams // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>?,
  ));
}


}

// dart format on
