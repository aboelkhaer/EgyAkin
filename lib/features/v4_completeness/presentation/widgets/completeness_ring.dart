import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// Completeness ring: percent in the middle, success at 100, warning below.
class CompletenessRing extends StatelessWidget {
  const CompletenessRing({super.key, required this.percent, this.size = 54});

  final int percent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final color = percent >= 100 ? c.success : c.warning;
    return Semantics(
      label: '$percent%',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: percent / 100,
                strokeWidth: size / 10,
                backgroundColor: c.segmentTrack,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            Text(
              '$percent%',
              textDirection: TextDirection.ltr,
              style: context.nlType.label.copyWith(
                fontSize: size * 0.24,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status pill: warning ("3 missing", "Below minimum case") or success
/// ("Minimum reached").
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, this.success = false});

  final String label;
  final bool success;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: success ? c.successFill : c.warningFill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.nlType.small.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: success ? c.success : c.warning,
        ),
      ),
    );
  }
}
