import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/domain/form_models.dart';
import '../../v4_form/domain/form_status.dart';
import '../../v4_form/domain/reading_moment.dart';
import '../../v4_form/presentation/widgets/smart_number_field.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/my_research_api.dart';

/// "Fix" on a data query: the question's own field with the value stored
/// now. A lab list is never replaced: the fix corrects one reading or adds
/// one, and the others go back as they are. What this sheet cannot fix
/// safely is fixed from the case.
class QueryFixSheet extends StatefulWidget {
  const QueryFixSheet({
    super.key,
    required this.query,
    required this.api,
    required this.onOpenCase,
  });

  final DataQuery query;
  final MyResearchApi api;
  final VoidCallback onOpenCase;

  @override
  State<QueryFixSheet> createState() => _QueryFixSheetState();
}

class _QueryFixSheetState extends State<QueryFixSheet> {
  static const _newReading = -1;

  bool _loading = true;
  bool _failed = false;

  /// Null once loaded: this answer cannot be fixed from here.
  FormQuestion? _question;
  FormAnswer? _answer;

  /// The stored readings, exactly as the server sent them.
  List<Map<dynamic, dynamic>> _readings = const [];
  int? _picked;
  String _reading = '';
  // The day alone: a stored time with seconds counts as nobody's choice.
  DateTime _date = DateUtils.dateOnly(DateTime.now());

