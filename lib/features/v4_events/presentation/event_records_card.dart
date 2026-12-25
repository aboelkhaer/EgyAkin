import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../app/shared/widgets/desktop/app_overlays.dart';
import '../../../app/shared/widgets/leave_guard.dart';
import '../../../app/shared/widgets/sheet_guard.dart';
import '../../../exports.dart';
import '../../v4_form/domain/answer_mark.dart';
import '../../v4_form/domain/form_models.dart';
import '../../v4_form/domain/form_status.dart';
import '../../v4_form/presentation/widgets/old_answers.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart';
import '../domain/event_record.dart';
import 'event_records_cubit.dart';

/// A repeating section as a card of records (spec 3.2): one row per record
/// (date · type, detail), "Add record", and a sheet to add or edit one. On
/// desktop the sheet opens as a side panel. Needs an [EventRecordsCubit].
class EventRecordsCard extends StatelessWidget {
  const EventRecordsCard({super.key, this.canEdit = true});

  final bool canEdit;

  static const wideWidth = 900.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return BlocConsumer<EventRecordsCubit, EventRecordsState>(
      listenWhen: (a, b) =>
          (a.pendingDelete == null && b.pendingDelete != null) ||
          (a.deleteFailure != b.deleteFailure && b.deleteFailure != null),
      listener: (context, state) {
        final cubit = context.read<EventRecordsCubit>();
        final messenger = ScaffoldMessenger.maybeOf(context);
        final failure = state.deleteFailure;
        if (failure != null) {
          // Waits its turn: the Undo of another record may be on screen.
          messenger?.showSnackBar(
            SnackBar(
              key: const ValueKey('record-delete-failed'),
              content: Text(
                failure.signedOut
                    ? context.tr('Your sign-in has ended. Sign in again.')
                    : context.tr(
                        'Could not delete the record. It is in the list again.',
                      ),
              ),
            ),
          );
          return;
        }
        messenger?.hideCurrentSnackBar();
        messenger?.showSnackBar(
          SnackBar(
            key: const ValueKey('record-deleted'),
            duration: cubit.undoWindow,
            // With an action a bar stays by default, and this Undo does
            // nothing once the window has passed.
            persist: false,
            content: Text(context.tr('Record deleted')),
            action: SnackBarAction(
              label: context.tr('Undo'),
              onPressed: cubit.undoDelete,
            ),
          ),
        );
      },
      builder: (context, state) {
        final cubit = context.read<EventRecordsCubit>();
        final section = cubit.section;
        final label = section.instanceLabel ?? section.name;
        return Column(
          key: ValueKey('records-${section.id}'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            switch (state.load) {
              RecordsLoad.loading => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                ),
              ),
              RecordsLoad.failed => Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('Could not load the records.'),
                      style: type.small.copyWith(color: c.danger),
                    ),
                  ),
                  NLLink(
                    key: ValueKey('records-retry-${section.id}'),
                    icon: Icons.refresh_rounded,
                    label: context.tr('Try again'),
                    onTap: cubit.load,
                  ),
                ],
              ),
              RecordsLoad.ready when state.records.isEmpty => Padding(
                key: ValueKey('records-empty-${section.id}'),
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  context
                      .tr('No {label} recorded')
                      .replaceAll('{label}', label.toLowerCase()),
                  style: type.body.copyWith(color: c.muted),
                ),
              ),
              RecordsLoad.ready => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final r in state.records)
                    _RecordRow(
                      record: r,
                      section: section,
                      onTap: () => _open(context, r),
                    ),
                ],
              ),
            },
            if (canEdit && state.load == RecordsLoad.ready) ...[
              const SizedBox(height: 8),
              NLSecondaryButton(
                key: ValueKey('record-add-${section.id}'),
                label: context.tr('Add record'),
                leading: const Icon(Icons.add_rounded),
                onPressed: () => _open(context, null),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _open(BuildContext context, EventRecord? record) {
    final cubit = context.read<EventRecordsCubit>();
    Widget sheet(BuildContext _) => BlocProvider.value(
      value: cubit,
      child: RecordSheet(record: record, canEdit: canEdit),
    );
    if (MediaQuery.sizeOf(context).width >= wideWidth) {
      return showAppSidePanel<void>(
        context: context,
        width: 440,
        builder: (dialogContext) => SafeArea(child: sheet(dialogContext)),
      );
    }
    return showGuardedBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      backgroundColor: context.nl.surface,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.9,
          child: sheet(sheetContext),
        ),
      ),
    );
  }
}

