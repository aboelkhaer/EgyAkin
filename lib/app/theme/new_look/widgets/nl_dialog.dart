import 'package:egy_akin/app/shared/widgets/app_keys.dart';
import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_buttons.dart';
import 'nl_required.dart';
import 'nl_wine_header.dart';

enum NLDialogTone { danger, warning, info, success, neutral }

/// Dialog card of the new look: a wine head with the icon on its edge, then
/// the title, message, optional extra content and full-width buttons (main,
/// secondary, and a third that is seldom meant).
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
  });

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

  static const _radius = 26.0;
  static const _buttonRadius = 15.0;
  static const _head = 78.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final mark = icon ?? primaryLeading;
    final text = message ?? '';
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(_radius),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x4D000000),
                      blurRadius: 48,
                      offset: Offset(0, 20),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Head(
                      height: _head,
                      radius: _radius,
                      icon: mark,
                      tone: icon == null && primaryDestructive
                          ? NLDialogTone.danger
                          : tone,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                          if (text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              text,
                              textAlign: TextAlign.center,
                              style: type.body.copyWith(
                                fontSize: 15,
                                height: 1.5,
                                color: c.muted,
                              ),
                            ),
                          ],
                          if (child != null) ...[
                            const SizedBox(height: 16),
                            child!,
                          ],
                          if (primaryLabel != null) ...[
                            const SizedBox(height: 22),
                            ..._primary(),
                          ],
                          if (secondaryLabel != null) ...[
                            SizedBox(height: primaryLabel != null ? 10 : 22),
                            NLSecondaryButton(
                              key: secondaryKey,
                              label: secondaryLabel!,
                              height: 50,
                              radius: _buttonRadius,
                              leading: secondaryLeading == null
                                  ? null
                                  : Icon(
                                      secondaryLeading,
                                      size: 18,
                                      color: c.accent,
                                    ),
                              onPressed: onSecondary,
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
                                  borderRadius: BorderRadius.circular(
                                    _buttonRadius,
                                  ),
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

  List<Widget> _primary() => [
    if (primaryLeading != null && !primaryLoading)
      NLMissingLine(missing, padding: const EdgeInsets.only(bottom: 8)),
    primaryLeading == null
        ? NLPrimaryButton(
            key: primaryKey,
            label: primaryLabel!,
            loading: primaryLoading,
            missing: missing,
            arrow: false,
            height: 50,
            radius: _buttonRadius,
            destructive: primaryDestructive,
            onPressed: onPrimary,
          )
        : _LeadingPrimary(
            key: primaryKey,
            label: primaryLabel!,
            icon: primaryLeading!,
            loading: primaryLoading,
            destructive: primaryDestructive,
            radius: _buttonRadius,
            onPressed: missing.isEmpty ? onPrimary : null,
          ),
  ];
}

/// The wine band of the card, with the icon in its tone's colour half over
/// the lower edge.
class _Head extends StatelessWidget {
  const _Head({
    required this.height,
    required this.radius,
    required this.icon,
    required this.tone,
  });

  final double height;
  final double radius;
  final IconData? icon;
  final NLDialogTone tone;

  static const _badge = 72.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final (fg, bg) = switch (tone) {
      NLDialogTone.danger => (c.danger, c.dangerFill),
      NLDialogTone.warning => (c.warning, c.warningFill),
      NLDialogTone.info => (c.info, c.infoFill),
      NLDialogTone.success => (c.success, c.successFill),
      NLDialogTone.neutral => (c.accent, c.segmentTrack),
    };
    final top = BorderRadius.vertical(top: Radius.circular(radius));
    if (icon == null) {
      return NLWinePanel(
        borderRadius: top,
        child: const SizedBox(height: 14, width: double.infinity),
      );
    }
    return SizedBox(
      height: height + _badge / 2,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: height,
            child: NLWinePanel(
              borderRadius: top,
              child: const SizedBox.expand(),
            ),
          ),
          Container(
            width: _badge,
            height: _badge,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(color: c.surface, shape: BoxShape.circle),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
                border: Border.all(color: fg.withValues(alpha: .22)),
              ),
              child: Icon(icon, size: 28, color: fg),
            ),
          ),
        ],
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
