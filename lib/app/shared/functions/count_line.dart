import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:flutter/widgets.dart';

/// "1 member" or "4 members", in the app's language.
String membersCountLine(BuildContext context, int? count) =>
    _line(context, count ?? 0, '{count} members');

/// "1 post" or "4 posts", in the app's language.
String postsCountLine(BuildContext context, int? count) =>
    _line(context, count ?? 0, '{count} posts');

String _line(BuildContext context, int count, String text) =>
    context.trCount(text, count);
