import 'section_form_look.dart' show SectionFormLook;
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/sheet_scroll_controller.dart';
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
    this.onSubmitted,
    this.autofocus = false,
    this.showsNormal = true,
    this.textInputAction = TextInputAction.next,
  });

  /// Enter was pressed in the box.
  final VoidCallback? onSubmitted;
  final bool autofocus;

  /// The "Normal …" line under the box.
  final bool showsNormal;
  final TextInputAction textInputAction;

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

  /// The unit the number fits, when it is impossible in the chosen one: 88
  /// typed as mg/dL is a creatinine in µmol/L.
  String? get _likelyUnit {
    final value = NumberNormalizer.parse(_controller.text);
    if (value == null || _check != RangeCheck.hard) return null;
    final units = [
      if (widget.range.unit case final main?) UnitOption(unit: main),
      ...widget.units,
    ];
    for (final u in units) {
      final factor = u.unit == widget.range.unit ? 1 : u.factor;
      if (u.unit == _unit || factor == null) continue;
      final check = widget.range.check(value * factor.toDouble());
      if (check == RangeCheck.ok || check == RangeCheck.outsideNormal) {
        return u.unit;
      }
    }
    return null;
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
    final picked = await showNLSheet<String>(
      context,
      isScrollControlled: false,
      anchored: true,
      builder: (_) => _UnitSheet(
        questionId: widget.questionId,
        label: widget.label,
        units: _choices,
        selected: _unit,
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
    final likely = canPick ? _likelyUnit : null;
    final (String? message, bool danger) = switch (true) {
      _ when serverText != null => (serverText, widget.serverRefused),
      // Old answers in words stay as they are; only new typing is checked.
      _
          when _editedSinceSave &&
              !NumberNormalizer.isUnfinished(typed) &&
              !NumberNormalizer.isReading(typed) =>
        (context.tr('Enter a number, for example 1.5'), true),
      _
          when _check == RangeCheck.hard &&
              widget.range.wholeOnly &&
              (NumberNormalizer.parse(typed) ?? 0) % 1 != 0 =>
        (context.tr('Write a whole number.'), true),
      _
          when _check == RangeCheck.hard &&
              widget.range.looksFahrenheit(
                NumberNormalizer.parse(typed) ?? 0,
              ) =>
        (context.tr('Is it in °F? Write it in °C.'), true),
      _ when likely != null => (
        context.tr('Did you mean {unit}?').replaceAll('{unit}', likely),
        true,
      ),
      _ when _check == RangeCheck.hard => (
          context.tr('This value is not possible. Check it.'),
          true,
        ),
      _ when _check == RangeCheck.soft => (
          context.tr('Unusual value. Please check it.'),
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
          autofocus: widget.autofocus,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onSubmitted == null
              ? null
              : (_) => widget.onSubmitted!(),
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
        if (hint != null && widget.showsNormal)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${context.tr('Normal')} '
              '${context.ltr('$hint${mainUnit == null ? '' : ' $mainUnit'}')}',
              key: ValueKey('smart-number-hint-${widget.questionId}'),
              style: type.small.copyWith(
                fontSize: SectionFormLook.of(context) ? 12.5 : null,
                color: c.muted,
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
        if (likely != null && canPick)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: ValueKey('use-unit-${widget.questionId}'),
              onPressed: () => _setUnit(likely),
              icon: Icon(
                Icons.swap_horiz_rounded,
                size: 18,
                color: c.primary,
              ),
              label: Text(
                context.tr('Use {name}').replaceAll('{name}', likely),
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

/// The units a number can be typed in: a sheet with a head on phones, only
/// the units in the desktop dropdown. Pops with the picked one.
class _UnitSheet extends StatefulWidget {
  const _UnitSheet({
    required this.questionId,
    required this.label,
    required this.units,
    required this.selected,
  });

  final String questionId;

  /// What is measured, under the title.
  final String label;
  final List<String> units;

  /// Null while the unit is unknown.
  final String? selected;

  @override
  State<_UnitSheet> createState() => _UnitSheetState();
}

class _UnitSheetState extends State<_UnitSheet> {
  final _scroll = SheetScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desktop = context.isDesktopLayout;
    final label = widget.label.trim();
    return SafeArea(
      child: SingleChildScrollView(
        controller: _scroll,
        padding: desktop
            ? const EdgeInsets.fromLTRB(10, 0, 10, 10)
            : const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!desktop) ...[
              NLSheetHead(
                icon: Icons.straighten_rounded,
                title: context.tr('Choose the unit'),
                subtitle: label.isEmpty ? null : label,
              ),
              const SizedBox(height: 14),
            ],
            for (final (i, u) in widget.units.indexed) ...[
              if (i > 0) SizedBox(height: desktop ? 6 : 10),
              _UnitChoice(
                key: ValueKey('unit-option-${widget.questionId}-$u'),
                unit: u,
                selected: u == widget.selected,
                dense: desktop,
                onTap: () => Navigator.of(context).pop(u),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _UnitChoice extends StatelessWidget {
  const _UnitChoice({
    super.key,
    required this.unit,
    required this.selected,
    required this.dense,
    required this.onTap,
  });

  final String unit;
  final bool selected;
  final bool dense;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? c.accent.withValues(alpha: c.isDark ? .14 : .07)
            : SectionFormLook.inset(c),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dense ? 12 : 16),
          side: BorderSide(
            color: selected ? c.accent : c.border,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: dense ? 44 : 56),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: dense ? 12 : 16,
                vertical: 8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        unit,
                        textDirection: TextDirection.ltr,
                        style: context.nlType.label.copyWith(
                          fontSize: dense ? 14 : 16,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: c.text,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  NLRadioMark(selected: selected, size: dense ? 20 : 22),
                ],
              ),
            ),
          ),
        ),
      ),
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
    final look = SectionFormLook.of(context);
    final color = warn
        ? c.warning
        : look
        ? c.accent
        : c.muted;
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
              color: warn
                  ? c.warningFill
                  : look
                  ? c.accent.withValues(alpha: c.isDark ? .14 : .08)
                  : c.segmentTrack,
              borderRadius: BorderRadius.circular(look ? 8 : 999),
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
