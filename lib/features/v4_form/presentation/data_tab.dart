import 'dart:math' as math;

import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;

import '../../../exports.dart';
import '../../v4_patient_file/presentation/reopen_request.dart'
    show ReopenRequestLine;
import '../domain/form_models.dart';
import '../domain/form_status.dart';
import '../domain/question_search.dart';
import 'data_tab_cubit.dart';
import 'widgets/unsaved_bar.dart';
import 'section_form.dart';

/// Opens a section: on the phone a page, on the desktop the middle column.
typedef OpenSection =
    void Function(String episodeId, FormSection section, {String? questionId});

/// The Data tab of the v4 patient file (spec 2.6): search in the file,
/// filter chips, patient-level sections once, then one card per episode
/// (open first, submitted ones collapsed with a lock). Lives inside the
/// file's scroll view, so it does not scroll by itself.
class DataTab extends StatefulWidget {
  const DataTab({
    super.key,
    this.canEdit = true,
    this.wide = false,
    this.sectionHeader,
  });

  final bool canEdit;

  /// Above an open section's questions (insights, 4.11).
  final Widget Function(
    String episodeId,
    String sectionId,
    ValueChanged<String> focus,
  )?
  sectionHeader;

  /// Desktop: section list on the start side, the open section beside it.
  final bool wide;

  @override
  State<DataTab> createState() => _DataTabState();
}

class _DataTabState extends State<DataTab> {
  final Set<String> _expanded = {};

  /// On the card of the registry to scroll to.
  final _focusKey = GlobalKey();

