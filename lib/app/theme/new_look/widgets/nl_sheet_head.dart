import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_wine_header.dart';

/// The wine head of an edit sheet.
class NLSheetHead extends StatelessWidget {
  const NLSheetHead({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.below,
    this.onBack,
    this.backKey,
  });

  final IconData icon;
  final String title;

  /// A quieter line under [title].
  final String? subtitle;

  /// Drawn on the wine, under the title.
  final Widget? below;

  /// A second page of the sheet: a back button takes the icon's place.
  final VoidCallback? onBack;
  final Key? backKey;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final line = subtitle;
    final back = onBack;
    return NLWinePanel(
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (back != null)
                DecoratedBox(
                  decoration: nlWineGlass(radius: 14),
                  child: IconButton(
                    key: backKey,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: back,
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      size: 22,
                      color: c.panelText,
                    ),
                  ),
                )
              else
                Container(
                  width: 44,
                  height: 44,
                  decoration: nlWineGlass(radius: 14),
                  child: Icon(icon, size: 22, color: c.panelText),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: type.heading2.copyWith(
                          fontSize: 18,
                          height: 1.25,
                          color: c.panelText,
                        ),
                      ),
                    ),
                    if (line != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        line,
                        style: type.small.copyWith(
                          fontSize: 13,
                          height: 1.4,
                          color: c.panelMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (below != null) ...[const SizedBox(height: 12), below!],
        ],
      ),
    );
  }
}
