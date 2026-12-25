import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../../exports.dart';

/// A patients list with nothing in it yet: what will be here and how it gets
/// there. The same words on phone and desktop.
class NothingYet extends StatelessWidget {
  /// The doctor's own list; [onAddPatient] null for a list no one adds to.
  const NothingYet.patients({super.key, this.onAddPatient})
    : icon = Icons.people_outline_rounded,
      title = AppStrings.noPatientsYet,
      text = onAddPatient == null
          ? null
          : AppStrings.addFirstPatientSubtitle;

  const NothingYet.marked({super.key})
    : onAddPatient = null,
      icon = Icons.bookmark_border_rounded,
      title = AppStrings.noMarkedPatients,
      text = AppStrings.openPatientAndUseMark;

  final IconData icon;

  /// English texts of the app.
  final String title;
  final String? text;
  final VoidCallback? onAddPatient;

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) {
        final c = context.nl;
        final type = context.nlType;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: c.accent),
              const SizedBox(height: 12),
              Text(
                context.tr(title),
                textAlign: TextAlign.center,
                style: type.label.copyWith(fontSize: 17, color: c.text),
              ),
              if (text != null) ...[
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Text(
                    context.tr(text!),
                    textAlign: TextAlign.center,
                    style: type.small.copyWith(color: c.muted),
                  ),
                ),
              ],
              if (onAddPatient != null) ...[
                const SizedBox(height: 16),
                NLPrimaryButton(
                  key: const ValueKey('add-first-patient'),
                  label: context.tr(AppStrings.addYourFirstPatient),
                  icon: Icons.person_add_alt_1_outlined,
                  arrow: false,
                  expand: false,
                  height: 46,
                  fontSize: 15,
                  onPressed: onAddPatient,
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}
