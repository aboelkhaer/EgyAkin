import 'package:egy_akin/exports.dart';

/// Lets pages opened over Chats on desktop (search, new chat, new group,
/// archived) open a chat in the Chats pane instead of pushing a page.
class DesktopChatPane {
  DesktopChatPane._();

  static bool Function(Map<String, dynamic> chatRoomArgs)? _open;

  /// Called by the Chats screen while its desktop panes are on screen.
  static void attach(bool Function(Map<String, dynamic>) open) => _open = open;

  static void detach(bool Function(Map<String, dynamic>) open) {
    if (identical(_open, open)) _open = null;
  }

  /// Closes the dialogs and panels over Chats and opens the chat there.
  /// Returns false when Chats is not showing its panes; push the chat then.
  static bool open(Map<String, dynamic> chatRoomArgs) {
    final open = _open;
    if (open == null) return false;
    navigatorKey.currentState?.popUntil((route) => route is! PopupRoute);
    return open(chatRoomArgs);
  }
}
