import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_lookup/dictionary_lookup.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../exports.dart';
import '../../domain/computed_details.dart' show displayNumber;
import '../../domain/form_models.dart';
import '../../domain/form_status.dart';
import 'computed_field.dart';
import 'smart_number_field.dart';
import 'weeks_days_field.dart';

/// One v4 question (spec 2.7): the field for its type, the "Other answer"
/// pill (unknown / not assessed / not applicable / declined), the "AI" tag
/// and the "To confirm" pill. A type this app does not know is a read-only
/// row ("Update the app to answer this") and never blocks the others.
class V4QuestionField extends StatelessWidget {
  const V4QuestionField({
    super.key,
    required this.question,
    required this.answer,
    required this.status,
    required this.onChanged,
    this.enabled = true,
    this.shownBecause,
    this.highlighted = false,
    this.serverMessage,
    this.serverRefused = false,
    this.onConfirm,
    this.onGoToField,
  });

  /// For a calculated value that is missing an input.
  final ValueChanged<MissingInput>? onGoToField;

  /// Confirms a carried pre-fill as it is ("To confirm"). Null hides it.
  final VoidCallback? onConfirm;

  final FormQuestion question;
  final FormAnswer? answer;
  final QuestionStatus status;

  /// The new answer (null clears it). Edits drop the AI tag.
  final ValueChanged<FormAnswer?> onChanged;
  final bool enabled;

  /// "Shown because …" for a question that a condition revealed.
  final String? shownBecause;
  final bool highlighted;
  final String? serverMessage;
  final bool serverRefused;

  FormAnswer _withValue(Object? value, String? other) => FormAnswer(
    value: value,
    other: other,
    source: 'manual',
    // Editing a carried pre-fill counts as confirming it.
    confirmed: true,
  );

  void _setValue(Object? value) => onChanged(
    FormValues.isEmpty(value) ? null : _withValue(value, answer?.other),
  );

  /// A select or multiple answer. Its "Other" text goes with the Other
  /// option: once that is taken off, the text goes too.
  void _setChoice(Object? value, String? other) => onChanged(
    FormValues.isEmpty(value)
        ? null
        : _withValue(
            value,
            FormValues.texts(value).any(isOther) ? other : null,
          ),
  );

  /// The options of a select or multiple question. A stored value that is
  /// not in the question's list stays one until the doctor taps it off.
  List<String> _optionsWith(Iterable<String> stored) => [
    ...question.values,
    for (final v in stored)
      if (!question.values.contains(v)) v,
  ];

  void _setOptions(List<String> options, Set<String> picked) => _setChoice([
    for (final o in options)
      if (picked.contains(o)) o,
  ], answer?.other);

