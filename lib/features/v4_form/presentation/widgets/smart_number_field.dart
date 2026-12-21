import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/number_normalizer.dart';
import '../../domain/number_range.dart';

/// Turns Arabic/Persian digits and comma decimals into `1.5` while typing.
class NormalizingNumberFormatter extends TextInputFormatter {
  const NormalizingNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalized = NumberNormalizer.normalize(newValue.text);
    if (normalized == newValue.text) return newValue;
    // Characters map one to one except removed spaces: keep the caret at the
    // same distance from the end.
    final fromEnd = newValue.text.length - newValue.selection.extentOffset;
    final offset = (normalized.length - fromEnd).clamp(0, normalized.length);
    return TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// v4 number question (spec 1.4): unit pill, "Normal …" hint, a warning for
/// an unlikely value (still saves) and the server's refusal for an
/// impossible one (422). Value, unit and range stay left-to-right in RTL.
class SmartNumberField extends StatefulWidget {
  const SmartNumberField({
    super.key,
    required this.questionId,
    required this.label,
    required this.range,
    required this.onChanged,
    this.initialValue,
    this.serverMessage,
    this.serverRefused = false,
    this.enabled = true,
  });

  final String questionId;
  final String label;
  final NumberRange range;
  final String? initialValue;

  /// Normalised text (`1.5`), as the server will store it.
  final ValueChanged<String> onChanged;

  /// From the last save: a warning (200 `warnings`) or a refusal (422).
  final String? serverMessage;
  final bool serverRefused;
  final bool enabled;

  @override
  State<SmartNumberField> createState() => _SmartNumberFieldState();
}

class _SmartNumberFieldState extends State<SmartNumberField> {
  late final TextEditingController _controller = TextEditingController(
    text: NumberNormalizer.normalize(widget.initialValue ?? ''),
  );
  RangeCheck _check = RangeCheck.ok;
  RangeCheck _reported = RangeCheck.ok;
  bool _editedSinceSave = false;

  @override
  void initState() {
    super.initState();
    _check = _checkFor(_controller.text);
  }

  @override
  void didUpdateWidget(SmartNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serverMessage != widget.serverMessage) {
      _editedSinceSave = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  RangeCheck _checkFor(String text) {
    final value = NumberNormalizer.parse(text);
    return value == null ? RangeCheck.ok : widget.range.check(value);
  }

  void _onChanged(String text) {
    final check = _checkFor(text);
    setState(() {
      _check = check;
      _editedSinceSave = true;
    });
    if ((check == RangeCheck.soft || check == RangeCheck.hard) &&
        check != _reported) {
      unawaited(AppAnalytics.track('value_out_of_range', {
        'kind': check == RangeCheck.hard ? 'hard' : 'soft',
        'question_code': widget.questionId,
      }));
    }
    _reported = check;
    widget.onChanged(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final unit = widget.range.unit;
    final hint = widget.range.normalHint;

    // Server feedback wins until the doctor edits the value again.
    final serverText = _editedSinceSave ? null : widget.serverMessage;
    final (String? message, bool danger) = switch (true) {
      _ when serverText != null => (serverText, widget.serverRefused),
      _ when _check == RangeCheck.hard => (
          context.tr('This value is not possible. Check it.'),
          true,
        ),
      _ when _check == RangeCheck.soft => (
          context.tr('Unlikely value. Check it before saving.'),
          false,
        ),
      _ => (null, false),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLTextField(
          key: ValueKey('smart-number-${widget.questionId}'),
          label: widget.label,
          controller: _controller,
          enabled: widget.enabled,
          ltr: true,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          inputFormatters: const [NormalizingNumberFormatter()],
          onChanged: _onChanged,
          suffixIcon: unit == null ? null : _UnitPill(unit: unit),
        ),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${context.tr('Normal')} $hint${unit == null ? '' : ' $unit'}',
                  key: ValueKey('smart-number-hint-${widget.questionId}'),
                  style: type.small.copyWith(color: c.muted),
                ),
              ),
            ),
          ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  danger
                      ? Icons.error_outline_rounded
                      : Icons.warning_amber_rounded,
                  size: 18,
                  color: danger ? c.danger : c.warning,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: NLOwnText(
                    message,
                    key: ValueKey('smart-number-message-${widget.questionId}'),
                    style: type.small.copyWith(
                      fontWeight: FontWeight.w500,
                      color: danger ? c.danger : c.warning,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _UnitPill extends StatelessWidget {
  const _UnitPill({required this.unit});

  final String unit;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Center(
        widthFactor: 1,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: c.segmentTrack,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            unit,
            textDirection: TextDirection.ltr,
            style: context.nlType.small.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.muted,
            ),
          ),
        ),
      ),
    );
  }
}
