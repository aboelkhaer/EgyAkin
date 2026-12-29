import 'package:egy_akin/app/shared/widgets/app_keys.dart';
import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_buttons.dart';
import 'nl_required.dart';

enum NLDialogTone { danger, warning, info, success, neutral }

/// Dialog card of the new look: icon badge, title, message, optional
/// extra content and up to two full-width buttons (main, then secondary).
///
/// Only draws: the caller keeps its own show function, barrier and pop
/// rules. Put it under a [NewLookTheme].
class NLDialog extends StatelessWidget {
  const NLDialog({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone = NLDialogTone.neutral,
    this.child,
    this.primaryLabel,
    this.onPrimary,
    this.primaryLoading = false,
    this.missing = const [],
    this.primaryKey,
    this.primaryLeading,
    this.primaryDestructive = false,
    this.secondaryLabel,
    this.onSecondary,
    this.secondaryKey,
    this.secondaryLeading,
    this.thirdLabel,
    this.onThird,
    this.thirdKey,
    this.thirdLeading,
    this.maxWidth = 420,
    this.featured = false,
  });

  /// Centred under a tinted head, with softer buttons.
  final bool featured;

  final String title;
  final String? message;
  final IconData? icon;
  final NLDialogTone tone;

  /// Shown between the message and the buttons.
  final Widget? child;

  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final bool primaryLoading;

  /// See [NLPrimaryButton.missing].
  final List<String> missing;
  final Key? primaryKey;

  /// Icon in front of the main button's label.
  final IconData? primaryLeading;

  /// Main button is a delete / block / remove action (darker red).
  final bool primaryDestructive;

  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final Key? secondaryKey;

  /// Icon in front of the second button's label.
  final IconData? secondaryLeading;

