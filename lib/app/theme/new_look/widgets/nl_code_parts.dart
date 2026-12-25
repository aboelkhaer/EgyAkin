import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_buttons.dart';

/// "We sent a 4-digit code to" + the email (left-to-right) + a change link.
class NLCodeSentTo extends StatelessWidget {
  const NLCodeSentTo({
    super.key,
    required this.prefix,
    required this.email,
    required this.changeLabel,
    required this.onChange,
    this.changeKey,
  });

  final String prefix;
  final String email;
  final String changeLabel;
  final VoidCallback onChange;
  final Key? changeKey;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(prefix, style: type.body.copyWith(color: c.muted)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 6, 4),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Icon(Icons.mail_outline_rounded, size: 18, color: c.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  textAlign: Directionality.of(context) == TextDirection.rtl
                      ? TextAlign.right
                      : TextAlign.left,
                  style: type.label.copyWith(color: c.text),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: NLLink(
                  key: changeKey,
                  label: changeLabel,
                  icon: Icons.edit_outlined,
                  weight: FontWeight.w600,
                  onTap: onChange,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How long a code works and where else to look for it.
class NLCodeHint extends StatelessWidget {
  const NLCodeHint({super.key});

  @override
  Widget build(BuildContext context) => Text(
        context.tr(AppStrings.nlCodeHint),
        style: context.nlType.small.copyWith(color: context.nl.muted),
      );
}

/// Under a code: "Resend the code in 0:42" while waiting, then a Resend link.
class NLResendRow extends StatelessWidget {
  const NLResendRow({
    super.key,
    required this.canResend,
    required this.waitLabel,
    required this.time,
    required this.resendLabel,
    required this.onResend,
    this.busy = false,
    this.resendKey,
  });

  final bool canResend;

  /// Text before [time], e.g. "Resend the code in".
  final String waitLabel;
  final String time;
  final String resendLabel;
  final VoidCallback onResend;

  /// A request is running: the link waits.
  final bool busy;
  final Key? resendKey;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    if (canResend) {
      return Center(
        child: Opacity(
          opacity: busy ? .5 : 1,
          child: NLLink(
            key: resendKey,
            label: resendLabel,
            icon: Icons.refresh_rounded,
            weight: FontWeight.w600,
            onTap: busy ? () {} : onResend,
          ),
        ),
      );
    }
    return SizedBox(
      height: NewLookMetrics.minTap,
      child: Center(
        child: Text.rich(
          TextSpan(
            style: type.small.copyWith(color: c.muted),
            children: [
              TextSpan(text: '$waitLabel '),
              TextSpan(
                text: time,
                style: TextStyle(
                  fontFamily: NewLookFonts.mono,
                  fontWeight: FontWeight.w500,
                  color: c.text,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
