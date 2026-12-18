import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_form/domain/form_models.dart';
import '../../../v4_form/domain/patient_calculations.dart';
import '../../../v4_form/presentation/widgets/computed_field.dart';
import 'overview_cards.dart';

/// The patient's calculated values (`GET …/calculations`, P4-L4) as
/// calculated fields: value, method, details and "how" sheet, or why it
/// can't be calculated with "Go to field". Hidden when the list is empty.
class CalculationsCard extends StatelessWidget {
  const CalculationsCard({
    super.key,
    required this.calculations,
    this.onGoToField,
    this.onCalculators,
  });

  final List<PatientCalculation> calculations;

  /// Opens the question a missing input names.
  final ValueChanged<MissingInput>? onGoToField;

  /// "Calculators" link (4.12); null hides it.
  final VoidCallback? onCalculators;

  @override
  Widget build(BuildContext context) {
    if (calculations.isEmpty) return const SizedBox.shrink();
    final lang = context.currentLocale?.languageCode;
    return OverviewCard(
      key: const ValueKey('calculations-card'),
      title: context.tr('Calculated values'),
      actionLabel: context.tr('Calculators'),
      onAction: onCalculators,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, calc) in calculations.indexed) ...[
            if (i > 0) Divider(height: 1, color: context.nl.hairline),
            ComputedField(
              key: ValueKey('calculation-${calc.key}'),
              question: calc.asQuestion(lang),
              onGoToField: onGoToField,
            ),
          ],
        ],
      ),
    );
  }
}
