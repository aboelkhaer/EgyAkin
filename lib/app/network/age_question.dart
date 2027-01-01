import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/localization_service.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';

/// A new date of birth may give an age far from the saved one: 2026 picked
/// for 1972 makes a patient of 54 a newborn. The server then answers 422 with
/// [code], saves nothing and waits for the doctor's word: this asks once and
/// sends the same request again. It sits on every call, as `IdentityQuestion`
/// does, so the form, Add with AI and a data query ask in the same way.
abstract final class AgeQuestion {
  static const code = 'age_confirmation';
  static const answer = 'age_confirmed';

  /// What the server asks, or null for any other answer.
  static String? of(DioException e) {
    final body = e.response?.data;
    if (e.response?.statusCode != 422 || body is! Map) return null;
    if (body['code'] != code || e.requestOptions.data is! Map) return null;
    return '${body['message']}';
  }

  /// The same request with the doctor's yes.
  static RequestOptions confirmed(RequestOptions options) =>
      options.copyWith(data: {...options.data as Map, answer: true});

  /// Whether the date is right; no is the main button.
  static Future<bool> ask(BuildContext context, String message) {
    final tr = LocalizationService.instance.translate;
    return askNLQuestion(
      context,
      title: tr('Is this date of birth right?'),
      message: message,
      icon: Icons.cake_outlined,
      yes: tr('Yes, the date is right'),
      yesIcon: Icons.check_rounded,
      no: tr('Go back and change it'),
      noIcon: Icons.edit_outlined,
      noFirst: true,
    );
  }

  /// After a no the server's answer goes on as it came: nothing was saved,
  /// and the page shows its reason.
  static Future<void> handle(
    Dio dio,
    DioException e,
    String message,
    ErrorInterceptorHandler handler,
    BuildContext? context,
  ) async {
    final sure = context != null && context.mounted
        ? await ask(context, message)
        : false;
    if (!sure) return handler.next(e);
    try {
      handler.resolve(await dio.fetch<dynamic>(confirmed(e.requestOptions)));
    } on DioException catch (second) {
      handler.next(second);
    }
  }
}
