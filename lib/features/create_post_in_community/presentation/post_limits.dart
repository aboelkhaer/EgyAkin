import 'dart:io';

import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/network/api_error_handler.dart';
import 'package:egy_akin/app/network/failure.dart';
import 'package:egy_akin/app/services/localization_service.dart';
import 'package:egy_akin/app/utilities/local_files.dart';

/// What the server takes with one post, checked before anything is sent.
abstract final class PostLimits {
  static const int letters = 3000;
  static const int pictures = 10;
  static const int pictureMegabytes = 20;

  /// What to do with a text over the limit, null when it fits. The text is
  /// never cut by itself.
  static String? tooLong(int length) => length <= letters
      ? null
      : LocalizationService.instance
            .translate('Too long: take out {count} letters')
            .replaceAll('{count}', '${length - letters}');

  static String tooManyPictures() => LocalizationService.instance
      .translate(AppStrings.postTakesTenPictures)
      .replaceAll('{count}', '$pictures');

  /// The line about the first of [files] that is too large, null when all fit.
  static Future<String?> tooLarge(List<File> files) async {
    for (final file in files) {
      if (await LocalFiles.length(file) > pictureMegabytes * 1024 * 1024) {
        return LocalizationService.instance
            .translate(AppStrings.pictureTooLargeForPost)
            .replaceAll('{name}', LocalFiles.name(file))
            .replaceAll('{size}', '$pictureMegabytes');
      }
    }
    return null;
  }

  /// One line for a post that was not saved. A reason the doctor can act on
  /// (no internet, a refusal in words) is said as it is.
  static String notSaved(Failure failure) {
    if (failure.code == 413) return AppStrings.picturesTooLargeTogether;
    final reason = failure.message.trim();
    final general =
        reason.isEmpty ||
        reason == AppStrings.defaultError ||
        reason == AppStrings.internalServerError;
    final serverFault =
        failure.code >= ResponseCode.internalServerError &&
        reason != AppStrings.serverUpdating;
    return general || serverFault ? AppStrings.postNotSaved : reason;
  }
}
