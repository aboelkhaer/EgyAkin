import 'package:dio/dio.dart';

import '../../app/network/plain_server_message.dart';
import 'patient_api_models.dart';

enum PatientApiFailure {
  offline,
  signedOut,
  forbidden,
  notFound,

  /// 409 on create: the national ID already has a file ([card]).
  duplicate,

  /// 422: field [errors].
  invalid,

  /// 429: try again after [retryAfter].
  throttled,
  failed,
}

/// Why a page of a patient can't open for this account; trying again can't
/// help.
enum PatientRefusal {
  closed,
  gone;

  static PatientRefusal? of(Object error) {
    final failure = switch (error) {
      PatientApiException e => e.failure,
      DioException e => PatientApiException.fromDio(e).failure,
      _ => null,
    };
    return switch (failure) {
      PatientApiFailure.forbidden => closed,
      PatientApiFailure.notFound => gone,
      _ => null,
    };
  }
}

class PatientApiException implements Exception {
  const PatientApiException(
    this.failure, {
    this.message,
    this.errors = const {},
    this.card,
    this.retryAfter,
    this.training,
    this.code,
    this.unanswered = false,
  });

  /// [code] of a 413: the request was larger than the server takes.
  static const tooLarge = 'too_large';

  final PatientApiFailure failure;

  /// The server's own message (already in the user's language).
  final String? message;
  final Map<String, List<String>> errors;
  final PatientCard? card;
  final Duration? retryAfter;

  /// 403 on create: the training to finish first, e.g. `first_case`.
  final String? training;

  /// The server's reason key, e.g. `not_enrolled` (409 in a study).
  final String? code;

  /// The request may have reached the server, but its answer never came.
  final bool unanswered;

  factory PatientApiException.fromDio(DioException e) {
    final status = e.response?.statusCode;
    final body = e.response?.data;
    final map = body is Map ? body : const {};
    final message = plainServerMessage(map['message']);
    if (status == null) {
      return PatientApiException(
        switch (e.type) {
          DioExceptionType.connectionError ||
          DioExceptionType.connectionTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.sendTimeout => PatientApiFailure.offline,
          _ => PatientApiFailure.failed,
        },
        unanswered: switch (e.type) {
          DioExceptionType.receiveTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.unknown => true,
          _ => false,
        },
      );
    }
    final errors = <String, List<String>>{};
    final raw = map['errors'];
    if (raw is Map) {
      raw.forEach((k, v) {
        errors['$k'] = v is List ? v.map((e) => '$e').toList() : ['$v'];
      });
    }
    final retry = num.tryParse('${map['retry_after']}');
    return PatientApiException(
      switch (status) {
        401 => PatientApiFailure.signedOut,
        403 => PatientApiFailure.forbidden,
        404 || 410 => PatientApiFailure.notFound,
        409 => PatientApiFailure.duplicate,
        422 => PatientApiFailure.invalid,
        429 => PatientApiFailure.throttled,
        _ => PatientApiFailure.failed,
      },
      message: message,
      errors: errors,
      card: PatientCard.fromJson(map['card']),
      retryAfter: retry == null ? null : Duration(seconds: retry.toInt()),
      training: map['training']?.toString(),
      code: map['code']?.toString() ?? (status == 413 ? tooLarge : null),
    );
  }

  @override
  String toString() => 'PatientApiException($failure, $message)';
}
