// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';
part 'gfr_calculator_model_response.freezed.dart';
part 'gfr_calculator_model_response.g.dart';

@freezed
abstract class GFRCalculatorModelResponse with _$GFRCalculatorModelResponse {
  const factory GFRCalculatorModelResponse({
    String? age,
    String? creatinine,
    String? gender,
    String? equationType,
    String? weight,
    String? height,
  }) = _GFRCalculatorModelResponse;
  factory GFRCalculatorModelResponse.fromJson(Map<String, dynamic> json) =>
      _$GFRCalculatorModelResponseFromJson(json);
}

@freezed
abstract class GFRCalculatorHistoryModelResponse
    with _$GFRCalculatorHistoryModelResponse {
  const factory GFRCalculatorHistoryModelResponse({
    String? age,
    String? creatinine,
    String? cystatin,
    String? gender,
    String? result,
    String? date,
    String? weight,
    String? height,
    String? equationType,
    /// `mg/dL` or `umol/L`. Null means mg/dL (older saved entries).
    String? creatinineUnit,
  }) = _GFRCalculatorHistoryModelResponse;
  factory GFRCalculatorHistoryModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$GFRCalculatorHistoryModelResponseFromJson(json);
}
