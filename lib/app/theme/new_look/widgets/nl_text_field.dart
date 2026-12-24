import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../new_look_theme.dart';
import 'nl_required.dart';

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
  });

  final String label;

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
  FocusNode? _ownFocus;
  bool _focused = false;
  bool? _localObscure;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(covariant NLTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_onFocus);
      _focus.addListener(_onFocus);
    }
  }

  void _onFocus() {
    if (mounted && _focused != _focus.hasFocus) {
      setState(() => _focused = _focus.hasFocus);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    super.dispose();
  }

  bool get _obscure => widget.onToggleObscure != null
      ? widget.obscureText
      : (_localObscure ?? widget.obscureText);

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final radius = BorderRadius.circular(NewLookMetrics.radius);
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
      focusNode: _focus,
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
        fillColor: c.field,
        hintText: widget.hint,
        hintStyle: inputStyle.copyWith(color: c.muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14.5),
        constraints: const BoxConstraints(minHeight: NewLookMetrics.fieldHeight),
        suffixIcon: suffix,
        suffixIconConstraints:
            const BoxConstraints(minWidth: 44, minHeight: 44),
        border: border(c.fieldBorder),
        enabledBorder: border(c.fieldBorder),
        disabledBorder: border(c.border),
        focusedBorder: border(context.nlFocus),
        errorBorder: border(c.danger),
        focusedErrorBorder: border(c.danger),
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
        AnimatedContainer(
          duration: NewLookMetrics.reduceMotion(context)
              ? Duration.zero
              : NewLookMetrics.tap,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: _focused
                ? [
                    BoxShadow(
                      color: context.nlFocus.withValues(alpha: .2),
                      spreadRadius: 3,
                    ),
                  ]
                : const [],
          ),
          child: field,
        ),
      ],
    );
  }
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
