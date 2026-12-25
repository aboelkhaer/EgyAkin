import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_own_text.dart';

/// The label over a field or a choice, with a red star when the form cannot
/// be sent without it. Screen readers hear "required" instead of the star.
class NLFieldLabel extends StatelessWidget {
  const NLFieldLabel(this.label, {super.key, this.required = false, this.style});

  final String label;
  final bool required;

  /// Default: the field label style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final style =
        this.style ?? context.nlType.label.copyWith(color: c.text);
    if (!required) return NLOwnText(label, style: style);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          child: NLOwnText(
            label,
            semanticsLabel: '$label, ${context.tr('required')}',
            style: style,
          ),
        ),
        ExcludeSemantics(
          child: Text(' *', style: style.copyWith(color: c.danger)),
        ),
      ],
    );
  }
}

/// "Still needed: Full name, Age", next to a main button that is off until
/// they are given. Draws nothing when nothing is missing.
class NLMissingLine extends StatelessWidget {
  const NLMissingLine(
    this.missing, {
    super.key,
    this.padding = EdgeInsets.zero,
    this.link = false,
  });

  /// Names of the missing fields as the form labels them, already translated.
  final List<String> missing;

  /// Kept only while the line is drawn.
  final EdgeInsetsGeometry padding;

  /// Drawn as a link: a tap goes to the first missing field.
  final bool link;

  @override
  Widget build(BuildContext context) {
    if (missing.isEmpty) return const SizedBox.shrink();
    final c = context.nl;
    final arabic = context.currentLocale?.languageCode == 'ar';
    return Padding(
      padding: padding,
      child: Text(
        context
            .tr('Still needed: {items}')
            .replaceAll('{items}', missing.join(arabic ? '، ' : ', ')),
        style: context.nlType.small.copyWith(
          color: link ? c.accent : c.muted,
          fontWeight: link ? FontWeight.w600 : null,
        ),
      ),
    );
  }
}

/// "Study title (at least 3 letters)": how [NLMissingLine] names a field that
/// was started but is still too short.
String nlAtLeast(BuildContext context, String field, int letters) => context
    .tr('{field} (at least {count} letters)')
    .replaceAll('{field}', field)
    .replaceAll('{count}', '$letters');
