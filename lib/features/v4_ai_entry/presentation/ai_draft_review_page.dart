import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../domain/ai_draft.dart';
import 'ai_draft_review_cubit.dart';
import 'ai_edit_sheet.dart';
import 'ai_source_panel.dart';
import 'nothing_found.dart';

/// AI draft review (spec 4.2). Needs an [AiDraftReviewCubit] above it.
/// Pops true once applied (also after a list of what was not saved), false
/// when discarded.
class AiDraftReviewPage extends StatelessWidget {
  const AiDraftReviewPage({super.key, this.onStartAgain, this.onGoToField});

  /// "Start again" on an expired or failed draft (opens Add data).
  final VoidCallback? onStartAgain;

  /// Opens the field of something that was not saved, to enter it by hand;
  /// null hides the button.
  final ValueChanged<AiNotSaved>? onGoToField;

  @override
  Widget build(BuildContext context) =>
      BlocListener<AiDraftReviewCubit, AiReviewState>(
        listenWhen: (a, b) => a.phase != b.phase,
        listener: (context, s) {
          if (s.phase == AiReviewPhase.applied) {
            Navigator.of(context).maybePop(true);
          } else if (s.phase == AiReviewPhase.discarded) {
            Navigator.of(context).maybePop(false);
          }
        },
        child: BlocSelector<AiDraftReviewCubit, AiReviewState, bool>(
          selector: (s) => s.phase == AiReviewPhase.partlyApplied,
          // Back after a partial Apply still tells the file to read again.
          builder: (context, partly) => PopScope<bool>(
            canPop: !partly,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) Navigator.of(context).pop(true);
            },
            child: AiFullPage(
              title: context.tr('Review AI draft'),
              child: AiDraftReviewView(
                onStartAgain: onStartAgain,
                onGoToField: onGoToField,
              ),
            ),
          ),
        ),
      );
}

/// Page with the new-look top bar whose body fills the rest (the review
/// keeps its footer on screen, so it is not one scroll view).
class AiFullPage extends StatelessWidget {
  const AiFullPage({
    super.key,
    required this.title,
    required this.child,
    this.desktopMaxWidth = ContentWidth.dashboard,
  });

  final String title;
  final Widget child;

