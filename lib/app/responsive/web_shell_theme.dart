import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Desktop/web chrome: denser controls, floating snackbars, pointer cursors.
class WebShellTheme extends StatelessWidget {
  const WebShellTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!context.isWideWindow) return child;
    final theme = Theme.of(context);
    final desktop = context.isDesktopLayout;
    final t = context.tokens;
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: color),
    );
    return Theme(
      data: theme.copyWith(
        visualDensity: kIsWeb
            ? VisualDensity.comfortable
            : VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        snackBarTheme: theme.snackBarTheme.copyWith(
          behavior: SnackBarBehavior.floating,
          width: 480,
        ),
        tooltipTheme: theme.tooltipTheme.copyWith(
          waitDuration: const Duration(milliseconds: 400),
        ),
        scrollbarTheme: theme.scrollbarTheme.copyWith(
          thickness: const WidgetStatePropertyAll(8),
          radius: const Radius.circular(8),
          thumbVisibility: const WidgetStatePropertyAll(true),
        ),
        // Desktop (≥ 900px): fields and buttons from the design tokens.
        inputDecorationTheme: desktop
            ? theme.inputDecorationTheme.copyWith(
                isDense: true,
                filled: true,
                fillColor: t.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                hintStyle: AppText.body.copyWith(color: t.muted),
                errorStyle: AppText.caption.copyWith(color: t.danger),
                border: outline(t.inputBorder),
                enabledBorder: outline(t.inputBorder),
                disabledBorder: outline(t.border),
                focusedBorder: outline(t.primary),
                errorBorder: outline(t.danger),
                focusedErrorBorder: outline(t.danger),
              )
            : theme.inputDecorationTheme,
        elevatedButtonTheme: desktop
            ? ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  backgroundColor: t.primary,
                  foregroundColor: t.onPrimary,
                  disabledBackgroundColor: t.primaryDisabled,
                  disabledForegroundColor: t.onPrimary,
                  elevation: 0,
                  minimumSize: const Size(0, AppSize.control),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  textStyle: AppText.button,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                ),
              )
            : theme.elevatedButtonTheme,
      ),
      child: child,
    );
  }
}
