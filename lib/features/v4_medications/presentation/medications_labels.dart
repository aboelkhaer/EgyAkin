import '../../../exports.dart';
import '../domain/medication_models.dart';

String settingLabel(BuildContext context, MedicationSetting s) => switch (s) {
  MedicationSetting.current => context.tr('Current (home)'),
  MedicationSetting.inHospital => context.tr('In hospital'),
  MedicationSetting.icu => context.tr('ICU'),
  MedicationSetting.discharge => context.tr('Discharge'),
};

IconData settingIcon(MedicationSetting s) => switch (s) {
  MedicationSetting.current => Icons.home_outlined,
  MedicationSetting.inHospital => Icons.local_hospital_outlined,
  MedicationSetting.icu => Icons.monitor_heart_outlined,
  MedicationSetting.discharge => Icons.logout_rounded,
};

/// "2.5 mg · By mouth · Once daily", what is known of it.
String howTaken(BuildContext context, Medication m, MedicationOptions options) {
  final lang = context.currentLocale?.languageCode ?? 'en';
  return [
    ?doseWithUnit(m, options, lang),
    if (m.route != null) options.label('routes', m.route, lang),
    if (m.frequency != null) options.label('frequencies', m.frequency, lang),
  ].join(' · ');
}

String? doseWithUnit(Medication m, MedicationOptions options, String lang) =>
    m.dose == null
    ? null
    : [
        m.dose!,
        if (m.doseUnit != null) options.label('dose_units', m.doseUnit, lang),
      ].join(' ');

/// "1 medicine", "2 medicines"; Arabic has a word for one, two, a few and
/// many.
String medicinesCount(BuildContext context, int count) => _counted(
  context,
  count,
  one: '1 medicine',
  two: '2 medicines',
  few: '{count} medicines',
  many: '{count} medicines (11 or more)',
);

String addMedicinesCount(BuildContext context, int count) => _counted(
  context,
  count,
  one: 'Add 1 medicine',
  two: 'Add 2 medicines',
  few: 'Add {count} medicines',
  many: 'Add {count} medicines (11 or more)',
);

String templatesCount(BuildContext context, int count) => _counted(
  context,
  count,
  one: '1 template',
  two: '2 templates',
  few: '{count} templates',
  many: '{count} templates (11 or more)',
);

String _counted(
  BuildContext context,
  int count, {
  required String one,
  required String two,
  required String few,
  required String many,
}) => context
    .tr(switch (count) {
      1 => one,
      2 => two,
      < 11 => few,
      _ => many,
    })
    .replaceAll('{count}', '$count');
