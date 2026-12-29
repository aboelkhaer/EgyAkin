import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../new_look_theme.dart';
import 'nl_required.dart';

/// Gives every field below it the soft look of [NLTextField.soft].
class NLSoftFields extends InheritedWidget {
  const NLSoftFields({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NLSoftFields>() != null;

  @override
  bool updateShouldNotify(NLSoftFields oldWidget) => false;
}

/// Labelled text field of the new look: 50 tall, 10 corners, accent ring
/// on focus, danger border and an error line with an icon.
///
/// Validation is whatever [validator] the screen passes: this widget only
/// draws it.
class NLTextField extends StatefulWidget {
  const NLTextField({
    super.key,
    required this.label,
    this.required = false,
    this.trailing,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.onToggleObscure,
    this.showObscureToggle = false,
    this.readOnly = false,
    this.enabled = true,
    this.inputFormatters,
    this.onTap,
    this.hint,
    this.ltr = false,
    this.autovalidateMode,
    this.fieldKey,
    this.suffixIcon,
    this.focusNode,
    this.autofillHints,
    this.enableSuggestions = true,
    this.onFieldSubmitted,
    this.autofocus = false,
    this.reserveError = false,
    this.below,
    this.icon,
    this.soft = false,
  });

  final String label;

  /// A quiet icon at the start of the box.
  final IconData? icon;

  /// A tinted box with rounder corners.
  final bool soft;

  /// Keeps the place of one error line under the field, so nothing below
  /// jumps when it comes.
  final bool reserveError;

  /// A line in that place while the field itself has no error.
  final Widget? below;

  /// Draws a red star after the label. Only a mark: the form decides what
  /// it needs.
  final bool required;

  /// Widget at the end of the label row (e.g. "Forgot it?").
  final Widget? trailing;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;

  /// Eye button. When null and [showObscureToggle] is set, the field keeps
  /// its own visibility state.
  final VoidCallback? onToggleObscure;
  final bool showObscureToggle;
  final bool readOnly;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;
  final VoidCallback? onTap;
  final String? hint;

  /// Email, phone and numbers stay left-to-right in Arabic.
  final bool ltr;
  final AutovalidateMode? autovalidateMode;
  final GlobalKey<FormFieldState<String>>? fieldKey;
  final Widget? suffixIcon;
  final FocusNode? focusNode;
  final Iterable<String>? autofillHints;
  final bool enableSuggestions;
  final ValueChanged<String>? onFieldSubmitted;
  final bool autofocus;

  @override
  State<NLTextField> createState() => _NLTextFieldState();
}

class _NLTextFieldState extends State<NLTextField> {
  bool? _localObscure;

  bool get _obscure => widget.onToggleObscure != null
      ? widget.obscureText
      : (_localObscure ?? widget.obscureText);

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final soft = widget.soft || NLSoftFields.of(context);
    final type = context.nlType;
    final radius = BorderRadius.circular(soft ? 12 : NewLookMetrics.radius);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color),
        );

    Widget? suffix = widget.suffixIcon;
    if (suffix == null &&
        (widget.onToggleObscure != null || widget.showObscureToggle)) {
      // Keep the eye out of Tab order so email → password stays one Tab.
      suffix = ExcludeFocus(
        child: IconButton(
          tooltip: context.tr(_obscure ? 'Show password' : 'Hide password'),
          onPressed: widget.onToggleObscure ??
              () => setState(() => _localObscure = !_obscure),
          icon: Icon(
            _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            size: 20,
            color: c.muted,
          ),
        ),
      );
    }

    final inputStyle = type.body.copyWith(
      height: 1.3,
      color: widget.enabled ? c.text : c.muted,
    );

    final field = TextFormField(
      key: widget.fieldKey,
      controller: widget.controller,
      initialValue: widget.controller == null ? widget.initialValue : null,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      obscureText: _obscure,
      enableSuggestions: widget.enableSuggestions && !_obscure,
      autocorrect: !_obscure && widget.enableSuggestions,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      inputFormatters: widget.inputFormatters,
      onTap: widget.onTap,
      onFieldSubmitted: widget.onFieldSubmitted,
      autofillHints: widget.autofillHints,
      textDirection: widget.ltr ? TextDirection.ltr : null,
      style: inputStyle,
      cursorColor: c.accent,
      errorBuilder: (context, error) => NLFieldMessage(text: error),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: soft ? c.background : c.field,
        hintText: widget.hint,
        hintStyle: inputStyle.copyWith(
          color: c.muted,
          fontSize: soft ? 14 : null,
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: soft ? 12 : 14,
          vertical: 14.5,
        ),
        constraints: const BoxConstraints(minHeight: NewLookMetrics.fieldHeight),
        prefixIcon: widget.icon == null
            ? null
            : Icon(widget.icon, size: 19, color: c.muted),
        prefixIconConstraints: widget.icon == null
            ? null
            : const BoxConstraints(minWidth: 42, minHeight: 44),
        suffixIcon: suffix,
        suffixIconConstraints:
            const BoxConstraints(minWidth: 44, minHeight: 44),
        helper: widget.below ??
            (widget.reserveError ? const NLFieldMessageSpace() : null),
        border: border(soft ? c.border : c.fieldBorder),
        enabledBorder: border(soft ? c.border : c.fieldBorder),
        disabledBorder: border(c.border),
        focusedBorder: _RingBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: context.nlFocus),
          ring: context.nlFocus.withValues(alpha: .2),
        ),
        errorBorder: border(c.danger),
        focusedErrorBorder: _RingBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: c.danger),
          ring: c.danger.withValues(alpha: .2),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // No label and nothing at its end: no empty row above the field.
        if (widget.label.isNotEmpty || widget.trailing != null) ...[
          Row(
            children: [
              Expanded(
                child: NLFieldLabel(widget.label, required: widget.required),
              ),
              if (widget.trailing != null) widget.trailing!,
            ],
          ),
          const SizedBox(height: 6),
        ],
        field,
      ],
    );
  }
}

/// The field's border with a soft ring around it. Drawn by the border itself,
/// so it stays around the box and leaves out the line under it.
class _RingBorder extends OutlineInputBorder {
  const _RingBorder({
    super.borderRadius,
    super.borderSide,
    required this.ring,
  });

  final Color ring;

  static const double _width = 3;

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    canvas.drawRRect(
      borderRadius
          .resolve(textDirection)
          .toRRect(rect)
          .inflate(_width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _width
        ..color = ring,
    );
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
  }

  @override
  bool operator ==(Object other) =>
      super == other && other is _RingBorder && other.ring == ring;

  @override
  int get hashCode => Object.hash(super.hashCode, ring);
}

/// The empty place of one [NLFieldMessage].
class NLFieldMessageSpace extends StatelessWidget {
  const NLFieldMessageSpace({super.key});

  @override
  Widget build(BuildContext context) => const Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: NLFieldMessage(text: ' '),
      );
}

/// Error (or other status) line under a field: icon + text in danger color.
class NLFieldMessage extends StatelessWidget {
  const NLFieldMessage({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Semantics(
        liveRegion: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                icon ?? Icons.error_outline_rounded,
                size: 18,
                color: c.danger,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: context.nlType.small
                    .copyWith(fontWeight: FontWeight.w500, color: c.danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
