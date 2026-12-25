import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/presentation/widgets/smart_number_field.dart'
    show NormalizingNumberFormatter;
import '../domain/ai_draft.dart';
import 'ai_draft_review_cubit.dart';
import 'nothing_found.dart';

/// AI draft review (spec 4.2). Needs an [AiDraftReviewCubit] above it.
/// Pops true once applied (also after a list of what was not saved), false
/// when discarded.
class AiDraftReviewPage extends StatelessWidget {
  const AiDraftReviewPage({super.key, this.onStartAgain});

  /// "Start again" on an expired or failed draft (opens Add data).
  final VoidCallback? onStartAgain;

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
              child: AiDraftReviewView(onStartAgain: onStartAgain),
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
    final type = context.nlType;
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: c.hairline)),
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('ai-page-back'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.arrow_back_rounded, color: c.text),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.label.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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

class AiDraftReviewView extends StatefulWidget {
  const AiDraftReviewView({super.key, this.onStartAgain});

  final VoidCallback? onStartAgain;

  @override
  State<AiDraftReviewView> createState() => _AiDraftReviewViewState();
}

class _AiDraftReviewViewState extends State<AiDraftReviewView> {
  /// The item whose source line is highlighted beside the review (desktop).
  String? _focus;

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
            return const Center(
              key: ValueKey('ai-review-loading'),
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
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
            return _NotSavedList(items: s.notSaved);
          case AiReviewPhase.ready:
            return _ready(context, s, cubit);
        }
      },
    );
  }

  Widget _ready(
    BuildContext context,
    AiReviewState s,
    AiDraftReviewCubit cubit,
  ) {
    final c = context.nl;
    final type = context.nlType;
    final d = s.draft!;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final pills = [
      (context.tr('Filled'), d.count(AiItemState.filled)),
      (context.tr('Conflicts'), d.count(AiItemState.conflict)),
      (context.tr('Needs date'), d.count(AiItemState.needsDate)),
      (context.tr('To check'), d.items.where((i) => i.doubtful).length),
      (context.tr('Medicines'), d.medications.length),
    ].where((p) => p.$2 > 0);

    final list = <Widget>[
      if (pills.isNotEmpty)
        Wrap(
          key: const ValueKey('ai-review-counts'),
          spacing: 8,
          runSpacing: 8,
          children: [for (final p in pills) NLBadge(label: '${p.$1} ${p.$2}')],
        ),
      const SizedBox(height: 12),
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
        if (section.items.isNotEmpty) ...[
          NLCard(
            key: ValueKey('ai-section-${section.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        section.nameFor(lang),
                        style: type.label.copyWith(color: c.text),
                      ),
                    ),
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
                for (final item in section.items)
                  _ItemRow(
                    item: item,
                    state: s,
                    focused: _focus == item.id,
                    onFocus: () => setState(() => _focus = item.id),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      if (d.medications.isNotEmpty) ...[
        NLCard(
          key: const ValueKey('ai-medications'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('Medicines'),
                style: type.label.copyWith(color: c.text),
              ),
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
                          m.endDate == null
                              ? context.tr(
                                  'Stopped. No date in the text, so yesterday is saved. You can correct it in Medicines.',
                                )
                              : context
                                    .tr('Stopped on {date}')
                                    .replaceAll(
                                      '{date}',
                                      context.nlDates().format(m.endDate!),
                                    ),
                          key: ValueKey('ai-med-stopped-${m.id}'),
                          style: type.small.copyWith(
                            color: c.warning,
                            fontWeight: FontWeight.w600,
                          ),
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
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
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
                    label: context.tr('Delete draft'),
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
                    onPressed: s.acceptedCount == 0 ? null : cubit.apply,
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

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 900;
        final scroll = ListView(
          padding: const EdgeInsets.all(16),
          children: list,
        );
        final source =
            !d.foundNothing && (d.sourceText != null || d.files.isNotEmpty);
        return Column(
          children: [
            Expanded(
              child: wide && source
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: scroll),
                        SizedBox(
                          width: 420,
                          child: _SourcePanel(
                            draft: d,
                            highlight: d.items
                                .where((i) => i.id == _focus)
                                .firstOrNull
                                ?.evidence,
                          ),
                        ),
                      ],
                    )
                  : scroll,
            ),
            footer,
          ],
        );
      },
    );
  }
}

