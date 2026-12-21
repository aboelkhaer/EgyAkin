import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../new_look_theme.dart';

/// Frame for a signed-in form page on phone and tablet (change password,
/// email verification): a plain bar with back and title, then the content
/// centred at up to [maxWidth]. The page scrolls.
class NLPageScaffold extends StatelessWidget {
  const NLPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.maxWidth = 520,
    this.onBack,
    this.pinned,
  });

  /// Stays under the title while the page scrolls.
  final Widget? pinned;

  final String title;
  final Widget child;
  final double maxWidth;

  /// Defaults to `Navigator.maybePop`.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: c.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.hairline)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      key: const ValueKey('nl-page-back'),
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed:
                          onBack ?? () => Navigator.of(context).maybePop(),
                      icon: Icon(Icons.arrow_back_rounded, color: c.text),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.label.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ?pinned,
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 24, 20, 32 + bottom),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: child,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card on the page background: surface fill, hairline border, 16 corners.
class NLCard extends StatelessWidget {
  const NLCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    // A Material, so fields and ink work wherever the card is placed.
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
        side: BorderSide(color: c.hairline),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
