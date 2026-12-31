import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../exports.dart';
import '../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;

/// The wine head of the sheets that add readings.
class DayReadingsHead extends StatelessWidget {
  const DayReadingsHead({
    super.key,
    required this.title,
    this.filled = 0,
    this.total = 0,
    this.patientName,
    this.patientKey = const ValueKey('day-patient'),
  });

  final String title;
  final String? patientName;
  final Key patientKey;

  /// How many of [total] boxes have a value; not shown without boxes.
  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return PatientPanel(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: panelGlass(radius: 14),
            child: Icon(Icons.science_outlined, size: 22, color: c.panelText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: type.heading2.copyWith(
                      fontSize: 18,
                      height: 1.25,
                      color: c.panelText,
                    ),
                  ),
                ),
                if (patientName case final name?) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline_rounded,
                        size: 14,
                        color: c.panelMuted,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: NLOwnText(
                          name,
                          key: patientKey,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.small.copyWith(
                            fontSize: 13,
                            color: c.panelMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (total > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: panelGlass(radius: 999),
              child: Text(
                context.ltr('$filled/$total'),
                style: type.small.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.panelText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A card of the sheet. [marked] outlines it once a value is in it.
class DayReadingsCard extends StatelessWidget {
  const DayReadingsCard({
    super.key,
    required this.child,
    this.marked = false,
    this.refused = false,
  });

  final Widget child;
  final bool marked;
  final bool refused;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return AnimatedContainer(
      duration: NewLookMetrics.reduceMotion(context)
          ? Duration.zero
          : NewLookMetrics.tap,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: refused
              ? c.danger
              : marked
              ? c.accent.withValues(alpha: .45)
              : c.hairline.withValues(alpha: .9),
        ),
        boxShadow: homeShadow(c),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// One of the registries to save in.
class DayEpisodeChoice extends StatelessWidget {
  const DayEpisodeChoice({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(13);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected
              ? c.accent.withValues(alpha: c.isDark ? .14 : .07)
              : c.isDark
              ? c.text.withValues(alpha: .05)
              : c.background,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: selected ? c.accent : c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 46),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    NLRadioMark(selected: selected, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: NLOwnText(
                        title,
                        style: context.nlType.small.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: c.text,
                        ),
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

/// Opens the way to one more lab.
class DayAddLab extends StatelessWidget {
  const DayAddLab({
    super.key,
    required this.label,
    required this.onTap,
    this.trailing = Icons.search_rounded,
  });

  final String label;
  final IconData trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return HomePress(
      scale: .98,
      child: Semantics(
        button: true,
        child: Material(
          color: c.isDark ? c.text.withValues(alpha: .06) : c.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: c.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: c.onPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: context.nlType.label.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                  ),
                  Icon(trailing, size: 20, color: c.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