/// After Apply: what the doctor accepted and the server did not write. The
/// draft is closed, so it can only be entered by hand.
class _NotSavedList extends StatelessWidget {
  const _NotSavedList({required this.items});

  final List<AiNotSaved> items;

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
    final value = await showCentersSheet<String>(
      context,
      builder: (_) => _EditSheet(
        label: item.label,
        initial: state.edited[item.id] ?? item.display ?? '${item.value ?? ''}',
        number: item.type == 'number' || item.type == 'decimal',
      ),
    );
    if (value != null) cubit.edit(item.id, value);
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
    if (picked != null) cubit.setDate(item.id, picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = context.read<AiDraftReviewCubit>();
    final on = state.accepted.contains(item.id);
    final edited = state.edited[item.id];
    final value = edited ?? item.valueText;
    final evidence = item.evidence;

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
          value: item.savedText,
          selected: !on,
          onTap: () => cubit.chooseNew(item.id, false),
        ),
        const SizedBox(height: 6),
        _Choice(
          key: ValueKey('ai-take-${item.id}'),
          title: context.tr('From the text'),
          value: value,
          selected: on,
          onTap: () => cubit.chooseNew(item.id, true),
        ),
      ] else
        valueLine,
      if (item.isReading && item.date != null)
        Text(
          context.nlDates().format(item.date!),
          style: type.small.copyWith(color: c.muted),
        ),
      if (item.state == AiItemState.needsDate) ...[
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
                state.dates[item.id] == null
                    ? context.tr('Needs date')
                    : context.nlDates().format(state.dates[item.id]!),
                style: type.small.copyWith(color: c.accent),
              ),
            ),
            if (item.suggestedDate != null && state.dates[item.id] == null)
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
        if (AiFlag.message(flag) != null)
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
                : item.doubtful
                ? c.warning
                : c.hairline,
            width: 3,
          ),
        ),
      ),
      child: switch (item.state) {
        AiItemState.filled => NLCheckbox(
          key: ValueKey('ai-accept-${item.id}'),
          value: on,
          onChanged: (v) => cubit.toggle(item.id, v),
          label: body,
        ),
        _ => Padding(
          padding: const EdgeInsetsDirectional.only(start: 12),
          child: body,
        ),
      },
    );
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

class _SourcePanel extends StatelessWidget {
  const _SourcePanel({required this.draft, this.highlight});

  final AiDraft draft;
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final text = draft.sourceText;
    final style = type.body.copyWith(color: c.text, height: 1.5);
    Widget? textView;
    if (text != null) {
      final h = highlight;
      final at = h == null ? -1 : text.indexOf(h);
      textView = at < 0
          ? Text(text, style: style)
          : Text.rich(
              TextSpan(
                style: style,
                children: [
                  TextSpan(text: text.substring(0, at)),
                  TextSpan(
                    text: h,
                    style: TextStyle(
                      backgroundColor: c.warningFill,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: text.substring(at + h!.length)),
                ],
              ),
            );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
      child: NLCard(
        key: const ValueKey('ai-source'),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('Source'),
                style: type.label.copyWith(color: c.text),
              ),
              const SizedBox(height: 8),
              ?textView,
              for (final f in draft.files)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    children: [
                      Icon(
                        Icons.insert_drive_file_outlined,
                        size: 16,
                        color: c.muted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          f.name,
                          style: type.small.copyWith(color: c.muted),
                        ),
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

class _EditSheet extends StatefulWidget {
  const _EditSheet({
    required this.label,
    required this.initial,
    this.number = false,
  });

  final String label;
  final String initial;
  final bool number;

  @override
  State<_EditSheet> createState() => _EditSheetState();
}

class _EditSheetState extends State<_EditSheet> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_text.text);

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLOwnText(
            widget.label,
            style: type.heading2.copyWith(color: c.text),
          ),
          const SizedBox(height: 12),
          NLTextField(
            key: const ValueKey('ai-edit-field'),
            label: widget.label,
            controller: _text,
            ltr: widget.number,
            inputFormatters: [
              if (widget.number) const NormalizingNumberFormatter(),
            ],
            keyboardType: widget.number
                ? const TextInputType.numberWithOptions(decimal: true)
                : TextInputType.text,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _done(),
          ),
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('ai-edit-save'),
            icon: Icons.check_rounded,
            label: context.tr('Save'),
            onPressed: _done,
          ),
        ],
      ),
    );
  }
}

/// Reading the pages again takes time and an AI use, so one press is not
/// enough to lose the draft.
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
