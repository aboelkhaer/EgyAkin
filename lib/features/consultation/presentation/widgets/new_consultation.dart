import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart'
    show PatientListItem;
import 'package:egy_akin/features/v4_patient_file/presentation/registry_names.dart'
    show patientLine, registryWithStage;
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_cubit.dart'
    show LoadPatientsPage;
import 'package:egy_akin/features/v4_patients_list/presentation/v4_patient_details.dart'
    show defaultV4PatientsLoader;

import '../../../../exports.dart';

/// A consultation starts from a patient; the list to choose from is the v4
/// one, so an older server has no button.
bool canStartConsultation() => defaultV4PatientsLoader() != null;

/// "New consultation": the patient first, then the page that asks the
/// question and picks the doctors, the same one the patient's file opens.
Future<void> startConsultation(
  BuildContext context, {
  required HomeModelResponse home,
  required DoctorModel doctor,
  LoadPatientsPage? load,
}) async {
  final loader = load ?? defaultV4PatientsLoader();
  if (loader == null) return;
  final patient = await showCentersSheet<PatientListItem>(
    context,
    titleBesideClose: true,
    builder: (_) => NewLookTheme(child: PatientForConsultation(load: loader)),
  );
  if (patient == null || !context.mounted) return;
  await navigatorKey.currentState?.pushNamed(
    AppRoutes.sendConsultation,
    arguments: AppRoutesArgs.sendConsultationRouteArgs(
      homeDataModel: home,
      currentDoctorModel: doctor,
      patientId: patient.id,
      isSendConsultation: true,
      groupId: '',
      isForAddNewDoctors: false,
      consultationId: '',
      ownerOfConsultationId: '',
      patientLine: patientLine(
        context,
        name: _nameOf(context, patient),
        age: patient.age,
        registry: patient.episodes.firstOrNull?.name,
      ),
    ),
  );
  // The new question shows in the list on the way back.
  if (sl.isRegistered<ConsultationCubit>()) {
    final cubit = resolveConsultationCubit();
    if (!cubit.isClosed) cubit.getCurrentDoctorConsultations();
  }
}

String _nameOf(BuildContext context, PatientListItem p) =>
    p.name ?? context.tr('Case #{id}').replaceAll('{id}', p.id);

/// The doctor's own cases with a search, to choose the one the question is
/// about. Only the case's doctor can ask, so shared cases are not in it.
class PatientForConsultation extends StatefulWidget {
  const PatientForConsultation({super.key, required this.load});

  final LoadPatientsPage load;

  static const searchDelay = Duration(milliseconds: 350);

  @override
  State<PatientForConsultation> createState() => _PatientForConsultationState();
}

class _PatientForConsultationState extends State<PatientForConsultation> {
  List<PatientListItem>? _items;
  Object? _error;
  String _query = '';
  Timer? _soon;
  int _call = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _soon?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final call = ++_call;
    setState(() => _error = null);
    try {
      final q = _query.trim();
      final page = await widget.load(1, {'scope': 'mine', if (q.isNotEmpty) 'q': q});
      if (!mounted || call != _call) return;
      setState(() => _items = page.items.where((p) => p.isOwner).toList());
    } catch (e) {
      if (!mounted || call != _call) return;
      setState(() => _error = e);
    }
  }

  void _onSearch(String value) {
    _query = value;
    _soon?.cancel();
    _soon = Timer(PatientForConsultation.searchDelay, _load);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final items = _items;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        context.isDesktopLayout ? 10 : 0,
        16,
        16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Which patient is it about?'),
            style: type.heading2.copyWith(fontSize: 18, color: c.text),
          ),
          const SizedBox(height: 4),
          Text(
            context.tr('Your own cases, the newest first.'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 12),
          NLTextField(
            key: const ValueKey('consultation-patient-search'),
            label: context.tr('Search by patient name'),
            textInputAction: TextInputAction.search,
            onChanged: _onSearch,
          ),
          const SizedBox(height: 12),
          if (_error != null) ...[
            NLNotice(
              kind: NLNoticeKind.danger,
              text: centersErrorText(context, _error!),
            ),
            const SizedBox(height: 8),
            NLSecondaryButton(
              icon: Icons.refresh_rounded,
              label: context.tr('Try again'),
              onPressed: _load,
            ),
          ] else if (items == null)
            const Flexible(
              child: NLSkeleton(
                kind: NLSkeletonKind.people,
                count: 4,
                padding: EdgeInsets.zero,
                framed: false,
              ),
            )
          else if (items.isEmpty)
            NLNotice(
              text: context.tr(
                _query.trim().isEmpty
                    ? 'You have no cases yet. Add a patient first.'
                    : AppStrings.noResultsFound,
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: c.hairline),
                itemBuilder: (context, i) => _PatientRow(
                  item: items[i],
                  onTap: () => Navigator.of(context).pop(items[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PatientRow extends StatelessWidget {
  const _PatientRow({required this.item, required this.onTap});

  final PatientListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final p = item;
    final details = [
      if (p.age != null) context.trCount('{n} y', p.age!),
      for (final e in p.episodes)
        registryWithStage(context, p.episodes, e),
      ?p.hospital,
    ].join(' · ');
    return InkWell(
      key: ValueKey('consultation-patient-${p.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            const NLIconTile(Icons.person_outline_rounded, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _nameOf(context, p),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.label.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (details.isNotEmpty)
                    NLOwnText(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(color: c.muted),
                    ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: c.muted,
              textDirection: Directionality.of(context),
            ),
          ],
        ),
      ),
    );
  }
}
