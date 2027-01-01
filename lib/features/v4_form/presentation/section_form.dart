import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;

import '../../../exports.dart';
import '../../v4_add_patient/domain/national_id_person.dart';
import '../../v4_add_patient/presentation/age_words.dart';
import '../../v4_add_patient/presentation/add_patient_v4_screen.dart'
    show ExistingFileCard;
import '../../v4_completeness/presentation/widgets/all_normal_button.dart';
import '../../v4_events/presentation/event_records_card.dart';
import '../../v4_events/presentation/event_records_cubit.dart';
import '../../v4_files/presentation/report_files_field.dart';
import '../../v4_labs/domain/lab_table.dart' show LabRow;
import '../../v4_labs/presentation/day_readings_sheet.dart';
import '../../v4_labs/presentation/readings_sheet.dart';
import '../../v4_patient_file/presentation/registry_names.dart'
    show patientLine;
import '../../v4_patient_file/presentation/reopen_request.dart'
    show ReopenRequestLine;
import '../../v4_research/presentation/answer_history_sheet.dart';
import '../data/national_id_repository.dart';
import '../domain/form_models.dart';
import '../domain/national_id.dart';
import '../domain/form_status.dart';
import 'data_tab_cubit.dart';
import 'unsaved_changes_guard.dart';
import 'widgets/auto_filled_pill.dart';
import 'widgets/national_id_field.dart';
import 'widgets/old_answers.dart';
import 'widgets/changed_answer.dart';
import 'widgets/section_form_look.dart';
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
    this.pinSaveStatus = false,
    this.saveWhenChanged = false,
  });

  /// In a list of several sections: Save shows under a section only once it
  /// has something to save or to say.
  final bool saveWhenChanged;

  /// Keeps "Saved / Saving" at the top of the view while the section
  /// scrolls inside a longer page. [SectionFormPage] has it under its title.
  final bool pinSaveStatus;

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
  /// By question, bumped when its answer changes from outside its field (All
  /// normal, Undo, state cleared) so the field starts again with the new
  /// value. The other fields stay: the doctor may be typing in one.
  final Map<String, int> _revisions = {};

  /// One place per question, so a field keeps its cursor when another
  /// question shows or hides beside it.
  final Map<String, GlobalKey> _places = {};
  final _focusKey = GlobalKey();
  late String? _focus = widget.focusQuestionId;

  late final DataTabCubit _cubit;

  @override
  void initState() {
    super.initState();
    if (_focus != null) _scrollToFocus();
    _cubit = context.read<DataTabCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cubit.sectionShown(_key, shown: true);
    });
  }

  @override
  void dispose() {
    final cubit = _cubit, key = _key;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => cubit.sectionShown(key, shown: false),
    );
    super.dispose();
  }

  void _renew(Iterable<String> questionIds) => setState(() {
    for (final id in questionIds) {
      _revisions[id] = (_revisions[id] ?? 0) + 1;
    }
  });

  static const _birthDateCode = 'shared_date_of_birth';

  static int? _ageOn(String? birthDate) {
    final born = DateTime.tryParse(birthDate ?? '');
    return born == null
        ? null
        : NationalIdPerson.fullYears(born, DateTime.now());
  }

  /// A new date of birth writes the age beside it again, so that the two
  /// never say different things. The questions it changed.
  List<String> _ageFromBirthDate(
    FormReader reader,
    FormQuestion q,
    FormAnswer? answer,
  ) {
    if (q.code != _birthDateCode) return const [];
    final age = _ageOn(FormValues.texts(answer?.value).firstOrNull);
    final ageQuestion = reader.form.allQuestions
        .where((x) => x.role == QuestionRole.age)
        .firstOrNull;
    // An age in another section is left to the save of the date, where the
    // server writes it: a draft there could be saved without the date, and so
    // without the question about a date that is far from the saved age.
    final cubit = context.read<DataTabCubit>();
    String? sectionOf(String id) =>
        cubit.sectionWithQuestion(widget.episodeId, id)?.id;
    if (ageQuestion == null || sectionOf(ageQuestion.id) != sectionOf(q.id)) {
      return const [];
    }
    if (answer == null) {
      // The date is taken off: the age it wrote goes too, or a wrong date
      // would leave its age behind. An age typed by hand stays.
      final wrote = _ageOn(
        FormValues.texts(reader.answerOf(q)?.value).firstOrNull,
      );
      final shown = FormValues.texts(reader.answerOf(ageQuestion)?.value);
      if (wrote == null || shown.firstOrNull != '$wrote') return const [];
      cubit.useStored(widget.episodeId, ageQuestion.id);
      return [ageQuestion.id];
    }
    if (age == null || age < 0) return const [];
    final ageId = ageQuestion.id;
    final now = FormValues.texts(reader.answerOf(ageQuestion)?.value);
    if (now.firstOrNull == '$age') return const [];
    cubit.setAnswer(
      widget.episodeId,
      ageId,
      FormAnswer(value: '$age'),
    );
    return [ageId];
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

  String get _key =>
      DataTabState.sectionKey(widget.episodeId, widget.sectionId);

  /// The first field the server refused comes into view.
  void _showRefused(DataTabState state) {
    final section = context.read<DataTabCubit>().sectionOf(
      widget.episodeId,
      widget.sectionId,
    );
    final messages = state.messages[widget.episodeId] ?? const {};
    final first = section?.allQuestions
        .where((q) => messages[q.id]?.refused ?? false)
        .firstOrNull;
    if (first != null) _focusOn(first.id);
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
    return BlocConsumer<DataTabCubit, DataTabState>(
      listenWhen: (before, now) =>
          before.saveErrors[_key] != now.saveErrors[_key] &&
          now.saveErrors[_key] == SectionSaveError.invalid,
      listener: (context, state) => _showRefused(state),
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
        final savable = editable && cubit.canSave;
        final form = Column(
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
            if (section.locked)
              if (cubit.episodeOf(widget.episodeId) case final e?)
                ReopenRequestLine(
                  episodeId: e.id,
                  canRequest: e.canRequestReopen,
                  requestedAt: e.reopenRequestedAt,
                  onAsk: cubit.askReopen == null
                      ? null
                      : () => cubit.askReopen!(context, e.id),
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
                          if (!q.locked &&
                              reader.statusOf(q) !=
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
                        _renew(fills.keys);
                      },
                      onUndo: (ids) {
                        cubit.discard(widget.episodeId, ids);
                        _renew(ids);
                      },
                    ),
                  ),
                ),
              ),
            LayoutBuilder(
              builder: (context, box) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _sectionBody(
                  context,
                  reader,
                  section,
                  editable,
                  true,
                  twoColumns:
                      context.isDesktopLayout &&
                      box.maxWidth >= _twoColumnsWidth,
                ),
              ),
            ),
            if (savable && (!widget.saveWhenChanged || _hasSaving(cubit, section)))
              _SaveBar(episodeId: widget.episodeId, section: section),
            if (widget.footer != null) ...[
              const SizedBox(height: 16),
              widget.footer!,
            ],
          ],
        );
        return savable && widget.pinSaveStatus
            ? _PinnedTop(
                height: _SaveStatus.height,
                top: _SaveStatus(episodeId: widget.episodeId, section: section),
                child: form,
              )
            : form;
      },
    );
  }

  bool _hasSaving(DataTabCubit cubit, FormSection section) {
    final key = DataTabState.sectionKey(widget.episodeId, section.id);
    final reader = cubit.readerFor(widget.episodeId);
    return cubit.state.saving.contains(key) ||
        cubit.state.saveErrors.containsKey(key) ||
        cubit.pendingItems(widget.episodeId, section.id).isNotEmpty ||
        (reader != null && reader.summaryOf(section).toConfirm > 0);
  }

  /// Two fields side by side need this much room.
  static const _twoColumnsWidth = 620.0;

  /// Fields that keep the whole row: chips, options and lists that wrap.
  static bool _isWide(FormQuestion q) =>
      !q.isKnownType && !q.isComputed ||
      q.isMultipleLookup ||
      q.type == FormQuestionType.multiple ||
      q.type == FormQuestionType.files;

  List<Widget> _sectionBody(
    BuildContext context,
    FormReader reader,
    FormSection section,
    bool editable,
    bool parentVisible, {
    bool twoColumns = false,
  }) {
    final c = context.nl;
    final cards = SectionFormLook.of(context);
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
    final dayReadings = _dayReadings(reader, section, editable);
    if (dayReadings.length >= 3) {
      final session = section.key == _dialysisSessionKey;
      final title = context.tr(session ? 'Add session' : "Add a day's readings");
      out.add(
        cards
            ? Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionActionTile(
                  key: ValueKey('add-day-${section.id}'),
                  icon: Icons.playlist_add_rounded,
                  label: title,
                  onPressed: () => _addDay(context, title, dayReadings),
                ),
              )
            :
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 8),
                child: IntrinsicWidth(
                  child: NLSecondaryButton(
                    key: ValueKey('add-day-${section.id}'),
                    icon: Icons.playlist_add_rounded,
                    label: title,
                    height: 40,
                    fontSize: 14,
                    onPressed: () => _addDay(context, title, dayReadings),
                  ),
                ),
              ),
            ),
      );
    }
    // The questions of one row, in two columns: up to two narrow fields.
    final row = <Widget>[];
    void endRow() {
      if (row.isEmpty) return;
      out.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: row.first),
            SizedBox(width: cards ? 12 : 24),
            Expanded(child: row.length > 1 ? row[1] : const SizedBox.shrink()),
          ],
        ),
      );
      if (!cards) out.add(Divider(height: 1, color: c.hairline));
      row.clear();
    }

    final desktop = context.isDesktopLayout;
    for (final q in section.questions) {
      final status = reader.statusOf(q);
      if (status == QuestionStatus.notApplicable) continue;
      final answer = reader.answerOf(q);
      final because = q.conditions.isEmpty
          ? null
          : _shownBecause(context, reader, q);
      // Answer history (spec 5.3): long-press; desktop shows an icon.
      final loadHistory = cubit.answerHistory;
      final openHistory =
          loadHistory == null || answer == null || !answer.hasValue
          ? null
          : () => showAnswerHistory(
              context,
              question: q.question,
              load: () => loadHistory(q.id),
              episodes: {for (final e in cubit.state.episodes) e.id: e.name},
              optionLabels: q.optionLabels,
            );
      final parentId = q.dependsOnQuestionId;
      final parent = parentId == null ? null : _question(reader, parentId);
      final fieldKey = ValueKey('field-${q.id}-${_revisions[q.id] ?? 0}');
      Widget field = V4QuestionField(
        key: fieldKey,
        question: q,
        answer: answer,
        status: status,
        enabled: editable && cubit.isEditable(q),
        shownBecause: because,
        highlighted: q.id == _focus,
        questionOf: (id) => _question(reader, id),
        parentAnswer: parent == null
            ? null
            : FormValues.texts(reader.answerOf(parent)?.value).firstOrNull,
        // A study visit's readings are saved with the visit.
        onAddReading:
            cubit.saveReading == null || q.scope == QuestionScope.studyVisit
            ? null
            : ({required value, required at, unit}) => cubit.addReading(
                widget.episodeId,
                q.id,
                value: value,
                at: at,
                unit: unit,
              ),
        onManageReadings:
            cubit.readingsApi == null || q.scope == QuestionScope.studyVisit
            ? null
            : () => _manageReadings(context, q),
        // A study visit's files wait for the visit itself.
        filesField:
            cubit.reportFiles == null ||
                q.type != FormQuestionType.files ||
                q.scope == QuestionScope.studyVisit
            ? null
            : ReportFilesField(
                controller: cubit.reportFiles!,
                questionId: q.id,
                episodeId: widget.episodeId,
                references: FormValues.texts(answer?.value),
                canEdit: editable && cubit.isEditable(q),
              ),
        compactOther: true,
        actions: [
          if (desktop && openHistory != null)
            QuestionIconButton(
              key: ValueKey('answer-history-open-${q.id}'),
              icon: Icons.history_rounded,
              tooltip: context.tr('History'),
              onTap: openHistory,
            ),
        ],
        serverMessage: switch (state.messages[widget.episodeId]?[q.id]) {
          null => null,
          FieldMessage(:final text, :final saveFirst) =>
            context
                .tr(text)
                .replaceAll(
                  '{section}',
                  saveFirst?.nameFor(
                        context.currentLocale?.languageCode ?? 'en',
                      ) ??
                      '',
                ),
        },
        serverRefused:
            state.messages[widget.episodeId]?[q.id]?.refused ?? false,
        onConfirm: answer == null || !cubit.canSave
            ? null
            : () {
                cubit.confirmOne(widget.episodeId, q.id, answer);
                _renew([q.id]);
              },
        onGoToField: (m) => _goTo(context, m),
        onChanged: (a) {
          final wasState = answer?.isPickedState == true;
          final renewed = [
            if (wasState || (a?.isPickedState ?? false)) q.id,
            if ('${answer?.value}' != '${a?.value}')
              for (final x in reader.form.allQuestions)
                if (x.dependsOnQuestionId == q.id) x.id,
          ];
          cubit.setAnswer(widget.episodeId, q.id, a);
          renewed.addAll(_ageFromBirthDate(reader, q, a));
          if (renewed.isNotEmpty) _renew(renewed);
        },
      );
      // National ID: Age, Gender and Governorate fill in as
      // the doctor types, only where empty; the server's save fills them
      // too. Only where the ID itself can be edited.
      if (q.role == QuestionRole.nationalId &&
          editable &&
          cubit.isEditable(q) &&
          sl.isRegistered<NationalIdRepository>()) {
        final episodeId = widget.episodeId;
        field = NationalIdField(
          key: fieldKey,
          label: q.question,
          repository: sl<NationalIdRepository>(),
          initialValue: FormValues.texts(answer?.value).firstOrNull,
          targets: NationalIdTargets.of(reader.form.allQuestions),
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
            _renew(fills.keys);
          },
        );
      }
      // The same widgets around the field with and without an answer: a new
      // one is built from nothing, and the field loses its cursor after the
      // first character. So what comes and goes is a parameter or a sibling.
      final born = q.code == _birthDateCode
          ? DateTime.tryParse(
              FormValues.texts(answer?.value).firstOrNull ?? '',
            )
          : null;
      // One place for a screen reader too, answered or not: a new one would
      // take the cursor away in the browser.
      field = Semantics(
        key: _places[q.id] ??= GlobalKey(debugLabel: 'answer-${q.id}'),
        container: true,
        explicitChildNodes: true,
        onLongPress: openHistory,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onLongPress: openHistory,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              field,
              if (state.messages[widget.episodeId]?[q.id]?.changed ?? false)
                ChangedAnswer(
                  question: q,
                  mine: answer,
                  onKeepMine: state.saving.contains(_key)
                      ? null
                      : () => unawaited(cubit.keepMine(widget.episodeId, q.id)),
                  onUseTheirs: state.saving.contains(_key)
                      ? null
                      : () {
                          cubit.useStored(widget.episodeId, q.id);
                          _renew([q.id]);
                        },
                ),
              if (born != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    context
                        .tr('Age is worked out from this date: {age}.')
                        .replaceAll('{age}', ageFromBirthDate(context, born)),
                    key: const ValueKey('age-from-birth-date'),
                    style: context.nlType.small.copyWith(color: c.muted),
                  ),
                ),
              if (answer?.source == allNormalSource)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AutoFilledPill(
                    label: q.normalValue?.trim().toLowerCase() == 'no'
                        ? 'Set by All No'
                        : 'Set by All normal',
                    muted: true,
                  ),
                ),
              // The National ID field has no icon row of its own.
              if (desktop && openHistory != null && field is NationalIdField)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: QuestionIconButton(
                    key: ValueKey('answer-history-open-${q.id}'),
                    icon: Icons.history_rounded,
                    tooltip: context.tr('History'),
                    onTap: openHistory,
                  ),
                ),
            ],
          ),
        ),
      );
      if (q.id == _focus) {
        field = KeyedSubtree(key: _focusKey, child: field);
      }
      final cell = cards
          ? SectionQuestionCard(
              highlighted: q.id == _focus,
              nested: q.conditions.isNotEmpty,
              child: field,
            )
          : q.conditions.isEmpty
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
            );
      if (twoColumns && !_isWide(q)) {
        row.add(cell);
        if (row.length == 2) endRow();
        continue;
      }
      endRow();
      out.add(cell);
      if (!cards) out.add(Divider(height: 1, color: c.hairline));
    }
    endRow();
    if (section.oldAnswers.isNotEmpty) {
      out.add(
        OldAnswers(sectionId: section.id, questions: section.oldAnswers),
      );
    }
    for (final child in section.children) {
      final childBody = _sectionBody(
        context,
        reader,
        child,
        editable,
        visible,
        twoColumns: twoColumns,
      );
      if (childBody.isEmpty) continue;
      out.add(
        cards
            ? SectionPartTitle(
                child.nameFor(context.currentLocale?.languageCode ?? 'en'),
              )
            :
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
    final messenger = ScaffoldMessenger.maybeOf(context);
    final place = cubit.fieldFor(widget.episodeId, m.questionId!);
    if (place == null) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(context.tr('This question is not in this form.')),
        ),
      );
      return;
    }
    if (place.answerFirst case final first?) {
      messenger?.showSnackBar(answerFirstMessage(context, first));
    }
    final lang = context.currentLocale?.languageCode ?? 'en';
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SectionFormPage(
          cubit: cubit,
          episodeId: place.episodeId,
          sectionId: place.section.id,
          title: place.section.nameFor(lang),
          canEdit: widget.canEdit,
          focusQuestionId: place.questionId,
        ),
      ),
    );
  }

  static const _dialysisSessionKey = 'hd_session';

  /// The dated numbers of this section, which one page can take together.
  List<LabRow> _dayReadings(
    FormReader reader,
    FormSection section,
    bool editable,
  ) {
    final cubit = context.read<DataTabCubit>();
    if (!editable || cubit.saveDay == null) return const [];
    return [
      for (final q in section.questions)
        if (q.type == FormQuestionType.repeatable &&
            q.scope != QuestionScope.studyVisit &&
            reader.statusOf(q) != QuestionStatus.notApplicable &&
            cubit.isEditable(q))
          if (LabRow.of(q) case final row when row.isNumber) row,
    ];
  }

  /// A long list opens on its usual labs, with the rest one press away.
  Future<void> _addDay(
    BuildContext context,
    String title,
    List<LabRow> rows,
  ) async {
    const boxes = 12;
    final cubit = context.read<DataTabCubit>();
    final usual = [
      for (final r in rows)
        if (rows.length <= boxes || r.labRank != null) r,
    ];
    final first = usual.isEmpty ? rows.take(boxes).toList() : usual;
    await showDayReadingsSheet(
      context,
      title: title,
      patientName: cubit.patient?.name,
      labs: first,
      more: [
        for (final r in rows)
          if (!first.contains(r)) r,
      ],
      save: (body) => cubit.addDay(widget.episodeId, body),
    );
  }

  /// The saved readings of [q], to correct or delete one.
  Future<void> _manageReadings(BuildContext context, FormQuestion q) async {
    final cubit = context.read<DataTabCubit>();
    // The edit holds the whole list: saving it later would bring back a
    // reading deleted now.
    if (cubit.state.drafts[widget.episodeId]?.containsKey(q.id) ?? false) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(context.tr('Save this section first.'))),
      );
      return;
    }
    await showReadingsSheet(
      context,
      api: cubit.readingsApi!,
      lab: LabRow.of(q),
      onChanged: () => unawaited(cubit.readingsChanged()),
    );
  }

  static FormQuestion? _question(FormReader reader, String id) =>
      reader.form.allQuestions.where((q) => q.id == id).firstOrNull;

  /// "Shown because <question> is <value>" from the first group that holds.
  String? _shownBecause(
    BuildContext context,
    FormReader reader,
    FormQuestion q,
  ) {
    final lang = context.currentLocale?.languageCode ?? 'en';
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
          .replaceAll('{value}', [
              for (final v in value) dep.optionLabel(v, lang) ?? context.tr(v),
            ].join(', '));
    }
    return null;
  }
}

