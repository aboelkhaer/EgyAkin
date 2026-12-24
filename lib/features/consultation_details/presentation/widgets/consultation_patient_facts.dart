import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_own_text.dart';

import '../../../../exports.dart';

/// What the asked doctor needs beside the question: age, sex, registry and
/// the latest creatinine and eGFR. Leaves out what the file does not have.
class ConsultationPatientFacts extends StatelessWidget {
  const ConsultationPatientFacts({super.key, required this.patient});

  final PatientHomeDataModel patient;

  static String _number(num value) =>
      value % 1 == 0 ? '${value.toInt()}' : '$value';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = patient;
    final day = DateTime.tryParse(p.egfrDate ?? '');
    final previous = p.egfrPrevious;
    final registries = (p.registries ?? const <String>[]).join(', ');
    final facts = <(String, String)>[
      if (p.age != null) (context.tr(AppStrings.age), _number(p.age!.round())),
      if ((p.gender ?? '').isNotEmpty)
        (
          context.tr('Sex'),
          context.tr(p.gender == 'female' ? 'Female' : 'Male'),
        ),
      if (registries.isNotEmpty) (context.tr('Registry'), registries),
      if (p.creatinine != null)
        (context.tr('Last creatinine'), '${_number(p.creatinine!)} mg/dL'),
      if (p.egfr != null)
        (
          context.tr('Last eGFR'),
          [
            '${p.egfr!.round()} mL/min/1.73 m²',
            if (previous != null && previous.round() != p.egfr!.round())
              context.tr('was {n}').replaceAll('{n}', '${previous.round()}'),
            if (day != null) context.nlDates().format(day),
          ].join(' · '),
        ),
    ];
    if (facts.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const ValueKey('consultation-patient-facts'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: t.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 10,
        children: [
          for (final (label, value) in facts)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: AppText.caption.copyWith(color: t.muted)),
                NLOwnText(
                  value,
                  style: AppText.table.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
