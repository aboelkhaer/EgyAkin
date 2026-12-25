import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/services/localization_service.dart';
import 'package:flutter/material.dart';

/// Shown in place of a part of the screen that could not be drawn, instead of
/// Flutter's plain grey box (release builds; see `main()`).
///
/// It can stand anywhere, from a whole page to one small cell, so it leans on
/// nothing above it: no theme, text direction, Material or size.
class FailedPart extends StatelessWidget {
  const FailedPart({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurface.withValues(alpha: 0.7);
    // Without a Scaffold above, the page itself failed and its back button
    // with it.
    final isWholePage =
        Scaffold.maybeOf(context) == null &&
        (ModalRoute.canPopOf(context) ?? false);
    final words = LocalizationService.instance;
    return Directionality(
      textDirection: words.textDirection,
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          // One line that shrinks where there is little room.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded, size: 28, color: color),
                  const SizedBox(height: 8),
                  Text(
                    words.translate('Something went wrong.'),
                    style: TextStyle(
                      fontFamily: theme.textTheme.bodyMedium?.fontFamily,
                      fontSize: 14,
                      color: color,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  if (isWholePage)
                    TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: NLIconLabel(
                        icon: Icons.arrow_back_rounded,
                        child: Text(words.translate('Go back')),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
