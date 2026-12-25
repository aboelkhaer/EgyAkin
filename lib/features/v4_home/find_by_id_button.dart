import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_button.dart';
import 'package:egy_akin/features/v4_form/domain/number_normalizer.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';

import '../../exports.dart';

/// The ID or phone number in [text] when it can be a whole one, in 0-9;
/// null for a name or a case number.
({String typeKey, String value})? typedPatientId(String text) {
  final digits = NumberNormalizer.latinDigits(
    text,
  ).replaceAll(RegExp(r'[\s-]'), '');
  if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(digits)) return null;
  final national = RegExp(r'^[23][0-9]{13}$').hasMatch(digits);
  return (
    typeKey: national ? IdentifierType.nationalIdKey : IdentifierType.phoneKey,
    value: digits,
  );
}

/// Under a patient search that found nothing: lists find only the doctor's
/// own patients by ID, Find patient looks in every file. Nothing to press
/// when [text] is not an ID or the account follows no patients.
class FindByIdButton extends StatelessWidget {
  const FindByIdButton({super.key, required this.text});

  final String text;

  /// Whether the button shows for [text].
  static bool isFor(String text) =>
      typedPatientId(text) != null &&
      PatientApiSwitch.useV4 &&
      sl.isRegistered<HomeCubit>() &&
      !signedInIsCommunityOnly();

  @override
  Widget build(BuildContext context) {
    if (!isFor(text)) return const SizedBox.shrink();
    final id = typedPatientId(text)!;
    return AppButton.secondary(
      key: const ValueKey('find-by-id'),
      icon: Icons.badge_outlined,
      label: context.tr('Look for this number in Find patient'),
      onPressed: () {
        final home = resolveHomeCubit();
        HomeV4Navigation(
          homeCubit: home,
          doctor: home.currentDoctorModel,
          homeData: home.homeDataModel,
        ).openFindPatient(context, typeKey: id.typeKey, id: id.value);
      },
    );
  }
}
