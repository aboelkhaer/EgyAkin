import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_own_text.dart';
import 'package:egy_akin/features/consultation/data/models/asked_doctor.dart';

import '../../../../exports.dart';

/// One value of the box: "Potassium" over "6.6 mmol/L", its date, and a line
/// of its own when the value can mislead.
typedef _Fact = ({String label, String value, String? date, String? note});

/// What the asked doctor needs beside the question: age, sex, registry, the
/// patient's last numbers with their dates and the medicines now. Leaves out
/// what the file does not have.
class ConsultationPatientFacts extends StatelessWidget {
  const ConsultationPatientFacts({super.key, this.patient, this.numbers});

  /// The older server's patient row; used when [numbers] is null.
  final PatientHomeDataModel? patient;
  final ConsultationNumbers? numbers;

  static String _number(num value) =>
      value % 1 == 0 ? '${value.toInt()}' : '$value';

  static _Fact _fact(
    String label,
    String value, {
    String? date,
    String? note,
  }) => (label: label, value: value, date: date, note: note);

  List<_Fact> _ofNumbers(BuildContext context, ConsultationNumbers n) => [
    if (n.age != null) _fact(context.tr(AppStrings.age), n.age!),
    if (n.gender != null)
      _fact(
        context.tr('Sex'),
        context.tr(n.gender == 'female' ? 'Female' : 'Male'),
      ),
    if (n.registries.isNotEmpty)
      _fact(context.tr('Registry'), n.registries.join(', ')),
    for (final x in n.numbers)
      _fact(
        x.label,
        [x.value, ?x.unit].join(' '),
        date: x.date == null ? null : context.nlDates().format(x.date!),
        note: x.note,
      ),
  ];

  List<_Fact> _ofPatient(BuildContext context, PatientHomeDataModel p) {
    final day = DateTime.tryParse(p.egfrDate ?? '');
    final previous = p.egfrPrevious;
    final registries = (p.registries ?? const <String>[]).join(', ');
    return [
      if (p.age != null)
        _fact(context.tr(AppStrings.age), _number(p.age!.round())),
      if ((p.gender ?? '').isNotEmpty)
        _fact(
          context.tr('Sex'),
          context.tr(p.gender == 'female' ? 'Female' : 'Male'),
        ),
      if (registries.isNotEmpty) _fact(context.tr('Registry'), registries),
      if (p.creatinine != null)
        _fact(
          context.tr('Last creatinine'),
          '${_number(p.creatinine!)} mg/dL',
        ),
      if (p.egfr != null)
        _fact(
          context.tr('Last eGFR'),
          [
            '${p.egfr!.round()} mL/min/1.73 m²',
            if (previous != null && previous.round() != p.egfr!.round())
              context.tr('was {n}').replaceAll('{n}', '${previous.round()}'),
            if (day != null) context.nlDates().format(day),
          ].join(' · '),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final n = numbers;
    final facts = n != null
        ? _ofNumbers(context, n)
        : patient != null
        ? _ofPatient(context, patient!)
        : const <_Fact>[];
    final medicines = n?.medicines ?? const <String>[];
    if (facts.isEmpty && medicines.isEmpty) return const SizedBox.shrink();
    Text small(String text) =>
        Text(text, style: AppText.caption.copyWith(color: t.muted));
    return Container(
      key: const ValueKey('consultation-patient-facts'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: t.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 24,
            runSpacing: 10,
            children: [
              for (final f in facts)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      small(
                        [f.label, ?f.date].join(' · '),
                      ),
                      NLOwnText(
                        f.value,
                        style: AppText.table.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (f.note != null) small(f.note!),
                    ],
                  ),
                ),
            ],
          ),
          if (medicines.isNotEmpty) ...[
            if (facts.isNotEmpty) const SizedBox(height: 10),
            small(context.tr('Medicines now')),
            NLOwnText(
              medicines.join(context.isRTL ? '، ' : ', '),
              style: AppText.table.copyWith(color: t.ink),
            ),
          ],
        ],
      ),
    );
  }
}
