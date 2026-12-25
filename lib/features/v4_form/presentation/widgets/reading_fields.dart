import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/form_models.dart' show UnitOption;
import '../../domain/number_range.dart';
import '../../domain/reading_moment.dart';
import 'smart_number_field.dart';

/// The boxes of one reading, the same to add one and to correct one: its
/// value with the unit and the normal range, its day and, when known, its
/// time.
class ReadingFields extends StatelessWidget {
  const ReadingFields({
    super.key,
    required this.id,
    required this.moment,
    required this.onValue,
    required this.onMoment,
    this.isNumber = true,
    this.range = const NumberRange(),
    this.units = const [],
    this.unit,
    this.unitUnknown = false,
    this.initialValue,
    this.serverMessage,
    this.onSubmit,
    this.autofocus = false,
    this.enabled = true,
    this.picksUnit = true,
  });

  /// Names the value box: `smart-number-{id}`, or `reading-text` for words.
  final String id;

  /// False for a finding written in words.
  final bool isNumber;
  final NumberRange range;
  final List<UnitOption> units;
  final String? unit;
  final bool unitUnknown;
  final String? initialValue;

  /// Why the server refused the value, until it is typed again.
  final String? serverMessage;

  /// Null: saved without a date.
  final ReadingMoment? moment;
  final void Function(String text, String? unit) onValue;
  final ValueChanged<ReadingMoment> onMoment;

  /// Enter in the value box.
  final VoidCallback? onSubmit;
  final bool autofocus;
  final bool enabled;

  /// False while the unit can't be kept with the value: the main one only.
  final bool picksUnit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (isNumber)
        SmartNumberField(
          questionId: id,
          label: context.tr('Value'),
          required: true,
          range: range,
          units: units,
          initialValue: initialValue,
          unit: unit,
          unitUnknown: unitUnknown,
          enabled: enabled,
          autofocus: autofocus,
          serverMessage: serverMessage,
          serverRefused: serverMessage != null,
          textInputAction: TextInputAction.done,
          onSubmitted: onSubmit,
          onChanged: picksUnit ? null : (t) => onValue(t, unit),
          onEntry: picksUnit ? onValue : null,
        )
      else
        NLTextField(
          key: const ValueKey('reading-text'),
          label: context.tr('Value'),
          required: true,
          initialValue: initialValue,
          enabled: enabled,
          autofocus: autofocus,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: onSubmit == null ? null : (_) => onSubmit!(),
          onChanged: (t) => onValue(t, unit),
        ),
      const SizedBox(height: 12),
      ReadingMomentFields(
        moment: moment,
        onChanged: onMoment,
        enabled: enabled,
      ),
    ],
  );
}

/// The day of a reading and, beside it, its time when it is known.
class ReadingMomentFields extends StatelessWidget {
  const ReadingMomentFields({
    super.key,
    required this.moment,
    required this.onChanged,
    this.enabled = true,
  });

  final ReadingMoment? moment;
  final ValueChanged<ReadingMoment> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final at = moment;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: NLDateField(
            key: const ValueKey('reading-date'),
            label: context.tr('Date'),
            value: at?.day,
            enabled: enabled,
            onPicked: (day) =>
                onChanged(at?.onDay(day) ?? ReadingMoment(day)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: NLTimeField(
            key: const ValueKey('reading-time'),
            label: context.tr('Time (optional)'),
            value: at?.time,
            enabled: enabled && at != null,
            onPicked: (time) => onChanged(at!.atTime(time)),
          ),
        ),
      ],
    );
  }
}
