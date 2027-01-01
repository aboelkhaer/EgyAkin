import 'package:egy_akin/app/network/age_question.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../exports.dart';
import '../../v4_case_team/presentation/ask_for_case.dart';
import '../../v4_centers/presentation/widgets/center_tiles.dart';
import '../../v4_form/presentation/widgets/auto_filled_pill.dart';
import '../../v4_form/presentation/widgets/id_number_field.dart';
import '../../v4_form/presentation/widgets/latin_digits_formatter.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart';
import '../../v4_lookup/dictionary_lookup.dart';
import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../../v4_patient_file/presentation/consent_photo_sheet.dart'
    show ConsentPhotoField;
import 'add_patient_look.dart';
import 'age_words.dart';
import 'add_patient_v4_cubit.dart';

/// v4 add patient (specs 2.2, 2.20): on the phone three steps (who,
/// registries, consent and center); on the desktop the three steps as
/// stacked cards with a sticky "Create file". Needs an [AddPatientV4Cubit].
class AddPatientV4Screen extends StatelessWidget {
  const AddPatientV4Screen({
    super.key,
    required this.onCreated,
    required this.onOpenExisting,
    this.onPrintConsent,
    this.pickConsentPhoto,
    this.pickCenter,
    this.notice,
    this.onKeep,
  });

  /// Shown above the steps, e.g. the data assistant banner.
  final Widget? notice;

  /// Keeps what is typed as a draft on this device.
  final Future<void> Function()? onKeep;

  /// The new file's id.
  final ValueChanged<String> onCreated;

  /// Opens the file that already has this ID (card view until he adds data).
  final ValueChanged<String> onOpenExisting;
  final VoidCallback? onPrintConsent;

  /// Returns a photo path of the signed form, or null.
  final Future<String?> Function()? pickConsentPhoto;

  /// Search or request a center (the case center is required).
  final Future<v4.Center?> Function(String? currentId)? pickCenter;