/// "Go to field" landed on [question], which decides whether the field shows.
SnackBar answerFirstMessage(BuildContext context, FormQuestion question) =>
    SnackBar(
      content: Text(
        context
            .tr('Answer "{question}" first. The field opens after it.')
            .replaceAll('{question}', question.question),
      ),
    );

Future<void> _saveSection(
  BuildContext context,
  String episodeId,
  String sectionId,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final savedText = context.tr('Saved');
  final saved = await context.read<DataTabCubit>().saveSection(
    episodeId,
    sectionId,
  );
  if (!saved) return;
  messenger?.showSnackBar(
    SnackBar(key: const ValueKey('section-saved'), content: Text(savedText)),
  );
}

/// Why the last save of the section [key] did not work; null after one that
/// did. The same words stand beside each Save.
String? _saveProblem(BuildContext context, DataTabState state, String key) =>
    switch (state.saveErrors[key]) {
      null => null,
      SectionSaveError.offline => context.tr(
        'No internet. Your answers stay here and are saved when it is back.',
      ),
      SectionSaveError.signedOut => context.tr(signInEndedOnSaveMessage),
      SectionSaveError.invalid => context.tr(
        'Some answers were not saved. Check the marked fields.',
      ),
      SectionSaveError.failed => context.tr('Could not save. Try again.'),
      SectionSaveError.locked => context.tr(
        'This section is locked because the case was submitted.',
      ),
      SectionSaveError.refused =>
        state.refusals[key] ??
            context.tr('You no longer have access to this case.'),
      SectionSaveError.duplicate =>
        state.refusals[key] ?? context.tr('This patient already has a file'),
      SectionSaveError.throttled => context.tr(
        'Too many tries. Wait a minute, then try again.',
      ),
      SectionSaveError.gone => context.tr(
        "This file was deleted or doesn't exist.",
      ),
    };

