import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_completeness/presentation/widgets/all_normal_button.dart';
import '../../v4_events/presentation/event_records_card.dart';
import '../../v4_events/presentation/event_records_cubit.dart';
import '../../v4_research/presentation/answer_history_sheet.dart';
import '../data/national_id_repository.dart';
import '../domain/form_models.dart';
import '../domain/national_id.dart';
import '../domain/form_status.dart';
import 'data_tab_cubit.dart';
import 'unsaved_changes_guard.dart';
import 'widgets/auto_filled_pill.dart';
import 'widgets/national_id_field.dart';
import 'widgets/v4_question_field.dart';

/// Marks answers set by "All normal" until the doctor edits them.
const allNormalSource = 'all_normal';

/// One section of the generic v4 form (spec 2.7), driven by `/form`: its
/// visible questions, show-if children indented with "Shown because …",
/// sub-sections, the "All normal / none" button and the state pills.
/// Reads and edits through [DataTabCubit]; saving is P2-F4's.
class SectionFormView extends StatefulWidget {
  const SectionFormView({
    super.key,
    required this.episodeId,
    required this.sectionId,
    this.canEdit = true,
    this.focusQuestionId,
    this.footer,
    this.header,
  });

  final String episodeId;
  final String sectionId;
  final bool canEdit;

  /// Above the questions (insights, 4.11); gets a callback that highlights
  /// and scrolls to a question of this section.
  final Widget Function(ValueChanged<String> focus)? header;

  /// Highlighted and scrolled to (search result, "Go to field").
  final String? focusQuestionId;
  final Widget? footer;

  @override
  State<SectionFormView> createState() => _SectionFormViewState();
}

class _SectionFormViewState extends State<SectionFormView> {
  /// Bumped when answers change from outside a field (All normal, Undo,
  /// state cleared) so fields rebuild with the new values.
  int _revision = 0;
  final _focusKey = GlobalKey();
  late String? _focus = widget.focusQuestionId;

  @override
  void initState() {
    super.initState();
    if (_focus != null) _scrollToFocus();
  }