  @override
  Widget build(BuildContext context) {
    if (question.isComputed) {
      return ComputedField(question: question, onGoToField: onGoToField);
    }
    final c = context.nl;
    final type = context.nlType;
    final q = question;
    final pickedState = answer != null && answer!.isPickedState
        ? answer!.state
        : null;
    final canEdit = enabled && q.isKnownType;

    final pills = <Widget>[
      if (answer?.isAiDraft == true) _AiTag(questionId: q.id),
      if (status == QuestionStatus.toConfirm)
        _Pill(
          key: ValueKey('to-confirm-${q.id}'),
          label: context.tr('To confirm'),
          fg: c.warning,
          bg: c.warningFill,
        ),
    ];
    // Text-like fields carry the question as their own label.
    final ownLabel = q.isKnownType && pickedState == null && _labelsItself;
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ownLabel ? const SizedBox.shrink() : Text.rich(
            TextSpan(
              text: q.question,
              children: [
                if (q.mandatory)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(color: c.danger),
                  ),
              ],
            ),
            style: type.label.copyWith(color: c.text),
          ),
        ),
        for (final p in pills) ...[const SizedBox(width: 6), p],
      ],
    );

    final Widget field;
    if (!q.isKnownType) {
      field = _UpdateAppRow(questionId: q.id);
    } else if (pickedState != null) {
      field = _StateChip(
        key: ValueKey('state-chip-${q.id}'),
        state: pickedState,
        onClear: canEdit ? () => onChanged(null) : null,
      );
    } else {
      field = _fieldFor(context, canEdit);
    }

    final showOther =
        canEdit && pickedState == null && q.allowedStates.isNotEmpty;

    return Container(
      key: ValueKey('v4-question-${q.id}'),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: highlighted
          ? BoxDecoration(
              color: c.infoFill,
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shownBecause != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                shownBecause!,
                key: ValueKey('shown-because-${q.id}'),
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            ),
          if (!ownLabel || pills.isNotEmpty) ...[
            header,
            SizedBox(height: ownLabel ? 4 : 8),
          ],
          field,
          if (status == QuestionStatus.toConfirm &&
              canEdit &&
              onConfirm != null &&
              answer?.isCarriedUnconfirmed == true)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('From the last episode. Still right?'),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ),
                  NLLink(
                    key: ValueKey('confirm-${q.id}'),
                    label: context.tr('Confirm'),
                    onTap: onConfirm!,
                    fontSize: 14,
                  ),
                ],
              ),
            ),
          if (serverMessage != null && !q.isNumber)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                serverMessage!,
                style: type.small.copyWith(
                  color: serverRefused ? c.danger : c.warning,
                ),
              ),
            ),
          if (showOther)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _OtherAnswerButton(
                  questionId: q.id,
                  states: q.allowedStates,
                  onPick: (state) {
                    unawaited(
                      AppAnalytics.track('answer_state_used', {'state': state}),
                    );
                    onChanged(
                      FormAnswer(state: state, source: 'manual'),
                    );
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Text, number, date and code fields show the question as their label.
  bool get _labelsItself => switch (question.type) {
    FormQuestionType.string ||
    FormQuestionType.double_ ||
    FormQuestionType.date ||
    FormQuestionType.lookup => true,
    _ => false,
  };

  String get _label => question.mandatory
      ? '${question.question} *'
      : question.question;

  Widget _fieldFor(BuildContext context, bool canEdit) {
    final q = question;
    final value = answer?.value;
    switch (q.type) {
      case FormQuestionType.select:
        final selected = FormValues.texts(value).firstOrNull;
        return _OptionPills(
          questionId: q.id,
          options: _optionsWith([?selected]),
          selected: {?selected},
          enabled: canEdit,
          onTap: (option) =>
              _setChoice(option == selected ? null : option, answer?.other),
          other: isOther(selected) ? answer?.other : null,
          showOther: isOther(selected),
          onOther: (text) => _setChoice(selected, text),
        );
      case FormQuestionType.multiple:
        final selected = FormValues.texts(value).toSet();
        final options = _optionsWith(selected);
        return _OptionPills(
          questionId: q.id,
          options: options,
          selected: selected,
          multiple: true,
          enabled: canEdit,
          onSet: (next) => _setOptions(options, next),
          onTap: (option) {
            final next = {...selected};
            if (!next.remove(option)) next.add(option);
            _setOptions(options, next);
          },
          showOther: selected.any(isOther),
          other: answer?.other,
          onOther: (text) => _setChoice(selected.toList(), text),
        );
      case FormQuestionType.string when !q.isNumber:
        return NLTextField(
          key: ValueKey('text-${q.id}'),
          label: _label,
          initialValue: FormValues.texts(value).firstOrNull,
          enabled: canEdit,
          ltr: q.inputFormat != null,
          onChanged: (text) => _setValue(text.trim().isEmpty ? null : text),
        );
      case FormQuestionType.string:
      case FormQuestionType.double_:
        if (q.inputFormat == 'weeks_days') {
          return WeeksDaysField(
            questionId: q.id,
            label: _label,
            initialValue: FormValues.texts(value).firstOrNull,
            enabled: canEdit,
            onChanged: (total) => _setValue(total?.toString()),
          );
        }
        return SmartNumberField(
          questionId: q.id,
          label: _label,
          range: q.range,
          initialValue: FormValues.texts(value).firstOrNull,
          enabled: canEdit,
          serverMessage: serverMessage,
          serverRefused: serverRefused,
          onChanged: (text) => _setValue(text.isEmpty ? null : text),
        );
      case FormQuestionType.date:
        return _DateField(
          label: _label,
          questionId: q.id,
          value: FormValues.texts(value).firstOrNull,
          enabled: canEdit,
          onChanged: (date) => _setValue(date),
        );
      case FormQuestionType.repeatable:
        return _Readings(
          question: q,
          readings: value is List ? value : const [],
          enabled: canEdit,
          onChanged: (list) => _setValue(list),
        );
      case FormQuestionType.lookup:
        final key = q.dictionaryKey;
        if (key != null && (q.inputFormat == 'multiple' || value is List)) {
          // Several items (spec 6.1): chips, stored as a list of codes.
          final codes = FormValues.texts(value);
          return DictionaryLookupField(
            key: ValueKey('lookup-${q.id}'),
            dictionaryKey: key,
            label: _label,
            multiple: true,
            values: [for (final c in codes) dictionaryItemFor(c)],
            enabled: canEdit,
            onChanged: (items) => _setValue(
              items.isEmpty ? null : [for (final i in items) i.code],
            ),
          );
        }
        if (key != null) {
          final code = FormValues.texts(value).firstOrNull;
          return DictionaryLookupField(
            key: ValueKey('lookup-${q.id}'),
            dictionaryKey: key,
            label: _label,
            values: [if (code != null) dictionaryItemFor(code)],
            enabled: canEdit,
            onChanged: (items) => _setValue(items.firstOrNull?.code),
          );
        }
        // No dictionary named: the code is typed.
        return NLTextField(
          key: ValueKey('lookup-${q.id}'),
          label: _label,
          hint: context.tr('Code'),
          initialValue: FormValues.texts(value).firstOrNull,
          enabled: canEdit,
          ltr: true,
          onChanged: (text) => _setValue(text.trim().isEmpty ? null : text),
        );
      case FormQuestionType.files:
        final count = value is List ? value.length : 0;
        return Text(
          count == 0
              ? context.tr('No files yet')
              : context.tr('{n} files').replaceAll('{n}', '$count'),
          style: context.nlType.small.copyWith(color: context.nl.muted),
        );
      default:
        return _UpdateAppRow(questionId: q.id);
    }
  }

  /// Whether an option is "Others" / "Other", which takes a text.
  static bool isOther(String? v) {
    final s = v?.trim().toLowerCase();
    return s == 'others' || s == 'other';
  }
}

class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.label, required this.fg, required this.bg});

  final String label;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      label,
      style: context.nlType.small.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: fg,
      ),
    ),
  );
}

