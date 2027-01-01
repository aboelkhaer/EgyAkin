import 'package:freezed_annotation/freezed_annotation.dart';
part 'reset_password_model_response.freezed.dart';
part 'reset_password_model_response.g.dart';

@freezed
abstract class ResetPasswordModelResponse with _$ResetPasswordModelResponse {
  const factory ResetPasswordModelResponse({
    bool? success,
    // String? message,
    /// Given with a right code; the new password is sent with it.
    @JsonKey(name: 'reset_token') String? resetToken,
  }) = _ResetPasswordModelResponse;
  factory ResetPasswordModelResponse.fromJson(Map<String, dynamic> json) =>
      _$ResetPasswordModelResponseFromJson(json);
}