  /// Something was changed or typed that is not sent yet.
  bool _touched = false;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final place = widget.query.place;
      final form = await widget.api.form(place.patientId, place.episodeId);
      if (!mounted) return;
      final question = _fixable(form);
      // A pre-fill from another episode is not this episode's answer.
      final stored = question?.answer?.isCarriedUnconfirmed == true
          ? null
          : question?.answer;
      setState(() {
        _loading = false;
        _question = question?.withAnswer(stored);
        _answer = stored == null ? null : FormAnswer(value: stored.value);
        if (question?.type == FormQuestionType.repeatable) {
          final value = stored?.value;
          _readings = [
            if (value is List) ...value.whereType<Map>(),
            // Saved before reading lists: one reading without a date.
            if (value is! List && !FormValues.isEmpty(value))
              {'value': '$value'},
          ];
          if (_readings.isEmpty) _picked = _newReading;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  FormQuestion? _fixable(PatientForm form) {
    for (final section in form.sections) {
      final q = section.allQuestions
          .where((q) => q.id == widget.query.place.questionId)
          .firstOrNull;
      if (q == null) continue;
      final canFix =
          !section.locked &&
          // A record's answer is not in the form.
          !section.repeating &&
          widget.query.instanceId == null &&
          q.isKnownType &&
          !q.isComputed &&
          q.type != FormQuestionType.files &&
          // A fix sends the value only, so an "Other" text would stay behind.
          q.answer?.other == null &&
          _inMainUnit(q);
      return canFix ? q : null;
    }
    return null;
  }

  /// The fix has no unit: the server takes its number as the main one. A
  /// number in another unit, or in none, is fixed from the case.
  static bool _inMainUnit(FormQuestion q) {
    final a = q.answer;
    if (a == null) return true;
    if (q.type != FormQuestionType.repeatable) {
      return !a.isUnitUnknown && (a.unit == null || a.unit == q.unit);
    }
    return (a.readingUnits ?? const <ReadingUnit>[]).every(
      (u) => !u.isUnknown && (u.unit == null || u.unit == q.unit),
    );
  }

  bool get _isReadings => _question?.type == FormQuestionType.repeatable;

  bool get _needsOtherText =>
      !_isReadings &&
      (_question?.type == FormQuestionType.select ||
          _question?.type == FormQuestionType.multiple) &&
      FormValues.texts(_answer?.value).any(V4QuestionField.isOther);

  /// What the fix sends; null while there is nothing to send.
  Object? get _value {
    if (!_isReadings) {
      final v = _answer?.value;
      return FormValues.isEmpty(v) || _needsOtherText ? null : v;
    }
    final picked = _picked;
    final text = _reading.trim();
    if (picked == null || text.isEmpty) return null;
    return [
      for (final (i, r) in _readings.indexed)
        if (i == picked) {...r, 'value': text} else r,
      if (picked == _newReading)
        {
          // To the millisecond, as the readings are stored.
          'timestamp': _date.toIso8601String().substring(0, 23),
          'value': text,
        },
    ];
  }

  Future<void> _send() async {
    final value = _value;
    if (_sending || value == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.fixQuery(widget.query.id, value);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        // 422: why the value was refused.
        _error = e is PatientApiException
            ? e.errors['value']?.firstOrNull ?? e.message ?? failed
            : failed;
      });
    }
  }

  void _typed(String text) => setState(() {
    _reading = text;
    _touched = text.trim().isNotEmpty;
  });

  void _openCase() {
    Navigator.of(context).pop();
    widget.onOpenCase();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showNLDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (d != null && mounted) setState(() => _date = d);
  }

  List<Widget> _readingFields(BuildContext context, FormQuestion q) {
    final c = context.nl;
    final type = context.nlType;
    final units = q.answer?.readingUnits;
    String day(int i, Object? timestamp) {
      final undated =
          units != null && i < units.length && units[i].undated;
      final d = !undated && ReadingMoment.isChosen(timestamp)
          ? DateTime.tryParse('$timestamp')
          : null;
      return d == null ? context.tr('Date unknown') : context.nlDates().format(d);
    }

    void pick(int i) => setState(() {
      _picked = i;
      _reading = '';
      _touched = false;
    });
    return [
      NLFieldLabel(
        context.tr('Which reading do you want to fix?'),
        required: true,
        style: type.small.copyWith(color: c.muted),
      ),
      for (final (i, r) in _readings.indexed)
        ChoiceRow(
          key: ValueKey('fix-reading-$i'),
          title: readingText(context, q, '${r['value'] ?? ''}', null),
          detail: day(i, r['timestamp']),
          selected: _picked == i,
          onTap: () => pick(i),
        ),
      ChoiceRow(
        key: const ValueKey('fix-reading-new'),
        title: context.tr('Add reading'),
        selected: _picked == _newReading,
        onTap: () => pick(_newReading),
      ),
      if (_picked != null) ...[
        const SizedBox(height: 8),
        if (q.readingType == null && q.keyboardType != 'text')
          SmartNumberField(
            key: ValueKey('fix-value-$_picked'),
            questionId: 'fix-${q.id}',
            label: context.tr('New value'),
            required: true,
            range: q.range,
            onChanged: _typed,
          )
        else
          NLTextField(
            key: ValueKey('fix-value-$_picked'),
            label: context.tr('New value'),
            required: true,
            onChanged: _typed,
          ),
      ],
      if (_picked == _newReading)
        InkWell(
          key: const ValueKey('fix-reading-date'),
          onTap: _pickDate,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Icon(Icons.event_outlined, size: 18, color: c.muted),
                const SizedBox(width: 8),
                Text(
                  context.nlDates().format(_date),
                  style: type.small.copyWith(color: c.text),
                ),
              ],
            ),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final q = _question;
    final openCase = NLSecondaryButton(
      key: const ValueKey('query-fix-open-case'),
      icon: Icons.folder_open_outlined,
      label: context.tr('Open case'),
      onPressed: _openCase,
    );
    return LeaveGuard(
      unsaved: _touched && !_sending,
      message: context.tr('What you wrote will be lost.'),
      child: SingleChildScrollView(
        key: const ValueKey('query-fix-sheet'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Fix the value'),
              style: type.label.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(widget.query.text, style: type.body.copyWith(color: c.text)),
            const SizedBox(height: 12),
            if (_loading)
              const NLSkeleton(
                key: ValueKey('query-fix-loading'),
                kind: NLSkeletonKind.form,
                count: 2,
                padding: EdgeInsets.zero,
                framed: false,
              )
            else if (_failed) ...[
              NLNotice(
                text: context.tr("Couldn't load. Try again."),
                icon: Icons.warning_amber_rounded,
              ),
              const SizedBox(height: 12),
              NLSecondaryButton(
                key: const ValueKey('query-fix-retry'),
                icon: Icons.refresh_rounded,
                label: context.tr('Retry'),
                onPressed: _load,
              ),
            ] else if (q == null) ...[
              NLNotice(
                key: const ValueKey('query-fix-elsewhere'),
                text: context.tr(
                  'This answer is fixed from the case. Open the case to change it.',
                ),
                icon: Icons.info_outline_rounded,
              ),
              const SizedBox(height: 12),
              openCase,
            ] else ...[
              if (_isReadings) ...[
                NLOwnText(
                  q.question,
                  style: type.label.copyWith(color: c.text),
                ),
                const SizedBox(height: 6),
                ..._readingFields(context, q),
              ] else
                V4QuestionField(
                  question: q.withoutStates().withoutUnits(),
                  answer: _answer,
                  status: QuestionStatus.answered,
                  onChanged: (a) => setState(() {
                    _answer = a;
                    _touched = true;
                  }),
                ),
              if (_needsOtherText) ...[
                const SizedBox(height: 10),
                NLNotice(
                  key: const ValueKey('query-fix-other'),
                  text: context.tr(
                    'To choose Others and write the text, open the case.',
                  ),
                  icon: Icons.info_outline_rounded,
                ),
                const SizedBox(height: 10),
                openCase,
              ],
              if (_error != null) ...[
                const SizedBox(height: 10),
                NLNotice(
                  text: _error!,
                  kind: NLNoticeKind.danger,
                  icon: Icons.warning_amber_rounded,
                ),
              ],
              const SizedBox(height: 16),
              NLPrimaryButton(
                key: const ValueKey('query-fix-save'),
                label: context.tr('Save'),
                icon: Icons.check_rounded,
                arrow: false,
                loading: _sending,
                // "Others" is written from the case, as the notice says.
                missing: [
                  if (_value == null && !_needsOtherText)
                    context.tr('New value'),
                ],
                onPressed: _value == null ? null : _send,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
