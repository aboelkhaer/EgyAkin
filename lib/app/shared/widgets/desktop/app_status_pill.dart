import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:flutter/material.dart';

enum AppStatusTone { success, warning, info, primary, neutral, danger }

/// Small rounded status label (Submitted, Draft, Pending outcome, Consult,
/// Verified, Admin only).
class AppStatusPill extends StatelessWidget {
  const AppStatusPill({
    super.key,
    required this.label,
    this.tone = AppStatusTone.neutral,
    this.width,
  });

  const AppStatusPill.submitted({super.key, required this.label, this.width})
    : tone = AppStatusTone.success;

  const AppStatusPill.draft({super.key, required this.label, this.width})
    : tone = AppStatusTone.warning;

  final String label;
  final AppStatusTone tone;

  /// Fixed width with centred text, so pills in a list line up.
  final double? width;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (Color bg, Color fg) = switch (tone) {
      AppStatusTone.success => (t.successSoft, t.successText),
      AppStatusTone.warning => (t.warningSoft, t.warningText),
      AppStatusTone.info => (t.infoSoft, t.infoText),
      AppStatusTone.primary => (t.primarySoft, t.primaryText),
      AppStatusTone.danger => (t.dangerSoft, t.danger),
      AppStatusTone.neutral => (t.surfaceMuted, t.inkSoft),
    };
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: width == null ? null : TextAlign.center,
        style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Small count badge for sidebar items and tabs.
class AppCountBadge extends StatelessWidget {
  const AppCountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
      decoration: BoxDecoration(
        color: t.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppText.caption.copyWith(
          color: t.primaryText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