/// Whether the section's answers are saved, always in view at the top of
/// the section, with a Save beside it.
class _SaveStatus extends StatelessWidget {
  const _SaveStatus({
    required this.episodeId,
    required this.section,
    this.onPanel = false,
  });

  /// Inside the wine head of the page.
  final bool onPanel;

  static const height = 40.0;

  final String episodeId;
  final FormSection section;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final cubit = context.read<DataTabCubit>();
    final key = DataTabState.sectionKey(episodeId, section.id);
    final saving = cubit.state.saving.contains(key);
    final problem = _saveProblem(context, cubit.state, key);
    final pending = cubit.pendingItems(episodeId, section.id).length;
    final (String text, Color color, IconData? icon) = switch (true) {
      _ when saving => (context.tr('Saving'), c.muted, null),
      _ when pending > 0 && problem != null => (
        problem,
        c.danger,
        Icons.error_outline_rounded,
      ),
      _ when pending > 0 => (
        context.tr('Unsaved changes: {n}').replaceAll('{n}', '$pending'),
        c.warning,
        Icons.edit_outlined,
      ),
      _ => (context.tr('Saved'), c.muted, Icons.check_circle_outline_rounded),
    };
    final reader = onPanel ? cubit.readerFor(episodeId) : null;
    final summary = reader?.summaryOf(section);
    final ink = !onPanel
        ? color
        : saving
        ? c.panelMuted
        : pending > 0 && problem != null
        ? NewLookColors.dark.danger
        : pending > 0
        ? NewLookColors.dark.warning
        : NewLookColors.dark.success;
    return Container(
      height: onPanel ? 42 : height,
      margin: onPanel ? const EdgeInsets.only(top: 12) : null,
      decoration: onPanel
          ? BoxDecoration(
              color: Colors.white.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: Colors.white.withValues(alpha: .12)),
            )
          : BoxDecoration(
              color: c.surface,
              border: Border(bottom: BorderSide(color: c.hairline)),
            ),
      padding: onPanel
          ? const EdgeInsetsDirectional.only(start: 12, end: 5)
          : const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          if (icon == null)
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: ink),
            )
          else
            Icon(icon, size: 16, color: ink),
          const SizedBox(width: 6),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                text,
                key: const ValueKey('section-save-status'),
                // A reason is a sentence.
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.nlType.small.copyWith(
                  height: 1.2,
                  fontSize: pending > 0 && problem != null
                      ? 13
                      : onPanel
                      ? 13
                      : null,
                  fontWeight: FontWeight.w600,
                  color: onPanel ? c.panelText : color,
                ),
              ),
            ),
          ),
          if (summary != null && summary.total > 0 && pending == 0 && !saving)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: 14,
                      child: CircularProgressIndicator(
                        value: (summary.answered / summary.total)
                            .clamp(0, 1)
                            .toDouble(),
                        strokeWidth: 2.5,
                        strokeCap: StrokeCap.round,
                        color: c.panelAccent,
                        backgroundColor: Colors.white.withValues(alpha: .18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    context
                        .tr('{n} of {total}')
                        .replaceAll('{n}', '${summary.answered}')
                        .replaceAll('{total}', '${summary.total}'),
                    style: context.nlType.small.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: c.panelMuted,
                    ),
                  ),
                ],
              ),
            ),
          if (pending > 0 && !saving)
            FilledButton.icon(
              key: const ValueKey('section-save-top'),
              onPressed: () => _saveSection(context, episodeId, section.id),
              style: onPanel
                  ? FilledButton.styleFrom(
                      backgroundColor: c.paper,
                      foregroundColor: NewLookColors.light.primary,
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    )
                  : FilledButton.styleFrom(
                      backgroundColor: c.primary,
                      foregroundColor: c.onPrimary,
                      visualDensity: VisualDensity.compact,
                    ),
              icon: const Icon(Icons.check_rounded, size: 18),
              label: Text(context.tr('Save')),
            ),
        ],
      ),
    );
  }
}

