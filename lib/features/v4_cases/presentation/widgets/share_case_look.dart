import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import '../../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show panelGlass;

Color shareInset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// Which of the two steps the doctor is on, in the wine head.
class ShareCaseSteps extends StatelessWidget {
  const ShareCaseSteps({super.key, required this.step, required this.label});

  final int step;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget dot(int n) => Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: n <= step ? c.paper : Colors.white.withValues(alpha: .1),
        border: Border.all(
          color: n <= step ? c.paper : Colors.white.withValues(alpha: .25),
        ),
      ),
      child: n < step
          ? Icon(Icons.check_rounded, size: 15, color: c.paperText)
          : Text(
              '$n',
              style: type.small.copyWith(
                fontSize: 12,
                height: 1,
                fontWeight: FontWeight.w700,
                color: n <= step ? c.paperText : c.panelMuted,
              ),
            ),
    );
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: panelGlass(radius: 14),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                dot(1),
                Container(
                  width: 18,
                  height: 2,
                  color: step > 1
                      ? c.paper
                      : Colors.white.withValues(alpha: .25),
                ),
                dot(2),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: type.small.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.panelText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One part of the form on a card of its own.
class ShareCaseCard extends StatelessWidget {
  const ShareCaseCard({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.required = false,
  });

  final IconData icon;
  final String title;
  final bool required;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return HomeSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              NLIconTile(icon, size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  header: true,
                  child: NLFieldLabel(
                    title,
                    required: required,
                    style: context.nlType.label.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}