  void _scrollToFocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _focusKey.currentContext;
      if (ctx != null && ctx.mounted) {
        Scrollable.ensureVisible(ctx, alignment: .2);
      }
    });
  }

  void _focusOn(String questionId) {
    setState(() => _focus = questionId);
    _scrollToFocus();
  }

  static FormSection? _find(List<FormSection> list, String id) {
    for (final s in list) {
      if (s.id == id) return s;
      final hit = _find(s.children, id);
      if (hit != null) return hit;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DataTabCubit, DataTabState>(
      builder: (context, state) {
        final cubit = context.read<DataTabCubit>();
        final reader = cubit.readerFor(widget.episodeId);
        final section = reader == null
            ? null
            : _find(reader.form.sections, widget.sectionId);
        if (reader == null || section == null) {
          return const SizedBox.shrink();
        }
        final editable = widget.canEdit && !section.locked;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?widget.header?.call(_focusOn),
            if (section.locked)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NLNotice(
                  text: context.tr(
                    'Final submit is done. These answers are read-only.',
                  ),
                  kind: NLNoticeKind.info,
                  icon: Icons.lock_outline_rounded,
                ),
              ),
            if (editable && section.allowAllNormal)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: IntrinsicWidth(
                    child: AllNormalButton(
                      sectionId: section.id,
                      questions: [
                        for (final q in section.allQuestions)
                          if (reader.statusOf(q) !=
                              QuestionStatus.notApplicable)
                            q.normalValueQuestion,
                      ],
                      currentAnswers: () => {
                        for (final q in section.allQuestions)
                          q.id: reader.answerOf(q)?.isPickedState == true
                              ? q.id
                              : reader.answerOf(q)?.value,
                      },
                      onFill: (fills) {
                        cubit.setAnswers(widget.episodeId, {
                          for (final e in fills.entries)
                            e.key: FormAnswer(
                              value: e.value,
                              source: allNormalSource,
                            ),
                        });
                        setState(() => _revision++);
                      },
                      onUndo: (ids) {
                        cubit.discard(widget.episodeId, ids);
                        setState(() => _revision++);
                      },
                    ),
                  ),
                ),
              ),
            ..._sectionBody(context, reader, section, editable, true),
            if (editable && cubit.canSave)
              _SaveBar(episodeId: widget.episodeId, section: section),
            if (widget.footer != null) ...[
              const SizedBox(height: 16),
              widget.footer!,
            ],
          ],
        );
      },
    );
  }

  List<Widget> _sectionBody(
    BuildContext context,
    FormReader reader,
    FormSection section,
    bool editable,
    bool parentVisible,
  ) {
    final c = context.nl;
    final cubit = context.read<DataTabCubit>();
    final state = cubit.state;
    final visible = parentVisible && reader.sectionVisible(section);
    if (!visible) return const [];
    final out = <Widget>[];
    final records = cubit.recordsApi;
    if (section.repeating && records != null) {
      out.add(
        BlocProvider(
          key: ValueKey('records-provider-${widget.episodeId}-${section.id}'),
          create: (_) => EventRecordsCubit(
            api: records,
            episodeId: widget.episodeId,
            section: section,
            track: (e, p) => unawaited(AppAnalytics.track(e, p)),
            onChanged: () => unawaited(cubit.refreshForms()),
          )..load(),
          child: EventRecordsCard(canEdit: editable),
        ),
      );
      return out;
    }
    for (final q in section.questions) {
      final status = reader.statusOf(q);
      if (status == QuestionStatus.notApplicable) continue;
      final answer = reader.answerOf(q);
      final because = q.conditions.isEmpty
          ? null
          : _shownBecause(context, reader, q);
      Widget field = V4QuestionField(
        key: ValueKey('field-${q.id}-$_revision'),
        question: q,
        answer: answer,
        status: status,
        enabled: editable && cubit.isEditable(q),
        shownBecause: because,
        highlighted: q.id == _focus,
        serverMessage: switch (state.messages[widget.episodeId]?[q.id]?.text) {
          null => null,
          final text => context.tr(text),
        },
        serverRefused:
            state.messages[widget.episodeId]?[q.id]?.refused ?? false,
        onConfirm: answer == null || !cubit.canSave
            ? null
            : () {
                cubit.confirmOne(widget.episodeId, q.id, answer);
                setState(() => _revision++);
              },
        onGoToField: (m) => _goTo(context, m),
        onChanged: (a) {
          final wasState = answer?.isPickedState == true;
          cubit.setAnswer(widget.episodeId, q.id, a);
          if (wasState || (a?.isPickedState ?? false)) {
            setState(() => _revision++);
          }
        },
      );
      // National ID (question 4): Age, Gender and Governorate fill in as
      // the doctor types, only where empty; the server's save fills them
      // too. Only where the ID itself can be edited.
      if (q.id == NationalIdTargets.idQuestion &&
          editable &&
          cubit.isEditable(q) &&
          sl.isRegistered<NationalIdRepository>()) {
        final episodeId = widget.episodeId;
        field = NationalIdField(
          key: ValueKey('field-${q.id}-$_revision'),
          label: q.question,
          repository: sl<NationalIdRepository>(),
          initialValue: FormValues.texts(answer?.value).firstOrNull,
          currentAnswers: () => {
            for (final x in reader.form.allQuestions)
              x.id: reader.answerOf(x)?.value,
          },
          onChanged: (text) => cubit.setAnswer(
            episodeId,
            q.id,
            text.isEmpty ? null : FormAnswer(value: text),
          ),
          onFill: (fills) {
            cubit.setAnswers(episodeId, {
              for (final e in fills.entries) e.key: FormAnswer(value: e.value),
            });
            setState(() => _revision++);
          },
        );
      }
      if (answer?.source == allNormalSource) {
        field = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            field,
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AutoFilledPill(label: 'Set by All normal', muted: true),
            ),
          ],
        );
      }
      // Answer history (spec 5.3): long-press; desktop shows "History".
      final history = cubit.answerHistory;
      if (history != null && answer != null && answer.hasValue) {
        void open() => showAnswerHistory(
          context,
          question: q.question,
          load: () => history(q.id),
          episodes: {for (final e in cubit.state.episodes) e.id: e.name},
        );
        field = GestureDetector(
          key: ValueKey('answer-history-${q.id}'),
          behavior: HitTestBehavior.translucent,
          onLongPress: open,
          child: context.isDesktopLayout
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    field,
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        key: ValueKey('answer-history-open-${q.id}'),
                        onPressed: open,
                        style: TextButton.styleFrom(
                          foregroundColor: c.muted,
                          visualDensity: VisualDensity.compact,
                        ),
                        icon: const Icon(Icons.history_rounded, size: 16),
                        label: Text(context.tr('History')),
                      ),
                    ),
                  ],
                )
              : field,
        );
      }
      if (q.id == _focus) {
        field = KeyedSubtree(key: _focusKey, child: field);
      }
      out.add(
        q.conditions.isEmpty
            ? field
            : Container(
                margin: const EdgeInsetsDirectional.only(start: 8),
                padding: const EdgeInsetsDirectional.only(start: 12),
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    start: BorderSide(color: c.hairline, width: 2),
                  ),
                ),
                child: field,
              ),
      );
      out.add(Divider(height: 1, color: c.hairline));
    }
    for (final child in section.children) {
      final childBody = _sectionBody(context, reader, child, editable, visible);
      if (childBody.isEmpty) continue;
      out.add(
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(
            child.nameFor(context.currentLocale?.languageCode ?? 'en'),
            style: context.nlType.label.copyWith(
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
        ),
      );
      out.addAll(childBody);
    }
    return out;
  }

  /// "Go to field" from a calculated value that misses an input.
  void _goTo(BuildContext context, MissingInput m) {
    if (!m.canGoTo) return;
    final cubit = context.read<DataTabCubit>();
    final sectionId = m.sectionId ?? widget.sectionId;
    final section = cubit.sectionOf(widget.episodeId, sectionId);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SectionFormPage(
          cubit: cubit,
          episodeId: widget.episodeId,
          sectionId: sectionId,
          title:
              section?.nameFor(context.currentLocale?.languageCode ?? 'en') ??
              '',
          canEdit: widget.canEdit,
          focusQuestionId: m.questionId,
        ),
      ),
    );
  }

  /// "Shown because <question> is <value>" from the first group that holds.
  String? _shownBecause(
    BuildContext context,
    FormReader reader,
    FormQuestion q,
  ) {
    final questions = {for (final x in reader.form.allQuestions) x.id: x};
    for (final cond in q.conditions) {
      if (cond.operator == 'has_classification') {
        return context
            .tr('Shown because the patient has {name}')
            .replaceAll('{name}', FormValues.texts(cond.value).join(', '));
      }
      final dep = questions[cond.dependsOnQuestionId];
      if (dep == null) continue;
      final value = FormValues.texts(reader.answerOf(dep)?.value);
      if (value.isEmpty) continue;
      return context
          .tr('Shown because "{question}" is {value}')
          .replaceAll('{question}', dep.question)
          .replaceAll('{value}', value.map(context.tr).join(', '));
    }
    return null;
  }
}

