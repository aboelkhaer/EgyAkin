import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_message_overlay.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_post_menu_button.dart';
import 'package:egy_akin/features/doctor_info_view/presentation/widgets/desktop/desktop_achievements.dart';
import 'package:flutter_test/flutter_test.dart';

import 'desktop_harness.dart';

/// Batch 6 and 7 overlays in dark mode and in Arabic (right to left).
void main() {
  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';

    testWidgets('$theme RTL: my message menu lines up with the bubble', (
      tester,
    ) async {
      const anchor = Rect.fromLTWH(20, 100, 300, 60);
      await pumpDesktop(
        tester,
        Scaffold(
          body: Stack(
            children: [
              ChatMessageOverlay(
                message: const ChatMessageItem(
                  id: '5',
                  text: 'مرحبا',
                  timeLabel: '9:00',
                  isOutgoing: true,
                ),
                anchorRect: anchor,
                peerInitials: 'AB',
                onDismiss: () {},
                onEmojiSelected: (_) {},
                onAction: (_) {},
              ),
            ],
          ),
        ),
        dark: dark,
        rtl: true,
      );
      await tester.pumpAndSettle();
      final menu = tester.getRect(
        find.ancestor(
          of: find.text(AppStrings.reply),
          matching: find.byType(Material),
        ).first,
      );
      // In Arabic my messages sit on the left.
      expect(menu.left, anchor.left);
      expect(menu.top, anchor.bottom + 4);
      expect(tester.takeException(), isNull);
    }, variant: desktopWidths);

    testWidgets('$theme RTL: the toast sits in the bottom right corner', (
      tester,
    ) async {
      await pumpDesktop(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => customSnackBar(context: context, message: 'تم'),
              child: const Text('go'),
            ),
          ),
        ),
        dark: dark,
        rtl: true,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2100)),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      final toast = tester.getRect(
        find.ancestor(of: find.text('تم'), matching: find.byType(Material)).first,
      );
      expect(toast.right, desktopWidths.currentValue! - 24);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
    }, variant: desktopWidths);

    testWidgets('$theme RTL: post menu, sheet and badge grid build', (
      tester,
    ) async {
      await pumpDesktop(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => ListView(
              children: [
                DesktopPostMenuButton(onSelected: (_) {}),
                TextButton(
                  onPressed: () => showAppSheet<void>(
                    context: context,
                    builder: (_) => const SizedBox(
                      height: 120,
                      child: Text('sheet'),
                    ),
                  ),
                  child: const Text('open sheet'),
                ),
                const DesktopAchievementsGrid(achievements: []),
              ],
            ),
          ),
        ),
        dark: dark,
        rtl: true,
      );
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.delete), findsOneWidget);
      await tester.tapAt(const Offset(5, 995));
      await tester.pumpAndSettle();
      await tester.tap(find.text('open sheet'));
      await tester.pumpAndSettle();
      expect(find.text('sheet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: desktopWidths);
  }
}
