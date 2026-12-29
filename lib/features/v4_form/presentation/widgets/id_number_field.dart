import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/services.dart';

import '../../../../exports.dart';
import '../../../v4_patient_api/patient_api_models.dart';
import 'latin_digits_formatter.dart';

/// A national ID, phone or other number of a known length. It takes digits
/// only and no more than [maxLength]; when the length is exact it counts
/// them ("5 / 14"). A short number is named once the doctor leaves the
/// field, a wrong one as soon as it is complete.
class IdNumberField extends StatefulWidget {
  const IdNumberField({
    super.key,
    required this.label,
    required this.minLength,
    required this.maxLength,
    required this.onChanged,
    this.isValid,
    this.invalidText,
    this.error,
    this.digitsOnly = true,
    this.required = false,
    this.controller,
    this.initialValue,
    this.keyboardType = TextInputType.number,
    this.suffixIcon,
    this.enabled = true,
    this.autofocus = false,
    this.icon,
  });

  /// The rules of [type], which come from the server.
  factory IdNumberField.of(
    IdentifierType type, {
    Key? key,
    required String label,
    required ValueChanged<String> onChanged,
    String? error,
    bool required = false,
    String? initialValue,
    Widget? suffixIcon,
    bool enabled = true,
    bool autofocus = false,
    IconData? icon,
  }) {
    final letters = type.key == IdentifierType.passportKey;
    return IdNumberField(
      key: key,
      label: label,
      minLength: type.minLength,
      maxLength: type.maxLength,
      isValid: type.isComplete,
      invalidText: type.key == IdentifierType.nationalIdKey
          ? wrongNationalId
          : null,
      error: error,
      digitsOnly: !letters,
      required: required,
      initialValue: initialValue,
      keyboardType: letters
          ? TextInputType.text
          : type.key == IdentifierType.phoneKey
          ? TextInputType.phone
          : TextInputType.number,
      suffixIcon: suffixIcon,
      enabled: enabled,
      autofocus: autofocus,
      icon: icon,
      onChanged: onChanged,
    );
  }

  static const wrongNationalId =
      "This ID isn't right. Check the birth date digits.";

  final String label;
  final int? minLength;
  final int? maxLength;
  final ValueChanged<String> onChanged;

  /// Whether a number of the right length is a right one.
  final bool Function(String value)? isValid;

  /// Not translated yet. Default: "This number is not correct. Check it."
  final String? invalidText;

  /// What the server said about the number; shown before anything else.
  final String? error;

  /// False: letters too (passport).
  final bool digitsOnly;
  final bool required;
  final TextEditingController? controller;
  final String? initialValue;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final bool enabled;
  final bool autofocus;

  /// A quiet icon at the start of the box.
  final IconData? icon;

  @override
  State<IdNumberField> createState() => _IdNumberFieldState();
}

class _IdNumberFieldState extends State<IdNumberField> {
  TextEditingController? _own;
  final FocusNode _focus = FocusNode();

  /// The doctor was in the field and left it.
  bool _left = false;

  TextEditingController get _controller =>
      widget.controller ??
      (_own ??= TextEditingController(text: widget.initialValue ?? ''));

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (mounted) setState(() => _left = !_focus.hasFocus);
  }

  @override
  void dispose() {
    _focus.dispose();
    _own?.dispose();
    super.dispose();
  }

  bool get _exact =>
      widget.digitsOnly &&
      widget.minLength != null &&
      widget.minLength == widget.maxLength;

  String? _message(BuildContext context, String text) {
    if (widget.error != null) return widget.error;
    if (text.isEmpty) return null;
    final min = widget.minLength;
    if (widget.digitsOnly && min != null && text.length < min) {
      if (!_left) return null;
      return context
          .tr(
            _exact
                ? 'Enter the full number ({count} digits). You typed {typed}.'
                : 'This number is too short. It has at least {count} digits.',
          )
          .replaceAll('{count}', '$min')
          .replaceAll('{typed}', '${text.length}');
    }
    if (!_exact && !_left) return null;
    if (widget.isValid?.call(text) ?? true) return null;
    return context.tr(
      widget.invalidText ?? 'This number is not correct. Check it.',
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _controller,
    builder: (context, value, _) {
      final text = value.text;
      final message = _message(context, text);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLTextField(
            label: widget.label,
            required: widget.required,
            controller: _controller,
            focusNode: _focus,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            ltr: true,
            keyboardType: widget.keyboardType,
            enableSuggestions: false,
            inputFormatters: [
              if (widget.digitsOnly) const LatinDigitsFormatter(),
              if (widget.maxLength != null)
                LengthLimitingTextInputFormatter(widget.maxLength),
            ],
            onChanged: widget.onChanged,
            suffixIcon: widget.suffixIcon,
            icon: widget.icon,
            trailing: _exact && text.isNotEmpty
                ? _Count(
                    typed: text.length,
                    of: widget.maxLength!,
                    good: message == null && text.length == widget.maxLength,
                  )
                : null,
          ),
          if (message != null)
            NLFieldMessage(
              key: const ValueKey('id-number-message'),
              text: message,
            ),
        ],
      );
    },
  );
}

/// "5 / 14" at the end of the label row, with a tick once it is all there.
class _Count extends StatelessWidget {
  const _Count({required this.typed, required this.of, required this.good});

  final int typed;
  final int of;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final color = good ? c.success : c.muted;
    return Row(
      key: const ValueKey('id-number-count'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (good) ...[
          Icon(Icons.check_circle_rounded, size: 16, color: color),
          const SizedBox(width: 4),
        ],
        Text(
          '$typed / $of',
          textDirection: TextDirection.ltr,
          style: context.nlType.small.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