class _AiTag extends StatelessWidget {
  const _AiTag({required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      label: context.tr('Filled from an AI draft. Check it before saving.'),
      child: GestureDetector(
        key: ValueKey('ai-tag-$questionId'),
        onTap: () {
          final messenger = ScaffoldMessenger.maybeOf(context);
          messenger?.hideCurrentSnackBar();
          messenger?.showSnackBar(
            SnackBar(
              content: Text(
                context.tr('Filled from an AI draft. Check it before saving.'),
              ),
            ),
          );
        },
        child: _Pill(label: 'AI', fg: c.info, bg: c.infoFill),
      ),
    );
  }
}

class _UpdateAppRow extends StatelessWidget {
  const _UpdateAppRow({required this.questionId});

  final String questionId;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      key: ValueKey('update-app-$questionId'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.system_update_alt_rounded, size: 18, color: c.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.tr('Update the app to answer this'),
              style: context.nlType.small.copyWith(color: c.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({super.key, required this.state, this.onClear});

  final String state;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
        decoration: BoxDecoration(
          color: c.segmentTrack,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr(AnswerState.label(state)),
              style: context.nlType.small.copyWith(
                fontWeight: FontWeight.w600,
                color: c.text,
              ),
            ),
            if (onClear != null)
              InkResponse(
                onTap: onClear,
                radius: 16,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: c.muted,
                    semanticLabel: context.tr('Clear'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OtherAnswerButton extends StatelessWidget {
  const _OtherAnswerButton({
    required this.questionId,
    required this.states,
    required this.onPick,
  });

  final String questionId;
  final List<String> states;
  final ValueChanged<String> onPick;

  Future<void> _open(BuildContext context) async {
    final c = context.nl;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: c.surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in states)
              ListTile(
                key: ValueKey('state-option-$s'),
                title: Text(
                  sheetContext.tr(AnswerState.label(s)),
                  style: sheetContext.nlType.body.copyWith(color: c.text),
                ),
                onTap: () => Navigator.of(sheetContext).pop(s),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (picked != null) onPick(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return InkWell(
      key: ValueKey('other-answer-$questionId'),
      borderRadius: BorderRadius.circular(999),
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: c.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          context.tr('Other answer'),
          style: context.nlType.small.copyWith(fontSize: 12, color: c.muted),
        ),
      ),
    );
  }
}

/// Options as selectable pills (one for select, several for multiple),
/// plus the free text when "Others" is picked.
class _OptionPills extends StatelessWidget {
  const _OptionPills({
    required this.questionId,
    required this.options,
    required this.selected,
    required this.enabled,
    required this.onTap,
    required this.showOther,
    required this.onOther,
    this.multiple = false,
    this.onSet,
    this.other,
  });

  final ValueChanged<Set<String>>? onSet;

  /// More options than this turn into a searchable picker instead of pills.
  static const pickerThreshold = 6;

  final bool multiple;

  final String questionId;
  final List<String> options;
  final Set<String> selected;
  final bool enabled;
  final ValueChanged<String> onTap;
  final bool showOther;
  final String? other;
  final ValueChanged<String?> onOther;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (options.length > pickerThreshold)
          _OptionPicker(
            questionId: questionId,
            options: options,
            selected: selected,
            enabled: enabled,
            multiple: multiple,
            onTap: onTap,
            onSet: onSet,
          )
        else
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final o in options)
              Semantics(
                button: true,
                selected: selected.contains(o),
                child: InkWell(
                  key: ValueKey('option-$questionId-$o'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: enabled ? () => onTap(o) : null,
                  child: AnimatedContainer(
                    duration: NewLookMetrics.reduceMotion(context)
                        ? Duration.zero
                        : NewLookMetrics.tap,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected.contains(o) ? c.primary : c.field,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: selected.contains(o)
                            ? c.primary
                            : c.fieldBorder,
                      ),
                    ),
                    child: Text(
                      context.tr(o),
                      style: type.small.copyWith(
                        fontWeight: FontWeight.w600,
                        color: selected.contains(o)
                            ? c.onPrimary
                            : (enabled ? c.text : c.muted),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (showOther) ...[
          const SizedBox(height: 8),
          NLTextField(
            key: ValueKey('other-text-$questionId'),
            label: context.tr('Other'),
            initialValue: other,
            enabled: enabled,
            onChanged: (t) => onOther(t.trim().isEmpty ? null : t),
          ),
        ],
      ],
    );
  }
}

/// Public entry to the searchable picker for any screen that would otherwise
/// show a long run of pills. Options are shown (and matched) by label.
class LongOptionPicker extends StatelessWidget {
  const LongOptionPicker({
    super.key,
    required this.pickerId,
    required this.labels,
    required this.selected,
    required this.onPick,
    this.multiple = false,
    this.onSetMany,
  });

  /// More options than this use the picker, fewer keep the pills.
  static const threshold = _OptionPills.pickerThreshold;

  final String pickerId;
  final List<String> labels;
  final Set<String> selected;
  final ValueChanged<String> onPick;
  final bool multiple;
  final ValueChanged<Set<String>>? onSetMany;

  @override
  Widget build(BuildContext context) => _OptionPicker(
    questionId: pickerId,
    options: labels,
    selected: selected,
    enabled: true,
    multiple: multiple,
    onTap: onPick,
    onSet: onSetMany,
  );
}

/// Long option list as one field: shows the answer, opens a searchable sheet.
/// Multiple choice keeps the picks as removable chips under the field.
class _OptionPicker extends StatelessWidget {
  const _OptionPicker({
    required this.questionId,
    required this.options,
    required this.selected,
    required this.enabled,
    required this.multiple,
    required this.onTap,
    this.onSet,
  });

  final String questionId;
  final List<String> options;
  final Set<String> selected;
  final bool enabled;
  final bool multiple;
  final ValueChanged<String> onTap;
  final ValueChanged<Set<String>>? onSet;

  Future<void> _open(BuildContext context) async {
    final c = context.nl;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      showDragHandle: true,
      builder: (_) => _OptionPickerSheet(
        questionId: questionId,
        options: options,
        initial: selected,
        multiple: multiple,
        onTap: onTap,
        onSet: onSet,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final picked = [for (final o in options) if (selected.contains(o)) o];
    final hint = context.tr(multiple ? 'Select options' : 'Select an option');
    final text = multiple || picked.isEmpty ? hint : context.tr(picked.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: ValueKey('option-picker-$questionId'),
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? () => _open(context) : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: c.field,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.fieldBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.body.copyWith(
                      color: !multiple && picked.isNotEmpty
                          ? (enabled ? c.text : c.muted)
                          : c.muted,
                    ),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: c.muted),
              ],
            ),
          ),
        ),
        if (multiple && picked.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in picked)
                InkWell(
                  key: ValueKey('option-$questionId-$o'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: enabled ? () => onTap(o) : null,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            context.tr(o),
                            style: type.small.copyWith(
                              fontWeight: FontWeight.w600,
                              color: c.onPrimary,
                            ),
                          ),
                        ),
                        if (enabled) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.close, size: 14, color: c.onPrimary),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _OptionPickerSheet extends StatefulWidget {
  const _OptionPickerSheet({
    required this.questionId,
    required this.options,
    required this.initial,
    required this.multiple,
    required this.onTap,
    this.onSet,
  });

  final String questionId;
  final List<String> options;
  final Set<String> initial;
  final bool multiple;
  final ValueChanged<String> onTap;
  final ValueChanged<Set<String>>? onSet;

  @override
  State<_OptionPickerSheet> createState() => _OptionPickerSheetState();
}

class _OptionPickerSheetState extends State<_OptionPickerSheet> {
  late final Set<String> _selected = {...widget.initial};
  String _query = '';
  static const _rowHeight = 52.0;

  /// Opens scrolled to the first picked option so the answer is in view.
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: () {
      final i = widget.options.indexWhere(widget.initial.contains);
      return i <= 2 ? 0.0 : (i - 2) * _rowHeight;
    }(),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toggle(String o) {
    if (!widget.multiple) {
      widget.onTap(o);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      if (!_selected.remove(o)) _selected.add(o);
    });
    final onSet = widget.onSet;
    if (onSet != null) {
      onSet({..._selected});
    } else {
      widget.onTap(o);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final o in widget.options)
        if (q.isEmpty ||
            o.toLowerCase().contains(q) ||
            context.tr(o).toLowerCase().contains(q))
          o,
    ];
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: media.size.height * 0.75),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  key: ValueKey('picker-search-${widget.questionId}'),
                  onChanged: (t) => setState(() => _query = t),
                  decoration: InputDecoration(
                    hintText: context.tr('Search'),
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                  ),
                ),
              ),
              Flexible(
                child: shown.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          context.tr('No results'),
                          style: type.body.copyWith(color: c.muted),
                        ),
                      )
                    : ListView.builder(
                        controller: _scroll,
                        shrinkWrap: true,
                        itemExtent: _rowHeight,
                        itemCount: shown.length,
                        itemBuilder: (_, i) {
                          final o = shown[i];
                          final on = _selected.contains(o);
                          return ListTile(
                            key: ValueKey(
                              'picker-option-${widget.questionId}-$o',
                            ),
                            title: Text(
                              context.tr(o),
                              style: type.body.copyWith(color: c.text),
                            ),
                            trailing: on
                                ? Icon(Icons.check, color: c.primary)
                                : null,
                            selected: on,
                            onTap: () => _toggle(o),
                          );
                        },
                      ),
              ),
              if (widget.multiple)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: ValueKey('picker-done-${widget.questionId}'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(context.tr('Done')),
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

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.questionId,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final String questionId;
  final String? value;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return NLTextField(
      key: ValueKey('date-$questionId-${value ?? ''}'),
      label: label,
      hint: 'YYYY-MM-DD',
      initialValue: value,
      readOnly: true,
      enabled: enabled,
      ltr: true,
      suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(value ?? '') ?? now,
          firstDate: DateTime(1900),
          lastDate: DateTime(now.year + 1),
        );
        if (picked != null) {
          onChanged(intl.DateFormat('yyyy-MM-dd').format(picked));
        }
      },
    );
  }
}

