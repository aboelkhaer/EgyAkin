import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:image_picker/image_picker.dart' as picker;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../exports.dart';
import '../../v4_centers/data/centers_api.dart';
import '../../v4_centers/presentation/assistant_banner.dart';
import '../../v4_form/data/remembered_answers.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import 'add_patient_v4_cubit.dart';
import 'add_patient_v4_screen.dart';

/// [AddPatientApi] over the v4 patient API.
class PatientApiAddPatient implements AddPatientApi {
  PatientApiAddPatient(this._api);

  final PatientApiV4 _api;

  @override
  Future<List<v4.IdentifierType>> identifierTypes() => _api.identifierTypes();

  @override
  Future<v4.LookupResult> lookup({
    required String type,
    required String value,
    String country = 'EG',
  }) => _api.lookup(type: type, value: value, country: country);

  @override
  Future<List<v4.ClassificationNode>> classifications() => _api.classifications();

  @override
  Future<List<v4.Center>> centers({String? search}) =>
      _api.centers(search: search);

  @override
  Future<String> create(Map<String, dynamic> body) async =>
      (await _api.create(body)).id;

  @override
  Future<void> uploadConsent(
    String patientId, {
    required Map<String, dynamic> fields,
    required String filePath,
  }) => _api.uploadConsent(patientId, fields: fields, filePath: filePath);
}

/// v4 add patient as opened from the app (`patient_api_version` 4).
class AddPatientV4Page extends StatelessWidget {
  const AddPatientV4Page({
    super.key,
    required this.doctorId,
    required this.openFile,
    this.api,
    this.centersApi,
  });

  final String doctorId;

  /// Opens a patient file (new or existing) in place of this page.
  final ValueChanged<String> openFile;
  final AddPatientApi? api;
  final CentersApi? centersApi;

  @override
  Widget build(BuildContext context) {
    final remembered = RememberedAnswers(sl<SharedPreferences>()).read(doctorId);
    String? text(String id) {
      final v = remembered[id];
      return v is String ? v : null;
    }

    return BlocProvider(
      create: (_) => AddPatientV4Cubit(
        api ?? PatientApiAddPatient(sl<PatientApiV4>()),
        remembered: {
          if (text('2') != null) 'hospital': text('2')!,
          if (text('168') != null) 'department': text('168')!,
        },
        track: (event, props) => unawaited(AppAnalytics.track(event, props)),
      )..load(),
      child: AddPatientV4Screen(
        onCreated: (id) {
          final s = context.read<AddPatientV4Cubit>().state;
          unawaited(
            RememberedAnswers(sl<SharedPreferences>()).remember(doctorId, {
              '2': s.hospital,
              '168': s.department,
            }),
          );
          openFile(id);
        },
        onOpenExisting: openFile,
        notice: centersApi != null || sl.isRegistered<CentersApi>()
            ? AssistantBanner(api: centersApi ?? sl<CentersApi>())
            : null,
        onPrintConsent: () => launchUrl(
          Uri.parse(PatientApiV4.consentFormUrl),
          mode: LaunchMode.externalApplication,
        ),
        pickConsentPhoto: () async {
          final file = await picker.ImagePicker().pickImage(
            source: picker.ImageSource.camera,
            imageQuality: 80,
          );
          return file?.path;
        },
      ),
    );
  }
}