  void _showFocused(DataTabState state) {
    final id = state.focusEpisodeId;
    if (id == null) return;
    // A submitted episode's card starts closed.
    _expanded.add(id);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<DataTabCubit>();
      if (cubit.isClosed || cubit.state.focusEpisodeId != id) return;
      cubit.episodeShown();
      final card = _focusKey.currentContext;
      if (card == null) return;
      unawaited(
        Scrollable.ensureVisible(
          card,
          duration: NewLookMetrics.reduceMotion(context)
              ? Duration.zero
              : NewLookMetrics.tap,
        ),
      );
    });
  }
  ({String episodeId, String sectionId, String? questionId})? _open;

  /// On the open section's column. The list and the form scroll as one page,
  /// so the form starts where the doctor picked it, not at the page's top.
  final _openKey = GlobalKey();
  final _openGap = ValueNotifier<double>(0);
  ScrollPosition? _page;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final page = widget.wide ? Scrollable.maybeOf(context)?.position : null;
    if (page == _page) return;
    _page?.removeListener(_followUp);
    _page = page?..addListener(_followUp);
  }

  @override
  void dispose() {
    _page?.removeListener(_followUp);
    _openGap.dispose();
    super.dispose();
  }

  /// How much of the open section's column is above what is seen.
  double get _hiddenAbove {
    final page = _page;
    final column = _openKey.currentContext?.findRenderObject();
    if (page == null || column == null || !page.hasPixels) return 0;
    final viewport = RenderAbstractViewport.maybeOf(column);
    if (viewport == null) return 0;
    final start = viewport.getOffsetToReveal(column, 0).offset;
    return math.max(0, page.pixels - start);
  }

  /// Scrolling back up takes the form along, so no empty space is above it.
  void _followUp() {
    if (_openGap.value == 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openGap.value = math.min(_openGap.value, _hiddenAbove);
    });
  }

  void _openSection(
    BuildContext context,
    String episodeId,
    FormSection section, {
    String? questionId,
  }) {
    final cubit = context.read<DataTabCubit>();
    final canEdit =
        widget.canEdit && cubit.canEditSection(episodeId, section.id);
    if (widget.wide) {
      setState(
        () => _open = (
          episodeId: episodeId,
          sectionId: section.id,
          questionId: questionId,
        ),
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openGap.value = _hiddenAbove;
      });
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SectionFormPage(
          cubit: cubit,
          episodeId: episodeId,
          sectionId: section.id,
          title: section.nameFor(context.currentLocale?.languageCode ?? 'en'),
          canEdit: canEdit,
          focusQuestionId: questionId,
          header: _header(episodeId, section.id),
        ),
      ),
    );
  }

  Widget Function(ValueChanged<String>)? _header(
    String episodeId,
    String sectionId,
  ) {
    final make = widget.sectionHeader;
    return make == null ? null : (focus) => make(episodeId, sectionId, focus);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataTabCubit, DataTabState>(
      builder: (context, state) {
        if (state.isLoading) return const _Skeleton();
        if (state.refusal case final refusal?) {
          return NoAccessView.patient(
            context,
            gone: refusal == PatientRefusal.gone,
            wasOpen: true,
          );
        }
        if (state.allFailed) {
          return _Problem(
            onRetry: () => context.read<DataTabCubit>().load(),
          );
        }
        _showFocused(state);
        final list = _list(context, state);
        final open = _open;
        if (!widget.wide || open == null) return list;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 360, child: list),
            const SizedBox(width: 16),
            Expanded(
              key: _openKey,
              child: ValueListenableBuilder(
                valueListenable: _openGap,
                builder: (_, gap, child) => Padding(
                  padding: EdgeInsets.only(top: gap),
                  child: child,
                ),
                child: NLCard(
                  key: ValueKey('data-open-${open.sectionId}'),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _OpenTitle(episodeId: open.episodeId, sectionId: open.sectionId),
                      SectionFormView(
                        key: ValueKey(
                          '${open.episodeId}-${open.sectionId}-${open.questionId}',
                        ),
                        pinSaveStatus: true,
                        episodeId: open.episodeId,
                        sectionId: open.sectionId,
                        focusQuestionId: open.questionId,
                        header: _header(open.episodeId, open.sectionId),
                        canEdit:
                            widget.canEdit &&
                            context.read<DataTabCubit>().canEditSection(
                              open.episodeId,
                              open.sectionId,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _list(BuildContext context, DataTabState state) {
    final cubit = context.read<DataTabCubit>();
    final lang = context.currentLocale?.languageCode ?? 'en';

    // Counts for the chips, over every visible section once.
    var missing = 0, toConfirm = 0, ai = 0;
    final patientEpisode = state.patientLevelEpisodeId;
    for (final e in state.episodes) {
      final reader = cubit.readerFor(e.id);
      if (reader == null) continue;
      for (final s in reader.form.sections) {
        if (s.isPatientLevel && e.id != patientEpisode) continue;
        final sum = reader.summaryOf(s);
        if (!sum.visible) continue;
        // Nothing can be added to a section the submit closed.
        // What waits for the discharge is counted on its own row.
        if (!s.locked && !s.afterDischarge) missing += sum.missing;
        toConfirm += sum.toConfirm;
        ai += sum.aiFilled;
      }
    }

    bool passes(FormSection s, SectionSummary sum) => switch (state.filter) {
      DataFilter.all => true,
      DataFilter.missing =>
        sum.missing > 0 && !s.locked && !s.afterDischarge,
      DataFilter.toConfirm => sum.toConfirm > 0,
      DataFilter.aiFilled => sum.aiFilled > 0,
    };

    final unsaved = {for (final p in unsavedPlaces(cubit)) p.key: p.count};
    final query = state.query.trim();
    bool isOpen(String episodeId, FormSection s) =>
        widget.wide &&
        _open?.episodeId == episodeId &&
        _open?.sectionId == s.id;
    final children = <Widget>[
      NLSearchBox(
        key: const ValueKey('data-search'),
        clearKey: const ValueKey('data-search-clear'),
        query: state.query,
        hint: context.tr('Search in this file (e.g. HbA1c)'),
        onChanged: cubit.setQuery,
      ),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (f, icon, label, count) in [
              (DataFilter.all, null, context.tr('All'), null),
              (
                DataFilter.missing,
                Icons.radio_button_unchecked_rounded,
                context.tr('Missing ({n})').replaceAll('{n}', '$missing'),
                missing,
              ),
              (
                DataFilter.toConfirm,
                Icons.adjust_rounded,
                context.tr('To confirm ({n})').replaceAll('{n}', '$toConfirm'),
                toConfirm,
              ),
              (
                DataFilter.aiFilled,
                Icons.auto_awesome_rounded,
                context.tr('AI-filled ({n})').replaceAll('{n}', '$ai'),
                ai,
              ),
            ])
              // A filter that would find nothing is not offered.
              if (count != 0 || state.filter == f) ...[
              _FilterChip(
                key: ValueKey('data-filter-${f.name}'),
                icon: icon,
                tone: f == DataFilter.aiFilled
                    ? context.nl.accent
                    : context.nl.warning,
                label: label,
                selected: state.filter == f,
                onTap: () => cubit.setFilter(f),
              ),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
      const SizedBox(height: 16),
    ];

    if (query.length >= 2) {
      children.add(_results(context, state, query, lang));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }

    var anyRow = false;
    // Patient-level sections once, at the top.
    final patientReader = patientEpisode == null
        ? null
        : cubit.readerFor(patientEpisode);
    if (patientReader != null) {
      final rows = [
        for (final s in patientReader.form.sections)
          if (s.isPatientLevel)
            (s, patientReader.summaryOf(s)),
      ].where((r) => passes(r.$1, r.$2)).toList();
      if (rows.isNotEmpty) {
        anyRow = true;
        children.add(
          _GroupCard(
            key: const ValueKey('data-patient-sections'),
            title: context.tr('Patient'),
            icon: Icons.person_outline_rounded,
            children: [
              for (final (s, sum) in rows)
                _SectionRow(
                  key: ValueKey('section-row-$patientEpisode-${s.id}'),
                  title: s.nameFor(lang),
                  section: s,
                  summary: sum,
                  unsaved: unsaved['$patientEpisode:${s.id}'] ?? 0,
                  selected: isOpen(patientEpisode!, s),
                  onTap: () => _openSection(context, patientEpisode, s),
                ),
            ],
          ),
        );
        children.add(const SizedBox(height: 12));
      }
    }

    for (final e in state.episodes) {
      final load = state.forms[e.id];
      final reader = cubit.readerFor(e.id);
      final collapsed = !e.isOpen && !_expanded.contains(e.id);
      final rows = reader == null
          ? const <(FormSection, SectionSummary)>[]
          : [
              for (final s in reader.form.sections)
                if (!s.isPatientLevel) (s, reader.summaryOf(s)),
            ].where((r) => passes(r.$1, r.$2)).toList();
      if (reader != null && rows.isEmpty && state.filter != DataFilter.all) {
        continue;
      }
      anyRow = true;
      final askReopen = widget.canEdit ? cubit.askReopen : null;
      final asks = ReopenRequestLine.hasContent(
        canRequest: e.canRequestReopen,
        requestedAt: e.reopenRequestedAt,
        onAsk: askReopen == null ? null : () {},
      );
      children.add(
        _GroupCard(
          key: ValueKey('data-episode-${e.id}'),
          titleKey: state.focusEpisodeId == e.id ? _focusKey : null,
          notice: !asks
              ? null
              : ReopenRequestLine(
                  episodeId: e.id,
                  canRequest: e.canRequestReopen,
                  requestedAt: e.reopenRequestedAt,
                  onAsk: askReopen == null
                      ? null
                      : () => askReopen(context, e.id),
                ),
          title: e.name,
          icon: Icons.folder_open_rounded,
          percent: e.percent,
          // Until its form is read, a submitted episode counts as locked.
          locked: reader == null ? !e.isOpen : cubit.isEpisodeLocked(e.id),
          collapsed: collapsed,
          onToggle: e.isOpen
              ? null
              : () => setState(() {
                  if (!_expanded.remove(e.id)) _expanded.add(e.id);
                }),
          children: switch (load) {
            EpisodeFormFailed() => [
              _InlineRetry(onRetry: () => cubit.retry(e.id)),
            ],
            EpisodeFormLoading() || null => [const _RowSkeleton()],
            EpisodeFormReady() => [
              for (final (s, sum) in rows)
                _SectionRow(
                  key: ValueKey('section-row-${e.id}-${s.id}'),
                  title: s.nameFor(lang),
                  section: s,
                  summary: sum,
                  unsaved: unsaved['${e.id}:${s.id}'] ?? 0,
                  selected: isOpen(e.id, s),
                  onTap: () => _openSection(context, e.id, s),
                ),
            ],
          },
        ),
      );
      children.add(const SizedBox(height: 12));
    }

    if (state.filter != DataFilter.all && !anyRow) {
      children.add(
        Padding(
          key: const ValueKey('data-filter-empty'),
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Text(
                context.tr(switch (state.filter) {
                  DataFilter.toConfirm => 'Nothing to confirm',
                  DataFilter.aiFilled => 'No answers filled by AI',
                  _ => 'Nothing is missing',
                }),
                textAlign: TextAlign.center,
                style: context.nlType.small.copyWith(color: context.nl.muted),
              ),
              const SizedBox(height: 8),
              NLLink(
                icon: Icons.list_rounded,
                label: context.tr('Show all'),
                onTap: () => cubit.setFilter(DataFilter.all),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  /// Questions found by the query, the best match first; tap jumps to the
  /// field.
  Widget _results(
    BuildContext context,
    DataTabState state,
    String query,
    String lang,
  ) {
    final c = context.nl;
    final cubit = context.read<DataTabCubit>();
    final search = QuestionSearch(query);
    final found = <(DataEpisode, FormSection, FormQuestion)>[];
    final seen = <String>{};
    for (final e in state.episodes) {
      final reader = cubit.readerFor(e.id);
      if (reader == null) continue;
      for (final top in reader.form.sections) {
        if (top.isPatientLevel && e.id != state.patientLevelEpisodeId) {
          continue;
        }
        for (final question in top.allQuestions) {
          if (search.match(question) == null ||
              !seen.add('${e.id}-${question.id}')) {
            continue;
          }
          if (reader.statusOf(question) == QuestionStatus.notApplicable) {
            continue;
          }
          found.add((e, top, question));
        }
      }
    }
    final hits = [
      for (final (e, top, question) in search.pick(
        found,
        (hit) => search.match(hit.$3),
      ))
        ListTile(
          key: ValueKey('search-hit-${e.id}-${question.id}'),
          contentPadding: EdgeInsets.zero,
          title: NLOwnText(
            question.question,
            style: context.nlType.label.copyWith(color: c.text),
          ),
          subtitle: Text(
            top.isPatientLevel
                ? top.nameFor(lang)
                : '${e.name} · ${top.nameFor(lang)}',
            style: context.nlType.small.copyWith(color: c.muted),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: c.muted,
          ),
          onTap: () =>
              _openSection(context, e.id, top, questionId: question.id),
        ),
    ];
    if (hits.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            const NLIconTile(Icons.search_off_rounded, size: 48),
            const SizedBox(height: 10),
            Text(
              context.tr('No question matches your search.'),
              key: const ValueKey('search-empty'),
              textAlign: TextAlign.center,
              style: context.nlType.small.copyWith(color: c.muted),
            ),
          ],
        ),
      );
    }
    return NLCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (final (i, hit) in hits.indexed) ...[
            if (i > 0) Divider(height: 1, color: c.hairline),
            hit,
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.tone,
    this.icon,
  });

  final IconData? icon;

  /// Of the icon while not selected: the colour its rows have.
  final Color tone;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final ink = selected ? c.onPrimary : c.text;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? null : c.surface,
            gradient: selected ? c.primaryGradient : null,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: selected ? Colors.transparent : c.hairline,
            ),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: selected ? ink : tone),
                const SizedBox(width: 6),
              ],
              NLOwnText(
                label,
                style: context.nlType.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
    this.locked = false,
    this.collapsed = false,
    this.onToggle,
    this.titleKey,
    this.notice,
    this.percent,
  });

  /// How complete the registry's data is, beside its name.
  final int? percent;

  /// Where the page scrolls to.
  final Key? titleKey;

  /// Under the title, also while collapsed.
  final Widget? notice;

  final String title;

  /// A lock takes its place once the case is submitted.
  final IconData icon;
  final List<Widget> children;
  final bool locked;
  final bool collapsed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return NLCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: titleKey,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: NLCardTitle(
                      title,
                      icon: locked ? Icons.lock_outline_rounded : icon,
                    ),
                  ),
                  if (percent case final percent?) ...[
                    const SizedBox(width: 12),
                    _Progress(percent: percent),
                  ],
                  if (onToggle != null)
                    Icon(
                      collapsed
                          ? Icons.expand_more_rounded
                          : Icons.expand_less_rounded,
                      color: c.muted,
                    ),
                ],
              ),
            ),
          ),
          ?notice,
          if (!collapsed) ...children,
        ],
      ),
    );
  }
}

