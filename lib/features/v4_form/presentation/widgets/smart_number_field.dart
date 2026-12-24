import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/form_models.dart' show UnitOption;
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
    this.required = false,
    this.onChanged,
    this.initialValue,
    this.serverMessage,
    this.serverRefused = false,
    this.enabled = true,
    this.units = const [],
    this.unit,
    this.unitUnknown = false,
    this.onEntry,
  });

  /// The units the number can be typed in; the doctor picks when there is
  /// more than one and [onEntry] takes the choice.
  final List<UnitOption> units;

  /// The unit [initialValue] is in; null = the main one.
  final String? unit;

  /// The value was saved without a unit: never shown in the main one.
  final bool unitUnknown;

  /// The number and the unit it is in, whenever either changes; the unit is
  /// null while it is unknown. Without it the unit can't be chosen.
  final void Function(String text, String? unit)? onEntry;

  final String questionId;
  final String label;

  /// Draws the red star after the label.
  final bool required;
  final NumberRange range;
  final String? initialValue;

  /// Normalised text (`1.5`), as the server will store it.
  final ValueChanged<String>? onChanged;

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

  /// Null while the unit is unknown.
  late String? _unit = widget.unitUnknown
      ? null
      : widget.unit ?? widget.range.unit;

  List<String> get _choices {
    final out = UnitOption.choices(widget.range.unit, widget.units);
    final own = widget.unit;
    // A stored unit the list no longer has stays one of the choices.
    return own == null || out.contains(own) ? out : [...out, own];
  }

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
    var changed = false;
    // While the field is empty the picked unit waits for the next number.
    if ((widget.initialValue ?? '').isNotEmpty &&
        (oldWidget.unit != widget.unit ||
            oldWidget.unitUnknown != widget.unitUnknown)) {
      _unit = widget.unitUnknown ? null : widget.unit ?? widget.range.unit;
      changed = true;
    }
    // A save can store the number in the main unit: 176.8 µmol/L comes back
    // as 2 mg/dL, and the typed number must not stay beside the new unit.
    final next = NumberNormalizer.normalize(widget.initialValue ?? '');
    if (oldWidget.initialValue != widget.initialValue &&
        next != NumberNormalizer.normalize(_controller.text)) {
      _controller.text = next;
      changed = true;
    }
    if (changed) _check = _checkFor(_controller.text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  RangeCheck _checkFor(String text) {
    final value = NumberNormalizer.parse(text);
    final factor = _factor;
    return value == null || factor == null
        ? RangeCheck.ok
        : widget.range.check(value * factor);
  }

  /// To the unit of [SmartNumberField.range]; null = not comparable.
  num? get _factor {
    if (_unit == widget.range.unit) return 1;
    return widget.units.where((u) => u.unit == _unit).firstOrNull?.factor;
  }

  void _setUnit(String unit) {
    setState(() {
      _unit = unit;
      _check = _checkFor(_controller.text);
      _editedSinceSave = true;
    });
    widget.onEntry?.call(_controller.text, unit);
  }

  Future<void> _pickUnit(BuildContext context) async {
    final c = context.nl;
    final picked = await showNLSheet<String>(
      context,
      isScrollControlled: false,
      anchored: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final u in _choices)
                ListTile(
                  key: ValueKey('unit-option-${widget.questionId}-$u'),
                  title: Text(
                    u,
                    textDirection: TextDirection.ltr,
                    style: sheetContext.nlType.body.copyWith(color: c.text),
                  ),
                  trailing: u == _unit
                      ? Icon(Icons.check, color: c.primary)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(u),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) _setUnit(picked);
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
    // An emptied field starts again in the main unit.
    if (text.isEmpty && _unit == null) _unit = widget.range.unit;
    widget.onChanged?.call(text);
    widget.onEntry?.call(text, _unit);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final mainUnit = widget.range.unit;
    final canPick =
        widget.enabled && widget.onEntry != null && _choices.length > 1;
    final unknown = _unit == null && mainUnit != null;
    final hint = widget.range.normalHint;

    // Server feedback wins until the doctor edits the value again.
    final serverText = _editedSinceSave ? null : widget.serverMessage;
    final typed = _controller.text;
    final (String? message, bool danger) = switch (true) {
      _ when serverText != null => (serverText, widget.serverRefused),
      // Old answers in words stay as they are; only new typing is checked.
      _
          when _editedSinceSave &&
              !NumberNormalizer.isUnfinished(typed) &&
              !NumberNormalizer.isReading(typed) =>
        (context.tr('Enter a number, for example 1.5'), true),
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
          required: widget.required,
          controller: _controller,
          enabled: widget.enabled,
          ltr: true,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          inputFormatters: const [NormalizingNumberFormatter()],
          onChanged: _onChanged,
          suffixIcon: mainUnit == null
              ? null
              : Builder(
                  builder: (context) => _UnitPill(
                    key: ValueKey('unit-${widget.questionId}'),
                    unit: _unit ?? context.tr('Unit?'),
                    warn: unknown,
                    onTap: canPick ? () => _pickUnit(context) : null,
                  ),
                ),
        ),
        if (unknown)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              context.tr(
                canPick ? 'Unit unknown. Choose the unit.' : 'Unit unknown',
              ),
              key: ValueKey('unit-unknown-${widget.questionId}'),
              style: type.small.copyWith(
                fontWeight: FontWeight.w500,
                color: c.warning,
              ),
            ),
          ),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${context.tr('Normal')} $hint${mainUnit == null ? '' : ' $mainUnit'}',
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
  const _UnitPill({
    super.key,
    required this.unit,
    this.warn = false,
    this.onTap,
  });

  final String unit;

  /// The unit is unknown.
  final bool warn;

  /// Opens the choice of units; null = one unit only.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final color = warn ? c.warning : c.muted;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: Center(
        widthFactor: 1,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: warn ? c.warningFill : c.segmentTrack,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.ltr,
              children: [
                Text(
                  unit,
                  textDirection: TextDirection.ltr,
                  style: context.nlType.small.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    size: 18,
                    color: color,
                    semanticLabel: context.tr('Unit'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
