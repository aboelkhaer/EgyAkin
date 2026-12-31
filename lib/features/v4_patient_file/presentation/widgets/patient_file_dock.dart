import 'dart:math' as math;

import 'package:egy_akin/app/shared/widgets/app_keys.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import 'patient_panel_parts.dart' show PatientPanel, panelGlass;

/// The actions at the foot of the patient file on a phone.
class PatientFileDock extends StatelessWidget {
  const PatientFileDock({
    super.key,
    required this.reviewLabel,
    required this.onReview,
    required this.bottom,
    this.onAddData,
  });

  final String reviewLabel;
  final VoidCallback onReview;
  final VoidCallback? onAddData;

  /// The safe area under the dock.
  final double bottom;

  /// The iPhone's safe area is much taller than its home line, so the dock
  /// goes down into it. Android's can hold the navigation keys.
  double _under(BuildContext context) {
    if (bottom == 0 || Theme.of(context).platform != TargetPlatform.iOS) {
      return 10 + bottom;
    }
    return math.max(16, bottom - 12);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(22);
    return Container(
      padding: EdgeInsets.fromLTRB(12, 8, 12, _under(context)),
      color: c.background,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: (c.isDark ? Colors.black : c.primary).withValues(
                alpha: c.isDark ? .4 : .25,
              ),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: PatientPanel(
          borderRadius: radius,
          padding: const EdgeInsets.all(7),
          child: Row(
            children: [
              if (onAddData case final add?) ...[
                Expanded(
                  flex: 4,
                  child: _DockAction(
                    key: const ValueKey('patient-file-add-data'),
                    icon: Icons.auto_awesome_rounded,
                    label: context.tr('Add with AI'),
                    onPressed: add,
                  ),
                ),
                const SizedBox(width: 7),
              ],
              Expanded(
                flex: 4,
                child: MainAction(
                  onPressed: onReview,
                  child: _DockAction(
                    key: const ValueKey('patient-file-review'),
                    icon: Icons.fact_check_outlined,
                    label: reviewLabel,
                    onPressed: onReview,
                    main: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockAction extends StatelessWidget {
  const _DockAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.main = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool main;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(16);
    final ink = main ? c.paperText : c.panelText;
    return HomePress(
      scale: .97,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Container(
          height: 52,
          decoration: main
              ? BoxDecoration(color: c.paper, borderRadius: radius)
              : panelGlass(radius: 16),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: main ? c.primaryGradient : null,
                        color: main
                            ? null
                            : Colors.white.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        icon,
                        size: 17,
                        color: main ? c.onPrimary : c.panelText,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: context.nlType.button.copyWith(
                            fontSize: 14.5,
                            color: ink,
                          ),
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
