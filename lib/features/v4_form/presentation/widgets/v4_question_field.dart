import 'package:egy_akin/app/shared/widgets/sheet_scroll_controller.dart';
import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_lookup/dictionary_lookup.dart';

import '../../../../exports.dart';
import '../../domain/computed_details.dart' show displayNumber;
import '../../domain/form_models.dart';
import '../../domain/form_status.dart';
import '../../domain/number_normalizer.dart';
import '../../domain/reading_moment.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../../v4_patient_api/patient_api_models.dart'
    show DictionaryItem, IdentifierType;
import 'computed_field.dart';
import 'id_number_field.dart';
import 'reading_fields.dart';
import 'section_form_look.dart' show SectionFormLook;
import 'smart_number_field.dart';
import 'weeks_days_field.dart';

/// Saves one reading now. Throws [PatientApiException] when it was not saved.
typedef ReadingAdder =
    Future<void> Function({
      required String value,
      required ReadingMoment at,
      String? unit,
    });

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
    this.questionOf,
    this.parentAnswer,
    this.onAddReading,
    this.onManageReadings,
    this.actions = const [],
    this.compactOther = false,
    this.filesField,
  });

  /// Finds a question of the same form (where an automatic code came from).
  final FormQuestion? Function(String questionId)? questionOf;

  /// The answer now of the question this one's options depend on.
  final String? parentAnswer;

  /// Saves one dated number right away with its unit; null adds it to the
  /// list, saved with the section.
  final ReadingAdder? onAddReading;

  /// Opens the saved readings to correct or delete one; null hides it.
  final VoidCallback? onManageReadings;

  /// The files of a "files" question, added and removed at once; null only
  /// counts them.
  final Widget? filesField;

  /// Small icons beside the question (desktop: History).
  final List<Widget> actions;

  /// "Other answer" as an icon beside the question instead of a pill below.
  final bool compactOther;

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

  FormAnswer _withValue(
    Object? value,
    String? other, {
    List<String>? otherCodes,
  }) {
    final kept = FormValues.texts(value);
    return FormAnswer(
      value: value,
      other: other,
      source: 'manual',
      // Editing a carried pre-fill counts as confirming it.
      confirmed: true,
      otherCodes: otherCodes,
      autoCodes: [
        for (final a in answer?.autoCodes ?? const <AutoCode>[])
          if (kept.contains(a.code)) a,
      ],
    );
  }

  void _setValue(Object? value) => onChanged(
    FormValues.isEmpty(value) ? null : _withValue(value, answer?.other),
  );

  /// A number with the unit it was typed in; null = still unknown.
  void _setNumber(String text, String? unit) => onChanged(
    text.isEmpty
        ? null
        : FormAnswer(
            value: text,
            other: answer?.other,
            source: 'manual',
            unit: unit,
            unitStatus: question.unit == null
                ? null
                : unit == null
                ? UnitStatus.unknown
                : UnitStatus.known,
          ),
  );

  /// A select or multiple answer. Its "Other" text (and the codes behind
  /// it) goes with the Other option: once that is taken off, they go too.
  void _setChoice(Object? value, String? other, {List<String>? otherCodes}) {
    final hasOther = FormValues.texts(value).any(isOther);
    onChanged(
      FormValues.isEmpty(value)
          ? null
          : _withValue(
              value,
              hasOther ? other : null,
              otherCodes: hasOther ? otherCodes : null,
            ),
    );
  }

  /// The options for this answer: the question's own, or the parent
  /// answer's (Governorate of the chosen Country).
  List<String> get _values =>
      question.dependsOnQuestionId == null || parentAnswer == null
      ? question.values
      : question.valuesByParent[parentAnswer] ?? question.values;

  /// The parent answer has no list here: the answer is typed.
  bool get _isTypedByParent =>
      question.dependsOnQuestionId != null &&
      question.valuesByParent.isNotEmpty &&
      parentAnswer != null &&
      !question.valuesByParent.containsKey(parentAnswer);

  /// The options of a select or multiple question. A stored value that is
  /// not in the question's list stays one until the doctor taps it off.
  List<String> _optionsWith(Iterable<String> stored) => [
    ..._values,
    for (final v in stored)
      if (!_values.contains(v)) v,
  ];

  void _setOptions(List<String> options, Set<String> picked) => _setChoice(
    [
      for (final o in options)
        if (picked.contains(o)) o,
    ],
    answer?.other,
    otherCodes: answer?.otherCodes,
  );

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
    final showOther =
        canEdit &&
        pickedState == null &&
        q.allowedStates.isNotEmpty &&
        // "Not done" never removes saved readings or files: they are deleted
        // one by one.
        !((q.type == FormQuestionType.repeatable ||
                q.type == FormQuestionType.files) &&
            !FormValues.isEmpty(answer?.value));
    final otherButton = _OtherAnswerButton(
      questionId: q.id,
      states: q.allowedStates,
      compact: compactOther,
      onPick: (state) {
        unawaited(AppAnalytics.track('answer_state_used', {'state': state}));
        onChanged(FormAnswer(state: state, source: 'manual'));
      },
    );
    final icons = [...actions, if (showOther && compactOther) otherButton];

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
    // With icons beside it, the question is always the row above the field.
    final readOnly = enabled || pickedState != null
        ? null
        : _readOnlyText(context);
    final ownLabel =
        q.isKnownType &&
        pickedState == null &&
        readOnly == null &&
        _labelsItself &&
        icons.isEmpty;
    final look = SectionFormLook.of(context);
    final header = Row(
      crossAxisAlignment: look && icons.isNotEmpty
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ownLabel
              ? const SizedBox.shrink()
              : Text.rich(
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
                  style: type.label.copyWith(
                    color: c.text,
                    fontWeight: look ? FontWeight.w600 : null,
                  ),
                  textDirection: NLOwnText.directionOf(q.question),
                  textAlign: Directionality.of(context) == TextDirection.rtl
                      ? TextAlign.right
                      : TextAlign.left,
                ),
        ),
        for (final p in pills) ...[const SizedBox(width: 6), p],
        for (final i in icons) ...[const SizedBox(width: 2), i],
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
      field = readOnly ?? _fieldFor(context, canEdit, ownLabel ? _label : '');
    }

    return Container(
      key: ValueKey('v4-question-${q.id}'),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: highlighted && !look
          ? BoxDecoration(
              color: c.primary.withValues(alpha: c.isDark ? .18 : .06),
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (shownBecause != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: NLOwnText(
                shownBecause!,
                key: ValueKey('shown-because-${q.id}'),
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            ),
          if (!ownLabel || pills.isNotEmpty) ...[
            header,
            SizedBox(height: ownLabel ? 4 : 8),
          ],
          // What stands around the field changes with the first character
          // (AI tag, "To confirm", icons): the key keeps the field itself.
          KeyedSubtree(key: ValueKey('question-field-${q.id}'), child: field),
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
                    icon: Icons.check_rounded,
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
              child: NLOwnText(
                serverMessage!,
                style: type.small.copyWith(
                  color: serverRefused ? c.danger : c.warning,
                ),
              ),
            ),
          if (showOther && !compactOther)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: otherButton,
              ),
            ),
        ],
      ),
    );
  }

  /// An answer that cannot be changed here, as plain text: an empty box or
  /// a row of options looks like something to fill. Null leaves the field,
  /// for answers that show more than their words (codes, readings, files).
  Widget? _readOnlyText(BuildContext context) {
    final q = question;
    if (!q.isKnownType || q.type == FormQuestionType.files) return null;
    final values = FormValues.texts(answer?.value);
    final String text;
    if (FormValues.isEmpty(answer?.value)) {
      text = context.tr('Not answered');
    } else if (!q.isLookup &&
        (answer?.otherCodes ?? const <String>[]).isEmpty &&
        (q.type == FormQuestionType.select ||
            q.type == FormQuestionType.multiple)) {
      final lang = context.currentLocale?.languageCode ?? 'en';
      final other = answer?.other?.trim() ?? '';
      text = [
        for (final v in values)
          isOther(v) && other.isNotEmpty
              ? other
              : q.optionLabel(v, lang) ?? context.tr(v),
      ].join(lang == 'ar' ? '، ' : ', ');
    } else if (q.type == FormQuestionType.string &&
        !q.isNumber &&
        !q.isLookup &&
        q.inputFormat == null) {
      text = values.join(', ');
    } else {
      return null;
    }
    final empty = values.isEmpty;
    return NLOwnText(
      text,
      key: ValueKey('read-only-${q.id}'),
      style: context.nlType.body.copyWith(
        color: empty ? context.nl.muted : context.nl.text,
      ),
    );
  }

  /// Text, number, date and code fields show the question as their label.
  bool get _labelsItself => switch (question.type) {
    FormQuestionType.string ||
    FormQuestionType.double_ ||
    FormQuestionType.date ||
    FormQuestionType.lookup => true,
    _ => question.isLookup,
  };

  String get _label =>
      question.mandatory ? '${question.question} *' : question.question;

  Widget _fieldFor(BuildContext context, bool canEdit, String label) {
    final q = question;
    final value = answer?.value;
    if (q.isLookup) return _lookup(context, canEdit, label);
    if (_isTypedByParent) return _typedByParent(context, canEdit);
    switch (q.type) {
      case FormQuestionType.select:
        final selected = FormValues.texts(value).firstOrNull;
        return _OptionPills(
          questionId: q.id,
          title: q.question,
          options: _optionsWith([?selected]),
          labels: q.optionLabels,
          selected: {?selected},
          enabled: canEdit,
          onTap: (option) => _setChoice(
            option == selected ? null : option,
            answer?.other,
            otherCodes: answer?.otherCodes,
          ),
          other: isOther(selected) ? _otherField(canEdit, selected) : null,
        );
      case FormQuestionType.multiple:
        final selected = FormValues.texts(value).toSet();
        final options = _optionsWith(selected);
        return _OptionPills(
          questionId: q.id,
          title: q.question,
          options: options,
          labels: q.optionLabels,
          selected: selected,
          multiple: true,
          enabled: canEdit,
          onSet: (next) => _setOptions(options, next),
          onTap: (option) {
            _setOptions(options, withOption(selected, option));
          },
          other: selected.any(isOther)
              ? _otherField(canEdit, selected.toList())
              : null,
        );
      case FormQuestionType.string when q.code == 'phone':
        return IdNumberField.of(
          IdentifierType.fallback.last,
          key: ValueKey('phone-${q.id}'),
          label: label,
          initialValue: FormValues.texts(value).firstOrNull,
          enabled: canEdit,
          error: serverMessage,
          onChanged: (text) => _setValue(text.isEmpty ? null : text),
        );
      case FormQuestionType.string when !q.isNumber:
        return NLTextField(
          key: ValueKey('text-${q.id}'),
          label: label,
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
            label: label,
            initialValue: FormValues.texts(value).firstOrNull,
            enabled: canEdit,
            onChanged: (total) => _setValue(total?.toString()),
          );
        }
        return SmartNumberField(
          questionId: q.id,
          label: label,
          range: q.range,
          initialValue: FormValues.texts(value).firstOrNull,
          enabled: canEdit,
          serverMessage: serverMessage,
          serverRefused: serverRefused,
          units: q.units,
          unit: answer?.unit,
          unitUnknown: answer?.isUnitUnknown ?? false,
          onChanged: q.picksUnit
              ? null
              : (text) => _setValue(text.isEmpty ? null : text),
          onEntry: q.picksUnit ? _setNumber : null,
        );
      case FormQuestionType.date:
        return _DateField(
          label: label,
          questionId: q.id,
          value: FormValues.texts(value).firstOrNull,
          enabled: canEdit,
          futureDates: q.futureDates,
          birthDate: q.code == 'shared_date_of_birth',
          onChanged: (date) => _setValue(date),
        );
      case FormQuestionType.repeatable:
        return _Readings(
          question: q,
          readings: value is List ? value : const [],
          units: answer?.readingUnits,
          enabled: canEdit,
          onAddReading: onAddReading,
          onManage: onManageReadings,
          onChanged: (list, units) => onChanged(
            FormAnswer(
              value: list,
              other: answer?.other,
              source: 'manual',
              readingUnits: units,
            ),
          ),
        );
      case FormQuestionType.files:
        if (filesField case final files?) return files;
        final count = value is List ? value.length : 0;
        return Text(
          count == 0
              ? context.tr('No files yet')
              : context.trCount('{n} files', count),
          style: context.nlType.small.copyWith(color: context.nl.muted),
        );
      default:
        return _UpdateAppRow(questionId: q.id);
    }
  }

  Widget _lookup(BuildContext context, bool canEdit, String label) {
    final q = question;
    final dictionary = q.dictionaryKey;
    final codes = FormValues.texts(answer?.value);
    if (dictionary == null) {
      // No dictionary named: the code is typed.
      return NLTextField(
        key: ValueKey('lookup-${q.id}'),
        label: label,
        hint: context.tr('Code'),
        initialValue: codes.firstOrNull,
        enabled: canEdit,
        ltr: true,
        onChanged: (text) => _setValue(text.trim().isEmpty ? null : text),
      );
    }
    // Several items (spec 6.1): chips, stored as a list of codes.
    final multiple = q.isMultipleLookup || answer?.value is List;
    final field = DictionaryLookupField(
      key: ValueKey('lookup-${q.id}'),
      dictionaryKey: dictionary,
      label: label,
      multiple: multiple,
      values: [
        for (final c in multiple ? codes : codes.take(1)) dictionaryItemFor(c),
      ],
      enabled: canEdit,
      automatic: {
        for (final a in answer?.autoCodes ?? const <AutoCode>[])
          a.code: _automaticNote(context, a),
      },
      onChanged: (items) => _setValue(
        items.isEmpty
            ? null
            : multiple
            ? [for (final i in items) i.code]
            : items.first.code,
      ),
    );
    final suggested = q.suggestedValue;
    if (suggested == null || codes.isNotEmpty || !canEdit) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        const SizedBox(height: 8),
        _SuggestedCode(
          questionId: q.id,
          dictionaryKey: dictionary,
          code: suggested,
          onUse: () => _setValue(multiple ? [suggested] : suggested),
        ),
      ],
    );
  }

  /// "Added automatically from "Provisional diagnosis" (AKI)".
  String _automaticNote(BuildContext context, AutoCode a) {
    final lang = context.currentLocale?.languageCode ?? 'en';
    final from = a.questionId == null ? null : questionOf?.call(a.questionId!);
    final option = a.option;
    if (from == null) return context.tr('Added automatically');
    return [
      context
          .tr('Added automatically from "{question}"')
          .replaceAll('{question}', from.question),
      if (option != null)
        '(${from.optionLabel(option, lang) ?? context.tr(option)})',
    ].join(' ');
  }

  /// Governorate of a country without a list: saved as "Others" and a text.
  Widget _typedByParent(BuildContext context, bool canEdit) {
    final stored = FormValues.texts(answer?.value).firstOrNull;
    return NLTextField(
      key: ValueKey('text-${question.id}'),
      label: '',
      hint: context.tr('Type the name'),
      initialValue: isOther(stored) ? answer?.other : stored,
      enabled: canEdit,
      onChanged: (t) =>
          onChanged(t.trim().isEmpty ? null : _withValue('Others', t.trim())),
    );
  }

  Widget _otherField(bool canEdit, Object? value) => _OtherText(
    question: question,
    text: answer?.other,
    codes: answer?.otherCodes ?? const [],
    enabled: canEdit,
    onChanged: (text, codes) => _setChoice(value, text, otherCodes: codes),
  );

  /// Whether an option is "Others" / "Other", which takes a text.
  static bool isOther(String? v) {
    final s = v?.trim().toLowerCase();
    return s == 'others' || s == 'other';
  }

  /// Options that say there is nothing to pick: "Normal", "None".
  static const _alone = {
    'normal',
    'none',
    'no',
    'nil',
    'nothing',
    'not done',
    'not available',
    'not established',
    'unavailable',
  };

  static bool standsAlone(String option) =>
      _alone.contains(option.trim().toLowerCase());

  /// [selected] with [option] added or taken off. "Normal" takes the others
  /// off, and any other one takes "Normal" off.
  static Set<String> withOption(Set<String> selected, String option) {
    if (selected.contains(option)) return {...selected}..remove(option);
    if (standsAlone(option)) return {option};
    return {
      for (final o in selected)
        if (!standsAlone(o)) o,
      option,
    };
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.label,
    required this.fg,
    required this.bg,
  });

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
    child: NLOwnText(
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
              Semantics(
                button: true,
                label: context.tr('Remove'),
                child: InkResponse(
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
    this.compact = false,
  });

  /// An icon with a tooltip instead of the pill.
  final bool compact;
  final String questionId;
  final List<String> states;
  final ValueChanged<String> onPick;

  Future<void> _open(BuildContext context) async {
    final picked = await showNLSheet<String>(
      context,
      anchored: true,
      builder: (sheetContext) => _OtherAnswerSheet(states: states),
    );
    if (picked != null) onPick(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    if (compact) {
      return QuestionIconButton(
        key: ValueKey('other-answer-$questionId'),
        icon: Icons.more_horiz_rounded,
        tooltip: context.tr('Other answer'),
        onTap: () => _open(context),
      );
    }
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

/// Title and a short line at the top of a picker sheet.
class _SheetIntro extends StatelessWidget {
  const _SheetIntro({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: c.onPrimary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NLOwnText(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: type.small.copyWith(color: c.muted)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Divider(height: 1, thickness: 1, color: c.hairline),
      ],
    );
  }
}

/// The four answers a question can take when it has no value.
class _OtherAnswerSheet extends StatelessWidget {
  const _OtherAnswerSheet({required this.states});

  final List<String> states;

  static (IconData, String) _look(String state) => switch (state) {
    AnswerState.unknown => (
      Icons.help_outline_rounded,
      'The answer is not known',
    ),
    AnswerState.notAssessed => (Icons.pending_outlined, 'This was not checked'),
    AnswerState.notApplicable => (Icons.block_rounded, 'This does not apply'),
    _ => (Icons.do_not_disturb_on_outlined, 'The patient chose not to answer'),
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final media = MediaQuery.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: media.size.height * 0.82),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SheetIntro(
                icon: Icons.more_horiz_rounded,
                title: context.tr('Other answer'),
                subtitle: context.tr(
                  'Use this when there is no value to record',
                ),
              ),
              const SizedBox(height: 12),
              for (final s in states) ...[
                Material(
                  color: c.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: c.hairline),
                  ),
                  child: InkWell(
                    key: ValueKey('state-option-$s'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => Navigator.of(context).pop(s),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: c.accent.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_look(s).$1, size: 20, color: c.accent),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr(AnswerState.label(s)),
                                  style: type.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: c.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  context.tr(_look(s).$2),
                                  style: type.small.copyWith(color: c.muted),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: c.muted),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A small icon beside a question's title (desktop).
class QuestionIconButton extends StatelessWidget {
  const QuestionIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final look = SectionFormLook.of(context);
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 16,
        child: Container(
          padding: EdgeInsets.all(look ? 4 : 3),
          decoration: look
              ? BoxDecoration(
                  color: SectionFormLook.inset(c),
                  borderRadius: BorderRadius.circular(8),
                )
              : null,
          child: Icon(icon, size: 18, color: c.muted, semanticLabel: tooltip),
        ),
      ),
    );
  }
}

/// The words an option is shown with: the question's label for it, else the
/// translated value.
String _optionText(
  BuildContext context,
  Map<String, OptionLabel> labels,
  String option,
) =>
    labels[option]?.of(context.currentLocale?.languageCode ?? 'en') ??
    context.tr(option);

/// Nationality offered from the Country: one tap to take it.
class _SuggestedCode extends StatefulWidget {
  const _SuggestedCode({
    required this.questionId,
    required this.dictionaryKey,
    required this.code,
    required this.onUse,
  });

  final String questionId;
  final String dictionaryKey;
  final String code;
  final VoidCallback onUse;

  @override
  State<_SuggestedCode> createState() => _SuggestedCodeState();
}

class _SuggestedCodeState extends State<_SuggestedCode> {
  @override
  void initState() {
    super.initState();
    unawaited(
      loadDictionaryItem(widget.dictionaryKey, widget.code).then((found) {
        if (found && mounted) setState(() {});
      }),
    );
  }

  @override
  Widget build(BuildContext context) => _SuggestionChips(
    keyPrefix: 'suggested-${widget.questionId}',
    labels: [
      dictionaryItemText(
        widget.dictionaryKey,
        dictionaryItemFor(widget.code),
        context.currentLocale?.languageCode ?? 'en',
      ),
    ],
    onTap: (_) => widget.onUse(),
  );
}

/// "Suggested:" and the texts to pick with one tap.
class _SuggestionChips extends StatelessWidget {
  const _SuggestionChips({
    required this.keyPrefix,
    required this.labels,
    required this.onTap,
  });

  final String keyPrefix;
  final List<String> labels;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final style = context.nlType.small.copyWith(fontSize: 13);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(context.tr('Suggested:'), style: style.copyWith(color: c.muted)),
        for (final l in labels)
          InkWell(
            key: ValueKey('$keyPrefix-$l'),
            borderRadius: BorderRadius.circular(999),
            onTap: () => onTap(l),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: c.infoFill,
                borderRadius: BorderRadius.circular(999),
              ),
              child: NLOwnText(
                l,
                style: style.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.info,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// What "Others" stands for: typed, with the texts used before offered under
/// it, or picked from the question's dictionary (ICD-10).
class _OtherText extends StatefulWidget {
  const _OtherText({
    required this.question,
    required this.text,
    required this.codes,
    required this.enabled,
    required this.onChanged,
  });

  final FormQuestion question;
  final String? text;
  final List<String> codes;
  final bool enabled;
  final void Function(String? text, List<String>? codes) onChanged;

  @override
  State<_OtherText> createState() => _OtherTextState();
}

class _OtherTextState extends State<_OtherText> {
  static const _maxSuggestions = 6;

  late final _controller = TextEditingController(
    text: widget.codes.isEmpty ? widget.text ?? '' : '',
  );

  @override
  void initState() {
    super.initState();
    _rememberTitles();
  }

  @override
  void didUpdateWidget(_OtherText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _rememberTitles();
    // Codes took the place of the typed text.
    if (widget.codes.isNotEmpty) _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The stored text names its codes: "E85 – Amyloidosis; N18.4 – …".
  void _rememberTitles() {
    final text = widget.text;
    if (text == null) return;
    for (final code in widget.codes) {
      final start = text.indexOf('$code – ');
      if (start < 0) continue;
      final from = start + code.length + 3;
      var end = text.length;
      for (final other in widget.codes) {
        final next = text.indexOf('; $other – ', from);
        if (next >= 0 && next < end) end = next;
      }
      rememberDictionaryItem(
        DictionaryItem(code: code, label: text.substring(from, end)),
      );
    }
  }

  void _setText(String text) {
    setState(() {});
    widget.onChanged(text.trim().isEmpty ? null : text, null);
  }

  void _setCodes(List<DictionaryItem> items) => widget.onChanged(
    items.isEmpty
        ? null
        : items.map((i) => '${i.code} – ${i.label}').join('; '),
    [for (final i in items) i.code],
  );

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final dictionary = q.otherDictionaryKey;
    final typed = _controller.text.trim().toLowerCase();
    final suggestions = [
      for (final s in q.suggestions)
        if (s.label.toLowerCase() != typed &&
            s.label.toLowerCase().contains(typed))
          s.label,
    ].take(_maxSuggestions).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dictionary != null) ...[
          DictionaryLookupField(
            key: ValueKey('other-codes-${q.id}'),
            dictionaryKey: dictionary,
            label: context.tr('Other'),
            hint: dictionary == 'icd10'
                ? context.tr('Search ICD-10 by name or code')
                : null,
            multiple: true,
            values: [for (final c in widget.codes) dictionaryItemFor(c)],
            enabled: widget.enabled,
            onChanged: _setCodes,
          ),
          const SizedBox(height: 8),
        ],
        if (widget.codes.isEmpty)
          NLTextField(
            key: ValueKey('other-text-${q.id}'),
            label: context.tr(
              dictionary == null ? 'Other' : 'Not in the list? Type it',
            ),
            controller: _controller,
            enabled: widget.enabled,
            onChanged: _setText,
          ),
        // "Others" alone says nothing to whoever reads the case.
        if (widget.enabled && widget.codes.isEmpty && typed.isEmpty)
          NLFieldMessage(
            key: ValueKey('other-text-needed-${q.id}'),
            text: context.tr('Write what it is.'),
          ),
        if (widget.enabled &&
            widget.codes.isEmpty &&
            suggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          _SuggestionChips(
            keyPrefix: 'suggestion-${q.id}',
            labels: suggestions,
            onTap: (label) {
              _controller.text = label;
              _setText(label);
            },
          ),
        ],
      ],
    );
  }
}