/// "date · type" and a detail line, read from the record's answers: the
/// first select answer is the type, the next answer the detail.
class _RecordRow extends StatelessWidget {
  const _RecordRow({
    required this.record,
    required this.section,
    required this.onTap,
  });

  final EventRecord record;
  final FormSection section;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final date = record.occurredAt;
    final lang = context.currentLocale?.languageCode ?? 'en';
    String? kind;
    String? detail;
    for (final q in section.allQuestions) {
      final a = record.answers[q.id];
      if (a == null) continue;
      final text = a.isPickedState
          ? context.tr(AnswerState.label(a.state))
          : [
              for (final v in FormValues.texts(a.value))
                q.optionLabel(v, lang) ?? context.tr(v),
            ].join(', ');
      if (text.isEmpty) continue;
      if (kind == null && q.type == FormQuestionType.select) {
        kind = text;
      } else {
        detail ??= text;
      }
    }
    final title = [
      date == null ? context.tr('No date') : context.nlDates().format(date),
      ?kind,
    ].join(' · ');
    return InkWell(
      key: ValueKey('record-${record.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: c.info, width: 2),
              ),
              child: Text(
                date == null ? '?' : '${date.day}',
                style: type.small.copyWith(
                  fontWeight: FontWeight.w700,
                  color: c.info,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: type.label.copyWith(color: c.text)),
                  if (detail != null)
                    NLOwnText(
                      detail,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(color: c.muted),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}

/// Add or edit one record: date, the section's fields, Delete and Save.
class RecordSheet extends StatefulWidget {
  const RecordSheet({super.key, this.record, this.canEdit = true});

  final EventRecord? record;
  final bool canEdit;

  @override
  State<RecordSheet> createState() => _RecordSheetState();
}

class _RecordSheetState extends State<RecordSheet> {
  late DateTime? _date = widget.record?.occurredAt ?? DateTime.now();

  /// The record being edited; a new one once the server has added it.
  late EventRecord? _record = widget.record;
  final Map<String, FormAnswer?> _edits = {};
  int _revision = 0;

  late final DateTime? _openedDate = _date;

  /// Save was pressed with no answer in the record.
  bool _askedForAnswer = false;

  bool get _unsaved =>
      _date != _openedDate ||
      _edits.entries.any((e) => answerMark(e.value) != answerMark(_record?.answers[e.key]));

  bool get _hasAnswer {
    final section = context.read<EventRecordsCubit>().section;
    return section.allQuestions.any((q) {
      final a = _answerOf(q.id);
      return a != null && (a.isPickedState || !_isBlank(a.value));
    });
  }

  static bool _isBlank(Object? value) => switch (value) {
    null => true,
    final String text => text.trim().isEmpty,
    final Iterable<Object?> list => list.isEmpty,
    _ => false,
  };

  FormAnswer? _answerOf(String id) =>
      _edits.containsKey(id) ? _edits[id] : _record?.answers[id];

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showNLDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final cubit = context.read<EventRecordsCubit>();
    if (cubit.state.saving) return;
    if (!_hasAnswer) {
      setState(() => _askedForAnswer = true);
      return;
    }
    final navigator = Navigator.of(context);
    final ok = await cubit.save(
      record: _record,
      occurredAt: _date!,
      answers: Map.of(_edits),
    );
    if (!mounted) return;
    if (ok) return navigator.pop();
    final created = cubit.created;
    if (created != null) setState(() => _record = created);
  }

  Future<void> _delete() async {
    final record = _record;
    if (record == null) return;
    final cubit = context.read<EventRecordsCubit>();
    final section = cubit.section;
    final sure = await askToDelete(
      context,
      title: context
          .tr('Delete this record of {section}?')
          .replaceAll('{section}', section.instanceLabel ?? section.name),
      message: context.tr('Every answer in the record goes with it.'),
    );
    if (!sure || !mounted) return;
    cubit.delete(record);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EventRecordsCubit>();
    final editable = widget.canEdit && !cubit.section.locked;
    return BlocBuilder<EventRecordsCubit, EventRecordsState>(
      builder: (context, state) => LeaveGuard(
        unsaved: editable && !state.saving && _unsaved,
        message: context.tr('This record is not saved yet.'),
        child: _form(context, state, editable: editable),
      ),
    );
  }

  Widget _form(
    BuildContext context,
    EventRecordsState state, {
    required bool editable,
  }) {
    final c = context.nl;
    final type = context.nlType;
    final section = context.read<EventRecordsCubit>().section;
    final isNew = _record == null;
    final label = section.instanceLabel ?? section.name;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isNew
                          ? context
                                .tr('New {label}')
                                .replaceAll('{label}', label)
                          : label,
                      style: type.heading2.copyWith(
                        fontSize: 18,
                        color: c.text,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('record-close'),
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(Icons.close_rounded, color: c.muted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              NLTextField(
                key: ValueKey('record-date-${_date?.toIso8601String() ?? ''}'),
                label: '${context.tr('Date')} *',
                readOnly: true,
                enabled: editable,
                ltr: true,
                initialValue: _date == null
                    ? ''
                    : context.nlDates().format(_date!),
                suffixIcon: const Icon(Icons.calendar_today_rounded),
                onTap: editable ? _pickDate : null,
              ),
              for (final q in section.allQuestions)
                V4QuestionField(
                  key: ValueKey('record-field-${q.id}-$_revision'),
                  question: q,
                  answer: _answerOf(q.id),
                  status: _answerOf(q.id) == null
                      ? QuestionStatus.empty
                      : QuestionStatus.answered,
                  enabled: editable,
                  serverMessage: switch (state.refused[q.id]) {
                    null => null,
                    final text => context.tr(text),
                  },
                  serverRefused: state.refused.containsKey(q.id),
                  onChanged: (a) {
                    final wasState = _answerOf(q.id)?.isPickedState == true;
                    setState(() {
                      _edits[q.id] = a;
                      _askedForAnswer = false;
                      if (wasState || (a?.isPickedState ?? false)) {
                        _revision++;
                      }
                    });
                  },
                ),
              OldAnswers(
                sectionId: section.id,
                questions: section.oldAnswers,
                answerOf: (id) => _record?.answers[id],
              ),
              if (_askedForAnswer) ...[
                const SizedBox(height: 8),
                NLNotice(
                  key: const ValueKey('record-needs-answer'),
                  kind: NLNoticeKind.warning,
                  text: context.tr(
                    'Write at least one answer before you save the record.',
                  ),
                ),
              ],
              if (state.error != null) ...[
                const SizedBox(height: 8),
                NLNotice(
                  key: const ValueKey('record-error'),
                  kind: state.error == 'offline'
                      ? NLNoticeKind.warning
                      : NLNoticeKind.danger,
                  icon: state.error == 'offline'
                      ? Icons.wifi_off_rounded
                      : null,
                  text: switch (state.error) {
                    'offline' => context.tr(
                      'Saving needs internet. Your answers stay here.',
                    ),
                    'signedOut' => context.tr(
                      'Your sign-in has ended. Sign in again.',
                    ),
                    'invalid' => context.tr(
                      'Some answers were not saved. Check the marked fields.',
                    ),
                    _ => context.tr('Could not save. Try again.'),
                  },
                ),
              ],
            ],
          ),
        ),
        if (editable)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: c.hairline)),
            ),
            child: Row(
              children: [
                if (!isNew) ...[
                  Expanded(
                    child: NLSecondaryButton(
                      key: const ValueKey('record-delete'),
                      label: context.tr('Delete'),
                      leading: Icon(
                        Icons.delete_outline_rounded,
                        color: c.danger,
                      ),
                      onPressed: state.saving ? null : _delete,
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 2,
                  child: NLPrimaryButton(
                    key: const ValueKey('record-save'),
                    icon: Icons.check_rounded,
                    label: context.tr('Save record'),
                    arrow: false,
                    loading: state.saving,
                    onPressed: _date == null || state.saving ? null : _save,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
