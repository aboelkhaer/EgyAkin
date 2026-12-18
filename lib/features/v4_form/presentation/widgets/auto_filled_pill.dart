import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// Small pill on a field the app filled: "From ID" (info) or
/// "From your last case" (muted). Tapping it clears the value.
class AutoFilledPill extends StatelessWidget {
  const AutoFilledPill({
    super.key,
    required this.label,
    this.muted = false,
    this.onClear,
  });

  final String label;
  final bool muted;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final fg = muted ? c.muted : c.info;
    final bg = muted ? c.segmentTrack : c.infoFill;
    return Semantics(
      button: onClear != null,
      child: GestureDetector(
        onTap: onClear,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr(label),
                style: context.nlType.small.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
              if (onClear != null) ...[
                const SizedBox(width: 4),
                Icon(Icons.close_rounded, size: 14, color: fg),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
