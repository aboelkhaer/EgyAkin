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
      ),
      child: child,
    );
  }
}
