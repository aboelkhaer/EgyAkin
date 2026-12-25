import 'package:egy_akin/app/shared/widgets/app_keys.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, tinted, text, danger }

enum AppButtonSize {
  /// 44px, the default.
  regular,

  /// 36px, for actions inside list and table rows.
  small;

  double get height =>
      this == AppButtonSize.small ? AppSize.controlSmall : AppSize.control;
}

/// Desktop button from the Components sheet. It is as wide as its label
/// unless [expand] is set (only for dialogs).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.tinted({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.tinted;

  final String label;

  /// `null` disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;

  /// Shows a spinner in place of the icon and ignores taps.
  final bool isLoading;
  final bool expand;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final small = size == AppButtonSize.small;
    final (Color bg, Color fg, Color? side) = switch (variant) {
      AppButtonVariant.primary => (
        _enabled ? t.primary : t.primaryDisabled,
        t.onPrimary,
        null,
      ),
      AppButtonVariant.secondary => (t.surface, t.ink, t.inputBorder),
      AppButtonVariant.tinted => (t.surface, t.primaryText, t.primaryBorder),
      AppButtonVariant.text => (Colors.transparent, t.primaryText, null),
      AppButtonVariant.danger => (t.surface, t.danger, t.dangerBorder),
    };
    final disabledOutline = !_enabled && variant != AppButtonVariant.primary;
    final foreground = disabledOutline ? fg.withValues(alpha: 0.45) : fg;

    final leading = isLoading
        ? SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : (icon == null ? null : Icon(icon, size: small ? 16 : 18));

    final button = TextButton(
      onPressed: _enabled ? onPressed : null,
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(Size(0, size.height)),
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(size.height)),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(
            horizontal: variant == AppButtonVariant.text || small ? 14 : 20,
          ),
        ),
        backgroundColor: WidgetStatePropertyAll(bg),
        // Primary: wine black shaded to the brand red, like NLPrimaryButton.
        backgroundBuilder: variant == AppButtonVariant.primary
            ? nlGradientBackground(
                context.nl.primaryGradient,
                radius: AppRadius.control,
              )
            : null,
        foregroundColor: WidgetStatePropertyAll(foreground),
        overlayColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed)
              ? (variant == AppButtonVariant.primary
                    ? Colors.black.withValues(alpha: 0.08)
                    : t.primarySoft.withValues(alpha: 0.6))
              : null,
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
            side: side == null ? BorderSide.none : BorderSide(color: side),
          ),
        ),
        // Merged onto the theme's label style so the button keeps the app
        // font (family and fallbacks) instead of the engine default.
        textStyle: WidgetStatePropertyAll(
          Theme.of(context).textTheme.labelLarge?.merge(
                small ? AppText.buttonSmall : AppText.button,
              ) ??
              (small ? AppText.buttonSmall : AppText.button),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        mouseCursor: WidgetStatePropertyAll(
          _enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        ),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 8)],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
    final sized = expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
    final danger = variant == AppButtonVariant.danger;
    if (!danger && variant != AppButtonVariant.primary) return sized;
    return MainAction(
      onPressed: _enabled ? onPressed : null,
      destructive: danger,
      child: sized,
    );
  }
}

/// Square 44px icon button with a border (notifications, more menu).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.showDot = false,
  });

  final IconData icon;

  /// Also the accessible label.
  final String tooltip;
  final VoidCallback? onPressed;

  /// Small red dot in the corner (unread items).
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: t.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: t.inputBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: SizedBox.square(
                dimension: AppSize.control,
                child: Icon(icon, size: 20, color: t.ink),
              ),
            ),
          ),
          if (showDot)
            PositionedDirectional(
              top: 9,
              end: 9,
              child: IgnorePointer(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: t.danger,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
