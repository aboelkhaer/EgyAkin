import 'package:egy_akin/app/theme/new_look/new_look_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Draws a ring around the control the keyboard is on, over the whole app.
///
/// Only while the doctor moves with Tab or the arrows: the first press of the
/// mouse or a finger takes it away. Text fields have a ring of their own.
class KeyboardFocusRing extends StatefulWidget {
  const KeyboardFocusRing({super.key, required this.child});

  final Widget child;

  static _KeyboardFocusRingState? _shown;

  /// For a key other than Tab or the arrows that moved to a control.
  static void show() => _shown?._show();

  @override
  State<KeyboardFocusRing> createState() => _KeyboardFocusRingState();
}

class _KeyboardFocusRingState extends State<KeyboardFocusRing> {
  final _ring = ValueNotifier<Rect?>(null);
  final _box = GlobalKey();
  bool _byKeyboard = false;

  static final _keys = {
    LogicalKeyboardKey.tab,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
  };

  @override
  void initState() {
    super.initState();
    KeyboardFocusRing._shown = this;
    HardwareKeyboard.instance.addHandler(_onKey);
    FocusManager.instance.addListener(_measureSoon);
  }

  @override
  void dispose() {
    if (KeyboardFocusRing._shown == this) KeyboardFocusRing._shown = null;
    HardwareKeyboard.instance.removeHandler(_onKey);
    FocusManager.instance.removeListener(_measureSoon);
    _ring.dispose();
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyUpEvent && _keys.contains(event.logicalKey)) {
      _show();
    }
    return false;
  }

  void _show() {
    _byKeyboard = true;
    _measureSoon();
  }

  void _hide() {
    _byKeyboard = false;
    _ring.value = null;
  }

  void _measureSoon() {
    if (!_byKeyboard) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _measure())
      ..ensureVisualUpdate();
  }

  void _measure() {
    if (!mounted) return;
    _ring.value = _byKeyboard ? _focused() : null;
  }

  Rect? _focused() {
    final node = FocusManager.instance.primaryFocus;
    final focus = node?.context;
    if (node == null || focus == null || node is FocusScopeNode) return null;
    // Not a control: a page that only listens to keys.
    if (node.skipTraversal || !focus.mounted) return null;
    if (focus.widget is EditableText ||
        focus.findAncestorWidgetOfExactType<EditableText>() != null) {
      return null;
    }
    final box = focus.findRenderObject();
    final own = _box.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    if (own is! RenderBox || !own.hasSize) return null;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(own),
      Offset.zero & box.size,
    );
    final window = Offset.zero & own.size;
    // The whole page is no place to point at.
    if (rect.height > window.height * .7 && rect.width > window.width * .7) {
      return null;
    }
    return rect.overlaps(window) ? rect : null;
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _hide(),
    child: NotificationListener<ScrollNotification>(
      onNotification: (_) {
        _measureSoon();
        return false;
      },
      child: Stack(
        key: _box,
        fit: StackFit.passthrough,
        children: [
          widget.child,
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: ValueListenableBuilder<Rect?>(
                  valueListenable: _ring,
                  builder: (context, rect, _) => rect == null
                      ? const SizedBox.shrink()
                      : CustomPaint(
                          key: const ValueKey('keyboard-focus-ring'),
                          painter: _RingPainter(
                            rect: rect,
                            line: context.nl.isDark
                                ? context.nl.accent
                                : context.nl.primary,
                            gap: context.nl.surface,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.rect,
    required this.line,
    required this.gap,
  });

  final Rect rect;
  final Color line;

  /// Between the ring and the control, so that it also shows on a control of
  /// the ring's own colour.
  final Color gap;

  @override
  void paint(Canvas canvas, Size size) {
    final around = rect.inflate(3).intersect((Offset.zero & size).deflate(1));
    if (around.isEmpty) return;
    RRect at(double by) => RRect.fromRectAndRadius(
      around.deflate(by),
      const Radius.circular(NewLookMetrics.radius),
    );
    Paint pen(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    canvas
      ..drawRRect(at(2), pen(gap, 2))
      ..drawRRect(at(0), pen(line, 2.5));
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.rect != rect || old.line != line || old.gap != gap;
}
