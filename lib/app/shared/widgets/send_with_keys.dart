import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Ctrl+Enter (or Cmd+Enter) sends what is written in [child]; Enter alone
/// stays a new line.
class SendWithKeys extends StatelessWidget {
  const SendWithKeys({super.key, required this.onSend, required this.child});

  /// Null while there is nothing to send.
  final VoidCallback? onSend;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    void send() => onSend?.call();
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): send,
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): send,
        const SingleActivator(LogicalKeyboardKey.numpadEnter, control: true):
            send,
      },
      child: child,
    );
  }
}
