import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';

import '../../../exports.dart';
import '../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../data/case_team_api.dart';
import 'case_team_texts.dart';

/// Opens [CaseRequestsPage] over the current page, or over home when there is
/// none (a tapped notification).
Future<void> openCaseRequests(BuildContext? context) async {
  if (!sl.isRegistered<CaseTeamApi>()) return;
  final navigator = context == null
      ? navigatorKey.currentState
      : Navigator.of(context, rootNavigator: !context.isDesktopLayout);
  await navigator?.push(
    WebAddress.tag(
      MaterialPageRoute<void>(
        builder: (_) => NewLookTheme(
          child: CaseRequestsPage(
            api: sl<CaseTeamApi>(),
            onOpenFile: openCaseFile,
            onTeamChanged: () {
              if (sl.isRegistered<HomeCubit>()) unawaited(sl<HomeCubit>().getHome(showLoading: false));
            },
          ),
        ),
      ),
      WebAddress.caseRequests,
    ),
  );
}

void openCaseFile(String patientId) {
  final home = sl<HomeCubit>();
  navigatorKey.currentState?.pushNamed(
    AppRoutes.patientSections,
    arguments: AppRoutesArgs.patientSectionsRouteArguments(
      patientId: patientId,
      currentDoctorModel: home.currentDoctorModel,
      currentDoctorPoints: HomeActions.parseHomeInt(
        home.homeDataModel.scoreValue,
      ),
      currentDoctorRole: home.homeDataModel.role.toString(),
      homeDataModel: home.homeDataModel,
      isAllDataOpen: false,
    ),
  );
}

/// Requests about the teams of cases: what waits for the doctor's answer, and
/// what they sent. A case shows by its number and without identity.
class CaseRequestsPage extends StatefulWidget {
  const CaseRequestsPage({
    super.key,
    required this.api,
    required this.onOpenFile,
    this.onTeamChanged,
  });

  final CaseTeamApi api;
  final ValueChanged<String> onOpenFile;

  /// An accepted request changed which cases the doctor has.
  final VoidCallback? onTeamChanged;

  @override
  State<CaseRequestsPage> createState() => _CaseRequestsPageState();
}

