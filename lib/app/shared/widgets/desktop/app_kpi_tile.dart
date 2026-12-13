import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_card.dart';
import 'package:flutter/material.dart';

/// Key figure: label, big number, optional weekly change and a note.
class AppKpiTile extends StatelessWidget {
  const AppKpiTile({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.note,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;

  /// e.g. "+2 this week", shown in green next to the number.
  final String? delta;
  final String? note;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppText.secondary.copyWith(color: t.muted)),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 10,
            children: [
              Text(
                value,
                style: AppText.kpi.copyWith(color: valueColor ?? t.ink),
              ),
              if (delta != null && delta!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    delta!,
                    style: AppText.caption.copyWith(
                      color: t.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          if (note != null && note!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              note!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: t.muted),
            ),
          ],
        ],
      ),
    );
  }
}
