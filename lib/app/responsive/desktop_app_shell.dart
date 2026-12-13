import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/responsive/desktop_sidebar.dart';
import 'package:egy_akin/app/responsive/layout_width_media_query.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/injection_container.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Puts the sidebar next to every signed-in page on windows ≥ 900px. Wraps
/// the app navigator (`MaterialApp.builder`), so the sidebar stays in place
/// while pages are pushed and popped.
///
/// Phones, narrow windows and the sign-in pages get the navigator unchanged.
///
/// While the sidebar shows, Ctrl+K (Cmd+K on macOS) opens search, or focuses
/// its field when search is already the top page.
class DesktopAppShell extends StatefulWidget {
  const DesktopAppShell({super.key, required this.child});

  /// The app navigator.
  final Widget child;

  @override
  State<DesktopAppShell> createState() => _DesktopAppShellState();
}

class _DesktopAppShellState extends State<DesktopAppShell> {
  bool _showSidebar = false;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (!_showSidebar || event is! KeyDownEvent) return false;
    if (event.logicalKey != LogicalKeyboardKey.keyK) return false;
    final keyboard = HardwareKeyboard.instance;
    if (!keyboard.isControlPressed && !keyboard.isMetaPressed) return false;
    final controller = DesktopShellController.instance;
    if (controller.topPageName == AppRoutes.search) {
      controller.searchFocusHandler?.call();
      return true;
    }
    final homeCubit = resolveHomeCubit();
    HomeActions.openSearch(
      currentDoctorModel: homeCubit.currentDoctorModel,
      homeDataModel: homeCubit.homeDataModel,
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final controller = DesktopShellController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final showSidebar = context.isDesktopLayout && controller.hasHome;
        _showSidebar = showSidebar;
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
                  child: LayoutWidthMediaQuery(child: widget.child),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
