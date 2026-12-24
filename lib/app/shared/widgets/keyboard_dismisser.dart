import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// The text field the doctor is typing in, or null. Read-only fields and
/// selectable text have no keyboard, so they do not count.
FocusNode? _typingFocus() {
  final focus = FocusManager.instance.primaryFocus;
  final field = focus?.context?.findAncestorStateOfType<EditableTextState>();
  return field == null || field.widget.readOnly ? null : focus;
}

/// Closes the keyboard if a text field has it. Does nothing otherwise.
void dismissKeyboard() => _typingFocus()?.unfocus();

/// Closes the phone keyboard when an empty part of any page is tapped.
///
/// Sits around the app navigator (`MaterialApp.builder`), so it covers pages,
/// dialogs and bottom sheets. It is the outermost tap target: buttons, links,
/// list rows, other text fields and the copy/paste menu all win the tap over
/// it, and a drag is never a tap. While no field is being typed in it takes
/// no part in touches at all.
///
/// A widget that swallows taps with an empty `onTap` hides them from here;
/// give it [dismissKeyboard] instead.
///
/// iOS and Android apps only: browsers and desktop keep Flutter's own rules.
class KeyboardDismisser extends StatelessWidget {
  const KeyboardDismisser({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final phone = !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android);
    if (!phone) return child;
    return RawGestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      gestures: {
        _EmptyTapRecognizer:
            GestureRecognizerFactoryWithHandlers<_EmptyTapRecognizer>(
          _EmptyTapRecognizer.new,
          (recognizer) => recognizer.onTap = dismissKeyboard,
        ),
      },
      child: child,
    );
  }
}

class _EmptyTapRecognizer extends TapGestureRecognizer {
  _EmptyTapRecognizer()
      : super(
          supportedDevices: const {
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
          },
        );

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      _typingFocus() != null && super.isPointerAllowed(event);
}