  /// Widest the body gets on desktop, measured from the start edge.
  final double desktopMaxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    if (context.isDesktopLayout) {
      // Desktop: back and title start the page, and the body runs from the
      // start edge (no phone bar, no centred column).
      return Scaffold(
        backgroundColor: c.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                NLDesktopPageHeader.gutter,
                24,
                NLDesktopPageHeader.gutter,
                16,
              ),
              child: NLDesktopPageHeader(title: title),
            ),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  key: const ValueKey('ai-page-body'),
                  constraints: BoxConstraints(maxWidth: desktopMaxWidth),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: NLDesktopPageHeader.gutter - 16,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLWineHeader(
              title: title,
              backKey: const ValueKey('ai-page-back'),
              onBack: () => Navigator.of(context).maybePop(),
              maxWidth: 1200,
            ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The bar at the foot of an [AiFullPage]: rounded on top on phones.
BoxDecoration aiFootDecoration(BuildContext context) {
  final c = context.nl;
  if (context.isDesktopLayout) {
    return BoxDecoration(
      color: c.surface,
      border: Border(top: BorderSide(color: c.hairline)),
    );
  }
  return BoxDecoration(
    color: c.surface,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
    boxShadow: [
      BoxShadow(
        color: c.isDark ? Colors.black38 : c.primary.withValues(alpha: .08),
        blurRadius: 18,
        offset: const Offset(0, -4),
      ),
    ],
  );
}

class AiDraftReviewView extends StatefulWidget {
  const AiDraftReviewView({super.key, this.onStartAgain, this.onGoToField});

  final VoidCallback? onStartAgain;
  final ValueChanged<AiNotSaved>? onGoToField;

  @override
  State<AiDraftReviewView> createState() => _AiDraftReviewViewState();
}

/// What the review shows: everything, or one kind of value.
enum _Show {
  all,
  check,
  conflicts,
  needsDate,
  fresh,
  medicines;

  bool takes(AiDraftItem i) => switch (this) {
    all => true,
    check => i.doubtful,
    conflicts => i.state == AiItemState.conflict,
    needsDate => i.state == AiItemState.needsDate,
    fresh => i.state == AiItemState.filled,
    medicines => false,
  };
}

class _AiDraftReviewViewState extends State<AiDraftReviewView> {
  /// The item whose source line is highlighted beside the review.
  String? _focus;

  _Show _show = _Show.all;

  /// On a phone the source opens over the review, at the line of [item].
  void _openSource(BuildContext context, AiDraft draft, {AiDraftItem? item}) =>
      unawaited(
        showCentersSheet<void>(
          context,
          builder: (_) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: AiSourcePanel(draft: draft, highlight: item?.evidence),
          ),
        ),
      );

  Future<void> _pickStopDate(
    BuildContext context,
    AiDraftReviewCubit cubit,
    AiDraftMedication m,
  ) async {
    final now = DateTime.now();
    final picked = await showNLDatePicker(
      context: context,
      initialDate: cubit.state.stopDates[m.id] ?? now,
      firstDate: DateTime(now.year - 30),
      lastDate: now,
    );
    if (picked != null && !cubit.isClosed) cubit.setStopDate(m.id, picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return BlocBuilder<AiDraftReviewCubit, AiReviewState>(
      builder: (context, s) {
        final cubit = context.read<AiDraftReviewCubit>();
        switch (s.phase) {
          case AiReviewPhase.loading:
          case AiReviewPhase.applied:
          case AiReviewPhase.discarded:
            return const Align(
              key: ValueKey('ai-review-loading'),
              alignment: Alignment.topCenter,
              child: NLSkeleton(kind: NLSkeletonKind.rows),
            );
          case AiReviewPhase.working:
            return _Centered(
              key: const ValueKey('ai-review-working'),
              children: [
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('The AI is reading…'),
                  style: type.heading2.copyWith(color: c.text),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr('You can leave. The draft is kept for you.'),
                  style: type.body.copyWith(color: c.muted),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          case AiReviewPhase.expired:
          case AiReviewPhase.failed:
            final expired = s.phase == AiReviewPhase.expired;
            return _Centered(
              key: ValueKey(expired ? 'ai-review-expired' : 'ai-review-failed'),
              children: [
                NLNotice(
                  kind: NLNoticeKind.warning,
                  text: expired
                      ? context.tr('This draft expired. Start again.')
                      : s.draft?.message ??
                            context.tr(
                              "The AI couldn't read this. Nothing was changed.",
                            ),
                ),
                const SizedBox(height: 16),
                if (!expired && s.draft == null)
                  NLSecondaryButton(
                    key: const ValueKey('ai-review-retry'),
                    icon: Icons.refresh_rounded,
                    label: context.tr('Try again'),
                    onPressed: cubit.retry,
                  )
                else if (widget.onStartAgain != null)
                  NLPrimaryButton(
                    key: const ValueKey('ai-review-start-again'),
                    icon: Icons.restart_alt_rounded,
                    label: context.tr('Start again'),
                    onPressed: widget.onStartAgain,
                  ),
              ],
            );
          case AiReviewPhase.partlyApplied:
            return _NotSavedList(
              items: s.notSaved,
              onGoToField: widget.onGoToField,
            );
          case AiReviewPhase.ready:
            return LayoutBuilder(
              builder: (context, box) =>
                  _ready(context, s, cubit, wide: box.maxWidth >= 900),
            );
        }
      },
    );
  }

  Widget _ready(
    BuildContext context,
    AiReviewState s,
    AiDraftReviewCubit cubit, {
    required bool wide,
  }) {
    final c = context.nl;
    final type = context.nlType;
    final d = s.draft!;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final hasSource =
        !d.foundNothing && (d.sourceText != null || d.files.isNotEmpty);
    int of(_Show show) => d.items.where(show.takes).length;
    final kinds = [
      (_Show.check, 'To check', Icons.warning_amber_rounded),
      (_Show.conflicts, 'Conflicts', Icons.compare_arrows_rounded),
      (_Show.needsDate, 'Needs date', Icons.event_rounded),
      (_Show.fresh, 'New values', Icons.add_circle_outline_rounded),
    ].where((k) => of(k.$1) > 0).toList();
    final clean = s.clean.length + s.cleanMedications.length;
    final phone = !context.isDesktopLayout;
    final inset = EdgeInsets.all(phone ? 16 : 24);

    final list = <Widget>[
      if (kinds.isNotEmpty || d.medications.isNotEmpty) ...[
        Wrap(
          key: const ValueKey('ai-review-counts'),
          spacing: 8,
          runSpacing: 8,
          children: [
            _KindChip(
              key: const ValueKey('ai-show-all'),
              icon: Icons.list_rounded,
              label:
                  '${context.tr('All')} '
                  '${d.items.length + d.medications.length}',
              selected: _show == _Show.all,
              onTap: () => setState(() => _show = _Show.all),
            ),
            for (final (show, label, icon) in kinds)
              _KindChip(
                key: ValueKey('ai-show-${show.name}'),
                icon: icon,
                label: '${context.tr(label)} ${of(show)}',
                danger: show == _Show.conflicts,
                selected: _show == show,
                onTap: () => setState(() => _show = show),
              ),
            if (d.medications.isNotEmpty)
              _KindChip(
                key: const ValueKey('ai-show-medicines'),
                icon: Icons.medication_outlined,
                label: '${context.tr('Medicines')} ${d.medications.length}',
                selected: _show == _Show.medicines,
                onTap: () => setState(() => _show = _Show.medicines),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
      if (clean > 0 || (hasSource && !wide)) ...[
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            if (clean > 0)
              OutlinedButton.icon(
                key: const ValueKey('ai-accept-all'),
                onPressed: s.applying ? null : cubit.acceptAll,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  side: BorderSide(color: c.accent),
                ),
                icon: Icon(Icons.done_all_rounded, size: 18, color: c.accent),
                label: Text(
                  context
                      .tr('Accept all that need no check ({n})')
                      .replaceAll('{n}', '$clean'),
                  style: type.body.copyWith(
                    color: c.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (hasSource && !wide)
              TextButton.icon(
                key: const ValueKey('ai-source-open'),
                onPressed: () => _openSource(context, d),
                style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
                icon: Icon(Icons.image_search_rounded, size: 18, color: c.accent),
                label: Text(
                  context.tr('Show the source'),
                  style: type.body.copyWith(color: c.accent),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
      ],
      if (d.incomplete) ...[
        NLNotice(
          key: const ValueKey('ai-review-incomplete'),
          kind: NLNoticeKind.warning,
          text: context.tr(
            'The report was not read to its end. Check the last rows, or send it again as separate photos.',
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (d.items.any((i) => i.doubtful)) ...[
        NLNotice(
          key: const ValueKey('ai-review-doubts'),
          kind: NLNoticeKind.warning,
          text: context.tr(
            'Some values need a look before you accept them. They are marked below.',
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (d.isEmpty)
        NLNotice(
          key: const ValueKey('ai-review-empty'),
          kind: NLNoticeKind.info,
          text: context.tr('Nothing new was found. Nothing was changed.'),
        ),
      if (d.foundNothing)
        if (AiHeardText.of(d) case final heard?) ...[
          const SizedBox(height: 12),
          AiHeardText(text: heard, spoken: d.isSpoken),
        ],
      for (final section in d.sections)
        if (section.items.any(_show.takes)) ...[
          NLCard(
            key: ValueKey('ai-section-${section.id}'),
            padding: inset,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (phone) ...[
                      const NLIconTile(Icons.fact_check_outlined, size: 32),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Text(
                        section.nameFor(lang),
                        style: type.label.copyWith(
                          color: c.text,
                          fontWeight: phone ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                    if (section.items.any((i) => s.clean.contains(i.id)))
                      TextButton.icon(
                      key: ValueKey('ai-accept-section-${section.id}'),
                      onPressed: () => cubit.acceptSection(section.id),
                      icon: const Icon(Icons.done_all_rounded, size: 18),
                      label: Text(
                        context.tr('Accept section'),
                        style: type.body.copyWith(color: c.accent),
                      ),
                    ),
                  ],
                ),
                for (final item in section.items.where(_show.takes))
                  _ItemRow(
                    item: item,
                    state: s,
                    focused: _focus == item.id,
                    onFocus: () {
                      setState(() => _focus = item.id);
                      if (!wide && hasSource) {
                        _openSource(context, d, item: item);
                      }
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      if (d.medications.isNotEmpty &&
          (_show == _Show.all || _show == _Show.medicines)) ...[
        NLCard(
          key: const ValueKey('ai-medications'),
          padding: inset,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (phone)
                Row(
                  children: [
                    const NLIconTile(Icons.medication_outlined, size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr('Medicines'),
                        style: type.label.copyWith(
                          color: c.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                )
              else
                Text(
                  context.tr('Medicines'),
                  style: type.label.copyWith(color: c.text),
                ),
              if (phone) const SizedBox(height: 8),
              for (final m in d.medications)
                NLCheckbox(
                  key: ValueKey('ai-med-${m.id}'),
                  value: s.medications.contains(m.id),
                  onChanged: (v) => cubit.toggleMedication(m.id, v),
                  label: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m.title, style: type.body.copyWith(color: c.text)),
                      if (m.detail.isNotEmpty)
                        Text(
                          m.detail,
                          style: type.small.copyWith(color: c.muted),
                        ),
                      if (m.listed case final listed?)
                        Text(
                          (m.stopped
                                  ? context.tr(
                                      'Stops the {name} already in the list.',
                                    )
                                  : context.tr(
                                      'Already in the list: {name}. Accepting adds a second one.',
                                    ))
                              .replaceAll('{name}', listed),
                          key: ValueKey('ai-med-listed-${m.id}'),
                          style: type.small.copyWith(
                            color: m.stopped ? c.text : c.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (m.stopped)
                        Text(
                          switch (m.endDate ?? s.stopDates[m.id]) {
                            null => context.tr('Stopped, date unknown'),
                            final day =>
                              context
                                  .tr('Stopped on {date}')
                                  .replaceAll(
                                    '{date}',
                                    context.nlDates().format(day),
                                  ),
                          },
                          key: ValueKey('ai-med-stopped-${m.id}'),
                          style: type.small.copyWith(
                            color: c.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      // Asked once; no answer keeps the date unknown.
                      if (m.stopped && m.endDate == null)
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (s.stopDates[m.id] == null)
                              Text(
                                context.tr(
                                  'Do you know the day it was stopped?',
                                ),
                                style: type.small.copyWith(color: c.muted),
                              ),
                            TextButton.icon(
                              key: ValueKey('ai-med-stop-date-${m.id}'),
                              onPressed: () => _pickStopDate(context, cubit, m),
                              icon: Icon(
                                Icons.event_rounded,
                                size: 18,
                                color: c.accent,
                              ),
                              label: Text(
                                context.tr(
                                  s.stopDates[m.id] == null
                                      ? 'Add the date'
                                      : 'Change the date',
                                ),
                                style: type.small.copyWith(color: c.accent),
                              ),
                            ),
                            if (s.stopDates[m.id] != null)
                              TextButton.icon(
                                key: ValueKey('ai-med-stop-unknown-${m.id}'),
                                onPressed: () => cubit.setStopDate(m.id, null),
                                icon: Icon(
                                  Icons.undo_rounded,
                                  size: 18,
                                  color: c.muted,
                                ),
                                label: Text(
                                  context.tr('Date unknown'),
                                  style: type.small.copyWith(color: c.muted),
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    ];

    final footer = Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: aiFootDecoration(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (s.problem == AiReviewProblem.applyFailed) ...[
            NLNotice(
              key: const ValueKey('ai-apply-failed'),
              kind: NLNoticeKind.danger,
              text:
                  s.problemMessage ?? context.tr("Couldn't save. Try again."),
            ),
            const SizedBox(height: 8),
          ],
          if (!d.isEmpty && s.acceptedCount == 0) ...[
            Text(
              context.tr('Tick what is right, then press Apply.'),
              key: const ValueKey('ai-apply-why'),
              style: type.small.copyWith(color: c.muted),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
          ],
          if (d.isEmpty && s.canApply) ...[
            NLPrimaryButton(
              key: const ValueKey('ai-keep-files'),
              icon: Icons.inventory_2_outlined,
              arrow: false,
              loading: s.applying,
              label: context.tr('Keep the photos and files only'),
              onPressed: cubit.apply,
            ),
            const SizedBox(height: 8),
          ],
          if (d.isEmpty)
            NLSecondaryButton(
              key: const ValueKey('ai-discard'),
              icon: d.keptFiles.isEmpty
                  ? Icons.close_rounded
                  : Icons.delete_outline_rounded,
              label: context.tr(
                d.keptFiles.isEmpty ? 'Close' : 'Delete draft',
              ),
              onPressed: s.applying
                  ? null
                  : d.keptFiles.isEmpty
                  ? cubit.discard
                  : () => _askDiscard(context, cubit, d),
            )
          else
            Row(
              children: [
                Expanded(
                  child: NLSecondaryButton(
                    key: const ValueKey('ai-discard'),
                    icon: Icons.delete_outline_rounded,
                    // The whole name doesn't fit beside Apply on a phone.
                    label: context.tr(
                      MediaQuery.sizeOf(context).width < 600
                          ? 'Delete'
                          : 'Delete draft',
                    ),
                    onPressed: s.applying
                        ? null
                        : () => _askDiscard(context, cubit, d),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: NLPrimaryButton(
                    key: const ValueKey('ai-apply'),
                    icon: Icons.check_rounded,
                    arrow: false,
                    loading: s.applying,
                    label: context
                        .tr('Apply {count} accepted')
                        .replaceAll('{count}', '${s.acceptedCount}'),
                    onPressed: s.acceptedCount == 0
                        ? null
                        : () => _apply(context, cubit),
                  ),
                ),
              ],
            ),
          // Quiet while there are values to look at: it closes the draft.
          if (!d.isEmpty && s.acceptedCount == 0 && s.canApply)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                key: const ValueKey('ai-keep-files'),
                onPressed: s.applying ? null : cubit.apply,
                icon: Icon(
                  Icons.inventory_2_outlined,
                  size: 18,
                  color: c.muted,
                ),
                label: Text(
                  context.tr('Keep the photos and files only'),
                  style: type.small.copyWith(color: c.muted),
                ),
              ),
            ),
        ],
      ),
    );

        final scroll = ListView(
          padding: const EdgeInsets.all(16),
          children: list,
        );
        return Column(
          children: [
            Expanded(
              child: wide && hasSource
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: scroll),
                        SizedBox(
                          width: 420,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              0,
                              16,
                              16,
                              16,
                            ),
                            child: AiSourcePanel(
                              draft: d,
                              highlight: d.items
                                  .where((i) => i.id == _focus)
                                  .firstOrNull
                                  ?.evidence,
                            ),
                          ),
                        ),
                      ],
                    )
                  : scroll,
            ),
            footer,
          ],
        );
  }
}

/// After Apply: what the doctor accepted and the server did not write. It is
/// entered by hand.
class _NotSavedList extends StatelessWidget {
  const _NotSavedList({required this.items, this.onGoToField});

  final List<AiNotSaved> items;
  final ValueChanged<AiNotSaved>? onGoToField;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      key: const ValueKey('ai-not-saved'),
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              NLNotice(
                kind: NLNoticeKind.warning,
                text: context
                    .tr(
                      'The rest is saved, but {n} of what you accepted is not. Enter it yourself in the file.',
                    )
                    .replaceAll('{n}', '${items.length}'),
              ),
              const SizedBox(height: 12),
              NLCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (n, i) in items.indexed) ...[
                      if (n > 0) Divider(height: 20, color: c.hairline),
                      NLOwnText(
                        i.label,
                        key: ValueKey('ai-not-saved-${i.id}'),
                        style: type.small.copyWith(color: c.muted),
                      ),
                      if (i.value.isNotEmpty || i.date != null)
                        NLOwnText(
                          [
                            if (i.value.isNotEmpty) context.ltr(i.value),
                            if (i.date != null)
                              context.nlDates().format(i.date!),
                          ].join(' · '),
                          style: type.body.copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      Text(
                        context.tr(i.message),
                        style: type.small.copyWith(color: c.warning),
                      ),
                      if (onGoToField != null && i.questionId != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: ValueKey('ai-not-saved-go-${i.id}'),
                            onPressed: () => onGoToField!(i),
                            icon: Icon(
                              Icons.edit_note_rounded,
                              size: 18,
                              color: c.accent,
                            ),
                            label: Text(
                              context.tr('Go to field'),
                              style: type.small.copyWith(color: c.accent),
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: NLPrimaryButton(
            key: const ValueKey('ai-not-saved-done'),
            arrow: false,
            icon: Icons.check_rounded,
            label: context.tr('Done'),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ),
      ],
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.state,
    required this.focused,
    required this.onFocus,
  });

  final AiDraftItem item;
  final AiReviewState state;
  final bool focused;
  final VoidCallback onFocus;

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<AiDraftReviewCubit>();
    final right = await askAiCorrection(
      context,
      item,
      edited: state.edited[item.id],
    );
    if (right == null || cubit.isClosed) return;
    final value = right.value;
    value == null
        ? cubit.restore(item.id)
        : cubit.edit(item.id, value, other: right.other);
  }

  Future<void> _pickDate(BuildContext context) async {
    final cubit = context.read<AiDraftReviewCubit>();
    final now = DateTime.now();
    final suggested = item.suggestedDate;
    final picked = await showNLDatePicker(
      context: context,
      // The server's offer is only where the picker opens: the doctor
      // still confirms it.
      initialDate:
          state.dates[item.id] ??
          (suggested != null && !suggested.isAfter(now) ? suggested : now),
      firstDate: DateTime(now.year - 30),
      lastDate: now,
    );
    if (picked != null && !cubit.isClosed) cubit.setDate(item.id, picked);
  }

  /// The hour of a reading whose day is known: two on one day stay two.
  Future<void> _pickHour(BuildContext context, DateTime day) async {
    final cubit = context.read<AiDraftReviewCubit>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final notYet = context.tr('This hour has not come yet.');
    final picked = await showTimePicker(
      context: context,
      initialTime: state.timed.contains(item.id)
          ? TimeOfDay.fromDateTime(day)
          : TimeOfDay.now(),
    );
    if (picked == null || cubit.isClosed) return;
    final at = DateTime(
      day.year,
      day.month,
      day.day,
      picked.hour,
      picked.minute,
    );
    if (at.isAfter(DateTime.now())) {
      messenger?.showSnackBar(SnackBar(content: Text(notYet)));
      return;
    }
    cubit.setDate(item.id, at, timed: true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = context.read<AiDraftReviewCubit>();
    final on = state.accepted.contains(item.id);
    final edited = state.edited[item.id];
    final lang = context.currentLocale?.languageCode ?? 'en';
    final read = item.valueTextFor(lang);
    final value = edited == null ? read : item.editText(edited, lang);
    final evidence = item.evidence;
    final mustCorrect = state.needsCorrection(item);
    final skipped = state.skipped.contains(item.id);
    final day = state.dates[item.id];
    final timed = state.timed.contains(item.id);

    Widget valueLine = NLOwnText(
      value,
      style: type.body.copyWith(color: c.text, fontWeight: FontWeight.w600),
    );
    if (item.editable) {
      valueLine = InkWell(
        key: ValueKey('ai-edit-${item.id}'),
        onTap: () => _edit(context),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: valueLine),
            const SizedBox(width: 6),
            Icon(Icons.edit_outlined, size: 16, color: c.muted),
          ],
        ),
      );
    }

    final details = <Widget>[
      NLOwnText(
        item.label,
        style: type.small.copyWith(color: c.muted),
      ),
      const SizedBox(height: 2),
      if (item.state == AiItemState.conflict) ...[
        _Choice(
          key: ValueKey('ai-keep-${item.id}'),
          title: context.tr('Saved'),
          value: item.savedTextFor(lang),
          selected: !on,
          onTap: () => cubit.chooseNew(item.id, false),
        ),
        const SizedBox(height: 6),
        _Choice(
          key: ValueKey('ai-take-${item.id}'),
          title: context.tr('From the text'),
          value: value,
          selected: on,
          onTap: () => mustCorrect
              ? unawaited(_edit(context))
              : cubit.chooseNew(item.id, true),
        ),
        if (item.editable && !mustCorrect)
          _SmallAction(
            key: ValueKey('ai-edit-${item.id}'),
            icon: Icons.edit_outlined,
            label: context.tr('Correct the value'),
            onPressed: () => _edit(context),
          ),
      ] else
        valueLine,
      if (edited != null)
        Text(
          context
              .tr('Corrected by you · read as {value}')
              .replaceAll('{value}', read),
          key: ValueKey('ai-corrected-${item.id}'),
          style: type.small.copyWith(color: c.muted),
        ),
      if (item.isReading && item.date != null)
        Text(
          context.nlDates().format(item.date!),
          style: type.small.copyWith(color: c.muted),
        ),
      if (skipped)
        Wrap(
          key: ValueKey('ai-skipped-${item.id}'),
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              context.tr('Skipped. It will not be saved.'),
              style: type.small.copyWith(
                color: c.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
            _SmallAction(
              key: ValueKey('ai-unskip-${item.id}'),
              icon: Icons.undo_rounded,
              label: context.tr('Undo'),
              onPressed: () => cubit.undoSkip(item.id),
            ),
          ],
        )
      else if (item.state == AiItemState.needsDate) ...[
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              key: ValueKey('ai-date-${item.id}'),
              onPressed: () => _pickDate(context),
              icon: Icon(Icons.event_rounded, size: 16, color: c.accent),
              label: Text(
                day == null
                    ? context.tr('Choose the date')
                    : context
                          .nlDates(timed ? 'd MMM yyyy, HH:mm' : 'd MMM yyyy')
                          .format(day),
                style: type.small.copyWith(color: c.accent),
              ),
            ),
            if (day != null)
              _SmallAction(
                key: ValueKey('ai-hour-${item.id}'),
                icon: Icons.schedule_rounded,
                label: context.tr(timed ? 'Change the hour' : 'Add the hour'),
                onPressed: () => _pickHour(context, day),
              ),
            if (item.suggestedDate != null && day == null)
              TextButton.icon(
                key: ValueKey('ai-suggest-${item.id}'),
                onPressed: () => cubit.setDate(item.id, item.suggestedDate!),
                icon: const Icon(Icons.event_available_outlined, size: 18),
                label: Text(
                  context
                      .tr('Use {date}')
                      .replaceAll(
                        '{date}',
                        context.nlDates().format(item.suggestedDate!),
                      ),
                  style: type.small.copyWith(color: c.accent),
                ),
              ),
            TextButton.icon(
              key: ValueKey('ai-skip-${item.id}'),
              onPressed: () => cubit.skipDate(item.id),
              icon: const Icon(Icons.skip_next_rounded, size: 18),
              label: Text(
                context.tr('Skip'),
                style: type.small.copyWith(color: c.muted),
              ),
            ),
          ],
        ),
      ],
      if (item.state == AiItemState.duplicate)
        Text(
          context.tr('Already saved'),
          style: type.small.copyWith(color: c.muted),
        ),
      for (final flag in item.flags)
        // A corrected value answers the doubts about the one that was read.
        if (AiFlag.message(flag) != null && edited == null)
          Padding(
            key: ValueKey('ai-flag-${item.id}-$flag'),
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  AiFlag.notes.contains(flag)
                      ? Icons.info_outline_rounded
                      : Icons.warning_amber_rounded,
                  size: 16,
                  color: AiFlag.notes.contains(flag) ? c.muted : c.warning,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    context.tr(AiFlag.message(flag)!),
                    style: type.small.copyWith(
                      color: AiFlag.notes.contains(flag) ? c.muted : c.warning,
                      fontWeight: AiFlag.notes.contains(flag)
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      if (mustCorrect && item.editable)
        _SmallAction(
          key: ValueKey('ai-correct-${item.id}'),
          icon: Icons.edit_outlined,
          label: context.tr('Correct the value'),
          strong: true,
          onPressed: () => _edit(context),
        ),
      if (evidence != null)
        InkWell(
          key: ValueKey('ai-evidence-${item.id}'),
          onTap: onFocus,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '“$evidence”',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: type.small.copyWith(
                color: focused ? c.accent : c.muted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
    ];

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: details,
    );
    return Container(
      key: ValueKey('ai-item-${item.id}'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsetsDirectional.only(start: 2, top: 4, bottom: 4),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(
            color: on
                ? c.accent
                : item.state == AiItemState.conflict
                ? c.danger
                : state.isDoubt(item)
                ? c.warning
                : c.hairline,
            width: 3,
          ),
        ),
      ),
      // No tick where ticking can't work yet: a value to correct first, or
      // one with no date.
      child:
          !mustCorrect &&
              (item.state == AiItemState.filled ||
                  (item.state == AiItemState.needsDate && day != null))
          ? NLCheckbox(
              key: ValueKey('ai-accept-${item.id}'),
              value: on,
              onChanged: (v) => cubit.toggle(item.id, v),
              label: body,
            )
          : Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: body,
            ),
    );
  }
}

/// A count that also filters the list. Red is for conflicts only.
class _KindChip extends StatelessWidget {
  const _KindChip({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final ink = selected
        ? c.onPrimary
        : danger
        ? c.danger
        : c.text;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? c.primary : c.surface,
            borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
            border: Border.all(
              color: selected
                  ? c.primary
                  : danger
                  ? c.danger
                  : c.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: ink),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: context.nlType.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.strong = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// The one thing to do on this row.
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final text = Text(
      label,
      style: context.nlType.small.copyWith(
        color: c.accent,
        fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
      ),
    );
    final mark = Icon(icon, size: 18, color: c.accent);
    return strong
        ? Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton.icon(
              onPressed: onPressed,
              icon: mark,
              label: text,
            ),
          )
        : TextButton.icon(onPressed: onPressed, icon: mark, label: text);
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    super.key,
    required this.title,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            border: Border.all(
              color: selected ? context.nlSelected.line : c.hairline,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              NLRadioMark(selected: selected, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: type.small.copyWith(color: c.muted)),
                    NLOwnText(
                      value.isEmpty ? '—' : value,
                      style: type.body.copyWith(color: c.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Reading the pages again takes time and an AI use, so one press is not
/// enough to lose the draft.
/// Apply; asks first what becomes of the values that were not accepted.
Future<void> _apply(BuildContext context, AiDraftReviewCubit cubit) async {
  final rest = cubit.state.restCount;
  if (rest == 0) {
    await cubit.apply();
    return;
  }
  final answer = await askNLLeave(
    context,
    title: rest == 1
        ? context.tr('1 value was not accepted')
        : context
              .tr('{n} values were not accepted')
              .replaceAll('{n}', '$rest'),
    message: context.tr(
      'Keep the rest here to review later, or save what you accepted and delete the rest.',
    ),
    save: context.tr('Keep the rest for later'),
    stay: context.tr('Back to the review'),
    leave: context.tr('Delete the rest'),
    leaveIcon: Icons.delete_outline_rounded,
  );
  if (cubit.isClosed || answer == null || answer == NLLeave.stay) return;
  await cubit.apply(keepRest: answer == NLLeave.save);
}

Future<void> _askDiscard(
  BuildContext context,
  AiDraftReviewCubit cubit,
  AiDraft draft,
) async {
  final files = draft.keptFiles.length;
  final sure = await askToDelete(
    context,
    title: context.tr('Delete this draft?'),
    message: [
      context.tr(
        'Everything the AI read here goes, and nothing is saved in the file.',
      ),
      if (files > 0)
        context
            .tr('The photos and files you added ({count}) go with it.')
            .replaceAll('{count}', '$files'),
    ].join(' '),
    yes: context.tr('Delete draft'),
  );
  if (sure && !cubit.isClosed && !cubit.state.applying) await cubit.discard();
}
