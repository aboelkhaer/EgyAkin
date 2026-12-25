import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/widgets.dart';

/// "1 member" or "4 members", in the app's language.
String membersCountLine(BuildContext context, int? count) =>
    _line(context, count ?? 0, '1 member', '{count} members');

/// "1 post" or "4 posts", in the app's language.
String postsCountLine(BuildContext context, int? count) =>
    _line(context, count ?? 0, '1 post', '{count} posts');

String _line(BuildContext context, int count, String one, String many) =>
    count == 1
    ? context.tr(one)
    : context.tr(many).replaceAll('{count}', '$count');