/// Options as selectable pills (one for select, several for multiple),
/// plus the free text when "Others" is picked.
class _OptionPills extends StatelessWidget {
  const _OptionPills({
    required this.questionId,
    this.title,
    required this.options,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.multiple = false,
    this.onSet,
    this.other,
    this.labels = const {},
  });

  /// Shown words by option value.
  final Map<String, OptionLabel> labels;

  final ValueChanged<Set<String>>? onSet;

  /// More options than this turn into a searchable picker instead of pills.
  static const pickerThreshold = 6;

  final bool multiple;

  final String questionId;

  /// The question, as the sheet title.
  final String? title;
  final List<String> options;
  final Set<String> selected;
  final bool enabled;
  final ValueChanged<String> onTap;

  /// Under the options while "Others" is picked.
  final Widget? other;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final look = SectionFormLook.of(context);
    final radius = BorderRadius.circular(look ? 12 : 999);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (options.length > pickerThreshold)
          _OptionPicker(
            normalAlone: true,
            questionId: questionId,
            title: title,
            options: options,
            labels: labels,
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
                    borderRadius: radius,
                    onTap: enabled ? () => onTap(o) : null,
                    child: AnimatedContainer(
                      duration: NewLookMetrics.reduceMotion(context)
                          ? Duration.zero
                          : NewLookMetrics.tap,
                      padding: EdgeInsets.symmetric(
                        horizontal: look ? 13 : 14,
                        vertical: look ? 9 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: selected.contains(o)
                            ? c.primary
                            : look
                            ? SectionFormLook.inset(c)
                            : c.field,
                        borderRadius: radius,
                        border: Border.all(
                          color: selected.contains(o)
                              ? c.primary
                              : look
                              ? c.border
                              : c.fieldBorder,
                        ),
                      ),
                      child: look && selected.contains(o)
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 15,
                                  color: c.onPrimary,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: NLOwnText(
                                    _optionText(context, labels, o),
                                    style: type.small.copyWith(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: c.onPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : NLOwnText(
                              _optionText(context, labels, o),
                              style: type.small.copyWith(
                                fontSize: look ? 13.5 : null,
                                fontWeight: look
                                    ? FontWeight.w500
                                    : FontWeight.w600,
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
        if (other != null) ...[const SizedBox(height: 8), other!],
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
    this.hint,
    this.title,
    this.names = const {},
  });

  /// The words shown for a label, where they differ from it.
  final Map<String, OptionLabel> names;

  /// Shown while nothing is picked, in place of "Select an option".
  final String? hint;

  /// The sheet title. The hint is used when this is empty.
  final String? title;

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
    title: title ?? hint,
    options: labels,
    labels: names,
    selected: selected,
    enabled: true,
    multiple: multiple,
    onTap: onPick,
    onSet: onSetMany,
    hint: hint,
  );
}

/// Long option list as one field: shows the answer, opens a searchable sheet.
/// Multiple choice keeps the picks as removable chips under the field.
class _OptionPicker extends StatelessWidget {
  const _OptionPicker({
    this.normalAlone = false,
    required this.questionId,
    this.title,
    required this.options,
    required this.selected,
    required this.enabled,
    required this.multiple,
    required this.onTap,
    this.onSet,
    this.labels = const {},
    this.hint,
  });

  /// "Normal" and the like can't stand beside another option: answers, not
  /// the options of a filter.
  final bool normalAlone;

  final String? hint;
  final String? title;

  final Map<String, OptionLabel> labels;
  final String questionId;
  final List<String> options;
  final Set<String> selected;
  final bool enabled;
  final bool multiple;
  final ValueChanged<String> onTap;
  final ValueChanged<Set<String>>? onSet;

  Future<void> _open(BuildContext context) async {
    await showNLSheet<void>(
      context,
      anchored: true,
      builder: (_) => _OptionPickerSheet(
        questionId: questionId,
        title: title,
        options: options,
        labels: labels,
        initial: selected,
        multiple: multiple,
        normalAlone: normalAlone,
        onTap: onTap,
        onSet: onSet,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final picked = [
      for (final o in options)
        if (selected.contains(o)) o,
    ];
    final hint =
        this.hint ??
        context.tr(multiple ? 'Select options' : 'Select an option');
    final text = multiple || picked.isEmpty
        ? hint
        : _optionText(context, labels, picked.first);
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
              color: NLSoftFields.of(context) ? c.background : c.field,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: NLSoftFields.of(context) ? c.border : c.fieldBorder,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: NLOwnText(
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
                          child: NLOwnText(
                            _optionText(context, labels, o),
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
    this.title,
    required this.options,
    required this.initial,
    required this.multiple,
    required this.onTap,
    this.normalAlone = false,
    this.onSet,
    this.labels = const {},
  });

  final bool normalAlone;
  final Map<String, OptionLabel> labels;
  final String questionId;
  final String? title;
  final List<String> options;
  final Set<String> initial;
  final bool multiple;
  final ValueChanged<String> onTap;
  final ValueChanged<Set<String>>? onSet;

  @override
  State<_OptionPickerSheet> createState() => _OptionPickerSheetState();
}

class _OptionPickerSheetState extends State<_OptionPickerSheet> {
  late Set<String> _selected = {...widget.initial};
  String _query = '';
  static const _rowHeight = 60.0;
  final _search = TextEditingController();

  /// The row that Enter picks, moved with the arrow keys; -1 = none yet.
  int _active = -1;

  void _move(int by, int count) {
    if (count == 0) return;
    setState(() => _active = (_active + by).clamp(0, count - 1));
    if (!_scroll.hasClients) return;
    final top = _active * _rowHeight;
    final view = _scroll.position.viewportDimension;
    if (top < _scroll.offset) {
      _scroll.jumpTo(top);
    } else if (top + _rowHeight > _scroll.offset + view) {
      _scroll.jumpTo(top + _rowHeight - view);
    }
  }

  /// Opens scrolled to the first picked option so the answer is in view.
  late final ScrollController _scroll = SheetScrollController(
    initialScrollOffset: () {
      final i = widget.options.indexWhere(widget.initial.contains);
      return i <= 2 ? 0.0 : (i - 2) * _rowHeight;
    }(),
  );

  @override
  void dispose() {
    _search.dispose();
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
      if (widget.normalAlone) {
        _selected = V4QuestionField.withOption(_selected, o);
      } else if (!_selected.remove(o)) {
        _selected.add(o);
      }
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
            // In both languages: "Egypt" and "مصر" find the same option.
            (widget.labels[o]?.en?.toLowerCase().contains(q) ?? false) ||
            (widget.labels[o]?.ar?.toLowerCase().contains(q) ?? false) ||
            context.tr(o).toLowerCase().contains(q))
          o,
    ];
    final media = MediaQuery.of(context);
    final title =
        widget.title ??
        context.tr(widget.multiple ? 'Select options' : 'Select an option');
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: media.size.height * 0.82),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: _SheetIntro(
                  icon: Icons.list_alt_rounded,
                  title: title,
                  subtitle: widget.multiple
                      ? context.tr('You can pick more than one')
                      : context.tr('Choose one answer'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                        _move(1, shown.length),
                    const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                        _move(-1, shown.length),
                  },
                  child: TextField(
                    key: ValueKey('picker-search-${widget.questionId}'),
                    controller: _search,
                    // A phone's keyboard would cover the list at once.
                    autofocus: context.isWideWindow,
                    onChanged: (t) => setState(() {
                      _query = t;
                      _active = t.trim().isEmpty ? -1 : 0;
                    }),
                    // Keeps the field active, for the next pick of several.
                    onEditingComplete: () {
                      if (_active >= 0 && _active < shown.length) {
                        _toggle(shown[_active]);
                      }
                    },
                    decoration: InputDecoration(
                      hintText: context.tr('Search'),
                      prefixIcon: Icon(Icons.search_rounded, color: c.muted),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: context.tr('Clear'),
                              onPressed: () {
                                _search.clear();
                                setState(() {
                                  _query = '';
                                  _active = -1;
                                });
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      filled: true,
                      fillColor: c.background,
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: c.hairline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: c.hairline),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: c.accent, width: 1.4),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 6),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    q.isEmpty
                        ? context.trCount('{n} options', shown.length)
                        : context
                              .tr('{n} of {total}')
                              .replaceAll('{n}', '${shown.length}')
                              .replaceAll(
                                '{total}',
                                '${widget.options.length}',
                              ),
                    style: type.small.copyWith(
                      color: c.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: shown.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 28,
                              color: c.muted,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              context.tr('No results'),
                              style: type.body.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scroll,
                        shrinkWrap: true,
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                        itemExtent: _rowHeight,
                        itemCount: shown.length,
                        itemBuilder: (_, i) {
                          final o = shown[i];
                          final on = _selected.contains(o);
                          final label = _optionText(context, widget.labels, o);
                          final mark = label.trim().isEmpty
                              ? '•'
                              : label.trim().characters.first.toUpperCase();
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Material(
                              color: on
                                  ? c.primary.withValues(alpha: 0.08)
                                  : i == _active
                                  ? c.segmentTrack
                                  : c.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: on
                                      ? c.primary.withValues(alpha: 0.28)
                                      : c.hairline,
                                ),
                              ),
                              child: InkWell(
                                key: ValueKey(
                                  'picker-option-${widget.questionId}-$o',
                                ),
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => _toggle(o),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 36,
                                        height: 36,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: on ? c.primary : c.surface,
                                          borderRadius: BorderRadius.circular(
                                            11,
                                          ),
                                          border: on
                                              ? null
                                              : Border.all(color: c.hairline),
                                        ),
                                        child: Text(
                                          mark,
                                          style: type.small.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: on ? c.onPrimary : c.accent,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: NLOwnText(
                                          label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: type.body.copyWith(
                                            color: c.text,
                                            fontWeight: on
                                                ? FontWeight.w600
                                                : FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                      if (on)
                                        Icon(
                                          Icons.check_circle_rounded,
                                          color: c.primary,
                                        )
                                      else
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          color: c.muted,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              if (widget.multiple)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: NLPrimaryButton(
                    key: ValueKey('picker-done-${widget.questionId}'),
                    label: context.tr('Done'),
                    icon: Icons.check_rounded,
                    arrow: false,
                    onPressed: () => Navigator.of(context).pop(),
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
    required this.futureDates,
    required this.birthDate,
  });

  final String label;
  final String questionId;
  final String? value;
  final bool enabled;
  final bool futureDates;
  final bool birthDate;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return NLDateField(
      key: ValueKey('date-$questionId-${value ?? ''}'),
      label: label,
      value: DateTime.tryParse(value ?? ''),
      enabled: enabled,
      lastDate: futureDates ? DateTime(now.year + 5) : null,
      birthDate: birthDate,
      onPicked: (day) => onChanged(DayFirstDate.stored(day)),
    );
  }
}

/// "2.1 mg/dL", "60 %", "70 · unit unknown", or the options' own words.
String readingText(
  BuildContext context,
  FormQuestion question,
  String value,
  ReadingUnit? unit,
) {
  if (question.readingType != null) {
    return [
      for (final part in value.split(', '))
        question.values.contains(part)
            ? _optionText(context, question.optionLabels, part)
            : part,
    ].join(', ');
  }
  final number = displayNumber(value);
  if (unit?.isUnknown ?? false) {
    return '$number · ${context.tr('unit unknown')}';
  }
  final shown = unit?.unit ?? question.unit;
  return shown == null ? number : '$number $shown';
}

/// Dated readings of a repeatable question (e.g. creatinine), latest
/// first, with "Add reading".
class _Readings extends StatelessWidget {
  const _Readings({
    required this.question,
    required this.readings,
    required this.enabled,
    required this.onChanged,
    this.units,
    this.onAddReading,
    this.onManage,
  });

  final VoidCallback? onManage;

  final FormQuestion question;
  final List<dynamic> readings;

  /// The unit of each entry of [readings]; null = the server does not say.
  final List<ReadingUnit>? units;
  final bool enabled;
  final ReadingAdder? onAddReading;

  /// The whole list with the new reading, and the units beside it.
  final void Function(List<Map<String, String>>, List<ReadingUnit>?) onChanged;

  /// How a reading is answered: from the options, as text or as a number.
  bool get _isChoice =>
      question.readingType == FormQuestionType.select ||
      question.readingType == FormQuestionType.multiple;
  bool get _isText => !_isChoice && question.keyboardType == 'text';

  ReadingUnit? _unitAt(int i) =>
      units != null && i < units!.length ? units![i] : null;

  List<({Map<String, String> row, ReadingUnit? unit})> get _rows => [
    for (final (i, r) in readings.indexed)
      if (r is Map)
        (
          row: {
            'timestamp': '${r['timestamp'] ?? ''}',
            'value': '${r['value'] ?? ''}',
          },
          unit: _unitAt(i),
        ),
  ];

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final saved = context.tr('Saved');
    final entry = await showNLSheet<_NewReading>(
      context,
      builder: (_) => _ReadingSheet(
        question: question,
        isChoice: _isChoice,
        isText: _isText,
        // Only a number is saved at once: that is what keeps its unit.
        save: _isChoice || _isText ? null : onAddReading,
      ),
    );
    if (entry == null) return;
    if (entry.saved) {
      messenger?.showSnackBar(SnackBar(content: Text(saved)));
      return;
    }
    final rows = _rows;
    onChanged(
      [
        for (final r in rows) r.row,
        {
          'timestamp':
              '${DayFirstDate.stored(entry.at.day)}'
              'T${entry.at.time ?? '00:00'}:00.000',
          'value': entry.value,
        },
      ],
      units == null
          ? null
          : [
              for (final r in rows) r.unit ?? const ReadingUnit(),
              ReadingUnit(
                unit: question.unit,
                status: question.unit == null ? null : UnitStatus.known,
              ),
            ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    // Newest first; the ones whose day is not known last.
    bool hasDay(({Map<String, String> row, ReadingUnit? unit}) r) =>
        ReadingMoment.isChosen(r.row['timestamp']) &&
        !(r.unit?.undated ?? false);
    final rows = _rows
      ..sort((a, b) {
        final x = hasDay(a), y = hasDay(b);
        return x == y
            ? b.row['timestamp']!.compareTo(a.row['timestamp']!)
            : (x ? -1 : 1);
      });
    final look = SectionFormLook.of(context);
    final action = look ? c.accent : c.primary;
    final actionStyle = !look
        ? null
        : TextButton.styleFrom(
            backgroundColor: c.accent.withValues(alpha: c.isDark ? .14 : .07),
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in rows)
          Container(
            margin: look ? const EdgeInsets.only(bottom: 6) : null,
            padding: look
                ? const EdgeInsets.symmetric(horizontal: 12, vertical: 9)
                : const EdgeInsets.only(bottom: 6),
            decoration: look
                ? BoxDecoration(
                    color: SectionFormLook.inset(c),
                    borderRadius: BorderRadius.circular(11),
                  )
                : null,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(
                  flex: look ? 1 : 0,
                  fit: look ? FlexFit.tight : FlexFit.loose,
                  child: Text(
                    !hasDay(r)
                        ? context.tr('Date unknown')
                        : ReadingMoment.stored(
                                r.row['timestamp']!,
                              )?.label(context) ??
                              r.row['timestamp']!,
                    style: type.small.copyWith(color: c.muted),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    readingText(context, question, r.row['value']!, r.unit),
                    textDirection: TextDirection.ltr,
                    textAlign: Directionality.of(context) == TextDirection.rtl
                        ? TextAlign.right
                        : TextAlign.left,
                    style: type.label.copyWith(
                      color: r.unit?.isUnknown ?? false ? c.warning : c.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (rows.isEmpty && look)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: SectionFormLook.inset(c),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.hairline),
            ),
            child: Row(
              children: [
                Icon(Icons.show_chart_rounded, size: 18, color: c.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('No readings yet'),
                    style: type.small.copyWith(color: c.muted),
                  ),
                ),
              ],
            ),
          )
        else if (rows.isEmpty)
          Text(
            context.tr('No readings yet'),
            style: type.small.copyWith(color: c.muted),
          ),
        if (enabled && look) const SizedBox(height: 8),
        if (enabled)
          Wrap(
            spacing: look ? 8 : 4,
            runSpacing: look ? 8 : 0,
            children: [
              TextButton.icon(
                key: ValueKey('add-reading-${question.id}'),
                onPressed: () => _add(context),
                style: actionStyle,
                icon: Icon(Icons.add_rounded, size: 18, color: action),
                label: Text(
                  context.tr('Add reading'),
                  style: type.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: action,
                  ),
                ),
              ),
              if (onManage != null && rows.isNotEmpty)
                TextButton.icon(
                  key: ValueKey('manage-readings-${question.id}'),
                  onPressed: onManage,
                  style: actionStyle,
                  icon: Icon(Icons.edit_outlined, size: 18, color: action),
                  label: Text(
                    context.tr('Correct or delete'),
                    style: type.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: action,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

/// What the reading sheet returns; [saved] once the server has it.
typedef _NewReading = ({String value, ReadingMoment at, bool saved});

/// One new reading: its value (number with unit, text or options) and date.
class _ReadingSheet extends StatefulWidget {
  const _ReadingSheet({
    required this.question,
    required this.isChoice,
    required this.isText,
    this.save,
  });

  final FormQuestion question;
  final bool isChoice;
  final bool isText;
  final ReadingAdder? save;

  @override
  State<_ReadingSheet> createState() => _ReadingSheetState();
}

class _ReadingSheetState extends State<_ReadingSheet> {
  String _text = '';
  String _other = '';
  Set<String> _picked = {};
  late String? _unit = widget.question.unit;
  ReadingMoment _at = ReadingMoment.today();
  bool _saving = false;
  String? _error;

  FormQuestion get _q => widget.question;

  /// The reading as it is stored: options joined, "Others" as its text.
  String get _value => widget.isChoice
      ? [
          for (final o in _q.values)
            if (_picked.contains(o))
              if (V4QuestionField.isOther(o) && _other.trim().isNotEmpty)
                _other.trim()
              else
                o,
        ].join(', ')
      : _text.trim();

  void _toggle(String option) => setState(() {
    if (_q.readingType == FormQuestionType.select) {
      _picked = _picked.contains(option) ? {} : {option};
    } else {
      _picked = V4QuestionField.withOption(_picked, option);
    }
  });

  /// A number lab takes a number only; the field says so.
  bool get _canAdd =>
      _value.isNotEmpty &&
      (widget.isChoice || widget.isText || NumberNormalizer.isReading(_value));

  Future<void> _submit() async {
    final value = _value;
    if (!_canAdd || _saving) return;
    final navigator = Navigator.of(context);
    final save = widget.save;
    if (save == null) {
      navigator.pop((value: value, at: _at, saved: false));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await save(value: value, at: _at, unit: _unit);
      if (mounted) navigator.pop((value: value, at: _at, saved: true));
    } catch (e) {
      if (!mounted) return;
      final offline =
          e is PatientApiException && e.failure == PatientApiFailure.offline;
      setState(() {
        _saving = false;
        _error = offline
            ? context.tr('Saving needs internet. Try again when connected.')
            : (e is PatientApiException ? e.message : null) ??
                  context.tr("Couldn't save. Try again.");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLOwnText(
            _q.question,
            style: context.nlType.label.copyWith(color: c.text),
          ),
          const SizedBox(height: 12),
          if (widget.isChoice) ...[
            _OptionPills(
              questionId: '${_q.id}-new',
              title: _q.question,
              options: _q.values,
              labels: _q.optionLabels,
              selected: _picked,
              enabled: !_saving,
              multiple: _q.readingType == FormQuestionType.multiple,
              onTap: _toggle,
              onSet: (next) => setState(() => _picked = next),
            ),
            if (_picked.any(V4QuestionField.isOther)) ...[
              const SizedBox(height: 8),
              NLTextField(
                key: ValueKey('other-text-${_q.id}-new'),
                label: context.tr('Other'),
                initialValue: _other,
                onChanged: (t) => setState(() => _other = t),
              ),
            ],
            const SizedBox(height: 12),
            ReadingMomentFields(
              moment: _at,
              enabled: !_saving,
              onChanged: (at) => setState(() => _at = at),
            ),
          ] else
            ReadingFields(
              id: '${_q.id}-new',
              isNumber: !widget.isText,
              range: _q.range,
              units: _q.units,
              unit: _unit,
              picksUnit: widget.save != null,
              moment: _at,
              autofocus: true,
              onValue: (text, unit) => setState(() {
                _text = text;
                _unit = unit;
                _error = null;
              }),
              onMoment: (at) => setState(() => _at = at),
              onSubmit: _submit,
            ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            NLNotice(
              key: const ValueKey('reading-error'),
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('reading-add'),
            icon: Icons.add_rounded,
            label: context.tr('Add reading'),
            loading: _saving,
            missing: [if (!_canAdd) context.tr('Value')],
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
