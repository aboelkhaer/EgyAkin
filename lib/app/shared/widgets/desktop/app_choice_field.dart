import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:flutter/material.dart';

/// Which control a question with options uses on desktop.
abstract final class AppChoiceRules {
  /// Selects with up to this many options show as segmented buttons; more
  /// options keep the dropdown.
  static const int maxSegmentedOptions = 3;

  static bool useSegmented(int optionCount) =>
      optionCount >= 2 && optionCount <= maxSegmentedOptions;
}

/// Field label with an optional red star, and the error line under the
/// field.
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel({
    super.key,
    required this.label,
    required this.child,
    this.isRequired = false,
    this.errorText,
    this.helperText,
  });

  final String label;
  final bool isRequired;
  final String? errorText;
  final String? helperText;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            children: [
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: t.danger),
                ),
            ],
          ),
          style: AppText.secondary.copyWith(
            color: t.inkSoft,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        child,
        if (errorText != null && errorText!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(errorText!, style: AppText.caption.copyWith(color: t.danger)),
        ] else if (helperText != null && helperText!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(helperText!, style: AppText.caption.copyWith(color: t.muted)),
        ],
      ],
    );
  }
}

/// Single choice shown as equal-width buttons (for 2 or 3 options). Tapping
/// the selected option again clears it when [allowDeselect] is set.
class AppSegmentedChoice extends StatelessWidget {
  const AppSegmentedChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.allowDeselect = false,
    this.enabled = true,
    this.hasError = false,
  });

  final List<String> options;
  final String? selected;
  final ValueChanged<String?> onChanged;
  final bool allowDeselect;
  final bool enabled;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpace.sm),
          Expanded(
            child: _ChoiceButton(
              label: options[i],
              selected: options[i] == selected,
              enabled: enabled,
              errorBorder: hasError ? t.danger : null,
              height: AppSize.control,
              shape: BorderRadius.circular(AppRadius.control),
              onTap: () {
                final isOn = options[i] == selected;
                if (isOn && !allowDeselect) return;
                onChanged(isOn ? null : options[i]);
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// Multiple choice shown as wrapping chips.
class AppChipsChoice extends StatelessWidget {
  const AppChipsChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggle,
    this.enabled = true,
    this.hasError = false,
  });

  final List<String> options;
  final Set<String> selected;

  /// Called with the option and whether it is now selected.
  final void Function(String option, bool isSelected) onToggle;
  final bool enabled;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final option in options)
          _ChoiceButton(
            label: option,
            selected: selected.contains(option),
            enabled: enabled,
            errorBorder: hasError ? t.danger : null,
            height: 40,
            shape: BorderRadius.circular(AppRadius.pill),
            fontSize: 14,
            onTap: () => onToggle(option, !selected.contains(option)),
          ),
      ],
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.height,
    required this.shape,
    required this.onTap,
    this.errorBorder,
    this.fontSize = 15,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final double height;
  final BorderRadius shape;
  final VoidCallback onTap;
  final Color? errorBorder;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final border = selected ? t.primary : (errorBorder ?? t.inputBorder);
    return Semantics(
      selected: selected,
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          color: selected ? t.primarySoft : t.surface,
          shape: RoundedRectangleBorder(
            borderRadius: shape,
            side: BorderSide(color: border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            hoverColor: t.rowHover,
            child: Container(
              height: height,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? t.primaryText : t.inkSoft,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
