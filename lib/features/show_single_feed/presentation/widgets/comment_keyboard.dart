import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// What the keyboard means for the comment box. Only this rebuilds while
/// the keyboard moves.
class CommentKeyboard extends StatefulWidget {
  const CommentKeyboard({
    super.key,
    required this.focusNode,
    required this.builder,
    this.child,
  });

  /// The comment field's focus.
  final FocusNode focusNode;

  /// [inset] is the room under the comment box: the keyboard or the home
  /// indicator, whichever is taller. [elsewhere] is true while another field
  /// of the page has the keyboard.
  final Widget Function(
    BuildContext context,
    double inset,
    bool elsewhere,
    Widget? child,
  )
  builder;
  final Widget? child;

  @override
  State<CommentKeyboard> createState() => _CommentKeyboardState();
}

class _CommentKeyboardState extends State<CommentKeyboard> {
  /// Kept while the keyboard goes down, after its field let go of it.
  bool _elsewhere = false;

  @override
  void initState() {
    super.initState();
    _elsewhere = _owner() ?? false;
    FocusManager.instance.addListener(_onFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocus);
    super.dispose();
  }

  /// Whether another field is typed in; null while none is.
  bool? _owner() {
    final focus = FocusManager.instance.primaryFocus;
    final field = focus?.context?.findAncestorStateOfType<EditableTextState>();
    if (field == null || field.widget.readOnly) return null;
    return focus != widget.focusNode;
  }

  void _onFocus() {
    final elsewhere = _owner();
    if (elsewhere == null || elsewhere == _elsewhere) return;
    setState(() => _elsewhere = elsewhere);
  }

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.viewPaddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return widget.builder(
      context,
      math.max(keyboard, safe),
      _elsewhere && keyboard > safe,
      widget.child,
    );
  }
}
