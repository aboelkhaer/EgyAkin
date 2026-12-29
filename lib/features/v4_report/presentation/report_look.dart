import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../exports.dart';
import '../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;

Color reportInset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// The wine head of the card that makes the report.
class ReportCreateHead extends StatelessWidget {
  const ReportCreateHead({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return PatientPanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: panelGlass(radius: 13),
            child: Icon(Icons.edit_note_rounded, size: 24, color: c.panelText),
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
                const SizedBox(height: 2),
                Text(
                  context.tr('Choose who reads it and in which language'),
                  style: type.small.copyWith(
                    fontSize: 12.5,
                    color: c.panelMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The name of a step of the report.
class ReportStep extends StatelessWidget {
  const ReportStep(this.number, this.text, {super.key});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.accent.withValues(alpha: c.isDark ? .16 : .09),
              shape: BoxShape.circle,
            ),
            child: ExcludeSemantics(
              child: Text(
                '$number',
                style: type.small.copyWith(
                  fontSize: 11.5,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  color: c.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: type.label.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Who the report is for, as two cards beside each other.
class ReportAudienceChoice extends StatelessWidget {
  const ReportAudienceChoice({
    super.key,
    required this.options,
    required this.icons,
    required this.selected,
    required this.onSelect,
  });

  final List<String> options;
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(child: _option(context, i)),
          ],
        ],
      ),
    );
  }

  Widget _option(BuildContext context, int i) {
    final c = context.nl;
    final on = i == selected;
    final radius = BorderRadius.circular(16);
    return HomePress(
      scale: .97,
      child: Semantics(
        button: true,
        selected: on,
        child: AnimatedContainer(
          duration: NewLookMetrics.reduceMotion(context)
              ? Duration.zero
              : NewLookMetrics.tap,
          decoration: BoxDecoration(
            color: on ? null : reportInset(c),
            gradient: on ? c.primaryGradient : null,
            borderRadius: radius,
            border: Border.all(color: on ? c.primary : c.border),
            boxShadow: on ? homeShadow(c, tint: c.primary) : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onSelect(i),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: on
                                ? Colors.white.withValues(alpha: .14)
                                : c.surface,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(
                            icons[i],
                            size: 18,
                            color: on ? c.onPrimary : c.accent,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          on
                              ? Icons.check_circle_rounded
                              : Icons.circle_outlined,
                          size: 18,
                          color: on ? c.onPrimary : c.border,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      options[i],
                      style: context.nlType.label.copyWith(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: on ? c.onPrimary : c.text,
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
