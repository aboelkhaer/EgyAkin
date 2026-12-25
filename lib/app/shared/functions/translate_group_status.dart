import 'package:flutter/material.dart';
import '../../utilities/translation_extension.dart';

/// What the button beside a group says. An invitation that was declined is
/// over: the doctor can ask again. A [private] group is asked, not joined.
String translateGroupStatus(
  String status,
  BuildContext context, {
  bool private = false,
}) {
  switch (status.toLowerCase()) {
    case 'invited':
      return context.tr('Invited');
    case 'accepted':
      return context.tr('Accepted');
    case 'pending':
      return context.tr('Asked to join');
    case 'joined':
      return context.tr('Joined');
    default:
      return context.tr(private ? 'Ask to join' : 'Join');
  }
} 