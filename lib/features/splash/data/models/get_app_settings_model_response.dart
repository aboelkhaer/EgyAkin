// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
part 'get_app_settings_model_response.freezed.dart';
part 'get_app_settings_model_response.g.dart';

@freezed
abstract class GetAppSettingsModelResponse with _$GetAppSettingsModelResponse {
  const factory GetAppSettingsModelResponse({
    @JsonKey(name: 'app_freeze') bool? appFreeze,
    @JsonKey(name: 'force_update') bool? forceUpdate,
    @JsonKey(name: 'registration_form_version') String? registrationFormVersion,

    /// v4 only: which patient screens to open (3 old, 4 new). Absent → 3.
    @JsonKey(name: 'patient_api_version') int? patientApiVersion,

    /// v4 only: where doctors write to for help.
    @JsonKey(name: 'support_email') String? supportEmail,
  }) = _GetAppSettingsModelResponse;
  factory GetAppSettingsModelResponse.fromJson(Map<String, dynamic> json) =>
      _$GetAppSettingsModelResponseFromJson(json);
}
