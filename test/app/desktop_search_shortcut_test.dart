import 'package:egy_akin/app/responsive/desktop_app_shell.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Ctrl/Cmd+K opens search, focuses it, and skips dialogs', (
    tester,
  ) async {
    final controller = DesktopShellController.instance;
    final navigator = GlobalKey<NavigatorState>();
    var opens = 0;
    var focuses = 0;
    var enabled = true;
    bool handler(KeyEvent event) => handleDesktopSearchShortcut(
          event,
          enabled: enabled,
          openSearch: () {
            opens++;
            return true;
          },
        );
    HardwareKeyboard.instance.addHandler(handler);
    addTearDown(() => HardwareKeyboard.instance.removeHandler(handler));
    addTearDown(() => controller.searchFocusHandler = null);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        navigatorObservers: [controller.observer],
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (_) => Text(settings.name ?? ''),
        ),
        initialRoute: AppRoutes.home,
      ),
    );
    await tester.pumpAndSettle();

    Future<void> ctrlK({bool meta = false}) async {
      final modifier =
          meta ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyUpEvent(modifier);
      await tester.pump();
    }

    // K alone does nothing.
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    expect(opens, 0);

    await ctrlK();
    expect(opens, 1);
    await ctrlK(meta: true);
    expect(opens, 2);

    // Disabled (no sidebar): ignored.
    enabled = false;
    await ctrlK();
    expect(opens, 2);
    enabled = true;

    // Search on top: focuses instead of opening another.
    controller.searchFocusHandler = () => focuses++;
    navigator.currentState!.pushNamed(AppRoutes.search);
    await tester.pumpAndSettle();
    await ctrlK();
    expect(focuses, 1);
    expect(opens, 2);

    // A dialog on top: ignored.
    showDialog<void>(
      context: navigator.currentContext!,
      builder: (_) => const Text('dialog'),
    );
    await tester.pumpAndSettle();
    await ctrlK();
    expect(focuses, 1);
    expect(opens, 2);
  });
}