/// "62%" over a short bar.
class _Progress extends StatelessWidget {
  const _Progress({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final color = percent >= 100 ? c.success : c.accent;
    return Semantics(
      key: const ValueKey('data-episode-progress'),
      label: '${context.tr('Data complete')} $percent%',
      excludeSemantics: true,
      child: SizedBox(
        width: 72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$percent%',
              textDirection: TextDirection.ltr,
              style: context.nlType.small.copyWith(
                fontSize: 13,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 3),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: (percent / 100).clamp(0, 1).toDouble(),
                minHeight: 4,
                color: color,
                backgroundColor: color.withValues(alpha: .14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Status circle + title + detail + chevron (shared "section row").
class _SectionRow extends StatelessWidget {
  const _SectionRow({
    super.key,
    required this.title,
    required this.section,
    required this.summary,
    required this.onTap,
    this.unsaved = 0,
    this.selected = false,
  });

  /// Open beside the list (desktop).
  final bool selected;

  /// Answers here that are not saved yet.
  final int unsaved;

  final String title;
  final FormSection section;
  final SectionSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final s = summary;
    final count = context
        .tr('{n} of {total}')
        .replaceAll('{n}', '${s.answered}')
        .replaceAll('{total}', '${s.total}');
    final (String detail, Color color, IconData icon) = switch (true) {
      _ when !s.visible => (
        context.tr('Not applicable'),
        c.muted,
        Icons.remove_circle_outline_rounded,
      ),
      _ when s.missing > 0 && section.locked => (
        context.tr('{n} left empty').replaceAll('{n}', '${s.missing}'),
        c.muted,
        Icons.lock_outline_rounded,
      ),
      _ when s.missing > 0 => (
        section.afterDischarge
            ? '${context.tr('After discharge')} · $count'
            : [
                s.progress == SectionProgress.notStarted
                    ? context.tr('Not started')
                    : count,
                context
                    .tr('{n} missing')
                    .replaceAll('{n}', '${s.missing}'),
              ].join(' · '),
        section.afterDischarge ? c.muted : c.warning,
        s.progress == SectionProgress.notStarted
            ? Icons.radio_button_unchecked_rounded
            : Icons.incomplete_circle_rounded,
      ),
      _ when s.toConfirm > 0 => (
        context.tr('{n} to confirm').replaceAll('{n}', '${s.toConfirm}'),
        c.warning,
        Icons.adjust_rounded,
      ),
      _ when s.progress == SectionProgress.notStarted => (
        context.tr('Not started'),
        c.muted,
        Icons.radio_button_unchecked_rounded,
      ),
      _ when s.progress == SectionProgress.partial => (
        count,
        c.muted,
        Icons.incomplete_circle_rounded,
      ),
      _ => (
        s.answered < s.total
            ? '${context.tr('Required answers done')} · $count'
            : context.tr('Complete'),
        c.success,
        Icons.check_circle_rounded,
      ),
    };
    return InkWell(
      onTap: s.visible ? onTap : null,
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: Container(
        decoration: selected
            ? BoxDecoration(
                color: context.nlSelected.fill,
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                border: BorderDirectional(
                  start: BorderSide(color: context.nlSelected.line, width: 4),
                ),
              )
            : null,
        padding: EdgeInsets.symmetric(
          vertical: 10,
          horizontal: selected ? 8 : 0,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NLOwnText(
                    title,
                    style: context.nlType.label.copyWith(color: c.text),
                  ),
                  Text(
                    detail,
                    style: context.nlType.small.copyWith(
                      fontSize: 13,
                      color: s.visible && s.missing == 0 && s.toConfirm == 0
                          ? c.muted
                          : color,
                    ),
                  ),
                  if (unsaved > 0)
                    Text(
                      context.tr('{n} not saved').replaceAll('{n}', '$unsaved'),
                      style: context.nlType.small.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.warning,
                      ),
                    ),
                ],
              ),
            ),
            if (unsaved > 0)
              Container(
                key: const ValueKey('section-unsaved-dot'),
                width: 9,
                height: 9,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: c.warning,
                  shape: BoxShape.circle,
                ),
              ),
            if (s.visible)
              Icon(
                Icons.chevron_right_rounded,
                color: c.muted,
              ),
          ],
        ),
      ),
    );
  }
}