  /// A way out that is seldom meant, under the other two.
  final String? thirdLabel;
  final VoidCallback? onThird;
  final Key? thirdKey;
  final IconData? thirdLeading;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final (fg, bg) = switch (tone) {
      NLDialogTone.danger => (c.danger, c.dangerFill),
      NLDialogTone.warning => (c.warning, c.warningFill),
      NLDialogTone.info => (c.info, c.infoFill),
      NLDialogTone.success => (c.success, c.successFill),
      NLDialogTone.neutral => (c.accent, c.segmentTrack),
    };
    if (featured) return _featured(context, fg, bg);
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(
                    NewLookMetrics.cardRadius,
                  ),
                  border: Border.all(color: c.hairline),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 40,
                      offset: Offset(0, 16),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (icon != null) ...[
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: bg,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, size: 24, color: fg),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: type.heading2.copyWith(color: c.text),
                      ),
                    ),
                    if (message != null && message!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(message!, style: type.body.copyWith(color: c.muted)),
                    ],
                    if (child != null) ...[const SizedBox(height: 16), child!],
                    if (primaryLabel != null) ...[
                      const SizedBox(height: 24),
                      if (primaryLeading != null && !primaryLoading)
                        NLMissingLine(
                          missing,
                          padding: const EdgeInsets.only(bottom: 8),
                        ),
                      primaryLeading == null
                          ? NLPrimaryButton(
                              key: primaryKey,
                              label: primaryLabel!,
                              loading: primaryLoading,
                              missing: missing,
                              arrow: false,
                              height: 50,
                              destructive: primaryDestructive,
                              onPressed: onPrimary,
                            )
                          : _LeadingPrimary(
                              key: primaryKey,
                              label: primaryLabel!,
                              icon: primaryLeading!,
                              loading: primaryLoading,
                              destructive: primaryDestructive,
                              onPressed: missing.isEmpty ? onPrimary : null,
                            ),
                    ],
                    if (secondaryLabel != null) ...[
                      SizedBox(height: primaryLabel != null ? 10 : 24),
                      NLSecondaryButton(
                        key: secondaryKey,
                        label: secondaryLabel!,
                        height: 50,
                        leading: secondaryLeading == null
                            ? null
                            : Icon(secondaryLeading, size: 18),
                        onPressed: onSecondary,
                      ),
                    ],
                    if (thirdLabel != null) ...[
                      const SizedBox(height: 6),
                      TextButton.icon(
                        key: thirdKey,
                        onPressed: onThird,
                        style: TextButton.styleFrom(foregroundColor: c.danger),
                        icon: Icon(thirdLeading, size: 18),
                        label: Text(thirdLabel!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _featured(BuildContext context, Color fg, Color bg) {
    final c = context.nl;
    final type = context.nlType;
    final radius = BorderRadius.circular(26);
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: radius,
                  border: Border.all(color: c.hairline.withValues(alpha: .8)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 48,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(22, 26, 22, 8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [bg, bg.withValues(alpha: 0)],
                        ),
                      ),
                      child: Column(
                        children: [
                          if (icon != null) ...[
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: fg.withValues(alpha: .1),
                                shape: BoxShape.circle,
                              ),
                              child: Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: c.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: fg.withValues(alpha: .25),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: fg.withValues(alpha: .18),
                                      blurRadius: 18,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Icon(icon, size: 28, color: fg),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: type.heading2.copyWith(
                                fontSize: 21,
                                color: c.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (message != null && message!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: c.isDark
                                    ? c.text.withValues(alpha: .06)
                                    : c.background,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                message!,
                                textAlign: TextAlign.center,
                                style: type.small.copyWith(
                                  fontSize: 14,
                                  height: 1.5,
                                  color: c.text.withValues(alpha: .8),
                                ),
                              ),
                            ),
                          if (child != null) ...[
                            const SizedBox(height: 14),
                            child!,
                          ],
                          if (primaryLabel != null) ...[
                            const SizedBox(height: 18),
                            if (primaryLeading != null && !primaryLoading)
                              NLMissingLine(
                                missing,
                                padding: const EdgeInsets.only(bottom: 8),
                              ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: c.isDark
                                    ? null
                                    : [
                                        BoxShadow(
                                          color: c.primary.withValues(
                                            alpha: .22,
                                          ),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                              ),
                              child: _LeadingPrimary(
                                key: primaryKey,
                                label: primaryLabel!,
                                icon: primaryLeading ?? Icons.check_rounded,
                                loading: primaryLoading,
                                destructive: primaryDestructive,
                                radius: 15,
                                onPressed: missing.isEmpty ? onPrimary : null,
                              ),
                            ),
                          ],
                          if (secondaryLabel != null) ...[
                            const SizedBox(height: 10),
                            TextButton.icon(
                              key: secondaryKey,
                              onPressed: onSecondary,
                              style: TextButton.styleFrom(
                                foregroundColor: c.text,
                                backgroundColor: c.isDark
                                    ? c.text.withValues(alpha: .08)
                                    : c.segmentTrack,
                                minimumSize: const Size.fromHeight(50),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                textStyle: type.button,
                              ),
                              icon: Icon(
                                secondaryLeading ?? Icons.close_rounded,
                                size: 18,
                                color: c.accent,
                              ),
                              label: Text(secondaryLabel!),
                            ),
                          ],
                          if (thirdLabel != null) ...[
                            const SizedBox(height: 6),
                            TextButton.icon(
                              key: thirdKey,
                              onPressed: onThird,
                              style: TextButton.styleFrom(
                                foregroundColor: c.danger,
                                minimumSize: const Size.fromHeight(44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                textStyle: type.label.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              icon: Icon(thirdLeading, size: 18),
                              label: Text(thirdLabel!),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Main button with an icon before the label (store icon on update).
class _LeadingPrimary extends StatelessWidget {
  const _LeadingPrimary({
    super.key,
    required this.label,
    required this.icon,
    required this.loading,
    required this.destructive,
    required this.onPressed,
    this.radius = NewLookMetrics.radius,
  });

  final double radius;
  final String label;
  final IconData icon;
  final bool loading;
  final bool destructive;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final off = onPressed == null && !loading;
    final ink = off ? c.muted : c.onPrimary;
    return MainAction(
      onPressed: loading ? null : onPressed,
      destructive: destructive,
      child: Semantics(
        button: true,
        enabled: onPressed != null && !loading,
        label: label,
        excludeSemantics: true,
        child: SizedBox(
          height: 50,
          width: double.infinity,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(radius),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(
                color: off
                    ? c.segmentTrack
                    : destructive
                    ? c.destructive
                    : null,
                gradient: off || destructive ? null : c.primaryGradient,
              ),
              child: InkWell(
                onTap: loading ? null : onPressed,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loading)
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.6,
                          color: c.onPrimary,
                          backgroundColor: c.onPrimary.withValues(alpha: .25),
                        ),
                      )
                    else
                      Icon(icon, size: 20, color: ink),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.button.copyWith(color: ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fade and a small scale, skipped under reduced motion. For
/// `showGeneralDialog(transitionBuilder: ...)`.
Widget nlDialogTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  if (NewLookMetrics.reduceMotion(context)) return child;
  final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
  return FadeTransition(
    opacity: curved,
    child: ScaleTransition(
      scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
      child: child,
    ),
  );
}
