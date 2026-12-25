import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/localization_service.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';

/// A post or comment may carry a patient's number or name. The server then
/// answers 422 with [field] and waits for the doctor's word: this asks once
/// and sends the same text again. It sits on every call, so posts, polls,
/// comments and replies ask in the same way.
abstract final class IdentityQuestion {
  static const field = 'identity_confirmation';
  static const answer = 'identity_confirmed';

  /// What the server asks about, or null for any other answer.
  static List<String>? of(DioException e) {
    final body = e.response?.data;
    if (e.response?.statusCode != 422 || body is! Map) return null;
    final errors = body['errors'];
    final asks = errors is Map ? errors[field] : null;
    if (asks is! List || asks.isEmpty) return null;
    return [for (final line in asks) '$line'];
  }

  /// The same request with the doctor's yes.
  static RequestOptions confirmed(RequestOptions options) {
    final data = options.data;
    return options.copyWith(
      data: switch (data) {
        FormData() => data.clone()..fields.add(const MapEntry(answer, '1')),
        Map() => {...data, answer: true},
        _ => {answer: true},
      },
    );
  }

  static Future<void> handle(
    Dio dio,
    DioException e,
    List<String> asks,
    ErrorInterceptorHandler handler,
    BuildContext? context,
  ) async {
    final tr = LocalizationService.instance.translate;
    var sure = false;
    if (context != null && context.mounted) {
      sure = await askNLQuestion(
        context,
        title: tr('Is there anything that shows who the patient is?'),
        message: asks.join('\n'),
        icon: Icons.privacy_tip_outlined,
        yes: tr('Post anyway'),
        yesIcon: Icons.send_rounded,
        no: tr('Go back and change it'),
        noIcon: Icons.edit_outlined,
        noFirst: true,
      );
    }
    if (!sure) {
      return handler.next(
        e.copyWith(
          response: Response<dynamic>(
            requestOptions: e.requestOptions,
            statusCode: 422,
            data: {'message': tr('Not posted yet. Change the text, then send it again.')},
          ),
        ),
      );
    }
    try {
      handler.resolve(await dio.fetch<dynamic>(confirmed(e.requestOptions)));
    } on DioException catch (second) {
      handler.next(second);
    }
  }
}