/// Dated readings of a repeatable question (e.g. creatinine), latest
/// first, with "Add reading".
class _Readings extends StatelessWidget {
  const _Readings({
    required this.question,
    required this.readings,
    required this.enabled,
    required this.onChanged,
  });

  final FormQuestion question;
  final List<dynamic> readings;
  final bool enabled;
  final ValueChanged<List<Map<String, String>>> onChanged;

  List<Map<String, String>> get _rows => [
    for (final r in readings)
      if (r is Map)
        {'timestamp': '${r['timestamp'] ?? ''}', 'value': '${r['value'] ?? ''}'},
  ];

  Future<void> _add(BuildContext context) async {
    String text = '';
    DateTime date = DateTime.now();
    final c = context.nl;
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: StatefulBuilder(
          builder: (context, setSheet) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                question.question,
                style: context.nlType.label.copyWith(color: c.text),
              ),
              const SizedBox(height: 12),
              SmartNumberField(
                questionId: '${question.id}-new',
                label: context.tr('Value'),
                range: question.range,
                onChanged: (t) => text = t,
              ),
              const SizedBox(height: 12),
              NLTextField(
                key: ValueKey('reading-date-${date.toIso8601String()}'),
                label: context.tr('Date'),
                initialValue: intl.DateFormat('yyyy-MM-dd').format(date),
                readOnly: true,
                ltr: true,
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now().add(const Duration(days: 1)),
                  );
                  if (picked != null) setSheet(() => date = picked);
                },
              ),
              const SizedBox(height: 16),
              NLPrimaryButton(
                key: const ValueKey('reading-add'),
                label: context.tr('Add reading'),
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (added == true && text.trim().isNotEmpty) {
      onChanged([
        ..._rows,
        {
          'timestamp': intl.DateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS").format(date),
          'value': text.trim(),
        },
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final rows = _rows
      ..sort((a, b) => b['timestamp']!.compareTo(a['timestamp']!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Text(
                    r['timestamp']!.length >= 10
                        ? r['timestamp']!.substring(0, 10)
                        : r['timestamp']!,
                    style: type.small.copyWith(color: c.muted),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${displayNumber(r['value'])}${question.unit == null ? '' : ' ${question.unit}'}',
                    style: type.label.copyWith(color: c.text),
                  ),
                ],
              ),
            ),
          ),
        if (rows.isEmpty)
          Text(
            context.tr('No readings yet'),
            style: type.small.copyWith(color: c.muted),
          ),
        if (enabled)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: ValueKey('add-reading-${question.id}'),
              onPressed: () => _add(context),
              icon: Icon(Icons.add_rounded, size: 18, color: c.primary),
              label: Text(
                context.tr('Add reading'),
                style: type.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