  static const wideWidth = 900.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return BlocConsumer<AddPatientV4Cubit, AddPatientV4State>(
      listenWhen: (a, b) =>
          a.createdId != b.createdId ||
          (a.duplicate == null && b.duplicate != null) ||
          (a.sameName == null && b.sameName != null),
      listener: (context, state) {
        final id = state.createdId;
        if (id != null) onCreated(id);
        final dup = state.duplicate;
        if (dup != null) _showDuplicate(context, dup);
        final same = state.sameName;
        if (same != null) _askSameName(context, same);
      },
      builder: (context, state) {
        final wide = MediaQuery.sizeOf(context).width >= wideWidth;
        final cubit = context.read<AddPatientV4Cubit>();
        final steps = <Widget>[
          _IdentityStep(onOpenExisting: (id) => _openExisting(context, id)),
          const _RegistriesStep(),
          _ConsentStep(
            onPrintConsent: onPrintConsent,
            pickConsentPhoto: pickConsentPhoto,
            pickCenter: pickCenter,
          ),
        ].map(
          (step) => KeyedSubtree(
            key: ValueKey('add-draft-${step.runtimeType}-${state.restored}'),
            child: step,
          ),
        ).toList();
        final titles = [
          context.tr('Patient'),
          context.tr('Registries'),
          context.tr('Consent and center'),
        ];
        final bottom = MediaQuery.paddingOf(context).bottom;
        final message = state.message;

        // Back on a phone goes one step back first, as the arrow does.
        Widget guarded(Widget page) => LeaveGuard(
          unsaved: state.hasTyped,
          message: context.tr(
            onKeep == null
                ? 'This patient is not saved yet. If you leave now, what you typed is lost.'
                : kIsWeb
                ? 'This patient is not saved yet. A draft stays here until you close this browser tab, without the consent photo.'
                : 'This patient is not saved yet. A draft stays on this phone for 7 days, without the consent photo.',
          ),
          onKeep: onKeep,
          onBack: () {
            if (wide || cubit.state.step.index == 0) return false;
            cubit.back();
            return true;
          },
          child: page,
        );

        if (wide) {
          return guarded(
            _DesktopAddPatient(
              state: state,
              notice: notice,
              titles: titles,
              steps: steps,
              onCreate: () => cubit.create(),
            ),
          );
        }

        final i = state.step.index;
        final body = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (notice != null) ...[notice!, const SizedBox(height: 12)],
            AddPatientEntrance(child: NLSoftFields(child: steps[i])),
          ],
        );
        final last = i == steps.length - 1;
        final valid = switch (state.step) {
          AddPatientV4Step.identity => state.identityValid,
          AddPatientV4Step.registries => state.registriesValid,
          AddPatientV4Step.consent => state.canCreate,
        };
        final footer = Row(
          children: [
            if (i > 0) ...[
              Expanded(
                child: NLSecondaryButton(
                  key: const ValueKey('add-back'),
                  label: context.tr('Back'),
                  icon: Icons.arrow_back_rounded,
                  height: 54,
                  fontSize: 15,
                  shrink: true,
                  onPressed: cubit.back,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: DecoratedBox(
                position: valid
                    ? DecorationPosition.background
                    : DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                  border: valid ? null : Border.all(color: c.hairline),
                  boxShadow: valid ? homeShadow(c, tint: c.primary) : null,
                ),
                child: NLPrimaryButton(
                  key: ValueKey(last ? 'add-create' : 'add-next'),
                  label: context.tr(last ? 'Create file' : 'Next'),
                  icon: last ? Icons.note_add_outlined : null,
                  fontSize: 16,
                  loading: state.creating,
                  onPressed: !valid
                      ? null
                      : (last ? () => cubit.create() : () => cubit.next()),
                ),
              ),
            ),
          ],
        );

        return guarded(
          Scaffold(
            backgroundColor: c.background,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AddPatientHeader(
                  step: i,
                  titles: titles,
                  typing: MediaQuery.viewInsetsOf(context).bottom > 0,
                  onBack: state.step.index > 0
                      ? cubit.back
                      : () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  // A new one for each step, so it opens at its top.
                  child: SingleChildScrollView(
                    key: ValueKey('add-step-$i'),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: body,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 12 + bottom),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(22),
                    ),
                    border: Border.all(color: c.hairline.withValues(alpha: .8)),
                    boxShadow: c.isDark
                        ? null
                        : [
                            BoxShadow(
                              color: c.primary.withValues(alpha: .07),
                              blurRadius: 20,
                              offset: const Offset(0, -6),
                            ),
                          ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: _MissingLine(state: state, step: state.step),
                        ),
                      ),
                      if (message != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: NLNotice(
                            key: const ValueKey('add-message'),
                            text: context.tr(message),
                            kind: NLNoticeKind.warning,
                            icon: Icons.warning_amber_rounded,
                          ),
                        ),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: footer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openExisting(BuildContext context, String id) {
    context.read<AddPatientV4Cubit>().openedExisting();
    onOpenExisting(id);
  }

  /// Without an ID nothing else tells the doctor that this may be a patient
  /// they already have.
  Future<void> _askSameName(
    BuildContext context,
    v4.PatientListItem patient,
  ) async {
    final cubit = context.read<AddPatientV4Cubit>();
    // True opens the patient there is; false makes another file.
    final open = await showNLSheet<bool>(
      context,
      isScrollControlled: false,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          key: const ValueKey('same-name-sheet'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sheetContext.tr('Is this the same patient?'),
                style: sheetContext.nlType.heading2.copyWith(
                  fontSize: 18,
                  color: sheetContext.nl.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                sheetContext.tr(
                  'You already have a patient with this name and age.',
                ),
                style: sheetContext.nlType.small.copyWith(
                  color: sheetContext.nl.muted,
                ),
              ),
              const SizedBox(height: 12),
              ExistingFileCard(
                card: v4.PatientCard(
                  patientId: patient.id,
                  maskedName: patient.name,
                  age: patient.age,
                  gender: patient.gender?.toLowerCase(),
                  isOwner: true,
                ),
              ),
              const SizedBox(height: 16),
              NLPrimaryButton(
                key: const ValueKey('same-name-open'),
                icon: Icons.folder_open_rounded,
                label: sheetContext.tr('Yes, view the file'),
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
              const SizedBox(height: 10),
              NLSecondaryButton(
                key: const ValueKey('same-name-another'),
                icon: Icons.person_add_alt_rounded,
                label: sheetContext.tr('No, create a new file'),
                onPressed: () => Navigator.of(sheetContext).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
    cubit.clearSameName();
    if (open == false) return cubit.create(another: true);
    if (open == true && context.mounted) _openExisting(context, patient.id);
  }

  Future<void> _showDuplicate(BuildContext context, v4.PatientCard card) async {
    final cubit = context.read<AddPatientV4Cubit>();
    final open = await showNLSheet<bool>(
      context,
      isScrollControlled: false,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                sheetContext.tr('This patient already has a file'),
                style: sheetContext.nlType.heading2.copyWith(
                  fontSize: 18,
                  color: sheetContext.nl.text,
                ),
              ),
              const SizedBox(height: 12),
              ExistingFileCard(card: card),
              if (card.canOpen) ...[
                const SizedBox(height: 16),
                NLPrimaryButton(
                  key: const ValueKey('duplicate-open'),
                  icon: Icons.folder_open_rounded,
                  label: sheetContext.tr('View file'),
                  onPressed: () => Navigator.of(sheetContext).pop(true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    cubit.clearDuplicate();
    if (open == true && context.mounted) _openExisting(context, card.patientId);
  }
}

/// What the doctor still has to give: over the button on the phone, beside
/// the cards on the desktop.
class _MissingLine extends StatelessWidget {
  const _MissingLine({required this.state, this.step});

  final AddPatientV4State state;

  /// The phone's step: only what holds its button. Null names everything.
  final AddPatientV4Step? step;

  @override
  Widget build(BuildContext context) {
    if (state.creating) return const SizedBox.shrink();
    final lang = context.currentLocale?.languageCode ?? 'en';
    final step = this.step;
    final padding = EdgeInsets.only(bottom: step == null ? 12 : 8);
    final c = context.nl;
    Widget strip(Widget line) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: c.isDark ? c.text.withValues(alpha: .06) : c.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(Icons.info_outline_rounded, size: 16, color: c.accent),
            ),
            const SizedBox(width: 8),
            Expanded(child: line),
          ],
        ),
      ),
    );
    if (state.lookup == LookupStatus.found) {
      final found = Text(
        context.tr('This patient already has a file'),
        key: const ValueKey('add-missing'),
        style: context.nlType.small.copyWith(color: context.nl.muted),
      );
      return step == null ? Padding(padding: padding, child: found) : strip(found);
    }
    final missing = step == null ? state.missing : state.missingFor(step);
    if (missing.isEmpty) return const SizedBox.shrink();
    final line = NLMissingLine(
      key: const ValueKey('add-missing'),
      padding: step == null ? padding : EdgeInsets.zero,
      [
        for (final m in missing)
          switch (m) {
            AddPatientMissing.id => state.type.nameFor(lang),
            AddPatientMissing.name => context.tr('Full name'),
            AddPatientMissing.age => context.tr('Age'),
            AddPatientMissing.sex => context.tr('Sex'),
            AddPatientMissing.phone => context.tr('A correct phone'),
            AddPatientMissing.registry => context.tr('Registry'),
            AddPatientMissing.consent => context.tr('Consent'),
            AddPatientMissing.guardian => context.tr('Guardian'),
            AddPatientMissing.center => context.tr('Case center'),
          },
      ],
    );
    return step == null ? line : strip(line);
  }
}

/// Desktop add patient: the page header carries back, the title and
/// "Create file"; the three steps are cards in one scrolling column, and a
/// panel beside them lists the steps (tap to jump), what is still needed and
/// the notices.
class _DesktopAddPatient extends StatefulWidget {
  const _DesktopAddPatient({
    required this.state,
    required this.notice,
    required this.titles,
    required this.steps,
    required this.onCreate,
  });

  final AddPatientV4State state;
  final Widget? notice;
  final List<String> titles;
  final List<Widget> steps;
  final VoidCallback onCreate;

  @override
  State<_DesktopAddPatient> createState() => _DesktopAddPatientState();
}

class _DesktopAddPatientState extends State<_DesktopAddPatient> {
  final _cards = [GlobalKey(), GlobalKey(), GlobalKey()];
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _jump(int i) {
    final target = _cards[i].currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: NewLookMetrics.reduceMotion(context)
          ? Duration.zero
          : NewLookMetrics.page,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final state = widget.state;
    final message = state.message;
    final done = [state.identityValid, state.registriesValid, state.canCreate];
    const gutter = NLDesktopPageHeader.gutter;
    final create = SizedBox(
      width: 220,
      child: NLPrimaryButton(
        key: const ValueKey('add-create'),
        label: context.tr('Create file'),
        icon: Icons.note_add_outlined,
        loading: state.creating,
        onPressed: state.canCreate ? widget.onCreate : null,
      ),
    );
    /// Tab goes through the form, then the button, then the list of steps.
    Widget tabOrder(double order, Widget child) => FocusTraversalOrder(
      order: NumericFocusOrder(order),
      child: FocusTraversalGroup(child: child),
    );
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Scaffold(
      backgroundColor: c.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(gutter, 24, gutter, 16),
            child: tabOrder(
              2,
              NLDesktopPageHeader(
                title: context.tr('New patient'),
                actions: [create],
              ),
            ),
          ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(gutter, 0, gutter, 12),
              child: NLNotice(
                key: const ValueKey('add-message'),
                text: context.tr(message),
                kind: NLNoticeKind.warning,
                icon: Icons.warning_amber_rounded,
              ),
            ),
          Expanded(
            // One scroll bar, at the edge of the window.
            child: Scrollbar(
              controller: _scroll,
              child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(
                context,
              ).copyWith(scrollbars: false),
              child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: tabOrder(1, SingleChildScrollView(
                    controller: _scroll,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      gutter,
                      8,
                      24,
                      gutter,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.notice != null) ...[
                          widget.notice!,
                          const SizedBox(height: 16),
                        ],
                        for (var i = 0; i < widget.steps.length; i++) ...[
                          KeyedSubtree(
                            key: _cards[i],
                            child: HomeSurface(
                              key: ValueKey('add-step-card-$i'),
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      NLIconTile(addPatientStepIcons[i]),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          '${i + 1}. ${widget.titles[i]}',
                                          style: type.heading2.copyWith(
                                            fontSize: 18,
                                            color: c.text,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  NLSoftFields(child: widget.steps[i]),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
                  )),
                ),
                SizedBox(
                  width: 300,
                  child: tabOrder(3, SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      0,
                      8,
                      gutter,
                      gutter,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Under the button that waits for it.
                        _MissingLine(state: state),
                        NLCard(
                          key: const ValueKey('add-steps-panel'),
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < widget.titles.length; i++)
                                _StepLink(
                                  key: ValueKey('add-step-link-$i'),
                                  number: i + 1,
                                  title: widget.titles[i],
                                  done: done[i],
                                  onTap: () => _jump(i),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  )),
                ),
              ],
            ),
            ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// One step in the desktop panel: its number (a tick once it is complete)
/// and title; tapping scrolls to its card.
class _StepLink extends StatelessWidget {
  const _StepLink({
    super.key,
    required this.number,
    required this.title,
    required this.done,
    required this.onTap,
  });

  final int number;
  final String title;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final selected = context.nlSelected;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? selected.line : null,
                border: done ? null : Border.all(color: c.fieldBorder),
              ),
              child: done
                  ? Icon(Icons.check_rounded, size: 16, color: c.surface)
                  : Text(
                      '$number',
                      style: type.small.copyWith(fontSize: 13, color: c.muted),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: type.label.copyWith(color: done ? c.text : c.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The search for an ID got no answer: said at once, with another try. The
/// file can still be made, since the search runs again before it.
class LookupFailedNotice extends StatelessWidget {
  const LookupFailedNotice({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('add-lookup-failed'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLNotice(
        text: context.tr("Couldn't check for an existing file."),
        kind: NLNoticeKind.warning,
        icon: Icons.warning_amber_rounded,
      ),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: IntrinsicWidth(
          child: NLSecondaryButton(
            key: const ValueKey('add-lookup-retry'),
            icon: Icons.refresh_rounded,
            label: context.tr('Retry'),
            height: NewLookMetrics.denseButtonHeight,
            fontSize: 14,
            onPressed: onRetry,
          ),
        ),
      ),
    ],
  );
}

/// A file found by ID, without identity (lookup, 409, Find patient). A file
/// that is closed to the doctor has no "View file": they can ask for it.
class ExistingFileCard extends StatelessWidget {
  const ExistingFileCard({super.key, required this.card, this.onOpen});

  final v4.PatientCard card;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final details = [
      if (card.age != null) '${card.age}',
      if (card.gender != null)
        context.tr(card.gender == 'female' ? 'Female' : 'Male'),
      ...card.classifications,
    ].join(' · ');
    return Container(
      key: ValueKey('existing-file-${card.patientId}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.folder_shared_outlined, color: c.info, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('Case #{id}').replaceAll('{id}', card.patientId),
                  style: type.label.copyWith(color: c.text),
                ),
              ),
            ],
          ),
          // Only the case's own doctor is sent the full name.
          if (card.isOwner)
            if (card.maskedName case final name?) ...[
              const SizedBox(height: 4),
              Text(name, style: type.label.copyWith(color: c.text)),
            ],
          if (details.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(details, style: type.small.copyWith(color: c.text)),
          ],
          if (card.isOwner ||
              card.ownerName != null ||
              card.center != null) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (card.isOwner)
                  context.tr('Your patient')
                else if (card.ownerName != null)
                  card.ownerName!,
                if (card.center != null) card.center!.nameFor(lang),
              ].join(' · '),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
          if (!card.canOpen) ...[
            const SizedBox(height: 10),
            AskForCase(
              patientId: card.patientId,
              hasDoctor: card.hasDoctor,
              doctorName: card.ownerName,
              asked: card.hasAsked,
            ),
          ] else if (onOpen != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IntrinsicWidth(
                child: NLSecondaryButton(
                  key: const ValueKey('existing-open'),
                  icon: Icons.folder_open_rounded,
                  label: context.tr('View file'),
                  height: NewLookMetrics.denseButtonHeight,
                  fontSize: 14,
                  onPressed: onOpen,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _IdentityStep extends StatelessWidget {
  const _IdentityStep({required this.onOpenExisting});

  final ValueChanged<String> onOpenExisting;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = context.read<AddPatientV4Cubit>();
    final s = context.watch<AddPatientV4Cubit>().state;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final wide =
        MediaQuery.sizeOf(context).width >= AddPatientV4Screen.wideWidth;
    Widget gap([double h = 14]) => SizedBox(height: h);

    final idTypeLabel = Text(
      context.tr('ID type'),
      style: type.label.copyWith(color: c.text),
    );
    final idType = IgnorePointer(
      ignoring: s.noId,
      child: Opacity(
        opacity: s.noId ? 0.5 : 1,
        child: NLSegmented(
          key: const ValueKey('add-id-type'),
          filled: true,
          icons: [
            for (final t in s.types)
              switch (t.key) {
                v4.IdentifierType.phoneKey => Icons.phone_iphone_rounded,
                v4.IdentifierType.passportKey => Icons.menu_book_outlined,
                _ => Icons.badge_outlined,
              },
          ],
          options: [for (final t in s.types) t.nameFor(lang)],
          selected: s.types.indexWhere((t) => t.key == s.typeKey),
          onSelect: (i) => cubit.setType(s.types[i].key),
        ),
      ),
    );
    final idField = IdNumberField.of(
      s.type,
      key: ValueKey('add-id-${s.typeKey}'),
      label: s.type.nameFor(lang),
      required: true,
      icon: s.typeKey == v4.IdentifierType.phoneKey
          ? Icons.phone_outlined
          : Icons.pin_outlined,
      // Ready to type on a computer; on a phone the keyboard would hide the
      // page.
      autofocus: wide,
      initialValue: s.idValue,
      onChanged: cubit.setId,
      error: s.errors['identifier.value'],
      suffixIcon: s.lookup == LookupStatus.checking
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : null,
    );
    final noIdBox = NLCheckbox(
      key: const ValueKey('add-no-id'),
      value: s.noId,
      onChanged: cubit.setNoId,
      label: Text(
        context.tr('The patient has no ID'),
        style: type.small.copyWith(color: c.text),
      ),
    );
    final found = <Widget>[
      if (s.lookup == LookupStatus.found && s.card != null) ...[
        gap(),
        Text(
          context.tr('This patient already has a file'),
          style: type.label.copyWith(color: c.info),
        ),
        gap(6),
        ExistingFileCard(
          card: s.card!,
          onOpen: () => onOpenExisting(s.card!.patientId),
        ),
      ],
      if (s.lookup == LookupStatus.failed) ...[
        gap(),
        LookupFailedNotice(onRetry: cubit.retryLookup),
      ],
      if (s.lookup == LookupStatus.throttled) ...[
        gap(),
        NLNotice(
          key: const ValueKey('add-throttled'),
          text:
              s.lookupMessage ??
              context.tr('Too many searches. Try again in a minute.'),
          kind: NLNoticeKind.warning,
          icon: Icons.hourglass_bottom_rounded,
        ),
      ],
    ];
    final noIdNotice = NLNotice(
      text: context.tr(
        'Without an ID we check your own patients for the same name and age.',
      ),
      kind: NLNoticeKind.info,
      icon: Icons.info_outline_rounded,
    );
    // Only beside the ID: without one nothing is searched.
    final logged = AddPatientHint(
      key: const ValueKey('add-id-logged'),
      icon: Icons.lock_outline_rounded,
      child: Text(
        context.tr('ID searches are logged.'),
        style: type.small.copyWith(fontSize: 12, height: 1.4, color: c.muted),
      ),
    );
    final name = NLTextField(
      key: const ValueKey('add-name'),
      label: context.tr('Full name'),
      icon: Icons.person_outline_rounded,
      required: true,
      initialValue: s.name,
      // What the server keeps of a name.
      inputFormatters: [LengthLimitingTextInputFormatter(255)],
      onChanged: cubit.setName,
    );
    final nameError = s.errors['name'] == null
        ? null
        : NLFieldMessage(text: s.errors['name']!);
    final born = NLDateField(
      key: const ValueKey('add-born'),
      label: context.tr('Date of birth'),
      value: s.born,
      birthDate: true,
      onPicked: (day) async {
        if (cubit.isFarFromTypedAge(day)) {
          final sure = await AgeQuestion.ask(
            context,
            context
                .tr(
                  'This date of birth gives an age of {new}, but the age you wrote is {typed}. Check the date.',
                )
                .replaceAll('{new}', ageFromBirthDate(context, day))
                .replaceAll(
                  '{typed}',
                  context.trCount(
                    s.ageInMonths ? '{n} months' : '{n} years',
                    s.ageTyped!,
                  ),
                ),
          );
          if (!sure) return;
        }
        cubit.setBorn(day);
      },
    );
    final ageProblem =
        s.errors['age'] ??
        s.errors['date_of_birth'] ??
        (s.ageWrong
            ? context.tr(
                s.ageInMonths
                    ? 'Write the months, from 0 to 23.'
                    : 'Write an age from 0 to 120 years.',
              )
            : null);
    // A new field each time the ID or the date fills the age: a field keeps
    // its first value.
    final age = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeyedSubtree(
          key: ValueKey('add-age-${s.idFills}'),
          child: NLTextField(
            key: const ValueKey('add-age'),
            icon: Icons.cake_outlined,
            label: context.tr(s.ageInMonths ? 'Age (months)' : 'Age (years)'),
            required: true,
            initialValue: s.age,
            ltr: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              const LatinDigitsFormatter(),
              LengthLimitingTextInputFormatter(3),
            ],
            onChanged: cubit.setAge,
          ),
        ),
        if (ageProblem != null)
          NLFieldMessage(
            key: const ValueKey('add-age-problem'),
            text: ageProblem,
          ),
        gap(8),
        NLSegmented(
          key: const ValueKey('add-age-unit'),
          filled: true,
          options: [context.tr('Years'), context.tr('Under 2 years: months')],
          selected: s.ageInMonths ? 1 : 0,
          onSelect: (i) => cubit.setAgeInMonths(i == 1),
        ),
        if (s.isUnderOne) ...[
          gap(6),
          Text(
            context.tr('No eGFR below 1 year in EGYAKIN.'),
            key: const ValueKey('add-no-egfr'),
            style: type.small.copyWith(color: c.muted),
          ),
        ],
      ],
    );
    final sex = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLFieldLabel(context.tr('Sex'), required: true),
        gap(6),
        NLSegmented(
          key: const ValueKey('add-gender'),
          filled: true,
          icons: const [Icons.male_rounded, Icons.female_rounded],
          options: [context.tr('Male'), context.tr('Female')],
          selected: switch (s.gender) {
            'male' => 0,
            'female' => 1,
            _ => -1,
          },
          onSelect: (i) => cubit.setGender(i == 0 ? 'male' : 'female'),
        ),
      ],
    );
    final fromId = s.fromId.isEmpty
        ? null
        : Text(
            context.tr('Read from the national ID. Change it if it is wrong.'),
            key: const ValueKey('add-from-id'),
            style: type.small.copyWith(fontSize: 12, color: c.muted),
          );
    final phone = IdNumberField.of(
      s.phoneType,
      key: const ValueKey('add-phone'),
      label: context.tr('Phone (optional)'),
      icon: Icons.phone_outlined,
      initialValue: s.phone,
      onChanged: cubit.setPhone,
      error: s.errors['phone'],
    );
    final sharedCard = s.phoneIsId ? s.card : null;
    final phoneShared = !s.phoneShared
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLNotice(
                key: const ValueKey('add-phone-shared'),
                text: context.tr(
                  'Another file has this phone. Check it is not the same patient.',
                ),
                kind: NLNoticeKind.warning,
                icon: Icons.warning_amber_rounded,
              ),
              // Another doctor's file is not shown for a phone alone.
              if (sharedCard != null && sharedCard.isOwner) ...[
                gap(8),
                ExistingFileCard(
                  card: sharedCard,
                  onOpen: () => onOpenExisting(sharedCard.patientId),
                ),
              ],
            ],
          );
    final department = _PickOrType(
      fieldKey: 'department',
      label: context.tr('Department'),
      value: s.department,
      options: s.departmentOptions,
      other: s.departmentOther,
      remembered: s.remembered.contains('department'),
      onPick: cubit.pickDepartment,
      onType: cubit.setDepartment,
    );

    final country = !s.asksCountry
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLFieldLabel(context.tr('Country')),
              gap(6),
              DictionaryLookupField(
                key: const ValueKey('add-country'),
                dictionaryKey: 'countries',
                label: '',
                hint: context.tr('Search countries'),
                values: [?s.country],
                onChanged: (v) => cubit.setCountry(v.firstOrNull),
              ),
            ],
          );

    if (wide) {
      // Desktop: two fields a row, notices last.
      Widget pair(Widget start, Widget end) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: start),
          const SizedBox(width: 24),
          Expanded(child: end),
        ],
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          pair(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [idTypeLabel, gap(6), idType],
            ),
            s.noId
                ? Padding(
                    padding: const EdgeInsets.only(top: 26),
                    child: noIdBox,
                  )
                : idField,
          ),
          if (s.phoneIsId && phoneShared != null) ...[gap(8), phoneShared],
          if (!s.noId) ...[gap(8), pair(noIdBox, logged)],
          ...found,
          gap(20),
          pair(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [name, ?nameError],
            ),
            sex,
          ),
          gap(),
          pair(born, age),
          if (fromId != null) ...[gap(6), fromId],
          gap(),
          if (s.phoneIsId)
            pair(department, country ?? const SizedBox())
          else ...[
            pair(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  phone,
                  if (phoneShared != null) ...[gap(8), phoneShared],
                ],
              ),
              department,
            ),
            if (country != null) ...[gap(), pair(country, const SizedBox())],
          ],
          if (s.noId) ...[gap(20), noIdNotice],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        AddPatientSection(
          icon: Icons.badge_outlined,
          title: context.tr('Patient identity'),
          children: [
            idTypeLabel,
            gap(6),
            idType,
            gap(),
            if (!s.noId) ...[idField, gap(8), logged],
            if (s.phoneIsId && phoneShared != null) ...[gap(8), phoneShared],
            gap(10),
            Container(
              padding: const EdgeInsetsDirectional.only(end: 10),
              decoration: BoxDecoration(
                color: s.noId
                    ? c.accent.withValues(alpha: c.isDark ? .12 : .05)
                    : null,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: s.noId ? context.nlSelected.line : c.hairline,
                ),
              ),
              child: noIdBox,
            ),
            ...found,
            if (s.noId) ...[gap(), noIdNotice],
          ],
        ),
        AddPatientSection(
          icon: Icons.person_outline_rounded,
          title: context.tr('Basic info'),
          children: [
            name,
            ?nameError,
            gap(),
            born,
            gap(),
            age,
            if (fromId != null) ...[
              gap(8),
              AddPatientHint(icon: Icons.auto_awesome_outlined, child: fromId),
            ],
            gap(),
            sex,
          ],
        ),
        AddPatientSection(
          icon: Icons.local_hospital_outlined,
          title: context.tr('Contact and department'),
          children: [
            if (!s.phoneIsId) ...[
              phone,
              if (phoneShared != null) ...[gap(8), phoneShared],
              gap(),
            ],
            department,
            if (country != null) ...[gap(), country],
          ],
        ),
      ],
    );
  }
}

