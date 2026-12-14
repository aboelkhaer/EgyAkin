import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:flutter/material.dart';

/// Form dropdown with the desktop field look: 44px, token colours.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.items,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    this.hint,
    this.validator,
  });

  final List<T> items;

  /// Shown as empty when it is not one of [items].
  final T? value;
  final String Function(T item) labelOf;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final text = AppText.body.copyWith(height: 1.2, color: t.ink);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: color),
    );
    return DropdownButtonFormField<T>(
      initialValue: items.contains(value) ? value : null,
      isExpanded: true,
      isDense: true,
      hint: hint == null
          ? null
          : Text(hint!, style: text.copyWith(color: t.muted)),
      items: [
        for (final item in items)
          DropdownMenuItem<T>(
            value: item,
            child: Text(
              labelOf(item),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: onChanged,
      validator: validator,
      style: text,
      dropdownColor: t.surface,
      borderRadius: BorderRadius.circular(AppRadius.control),
      menuMaxHeight: 320,
      icon: Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: t.muted),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: t.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        constraints: const BoxConstraints(minHeight: AppSize.control),
        border: border(t.inputBorder),
        enabledBorder: border(t.inputBorder),
        focusedBorder: border(t.primary),
        errorBorder: border(t.danger),
        focusedErrorBorder: border(t.danger),
        errorStyle: AppText.caption.copyWith(color: t.danger),
      ),
    );
  }
}
