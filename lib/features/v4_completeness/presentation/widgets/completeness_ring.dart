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

/// "N missing" and "Below minimum case" on a draft (v4 keys only: nothing
/// shows when the server does not send them, so v3 looks as before).
class DraftCompletenessPills extends StatelessWidget {
  const DraftCompletenessPills({
    super.key,
    this.missingCount,
    this.minimumComplete,
  });

  final int? missingCount;
  final bool? minimumComplete;

  @override
  Widget build(BuildContext context) {
    final pills = <Widget>[
      if (missingCount != null && missingCount! > 0)
        StatusPill(
          key: const ValueKey('draft-missing-pill'),
          label: context.tr('{n} missing').replaceAll('{n}', '$missingCount'),
        ),
      if (minimumComplete == false)
        StatusPill(
          key: const ValueKey('draft-minimum-pill'),
          label: context.tr('Below minimum case'),
        ),
    ];
    if (pills.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(spacing: 6, runSpacing: 4, children: pills),
    );
  }
}
