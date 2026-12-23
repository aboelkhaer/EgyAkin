import 'package:flutter/material.dart';

import '../../../exports.dart';

/// Spoken label for a round icon-only button, picked from its icon.
/// Returns null when the icon has no obvious meaning.
String? iconSemanticLabel(BuildContext context, IconData icon) {
  final m = MaterialLocalizations.of(context);
  if (icon == Icons.arrow_back_ios_new_rounded ||
      icon == Icons.arrow_back_ios_rounded ||
      icon == Icons.arrow_back_rounded ||
      icon == Icons.arrow_back) {
    return m.backButtonTooltip;
  }
  if (icon == Icons.close_rounded || icon == Icons.close) {
    return m.closeButtonTooltip;
  }
  if (icon == Icons.more_vert_rounded ||
      icon == Icons.more_vert ||
      icon == Icons.more_horiz_rounded ||
      icon == Icons.more_horiz) {
    return m.showMenuTooltip;
  }
  if (icon == Icons.search_rounded || icon == Icons.search) {
    return m.searchFieldLabel;
  }
  if (icon == Icons.chat_bubble_outline_rounded ||
      icon == Icons.chat_bubble_outline) {
    return context.tr(AppStrings.comment);
  }
  if (icon == Icons.bookmark ||
      icon == Icons.bookmark_border ||
      icon == Icons.bookmark_rounded ||
      icon == Icons.bookmark_border_rounded) {
    return context.tr(AppStrings.save);
  }
  if (icon == Icons.share_rounded || icon == Icons.ios_share_rounded) {
    return context.tr(AppStrings.share);
  }
  if (icon == Icons.edit_rounded || icon == Icons.edit_outlined) {
    return context.tr(AppStrings.edit);
  }
  if (icon == Icons.delete_rounded || icon == Icons.delete_outline_rounded) {
    return m.deleteButtonTooltip;
  }
  return null;
}
