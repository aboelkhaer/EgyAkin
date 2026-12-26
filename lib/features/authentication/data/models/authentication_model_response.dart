// ignore_for_file: invalid_annotation_target
import 'package:egy_akin/exports.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'authentication_model_response.freezed.dart';
part 'authentication_model_response.g.dart';

@freezed
abstract class AuthenticationModelResponse with _$AuthenticationModelResponse {
  const factory AuthenticationModelResponse({
    bool? value,
    String? token,
    @JsonKey(name: 'data') DoctorModel? doctorModel,
    String? provider,
    List<String>? permissions,
    /// Present when registration redeemed an external consultation invite.
    RegisterInviteInfo? invite,
  }) = _AuthenticationModelResponse;
  factory AuthenticationModelResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthenticationModelResponseFromJson(json);
}

@freezed
abstract class RegisterInviteInfo with _$RegisterInviteInfo {
  const factory RegisterInviteInfo({
    bool? accepted,
    bool? trusted,
    @JsonKey(name: 'syndicate_verified') bool? syndicateVerified,
    @JsonKey(name: 'consultation_ids') List<int>? consultationIds,

    /// Why the invitation could not be used, when it was not [accepted].
    String? message,
  }) = _RegisterInviteInfo;

  factory RegisterInviteInfo.fromJson(Map<String, dynamic> json) =>
      _$RegisterInviteInfoFromJson(json);
}

@freezed
abstract class DoctorModel with _$DoctorModel {
  const factory DoctorModel({
    int? id,
    @JsonKey(name: 'name', readValue: _readDoctorFirstName) String? firstName,
    @JsonKey(name: 'lname', readValue: _readDoctorLastName) String? lastName,
    String? email,
    String? age,
    String? fcmToken,
    String? specialty,
    String? token,
    String? password,
    String? workingplace,
    String? isSyndicateCardRequired,
    String? phone,
    String? job,
    String? gender,
    @JsonKey(name: 'image', readValue: _readDoctorImage) String? image,
    @JsonKey(name: 'password_confirmation') String? passwordConfirmation,
    @JsonKey(name: 'syndicate_card') String? syndicateCard,
    @JsonKey(name: 'patients_count') String? patientsCount,
    String? highestdegree,
    @JsonKey(name: 'registration_number') String? registrationNumber,
    @JsonKey(name: 'email_verified_at') String? emailVerifiedAt,
    @JsonKey(name: 'phone_verified_at') String? phoneVerifiedAt,
    @JsonKey(name: 'invitation_id') int? invitationId,
    @JsonKey(name: 'deviceId') String? deviceId,
    bool? blocked,
    bool? limited,
    List<PatientHomeDataModel>? patients,
    @JsonKey(name: 'user_type') String? userType,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
  }) = _DoctorModel;
  factory DoctorModel.fromJson(Map<String, dynamic> json) =>
      _$DoctorModelFromJson(json);
}

Object? _readDoctorFirstName(Map json, String key) {
  return json['name'] ??
      json['first_name'] ??
      json['firstName'] ??
      json['full_name'];
}

Object? _readDoctorLastName(Map json, String key) {
  return json['lname'] ?? json['last_name'] ?? json['lastName'];
}

Object? _readDoctorImage(Map json, String key) {
  return json['image'] ??
      json['avatar'] ??
      json['profile_image'] ??
      json['profileImage'] ??
      json['photo'];
}
