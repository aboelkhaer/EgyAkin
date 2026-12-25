import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/services/kept_form.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../exports.dart';
import '../../v4_centers/data/centers_api.dart';
import '../../v4_centers/presentation/assistant_banner.dart';
import '../../v4_centers/presentation/center_picker.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/data/remembered_answers.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../../v4_patient_file/presentation/consent_photo_sheet.dart'
    show pickConsentPhoto;
import '../../v4_research/data/research_me_api.dart';
import '../../v4_research/presentation/training_page.dart';
import 'add_patient_v4_cubit.dart';
import 'add_patient_v4_screen.dart';
import 'find_patient_screen.dart';
import 'patient_drafts.dart';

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
  Future<v4.MyCenters> myCenters() => _api.myCenters();

  @override
  Future<List<v4.PatientListItem>> ownPatients(String name) async =>
      (await _api.patients(filters: {'search': name})).items;

  @override
  Future<Map<String, List<String>>> registrationOptions() =>
      _api.sectionOptions(AddPatientApi.registrationSectionId);

  @override
  Future<({String id, bool existed})> create(Map<String, dynamic> body) async {
    final created = await _api.create(body);
    return (id: created.file.id, existed: created.existed);
  }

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
    this.initialTypeKey,
    this.initialId,
  });

  final String doctorId;

  /// From Find patient's "New patient with this ID".
  final String? initialTypeKey;
  final String? initialId;

  /// Opens a patient file (new or existing) in place of this page.
  final ValueChanged<String> openFile;
  final AddPatientApi? api;
  final CentersApi? centersApi;

  /// Tells the doctor the photo was not saved, with a retry. The page and
  /// its context are gone by then, so the texts are read now.
  void _photoNotSaved(
    BuildContext context,
    AddPatientV4Cubit cubit,
    String id,
  ) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final failed = context.tr(
      'The file was created, but the consent photo was not saved.',
    );
    final retry = context.tr('Try again');
    final saved = context.tr('Consent photo saved');
    void show() {
      messenger.showSnackBar(
        SnackBar(
          key: const ValueKey('consent-photo-failed'),
          duration: const Duration(seconds: 20),
          persist: false,
          content: Text(failed),
          action: SnackBarAction(
            label: retry,
            onPressed: () async {
              if (await cubit.uploadConsentPhoto(id)) {
                messenger.showSnackBar(SnackBar(content: Text(saved)));
              } else {
                show();
              }
            },
          ),
        ),
      );
    }

    show();
  }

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
          if (text('168') != null) 'department': text('168')!,
        },
        lastCenterId: text(RememberedAnswers.centerId),
        track: (event, props) => unawaited(AppAnalytics.track(event, props)),
        // The server still asks for the training (stale local "done").
        onTrainingRequired: sl.isRegistered<ResearchMeApi>()
            ? (key) => unawaited(
                openRequiredTraining(
                  context,
                  api: sl<ResearchMeApi>(),
                  doctorId: doctorId,
                  key: key,
                ),
              )
            : null,
      )..load(),
      child: _Prefill(
        typeKey: initialTypeKey,
        id: initialId,
        // Under the provider: this page's own context is above the cubit.
        child: Builder(
          builder: (context) => AddPatientV4Screen(
        onCreated: (id) {
          final cubit = context.read<AddPatientV4Cubit>();
          final s = cubit.state;
          unawaited(KeptForm(patientDraftScope(cubit.clientId)).remove());
          unawaited(
            RememberedAnswers(sl<SharedPreferences>()).remember(doctorId, {
              RememberedAnswers.centerId: s.centerId,
              '168': s.department,
            }),
          );
          // Shown over the new file: this page is replaced right away.
          if (s.alreadyCreated) {
            ScaffoldMessenger.maybeOf(context)?.showSnackBar(
              SnackBar(
                key: const ValueKey('file-already-created'),
                duration: const Duration(seconds: 10),
                persist: false,
                content: Text(
                  context.tr(
                    'An earlier try had already created this file. Changes you made after it were not saved.',
                  ),
                ),
              ),
            );
          }
          if (s.photoNotSaved) _photoNotSaved(context, cubit, id);
          if (sl.isRegistered<HomeCubit>()) sl<HomeCubit>().patientsChanged();
          openFile(id);
        },
        onOpenExisting: openFile,
        notice: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PatientDraftsNotice(),
            if (centersApi != null || sl.isRegistered<CentersApi>())
              AssistantBanner(api: centersApi ?? sl<CentersApi>()),
          ],
        ),
        onKeep: () => keepPatientDraft(context.read<AddPatientV4Cubit>()),
        onPrintConsent: () => launchUrl(
          Uri.parse(PatientApiV4.consentFormUrl),
          mode: LaunchMode.externalApplication,
        ),
        pickConsentPhoto: () => pickConsentPhoto(context),
        // The server requires the case center: search or request one.
        pickCenter: centersApi != null || sl.isRegistered<CentersApi>()
            ? (currentId) => showCentersSheet<v4.Center>(
                context,
                builder: (_) =>
                    CenterPicker(
                  api: centersApi ?? sl<CentersApi>(),
                  currentId: currentId,
                  title: 'Case center',
                ),
              )
            : null,
      ),
        ),
      ),
    );
  }
}

/// Fills the ID once (search → Find patient → new patient with this ID).
class _Prefill extends StatefulWidget {
  const _Prefill({required this.child, this.typeKey, this.id});

  final Widget child;
  final String? typeKey;
  final String? id;

  @override
  State<_Prefill> createState() => _PrefillState();
}

class _PrefillState extends State<_Prefill> {
  @override
  void initState() {
    super.initState();
    final id = widget.id;
    if (id == null || id.isEmpty) return;
    final cubit = context.read<AddPatientV4Cubit>();
    if (widget.typeKey != null) cubit.setType(widget.typeKey!);
    cubit.setId(id);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Find patient by ID (spec 2.3) as opened from the home Tools entry.
class FindPatientV4Page extends StatelessWidget {
  const FindPatientV4Page({
    super.key,
    required this.openFile,
    required this.onNewPatient,
    this.api,
    this.centersApi,
    this.initialTypeKey,
    this.initialId,
  });

  /// Typed already in a search that found nothing.
  final String? initialTypeKey;
  final String? initialId;

  final ValueChanged<String> openFile;
  final void Function(String typeKey, String value) onNewPatient;
  final AddPatientApi? api;
  final CentersApi? centersApi;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddPatientV4Cubit(
        api ?? PatientApiAddPatient(sl<PatientApiV4>()),
        track: (event, props) => unawaited(AppAnalytics.track(event, props)),
      )..load(),
      child: _Prefill(
        typeKey: initialTypeKey,
        id: initialId,
        child: FindPatientScreen(
          onOpenFile: openFile,
          onNewPatient: onNewPatient,
          notice: centersApi != null || sl.isRegistered<CentersApi>()
              ? AssistantBanner(api: centersApi ?? sl<CentersApi>())
              : null,
        ),
      ),
    );
  }
}
