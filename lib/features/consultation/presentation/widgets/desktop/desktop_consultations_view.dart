import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/asked_doctors.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/consultation_filter.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/new_consultation.dart';
import 'package:egy_akin/features/consultation_details/presentation/cubit/consultation_details_state.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';

import '../../../../../exports.dart';

/// Desktop consultations page (≥ 900px): the list on the left (My
/// consultations / Received, search and Open / Closed, all on the loaded
/// lists) and the selected consultation's details on the right, using the
/// existing details screen and cubit.
class DesktopConsultationsView extends StatefulWidget {
  const DesktopConsultationsView({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    required this.initialTab,
    this.detailsBuilder,
  });

  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final int initialTab;

  /// Builds the right pane for a consultation; defaults to the existing
  /// details screen. Tests pass their own.
  final Widget Function(
    BuildContext context,
    GetCurrentDoctorConsultationModelResponse consultation,
    bool isReceived,
    VoidCallback onClose,
  )?
  detailsBuilder;

  @override
  State<DesktopConsultationsView> createState() =>
      _DesktopConsultationsViewState();
}

class _DesktopConsultationsViewState extends State<DesktopConsultationsView> {
  late int _tab = widget.initialTab.clamp(0, 1);
  ConsultationStatusFilter _status = ConsultationStatusFilter.all;
  final _search = TextEditingController();
  String _query = '';

  /// Selected consultation id and the list it came from.
  String? _selectedId;
  bool _selectedIsReceived = false;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ConsultationCubit>();
    cubit.getCurrentDoctorConsultations();
    cubit.getReceivedConsultations();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool get _isReceivedTab => _tab == 1;

  /// Null while the server has no v4 patients list to choose from.
  VoidCallback? get _newConsultation => canStartConsultation()
      ? () => startConsultation(
          context,
          home: widget.homeDataModel,
          doctor: widget.currentDoctorModel,
        )
      : null;

  List<GetCurrentDoctorConsultationModelResponse> _visible(
    ConsultationCubit cubit,
  ) {
    final source = _isReceivedTab
        ? cubit.receivedConsultations
        : cubit.myConsultations;
    return filterConsultations(source, status: _status, query: _query);
  }

  bool get _isUnfiltered =>
      _query.isEmpty && _status == ConsultationStatusFilter.all;

  GetCurrentDoctorConsultationModelResponse? _selected(
    ConsultationCubit cubit,
  ) {
    final id = _selectedId;
    if (id == null) return null;
    final list = _selectedIsReceived
        ? cubit.receivedConsultations
        : cubit.myConsultations;
    for (final c in list) {
      if (c.id?.toString() == id) return c;
    }
    return null;
  }

  /// Open / closed of a loaded consultation, `null` while loading.
  static bool? _openOf(ConsultationDetailsState state) => state.maybeWhen(
    loaded: (details, _, __, ___, ____, isLocking, _____) =>
        isLocking ? null : (details.isOpen ?? true),
    orElse: () => null,
  );