/// The Department: picked from the question's options as in the old add
/// patient, with a text field for the name when "Others" is picked.
/// Without options (not loaded) a plain text field.
class _PickOrType extends StatelessWidget {
  const _PickOrType({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.options,
    required this.other,
    required this.remembered,
    required this.onPick,
    required this.onType,
  });

  final String fieldKey;
  final String label;
  final String value;
  final List<String> options;
  final bool other;
  final bool remembered;
  final ValueChanged<String> onPick;
  final ValueChanged<String> onType;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final pill = remembered
        ? const AutoFilledPill(label: 'From your last case', muted: true)
        : null;
    if (options.isEmpty) {
      return NLTextField(
        key: ValueKey('add-$fieldKey'),
        label: label,
        initialValue: value,
        onChanged: onType,
        trailing: pill,
      );
    }
    final othersOption = options.firstWhere(
      AddPatientV4Cubit.isOthers,
      orElse: () => options.last,
    );
    final selected = other
        ? {othersOption}
        : {
            for (final o in options)
              if (o == value) o,
          };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: type.label.copyWith(color: c.text)),
            ),
            ?pill,
          ],
        ),
        const SizedBox(height: 6),
        LongOptionPicker(
          key: ValueKey('add-$fieldKey'),
          pickerId: 'add-$fieldKey',
          labels: options,
          selected: selected,
          onPick: onPick,
        ),
        if (other) ...[
          const SizedBox(height: 8),
          NLTextField(
            key: ValueKey('add-$fieldKey-other'),
            label: context.tr('Other'),
            initialValue: value,
            onChanged: onType,
          ),
        ],
      ],
    );
  }
}