/// "Confirm all unchanged" and "Save" under a section (spec 2.7). Edits
/// stay in the cubit until saved, also when the doctor leaves the page.
class _SaveBar extends StatelessWidget {
  const _SaveBar({required this.episodeId, required this.section});

  final String episodeId;
  final FormSection section;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DataTabCubit>();
    final state = cubit.state;
    final reader = cubit.readerFor(episodeId);
    final key = DataTabState.sectionKey(episodeId, section.id);
    final saving = state.saving.contains(key);
    final pending = cubit.pendingItems(episodeId, section.id).length;
    final toConfirm = reader == null
        ? 0
        : section.allQuestions
              .where((q) => reader.statusOf(q) == QuestionStatus.toConfirm)
              .where((q) => reader.answerOf(q)?.isCarriedUnconfirmed == true)
              .length;
    final error = state.saveErrors[key];
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            NLNotice(
              key: const ValueKey('section-save-error'),
              kind: error == SectionSaveError.offline
                  ? NLNoticeKind.warning
                  : NLNoticeKind.danger,
              text: switch (error) {
                SectionSaveError.offline => context.tr(
                  'Saving needs internet. Your answers stay here.',
                ),
                SectionSaveError.invalid => context.tr(
                  'Some answers were not saved. Check the marked fields.',
                ),
                SectionSaveError.failed => context.tr(
                  'Could not save. Try again.',
                ),
                SectionSaveError.locked => context.tr(
                  'This section is locked because the case was submitted.',
                ),
              },
            ),
            const SizedBox(height: 12),
          ],
          if (toConfirm > 0) ...[
            NLSecondaryButton(
              key: const ValueKey('confirm-all'),
              label: context
                  .tr('Confirm all unchanged ({n})')
                  .replaceAll('{n}', '$toConfirm'),
              leading: const Icon(Icons.done_all_rounded),
              onPressed: saving
                  ? null
                  : () => cubit.confirmAll(episodeId, section.id),
            ),
            const SizedBox(height: 10),
          ],
          NLPrimaryButton(
            key: const ValueKey('section-save'),
            label: pending == 0
                ? context.tr('Saved')
                : pending == 1
                ? context.tr('Save 1 change')
                : context.tr('Save {n} changes').replaceAll('{n}', '$pending'),
            arrow: false,
            loading: saving,
            loadingLabel: context.tr('Saving'),
            onPressed: pending == 0 || saving
                ? null
                : () async {
                    final messenger = ScaffoldMessenger.maybeOf(context);
                    final savedText = context.tr('Saved');
                    final saved = await cubit.saveSection(
                      episodeId,
                      section.id,
                    );
                    if (saved) {
                      messenger?.showSnackBar(
                        SnackBar(
                          key: const ValueKey('section-saved'),
                          content: Text(savedText),
                        ),
                      );
                    }
                  },
          ),
        ],
      ),
    );
  }
}

/// The section form as its own page (phone), over the Data tab's cubit.
class SectionFormPage extends StatelessWidget {
  const SectionFormPage({
    super.key,
    required this.cubit,
    required this.episodeId,
    required this.sectionId,
    required this.title,
    this.canEdit = true,
    this.focusQuestionId,
    this.header,
  });

  final DataTabCubit cubit;
  final Widget Function(ValueChanged<String> focus)? header;
  final String episodeId;
  final String sectionId;
  final String title;
  final bool canEdit;
  final String? focusQuestionId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: cubit,
      child: UnsavedChangesGuard(
        cubit: cubit.canSave && canEdit ? cubit : null,
        section: (episodeId: episodeId, sectionId: sectionId),
        child: NLPageScaffold(
          title: title,
          maxWidth: 720,
          child: SectionFormView(
            episodeId: episodeId,
            sectionId: sectionId,
            canEdit: canEdit,
            focusQuestionId: focusQuestionId,
            header: header,
          ),
        ),
      ),
    );
  }
}