class _CaseRequestsPageState extends State<CaseRequestsPage>
    with StopsPageReads<CaseRequestsPage> {
  CaseRequests? _requests;
  String? _error;

  /// The request being answered: its buttons wait.
  String? _busy;

  /// Cases the doctor has just been let into, with the server's words.
  final Map<String, String> _joined = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final requests = await reading(widget.api.requests);
      if (mounted) {
        setState(() {
          _requests = requests;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = caseTeamError(context, e));
    }
  }

  Future<void> _answer(
    TeamRequest r,
    Future<String> Function(String id) send, {
    bool accept = false,
  }) async {
    if (_busy != null) return;
    setState(() => _busy = r.id);
    try {
      final said = await send(r.id);
      if (!mounted) return;
      final patient = r.card?.patientId;
      setState(() {
        if (accept && patient != null) {
          _joined[patient] = said;
        }
      });
      if (accept) widget.onTeamChanged?.call();
      if (!accept || patient == null) {
        customSnackBar(context: context, message: said);
      }
    } catch (e) {
      if (mounted) {
        customSnackBar(context: context, message: caseTeamError(context, e));
      }
    }
    // Also after a refusal: it may have been answered or taken back.
    await _load();
    if (mounted) setState(() => _busy = null);
  }

  @override
  Widget build(BuildContext context) => NLPageScaffold(
    title: context.tr('Case requests'),
    maxWidth: 640,
    desktopMaxWidth: 760,
    child: _body(context),
  );

  Widget _body(BuildContext context) {
    final requests = _requests;
    if (requests == null) {
      final closed = _error == null ? null : NoAccessView.ofAccount(context);
      if (closed != null) return closed;
      return _error == null
          ? const NLSkeleton(
              kind: NLSkeletonKind.cards,
              count: 2,
              padding: EdgeInsets.zero,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NLNotice(
                  key: const ValueKey('case-requests-error'),
                  text: _error!,
                  icon: Icons.warning_amber_rounded,
                ),
                const SizedBox(height: 12),
                NLSecondaryButton(
                  key: const ValueKey('case-requests-retry'),
                  label: context.tr(AppStrings.tryAgain),
                  icon: Icons.refresh_rounded,
                  onPressed: () {
                    setState(() => _error = null);
                    unawaited(_load());
                  },
                ),
              ],
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: patient, value: said) in _joined.entries) ...[
          NLNotice(
            key: ValueKey('case-joined-$patient'),
            text: said,
            kind: NLNoticeKind.success,
          ),
          const SizedBox(height: 8),
          NLPrimaryButton(
            key: ValueKey('case-joined-open-$patient'),
            label: context
                .tr('Open case #{id}')
                .replaceAll('{id}', patient),
            icon: Icons.folder_open_rounded,
            onPressed: () => widget.onOpenFile(patient),
          ),
          const SizedBox(height: 16),
        ],
        _title(context, 'Waiting for your answer'),
        if (requests.waiting.isEmpty)
          _empty(context, 'No one waits for an answer from you.'),
        for (final r in requests.waiting)
          _RequestCard(
            request: r,
            title: waitingTitle(context, r),
            meaning: waitingMeaning(context, r),
            person: r.from,
            buttons: [
              NLPrimaryButton(
                key: ValueKey('case-accept-${r.id}'),
                label: context.tr('Accept'),
                icon: Icons.check_rounded,
                height: 46,
                fontSize: 15,
                loading: _busy == r.id,
                onPressed: _busy != null
                    ? null
                    : () => _answer(r, widget.api.accept, accept: true),
              ),
              NLSecondaryButton(
                key: ValueKey('case-decline-${r.id}'),
                label: context.tr('Decline'),
                icon: Icons.close_rounded,
                height: 46,
                fontSize: 15,
                onPressed: _busy != null
                    ? null
                    : () => _answer(r, widget.api.decline),
              ),
            ],
          ),
        const SizedBox(height: 12),
        _title(context, 'Sent by you'),
        if (requests.sent.isEmpty)
          _empty(context, 'You have no request waiting for an answer.'),
        for (final r in requests.sent)
          _RequestCard(
            request: r,
            title: sentTitle(context, r),
            person: r.to,
            buttons: [
              NLSecondaryButton(
                key: ValueKey('case-cancel-${r.id}'),
                label: context.tr('Take the request back'),
                icon: Icons.undo_rounded,
                height: 46,
                fontSize: 15,
                onPressed: _busy != null
                    ? null
                    : () => _answer(r, widget.api.cancel),
              ),
            ],
          ),
      ],
    );
  }

  Widget _title(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      header: true,
      child: Text(
        context.tr(text),
        style: context.nlType.label.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: context.nl.text,
        ),
      ),
    ),
  );

  Widget _empty(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      context.tr(text),
      style: context.nlType.small.copyWith(color: context.nl.muted),
    ),
  );
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.title,
    required this.buttons,
    this.meaning,
    this.person,
  });

  final TeamRequest request;
  final String title;
  final String? meaning;
  final CaseColleague? person;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final card = request.card;
    final person = this.person;
    return Padding(
      key: ValueKey('case-request-${request.id}'),
      padding: const EdgeInsets.only(bottom: 12),
      child: NLCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (person != null) ...[
                  ProfileAvatar(
                    name: person.name,
                    image: person.image,
                    size: 40,
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: type.label.copyWith(color: c.text)),
                      if (person != null && person.detail.isNotEmpty)
                        Text(
                          person.detail,
                          style: type.small.copyWith(color: c.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (card != null) ...[
              const SizedBox(height: 10),
              Text(
                caseLine(context, card),
                style: type.small.copyWith(color: c.text),
              ),
            ],
            if (request.message case final message?) ...[
              const SizedBox(height: 8),
              Text('“$message”', style: type.body.copyWith(color: c.text)),
            ],
            if (meaning case final meaning?) ...[
              const SizedBox(height: 8),
              Text(meaning, style: type.small.copyWith(color: c.muted)),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                for (final (i, button) in buttons.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: button),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Case #45 · 54 · Male · CKD": enough to know the case, not the patient.
String caseLine(BuildContext context, v4.PatientCard card) => [
  context.tr('Case #{id}').replaceAll('{id}', card.patientId),
  if (card.age != null) '${card.age}',
  if (card.gender != null)
    context.tr(card.gender == 'female' ? 'Female' : 'Male'),
  ...card.classifications,
].join(' · ');
