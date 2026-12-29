import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import '../../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;

/// The new-look colours for a widget that is told whether it is dark.
NewLookColors consultColors(bool isDark) =>
    isDark ? NewLookColors.dark : NewLookColors.light;

Color consultInset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// The wine head of a page that asks about a patient.
class ConsultHeader extends StatelessWidget {
  const ConsultHeader({
    super.key,
    required this.isDark,
    required this.title,
    required this.icon,
    required this.onBack,
    this.patientLine,
    this.hint,
    this.badge,
    this.compact = false,
  });

  final bool isDark;
  final String title;
  final IconData icon;
  final VoidCallback onBack;
  final String? patientLine;
  final String? hint;
  final String? badge;

  /// Only the title, while the keyboard is up.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = consultColors(isDark);
    final type = context.nlType;
    final line = patientLine;
    final note = hint;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: PatientPanel(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26)),
        padding: EdgeInsets.fromLTRB(
          14,
          MediaQuery.paddingOf(context).top + 8,
          16,
          16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: context.tr('Back'),
                  child: Material(
                    color: Colors.white.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(13),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onBack,
                      child: SizedBox.square(
                        dimension: 40,
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 17,
                          color: c.panelText,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PageFromLine(
                    name: title,
                    color: c.panelMuted,
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.heading2.copyWith(
                          fontSize: 19,
                          height: 1.3,
                          color: c.panelText,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (badge case final badge?)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: c.paper,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge,
                      style: type.small.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.paperText,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 38,
                    height: 38,
                    decoration: panelGlass(radius: 12),
                    child: Icon(icon, size: 19, color: c.panelText),
                  ),
              ],
            ),
            if (!compact && line != null && line.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: panelGlass(radius: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: 17,
                        color: c.panelText,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        line,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(
                          fontSize: 12.5,
                          height: 1.45,
                          color: c.panelText.withValues(alpha: .88),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (!compact && note != null && note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                note,
                style: type.small.copyWith(fontSize: 12.5, color: c.panelMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// An illustration of one main icon and two small ones.
class ConsultArt extends StatelessWidget {
  const ConsultArt({
    super.key,
    required this.colors,
    required this.icon,
    required this.first,
    required this.second,
  });

  final NewLookColors colors;
  final IconData icon;
  final IconData first;
  final IconData second;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    Widget ring(double size, double alpha) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.accent.withValues(alpha: alpha),
      ),
    );
    Widget badge(IconData icon, Color color) => Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: c.hairline),
        boxShadow: homeShadow(c),
      ),
      child: Icon(icon, size: 17, color: color),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: 176,
        height: 132,
        child: Stack(
          alignment: Alignment.center,
          children: [
            ring(130, .05),
            ring(98, .09),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: c.primaryGradient,
                borderRadius: BorderRadius.circular(21),
                boxShadow: homeShadow(c, tint: c.primary),
              ),
              child: Icon(icon, size: 31, color: c.onPrimary),
            ),
            PositionedDirectional(
              top: 10,
              end: 12,
              child: badge(first, c.info),
            ),
            PositionedDirectional(
              bottom: 12,
              start: 12,
              child: badge(second, c.success),
            ),
          ],
        ),
      ),
    );
  }
}
