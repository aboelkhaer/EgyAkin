import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_message_overlay.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

void main() {
  testWidgets('a message opens a small menu beside it on desktop', (
    tester,
  ) async {
    final actions = <ChatMessageAction>[];
    final emojis = <String>[];
    var dismissed = 0;
    final width = desktopWidths.currentValue!;
    final anchor = Rect.fromLTWH(width - 320, 900, 300, 60);
    await pumpDesktop(
      tester,
      Scaffold(
        body: Stack(
          children: [
            ChatMessageOverlay(
              message: const ChatMessageItem(
                id: '5',
                text: 'Hello',
                timeLabel: '9:00',
                isOutgoing: true,
              ),
              anchorRect: anchor,
              peerInitials: 'AB',
              onDismiss: () => dismissed++,
              onEmojiSelected: emojis.add,
              onAction: actions.add,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final menu = tester.getRect(
      find.ancestor(
        of: find.text(AppStrings.reply),
        matching: find.byType(Material),
      ).first,
    );
    expect(menu.width, 248);
    // No room under the last message, so it opens above it, end-aligned.
    expect(menu.bottom, lessThanOrEqualTo(anchor.top));
    expect(menu.right, closeTo(anchor.right, 0.5));
    expect(find.text(AppStrings.delete), findsOneWidget);

    await tester.tap(find.text(AppStrings.copy));
    await tester.pumpAndSettle();
    expect(actions, [ChatMessageAction.copy]);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('Esc closes the desktop menu', (tester) async {
    var dismissed = 0;
    await pumpDesktop(
      tester,
      Scaffold(
        body: Stack(
          children: [
            ChatMessageOverlay(
              message: const ChatMessageItem(
                id: '5',
                text: 'Hello',
                timeLabel: '9:00',
                isOutgoing: false,
              ),
              anchorRect: const Rect.fromLTWH(20, 100, 300, 60),
              peerInitials: 'AB',
              onDismiss: () => dismissed++,
              onEmojiSelected: (_) {},
              onAction: (_) {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(dismissed, 1);
  }, variant: desktopWidths);
}
