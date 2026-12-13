import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/responsive/desktop_sidebar.dart';
import 'package:egy_akin/app/responsive/layout_width_media_query.dart';
import 'package:flutter/material.dart';

/// Puts the sidebar next to every signed-in page on windows ≥ 900px. Wraps
/// the app navigator (`MaterialApp.builder`), so the sidebar stays in place
/// while pages are pushed and popped.
///
/// Phones, narrow windows and the sign-in pages get the navigator unchanged.
class DesktopAppShell extends StatelessWidget {
  const DesktopAppShell({super.key, required this.child});

  /// The app navigator.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final controller = DesktopShellController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final showSidebar = context.isDesktopLayout && controller.hasHome;
        return ColoredBox(
          color: context.tokens.page,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showSidebar) const DesktopSidebar(),
              // Keyed so the navigator keeps its state when the sidebar
              // comes and goes while resizing.
              Expanded(
                key: const ValueKey('desktop-shell-content'),
                child: DesktopShellScope(
                  active: showSidebar,
                  child: LayoutWidthMediaQuery(child: child),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