class _RegistriesStep extends StatelessWidget {
  const _RegistriesStep();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = context.read<AddPatientV4Cubit>();
    final s = context.watch<AddPatientV4Cubit>().state;
    final lang = context.currentLocale?.languageCode ?? 'en';
    if (s.treeFailed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            text: context.tr("Couldn't load. Try again."),
            kind: NLNoticeKind.warning,
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('add-tree-retry'),
            label: context.tr('Retry'),
            icon: Icons.refresh_rounded,
            onPressed: cubit.loadTree,
          ),
        ],
      );
    }
    final names = <String, String>{
      for (final n in s.tree) ...{
        n.key: n.nameFor(lang),
        for (final ch in n.children) ch.key: ch.nameFor(lang),
      },
    };

    Widget card(v4.ClassificationNode n) {
      final selected = s.selected.contains(n.key);
      final impliedBy = s.implied.contains(n.key)
          ? s.tree
                .where(
                  (o) =>
                      o.implies.contains(n.key) && s.selected.contains(o.key),
                )
                .map((o) => o.nameFor(lang))
                .firstOrNull
          : null;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          button: true,
          selected: selected,
          child: InkWell(
            key: ValueKey('registry-option-${n.key}'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => cubit.toggleClassification(n.key),
            child: AnimatedContainer(
              duration: NewLookMetrics.reduceMotion(context)
                  ? Duration.zero
                  : NewLookMetrics.tap,
              padding: const EdgeInsets.all(12),
              decoration: addPatientChoice(context, selected),
              child: Row(
                children: [
                  NLIconTile(
                    n.kind == 'control'
                        ? Icons.people_outline_rounded
                        : Icons.folder_outlined,
                    size: 38,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          n.nameFor(lang),
                          style: type.label.copyWith(color: c.text),
                        ),
                        if (impliedBy != null)
                          Text(
                            context
                                .tr('Added with {name}')
                                .replaceAll('{name}', impliedBy),
                            style: type.small.copyWith(
                              fontSize: 12,
                              color: c.muted,
                            ),
                          ),
                        if (n.implies.isNotEmpty)
                          Text(
                            context
                                .tr('Also adds {names}')
                                .replaceAll(
                                  '{names}',
                                  n.implies
                                      .map((k) => names[k] ?? k)
                                      .join(lang == 'ar' ? '، ' : ', '),
                                ),
                            style: type.small.copyWith(
                              fontSize: 12,
                              color: c.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  NLCheckMark(selected: selected),
                ],
              ),
            ),
          ),
        ),
      );
    }

    /// A registry with its stages under it.
    Widget family(v4.ClassificationNode n) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card(n),
        if (s.selected.contains(n.key) && n.children.isNotEmpty)
          Container(
            margin: const EdgeInsetsDirectional.only(start: 12, bottom: 14),
            padding: const EdgeInsetsDirectional.only(start: 12),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: c.accent.withValues(alpha: .3),
                  width: 2,
                ),
              ),
            ),
            child: _StageButtons(
              registry: n,
              selected: s.selected,
              setBy: s.stageSetBy(n)?.nameFor(lang),
              onTap: cubit.toggleClassification,
            ),
          ),
      ],
    );

    /// One list on the phone; two columns, read down, on the desktop.
    Widget group(Iterable<v4.ClassificationNode> nodes) {
      final list = nodes.toList();
      final wide =
          MediaQuery.sizeOf(context).width >= AddPatientV4Screen.wideWidth;
      Widget column(Iterable<v4.ClassificationNode> part) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final n in part) family(n)],
      );
      if (!wide || list.length < 4) return column(list);
      final half = (list.length + 1) ~/ 2;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: column(list.take(half))),
          const SizedBox(width: 16),
          Expanded(child: column(list.skip(half))),
        ],
      );
    }

    if (s.tree.isEmpty) {
      return const NLSkeletonBlocks([64, 64, 64], gap: 10);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, bottom: 12),
          child: NLFieldLabel(
            context.tr('Which registries is this patient in?'),
            required: true,
            style: type.label.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ),
        group(s.tree.where((n) => n.kind != 'control')),
        // Shown only when the admin makes the control group visible (the
        // server then sends it).
        if (s.tree.any((n) => n.kind == 'control')) ...[
          const SizedBox(height: 8),
          group(s.tree.where((n) => n.kind == 'control')),
        ],
      ],
    );
  }
}