class _InlineRetry extends StatelessWidget {
  const _InlineRetry({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            context.tr("Couldn't load. Try again."),
            style: context.nlType.small.copyWith(color: context.nl.warning),
          ),
        ),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(context.tr('Retry')),
        ),
      ],
    ),
  );
}

class _RowSkeleton extends StatelessWidget {
  const _RowSkeleton();

  @override
  Widget build(BuildContext context) =>
      const NLSkeletonBlocks([36, 36, 36]);
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return const NLSkeletonBlocks([
      52,
      36,
      160,
      200,
    ], key: ValueKey('data-skeleton'));
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLNotice(
        text: context.tr("Couldn't load. Try again."),
        kind: NLNoticeKind.warning,
        icon: Icons.warning_amber_rounded,
      ),
      const SizedBox(height: 12),
      NLSecondaryButton(
        key: const ValueKey('data-retry'),
        icon: Icons.refresh_rounded,
        label: context.tr('Retry'),
        onPressed: onRetry,
      ),
    ],
  );
}

/// The name of the section open beside the list, and which registry it is in.
class _OpenTitle extends StatelessWidget {
  const _OpenTitle({required this.episodeId, required this.sectionId});

  final String episodeId;
  final String sectionId;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final cubit = context.read<DataTabCubit>();
    final section = cubit.sectionOf(episodeId, sectionId);
    if (section == null) return const SizedBox.shrink();
    final registry = section.isPatientLevel
        ? null
        : cubit.episodeOf(episodeId)?.name;
    return Padding(
      key: const ValueKey('data-open-title'),
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: NLOwnText(
              section.nameFor(context.currentLocale?.languageCode ?? 'en'),
              style: context.nlType.heading2.copyWith(color: c.text),
            ),
          ),
          if (registry != null)
            NLOwnText(
              registry,
              style: context.nlType.small.copyWith(color: c.muted),
            ),
        ],
      ),
    );
  }
}