/// Keeps [top] in view at the top of the page's scroll while [child] is.
class _PinnedTop extends StatefulWidget {
  const _PinnedTop({
    required this.top,
    required this.height,
    required this.child,
  });

  final Widget top;
  final double height;
  final Widget child;

  @override
  State<_PinnedTop> createState() => _PinnedTopState();
}

class _PinnedTopState extends State<_PinnedTop> {
  /// How far the section has scrolled past the top of the view.
  double _shift(ScrollPosition position) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !position.hasPixels) return 0;
    final start = RenderAbstractViewport.maybeOf(
      box,
    )?.getOffsetToReveal(box, 0).offset;
    if (start == null) return 0;
    final max = box.size.height - widget.height;
    return max <= 0 ? 0 : (position.pixels - start).clamp(0, max).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(top: widget.height + 12),
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: position == null
              ? widget.top
              : ListenableBuilder(
                  listenable: position,
                  builder: (_, child) => Transform.translate(
                    offset: Offset(0, _shift(position)),
                    child: child,
                  ),
                  child: widget.top,
                ),
        ),
      ],
    );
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
              .where((q) => !q.locked)
              .where((q) => reader.statusOf(q) == QuestionStatus.toConfirm)
              .where((q) => reader.answerOf(q)?.isCarriedUnconfirmed == true)
              .length;
    final error = state.saveErrors[key];
    final otherFile = error == SectionSaveError.duplicate
        ? state.otherFiles[key]
        : null;
    final openFile = cubit.openFile;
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
              icon: error == SectionSaveError.offline
                  ? Icons.wifi_off_rounded
                  : null,
              text: _saveProblem(context, state, key)!,
            ),
            if (error == SectionSaveError.signedOut) ...[
              const SizedBox(height: 10),
              NLSecondaryButton(
                key: const ValueKey('section-sign-in-again'),
                icon: Icons.login_rounded,
                label: context.tr('Sign in again'),
                onPressed: () =>
                    sl<HomeCubit>().signOutForUnUnauthenticated(),
              ),
            ],
            if (otherFile != null) ...[
              const SizedBox(height: 10),
              ExistingFileCard(
                card: otherFile,
                onOpen: openFile == null
                    ? null
                    : () => openFile(otherFile.patientId),
              ),
            ],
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
            icon: Icons.check_rounded,
            label: pending == 0
                ? context.tr('Save')
                : pending == 1
                ? context.tr('Save 1 change')
                : context.trCount('Save {n} changes', pending),
            arrow: false,
            loading: saving,
            loadingLabel: context.tr('Saving'),
            onPressed: pending == 0 || saving
                ? null
                : () => _saveSection(context, episodeId, section.id),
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

  /// The patient and, for a section of one registry, which registry.
  String? _patientLine(BuildContext context) {
    final patient = cubit.patient;
    if (patient == null) return null;
    final shared =
        cubit.sectionOf(episodeId, sectionId)?.isPatientLevel ?? false;
    return patientLine(
      context,
      name: patient.name,
      age: patient.age,
      registry: shared ? null : cubit.episodeOf(episodeId)?.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final showsStatus = canEdit && cubit.canSave;
    final line = _patientLine(context);
    Widget? status({bool onPanel = false}) => !showsStatus
        ? null
        : BlocBuilder<DataTabCubit, DataTabState>(
            builder: (_, __) => switch (cubit.sectionOf(
              episodeId,
              sectionId,
            )) {
              final section? when !section.locked => _SaveStatus(
                episodeId: episodeId,
                section: section,
                onPanel: onPanel,
              ),
              _ => const SizedBox.shrink(),
            },
          );
    return BlocProvider.value(
      value: cubit,
      child: UnsavedChangesGuard(
        cubit: cubit.canSave && canEdit ? cubit : null,
        section: (episodeId: episodeId, sectionId: sectionId),
        child: NLPageScaffold(
          title: title,
          subtitle: line,
          subtitleOnPhone: true,
          pinned: status(),
          phoneHeader: SectionFormHeader(
            title: title,
            subtitle: line,
            status: status(onPanel: true),
          ),
          maxWidth: 720,
          desktopMaxWidth: ContentWidth.wide,
          child: SectionFormLook(
            child: NLSoftFields(
              child: SectionFormView(
                episodeId: episodeId,
                sectionId: sectionId,
                canEdit: canEdit,
                focusQuestionId: focusQuestionId,
                header: header,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