  /// After lock / unlock, the row's Open / Closed label follows at once. The
  /// list cubit may drop the update when its state compares equal, so mark
  /// the row here too and rebuild.
  void _onOpenChanged(String id, bool isOpen) {
    if (!mounted) return;
    final cubit = context.read<ConsultationCubit>();
    final row = _selected(cubit);
    if (!cubit.isClosed && row != null && row.isOpen != isOpen) {
      cubit.updateConsultationIsOpen(id, isOpen);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.page,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final roomy = constraints.maxWidth >= 1000;
          final gutter = roomy ? AppSpace.xxl : AppSpace.lg;
          final listWidth = constraints.maxWidth >= 1200
              ? 400.0
              : (constraints.maxWidth >= 900 ? 340.0 : 290.0);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              AppSpace.xl,
              gutter,
              AppSpace.xl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppPageHeader(
                  title: context.tr(AppStrings.consultations),
                  overline: context.tr(AppStrings.reviewConsultationsSubtitle),
                  actions: [
                    if (_newConsultation != null)
                      AppButton(
                        key: const ValueKey('new-consultation'),
                        label: context.tr('New consultation'),
                        icon: Icons.add_comment_outlined,
                        onPressed: _newConsultation,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpace.lg),
                Expanded(
                  child: BlocConsumer<ConsultationCubit, ConsultationState>(
                    listener: (context, state) {
                      state.maybeWhen(
                        orElse: () {},
                        error: (message) {
                          // An empty list says it in its place.
                          final cubit = context.read<ConsultationCubit>();
                          final shown = _isReceivedTab
                              ? cubit.receivedConsultations
                              : cubit.myConsultations;
                          if (shown.isEmpty) return;
                          customSnackBar(context: context, message: message);
                        },
                      );
                    },
                    builder: (context, state) {
                      final cubit = context.read<ConsultationCubit>();
                      final selected = _selected(cubit);
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: listWidth,
                            child: _buildList(context, cubit),
                          ),
                          const SizedBox(width: AppSpace.lg),
                          Expanded(child: _buildDetails(context, selected)),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, ConsultationCubit cubit) {
    final t = context.tokens;
    final loading = _isReceivedTab
        ? cubit.isLoadingReceived && cubit.receivedConsultations.isEmpty
        : cubit.isLoadingMy && cubit.myConsultations.isEmpty;
    final error = _isReceivedTab
        ? (cubit.receivedConsultations.isEmpty ? cubit.receivedError : null)
        : (cubit.myConsultations.isEmpty ? cubit.myError : null);
    final closed = error == null
        ? null
        : NoAccessView.ofAccount(
            context,
            needsCard: 'Verify your syndicate card to use consultations.',
          );
    final items = _visible(cubit);
    final received = cubit.receivedConsultations.length;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: AppSegmentedTabs(
                      labels: [
                        context.tr(AppStrings.myConsultations),
                        received > 0
                            ? '${context.tr(AppStrings.received)} $received'
                            : context.tr(AppStrings.received),
                      ],
                      icons: const [
                        Icons.outbox_outlined,
                        Icons.inbox_outlined,
                      ],
                      selectedIndex: _tab,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _search,
                    onChanged: (v) => setState(() => _query = v),
                    style: AppText.table.copyWith(color: t.ink),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: context.tr(AppStrings.searchByPatientOrDoctor),
                      hintStyle: AppText.table.copyWith(color: t.muted),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: t.muted,
                      ),
                      filled: true,
                      fillColor: t.surface,
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        borderSide: BorderSide(color: t.inputBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.control),
                        borderSide: BorderSide(color: t.primary),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.md),
                Wrap(
                  spacing: AppSpace.sm,
                  runSpacing: AppSpace.sm,
                  children: [
                    for (final (f, label) in [
                      (ConsultationStatusFilter.all, AppStrings.all),
                      (ConsultationStatusFilter.open, 'consultation_open'),
                      (ConsultationStatusFilter.closed, 'consultation_closed'),
                    ])
                      AppFilterPill(
                        label: context.tr(label),
                        selected: _status == f,
                        onTap: () => setState(() => _status = f),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: loading
                ? const NLSkeleton(
                    kind: NLSkeletonKind.people,
                    count: 6,
                    framed: false,
                  )
                : closed != null
                ? SingleChildScrollView(child: closed)
                : error != null
                ? LoadErrorView(
                    message: error,
                    onRetry: _isReceivedTab
                        ? cubit.getReceivedConsultations
                        : cubit.getCurrentDoctorConsultations,
                  )
                : items.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: _isUnfiltered && !_isReceivedTab
                          ? AppEmptyState(
                              message:
                                  '${context.tr(AppStrings.noConsultationsYet)}\n${context.tr('Choose a patient, write your question and pick the doctors to ask.')}',
                              action: _newConsultation == null
                                  ? null
                                  : AppButton.tinted(
                                      label: context.tr('New consultation'),
                                      icon: Icons.add_comment_outlined,
                                      onPressed: _newConsultation,
                                    ),
                            )
                          : AppEmptyState(
                              message: context.tr(
                                _isUnfiltered
                                    ? AppStrings.noConsultationsYet
                                    : AppStrings.noResultsFound,
                              ),
                            ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      _isReceivedTab
                          ? await cubit.getReceivedConsultations()
                          : await cubit.getCurrentDoctorConsultations();
                    },
                    child: ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (context, i) {
                        final c = items[i];
                        return DesktopConsultationRow(
                          consultation: c,
                          isSent: !_isReceivedTab,
                          selected:
                              c.id?.toString() == _selectedId &&
                              _selectedIsReceived == _isReceivedTab,
                          onTap: () {
                            setState(() {
                              _selectedId = c.id?.toString();
                              _selectedIsReceived = _isReceivedTab;
                            });
                            if (!_isReceivedTab) cubit.markAnswersRead('${c.id}');
                          },
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetails(
    BuildContext context,
    GetCurrentDoctorConsultationModelResponse? selected,
  ) {
    final t = context.tokens;
    if (selected == null) {
      return AppCard(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: t.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.forum_outlined,
                  size: 28,
                  color: t.primaryText,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              Text(
                context.tr(AppStrings.selectAConsultation),
                style: AppText.cardTitle.copyWith(color: t.ink),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr(AppStrings.selectAConsultationSubtitle),
                textAlign: TextAlign.center,
                style: AppText.secondary.copyWith(color: t.muted),
              ),
            ],
          ),
        ),
      );
    }
    void close() => setState(() => _selectedId = null);
    final pane =
        widget.detailsBuilder?.call(
          context,
          selected,
          _selectedIsReceived,
          close,
        ) ??
        BlocProvider<ConsultationDetailsCubit>(
          key: ValueKey('consultation-${selected.id}-$_selectedIsReceived'),
          create: (_) => sl<ConsultationDetailsCubit>(),
          child: BlocListener<ConsultationDetailsCubit, ConsultationDetailsState>(
            listenWhen: (previous, current) =>
                _openOf(current) != null &&
                _openOf(current) != _openOf(previous),
            listener: (context, state) =>
                _onOpenChanged(selected.id.toString(), _openOf(state)!),
            child: ConsultationDetailsScreen(
              currentDoctorModel: widget.currentDoctorModel,
              homeDataModel: widget.homeDataModel,
              consultationId: selected.id.toString(),
              patientName: selected.patientName ?? '',
              patientId: selected.patientId,
              isReceivedConsultation: _selectedIsReceived,
              isOpen: selected.isOpen ?? false,
              embedded: true,
              onClose: close,
            ),
          ),
        );
    return AppCard(padding: EdgeInsets.zero, child: pane);
  }
}

/// One consultation in the desktop list: patient, question, doctor, time
/// and Open / Closed.
class DesktopConsultationRow extends StatelessWidget {
  const DesktopConsultationRow({
    super.key,
    required this.consultation,
    required this.selected,
    required this.onTap,
    this.isSent = false,
  });

  /// My own question: the row says whom I asked and who answered, in place
  /// of my name.
  final bool isSent;
  final GetCurrentDoctorConsultationModelResponse consultation;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final c = consultation;
    final open = c.isOpen ?? false;
    final hasDoctor =
        (c.doctorFirstName ?? '').trim().isNotEmpty ||
        (c.doctorLastName ?? '').trim().isNotEmpty;
    final doctor = hasDoctor
        ? doctorName(
            firstName: c.doctorFirstName ?? '',
            lastName: c.doctorLastName ?? '',
            role: c.isSyndicateCard ?? '',
          )
        : '';
    final asked = isSent
        ? askedDoctorsLine(context, c.asked ?? const [])
        : '';
    final question = (c.consultMessage ?? '').trim().replaceAll(
      RegExp(r'\s+'),
      ' ',
    );
    final time = desktopTimeAgo(
      context,
      (c.updatedAt?.trim().isNotEmpty ?? false) ? c.updatedAt : c.createdAt,
    );
    return Material(
      color: selected ? t.primarySoft.withValues(alpha: 0.5) : t.surface,
      child: InkWell(
        onTap: onTap,
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
          decoration: BoxDecoration(
            border: BorderDirectional(
              top: BorderSide(color: t.divider),
              start: BorderSide(
                width: 3,
                color: selected ? t.primary : Colors.transparent,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      (c.patientName ?? '').trim().isEmpty
                          ? '#${c.patientId ?? ''}'
                          : c.patientName!.trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.table.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (time.isNotEmpty)
                    Text(time, style: AppText.caption.copyWith(color: t.muted)),
                ],
              ),
              if (question.isNotEmpty) ...[
                const SizedBox(height: 2),
                NLOwnText(
                  question,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.secondary.copyWith(color: t.inkSoft),
                ),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      asked.isEmpty ? doctor : asked,
                      maxLines: asked.isEmpty ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: t.muted),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (isSent && (c.newAnswers ?? 0) > 0) ...[
                    NewAnswersPill(count: c.newAnswers),
                    const SizedBox(width: 6),
                  ],
                  AppStatusPill(
                    label: consultationStateText(context, isOpen: open),
                    tone: open ? AppStatusTone.success : AppStatusTone.neutral,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
