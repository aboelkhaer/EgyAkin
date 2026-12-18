import '../../../exports.dart';
import '../domain/medication_models.dart';

String settingLabel(BuildContext context, MedicationSetting s) => switch (s) {
  MedicationSetting.current => context.tr('Current (home)'),
  MedicationSetting.inHospital => context.tr('In hospital'),
  MedicationSetting.icu => context.tr('ICU'),
  MedicationSetting.discharge => context.tr('Discharge'),
};