/// The stages (or types) of a registry in one row of buttons: one at a time, and none
/// is fine too. With [setBy] the stage comes with another registry.
class _StageButtons extends StatelessWidget {
  const _StageButtons({
    required this.registry,
    required this.selected,
    required this.setBy,
    required this.onTap,
  });

  final v4.ClassificationNode registry;
  final Set<String> selected;
  final String? setBy;
  final ValueChanged<String> onTap;

  /// The eGFR of each CKD stage (KDIGO 2024), under its name.
  static const _egfrRanges = {
    'ckd_g1': '90 or more',
    'ckd_g2': '60 to 89',
    'ckd_g3a': '45 to 59',
    'ckd_g3b': '30 to 44',
    'ckd_g4': '15 to 29',
    'ckd_g5': 'below 15',
    'ckd_g5d': 'on dialysis',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr(
            registry.key == 'ckd' ? 'Stage (optional)' : 'Type (optional)',
          ),
          style: type.small.copyWith(color: c.muted),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final stage in registry.children)
              _button(
                context,
                stage.key,
                stage.nameFor(lang),
                on: selected.contains(stage.key),
              ),
          ],
        ),
        if (registry.children.any((s) => _egfrRanges.containsKey(s.key)))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context.tr('The numbers are the eGFR in mL/min/1.73 m².'),
              style: type.small.copyWith(fontSize: 12, color: c.muted),
            ),
          ),
        if (selected.contains('ckd_g1') || selected.contains('ckd_g2'))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context.tr(
                'Only with kidney damage, such as protein in the urine.',
              ),
              key: const ValueKey('registry-stage-damage'),
              style: type.small.copyWith(color: c.text),
            ),
          ),
        if (setBy != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context
                  .tr('Stage added with {name}')
                  .replaceAll('{name}', setBy!),
              key: ValueKey('registry-stage-set-by-${registry.key}'),
              style: type.small.copyWith(fontSize: 12, color: c.muted),
            ),
          ),
      ],
    );
  }

  Widget _button(
    BuildContext context,
    String key,
    String label, {
    required bool on,
  }) {
    final c = context.nl;
    final locked = setBy != null;
    return Semantics(
      button: true,
      enabled: !locked,
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        key: ValueKey('registry-option-$key'),
        borderRadius: BorderRadius.circular(12),
        onTap: locked ? null : () => onTap(key),
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: on ? c.primary : c.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: on ? c.primary : c.border),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: context.nlType.label.copyWith(
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                    color: on ? c.onPrimary : (locked ? c.muted : c.text),
                  ),
                ),
                if (_egfrRanges[key] case final range?)
                  Text(
                    context.tr(range),
                    style: context.nlType.small.copyWith(
                      fontSize: 12,
                      color: on ? c.onPrimary.withValues(alpha: .8) : c.muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsentStep extends StatelessWidget {
  const _ConsentStep({
    this.onPrintConsent,
    this.pickConsentPhoto,
    this.pickCenter,
  });

  final VoidCallback? onPrintConsent;
  final Future<String?> Function()? pickConsentPhoto;
  final Future<v4.Center?> Function(String? currentId)? pickCenter;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = context.read<AddPatientV4Cubit>();
    final s = context.watch<AddPatientV4Cubit>().state;
    final lang = context.currentLocale?.languageCode ?? 'en';

    Future<void> pick() async {
      final center = await pickCenter!(s.centerId);
      if (center != null) cubit.pickCenter(center);
    }

    Widget radio(ConsentMethod m, String title, String hint) {
      final on = s.consent == m;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          key: ValueKey('consent-${m.name}'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => cubit.setConsent(m),
          child: AnimatedContainer(
            duration: NewLookMetrics.reduceMotion(context)
                ? Duration.zero
                : NewLookMetrics.tap,
            padding: const EdgeInsets.all(12),
            decoration: addPatientChoice(context, on),
            child: Row(
              children: [
                NLIconTile(
                  m == ConsentMethod.verbal
                      ? Icons.record_voice_over_outlined
                      : Icons.draw_outlined,
                  size: 38,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(title),
                        style: type.label.copyWith(color: c.text),
                      ),
                      Text(
                        context.tr(hint),
                        style: type.small.copyWith(
                          fontSize: 13,
                          color: c.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                NLRadioMark(selected: on),
              ],
            ),
          ),
        ),
      );
    }

    final wide =
        MediaQuery.sizeOf(context).width >= AddPatientV4Screen.wideWidth;
    final heading = type.label.copyWith(
      fontSize: 15,
      height: 1.3,
      fontWeight: FontWeight.w700,
      color: c.text,
    );
    final consentTitle = NLFieldLabel(
      context.tr(
        s.isMinor
            ? 'How did the parent or guardian agree?'
            : 'How did the patient agree?',
      ),
      required: true,
      style: heading,
    );
    final consent = <Widget>[
      radio(
        ConsentMethod.verbal,
        'Verbal consent',
        s.isMinor
            ? 'The parent or guardian agreed after you explained the registry.'
            : 'The patient agreed after you explained the registry.',
      ),
      radio(
        ConsentMethod.written,
        'Signed form',
        s.isMinor
            ? 'The parent or guardian signed the printed consent form.'
            : 'The patient signed the printed consent form.',
      ),
      if (s.errors['consent.method'] != null)
        NLFieldMessage(text: s.errors['consent.method']!),
      if (s.consent == ConsentMethod.written && pickConsentPhoto != null) ...[
        const SizedBox(height: 4),
        ConsentPhotoField(
          path: s.consentPhoto,
          pick: pickConsentPhoto,
          optional: true,
          onChanged: cubit.setConsentPhoto,
        ),
      ],
      if (onPrintConsent != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('consent-print'),
            onPressed: onPrintConsent,
            icon: Icon(Icons.print_outlined, size: 18, color: c.accent),
            label: Text(
              context.tr('Print the consent form'),
              style: type.small.copyWith(
                fontWeight: FontWeight.w600,
                color: c.accent,
              ),
            ),
          ),
        ),
      if (s.isMinor) ...[
        const SizedBox(height: 12),
        NLNotice(
          key: const ValueKey('consent-minor'),
          text: context.tr(
            'The patient is under 18. A parent or guardian gives consent.',
          ),
          kind: NLNoticeKind.info,
          icon: Icons.family_restroom_rounded,
        ),
        const SizedBox(height: 12),
        NLTextField(
          key: const ValueKey('guardian-name'),
          icon: Icons.person_outline_rounded,
          label: context.tr('Guardian name'),
          required: true,
          initialValue: s.guardianName,
          onChanged: cubit.setGuardianName,
        ),
        const SizedBox(height: 12),
        NLTextField(
          key: const ValueKey('guardian-relation'),
          icon: Icons.family_restroom_rounded,
          label: context.tr('Relation to the patient'),
          required: true,
          hint: context.tr('e.g. father'),
          initialValue: s.guardianRelation,
          onChanged: cubit.setGuardianRelation,
        ),
      ],
    ];
    final centerTitle = NLFieldLabel(
      context.tr('Case center'),
      required: true,
      style: heading,
    );
    final remembered = s.remembered.contains('center')
        ? const AutoFilledPill(label: 'From your last case', muted: true)
        : null;
    final center = <Widget>[
      Text(
        context.tr(
          'The hospital in the file is this center. You can change it in Patient details.',
        ),
        key: const ValueKey('add-center-is-hospital'),
        style: type.small.copyWith(color: c.muted),
      ),
      const SizedBox(height: 8),
      if (s.centers.isEmpty)
        PickBox(
          key: const ValueKey('add-pick-center'),
          text: context.tr('Choose a center'),
          detail: context.tr('Choose the hospital or center of this case.'),
          placeholder: true,
          onTap: pickCenter == null ? null : pick,
        )
      else ...[
        if (s.centerId == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              context.tr('Choose the hospital or center of this case.'),
              key: const ValueKey('add-center-required'),
              style: type.small.copyWith(color: c.muted),
            ),
          ),
        for (final center
            in pickCenter == null ? s.centers : s.shortCenters)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CenterTile(
              key: ValueKey('center-${center.id}'),
              center: center,
              language: lang,
              selected: s.centerId == center.id,
              onTap: () => cubit.setCenter(center.id),
              rich: true,
            ),
          ),
        if (pickCenter != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IntrinsicWidth(
              child: NLSecondaryButton(
                key: const ValueKey('add-pick-center'),
                label: context.tr('Another center'),
                leading: const Icon(Icons.search_rounded),
                height: NewLookMetrics.denseButtonHeight,
                fontSize: 14,
                onPressed: pick,
              ),
            ),
          ),
      ],
      if (s.errors['center_id'] != null)
        NLFieldMessage(
          key: const ValueKey('add-center-error'),
          text: s.errors['center_id']!,
        ),
    ];
    if (wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          consentTitle,
          const SizedBox(height: 10),
          ...consent,
          const SizedBox(height: 20),
          Row(children: [Expanded(child: centerTitle), ?remembered]),
          const SizedBox(height: 4),
          ...center,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        AddPatientSection(
          icon: Icons.verified_user_outlined,
          title: consentTitle,
          children: consent,
        ),
        AddPatientSection(
          icon: Icons.apartment_rounded,
          title: centerTitle,
          trailing: remembered,
          children: center,
        ),
      ],
    );
  }
}
