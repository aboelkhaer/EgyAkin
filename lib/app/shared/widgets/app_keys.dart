import 'dart:async';

import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/page_steps.dart';
import 'package:egy_akin/app/shared/widgets/keyboard_focus_ring.dart';
import 'package:egy_akin/app/shared/widgets/sheet_guard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Marks the button that a form, a sheet or a question is there for, so that
/// Enter presses it ([AppKeys]). The app's own main buttons carry it; a plain
/// [ElevatedButton] or [FilledButton] counts as one without it.
class MainAction extends StatelessWidget {
  const MainAction({
    super.key,
    required this.onPressed,
    this.destructive = false,
    required this.child,
  });

  /// Null while the button is off.
  final VoidCallback? onPressed;

  /// Delete, block, remove: Enter only moves to it, a second Enter presses.
  final bool destructive;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Enter and Escape over the whole app, for every key that no control used
/// itself (a chat box sends on Enter, an open list of names closes on Escape).
///
/// Escape closes what is open over the page, else leaves the text field, else
/// goes back like the page's own Back button. Enter in a one-line field goes
/// to the next field and from the last one presses the main button; in a
/// question it presses the main button.
///
/// Only keys of a real keyboard come here; the one on a phone's screen has
/// its own Next and Done.
class AppKeys extends StatefulWidget {
  const AppKeys({super.key, required this.navigatorKey, required this.child});

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<AppKeys> createState() => _AppKeysState();
}

class _AppKeysState extends State<AppKeys> {
  @override
  void initState() {
    super.initState();
    // While the focus is on nothing under this widget.
    FocusManager.instance.addLateKeyEventHandler(_onKey);
  }

  @override
  void dispose() {
    FocusManager.instance.removeLateKeyEventHandler(_onKey);
    super.dispose();
  }

  KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed ||
        keyboard.isShiftPressed) {
      return KeyEventResult.ignored;
    }
    final used = switch (event.logicalKey) {
      LogicalKeyboardKey.escape => _escape(),
      LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter => _enter(),
      _ => false,
    };
    return used ? KeyEventResult.handled : KeyEventResult.ignored;
  }

  bool _escape() {
    final navigator = widget.navigatorKey.currentState;
    final shell = DesktopShellController.instance;
    final top = shell.topRoute;
    if (navigator == null || top == null) return false;
    if (top is! PageRoute) {
      // One that must be answered, such as a recording, stays.
      if (top is ModalRoute && !top.barrierDismissible) return false;
      unawaited(navigator.maybePop());
      return true;
    }
    final field = _focusedField();
    if (field != null) {
      field.widget.focusNode.unfocus();
      return true;
    }
    if (shell.stepsTo(top).length < 2) {
      final inTab = PageNames.openInTab(top)?.navigator;
      if (inTab == null) return false;
      unawaited(inTab.maybePop());
      return true;
    }
    unawaited(navigator.maybePop());
    return true;
  }

  bool _enter() {
    final top = DesktopShellController.instance.topRoute;
    if (top is! ModalRoute || !(top.animation?.isCompleted ?? true)) {
      return false;
    }
    final field = _focusedField();
    if (field != null) return _enterInField(field);
    if (top is PageRoute || !_nothingFocused()) return false;
    final page = top.subtreeContext;
    if (page == null) return false;
    final buttons = _Controls.under(page).buttons;
    final main = buttons.where((b) => !b.destructive).toList();
    if (main.length == 1) {
      final press = main.single.onPressed;
      press?.call();
      return press != null;
    }
    if (main.isNotEmpty || buttons.length != 1) return false;
    return _focusOn(buttons.single);
  }

  bool _enterInField(EditableTextState field) {
    final own = field.widget;
    if (own.maxLines != 1 || own.controller.value.isComposingRangeValid) {
      return false;
    }
    if (own.readOnly) {
      // A date or a choice that opens on a press.
      final open = field.context
          .findAncestorWidgetOfExactType<TextField>()
          ?.onTap;
      open?.call();
      return open != null;
    }
    if (_wantsEnter(field) || isSearchField(field)) return false;
    final step = _after(field);
    if (step == null) return false;
    // The browser tells the field about Enter as well, right after this.
    Timer.run(() {
      if (!mounted || !field.mounted) return;
      step();
    });
    return true;
  }

  /// The form has its own answer to Enter.
  static bool _wantsEnter(EditableTextState field) =>
      field.widget.onSubmitted != null ||
      field.widget.onEditingComplete != null;

  /// What Enter does after [field]: the next field, or the main button of the
  /// nearest part of the page that has one.
  static VoidCallback? _after(EditableTextState field) {
    VoidCallback? step;
    field.context.visitAncestorElements((ancestor) {
      // What is above the page belongs to other pages.
      if (ancestor.widget is Overlay) return false;
      if (ancestor.widget is! MultiChildRenderObjectWidget &&
          ancestor.widget is! SlottedMultiChildRenderObjectWidget &&
          ancestor.widget is! SliverMultiBoxAdaptorWidget) {
        return true;
      }
      final controls = _Controls.under(ancestor);
      final next = controls.after(field);
      switch (next) {
        case final EditableTextState other:
          step = other.widget.focusNode.requestFocus;
        case final _Button button:
          if (button.destructive) return false;
          // A long list builds its rows as they scroll in: the next field may
          // be there and not built yet.
          final list = field.context
              .findAncestorRenderObjectOfType<RenderSliverMultiBoxAdaptor>();
          final position = Scrollable.maybeOf(field.context)?.position;
          if (list != null &&
              (position?.extentAfter ?? 0) > 1 &&
              button.element
                      .findAncestorRenderObjectOfType<
                        RenderSliverMultiBoxAdaptor
                      >() !=
                  list) {
            return false;
          }
          step = button.onPressed ?? () {};
        default:
          return true;
      }
      return false;
    });
    return step;
  }

  static EditableTextState? _focusedField() => FocusManager
      .instance
      .primaryFocus
      ?.context
      ?.findAncestorStateOfType<EditableTextState>();

  static bool _nothingFocused() {
    final focus = FocusManager.instance.primaryFocus;
    return focus == null || focus is FocusScopeNode || focus.skipTraversal;
  }

  static bool _focusOn(_Button button) {
    final node = FocusManager.instance.rootScope.descendants
        .where(
          (n) =>
              n.canRequestFocus &&
              !n.skipTraversal &&
              n is! FocusScopeNode &&
              _isUnder(n.context, button.element),
        )
        .firstOrNull;
    if (node == null || button.onPressed == null) return false;
    KeyboardFocusRing.show();
    node.requestFocus();
    return true;
  }

  static bool _isUnder(BuildContext? context, Element ancestor) {
    var found = false;
    context?.visitAncestorElements((e) {
      found = e == ancestor;
      return !found;
    });
    return found;
  }

  /// Under the app's own shortcuts, whose Escape a text field on a page keeps
  /// for itself without doing anything.
  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) => _onKey(event),
    child: widget.child,
  );
}

class _Button {
  const _Button(this.element, this.onPressed, {this.destructive = false});

  final Element element;
  final VoidCallback? onPressed;
  final bool destructive;
}

/// The text fields and main buttons of a part of the page, in reading order.
class _Controls {
  _Controls._();

  factory _Controls.under(BuildContext context) {
    final controls = _Controls._();
    (context as Element).visitChildElements(controls._visit);
    return controls;
  }

  final List<Object> _all = [];

  Iterable<_Button> get buttons => _all.whereType<_Button>();

  void _visit(Element element) {
    final widget = element.widget;
    switch (widget) {
      // Another tab, or a part that is hidden for now.
      case Offstage(offstage: true) || Visibility(visible: false):
        return;
      case ExcludeFocus(excluding: true):
        return;
      case MainAction(:final onPressed, :final destructive):
        _all.add(_Button(element, onPressed, destructive: destructive));
        return;
      case ElevatedButton(:final onPressed) || FilledButton(:final onPressed):
        _all.add(_Button(element, onPressed));
        return;
      case EditableText():
        final field = (element as StatefulElement).state as EditableTextState;
        _all.add(field);
        return;
    }
    element.visitChildren(_visit);
  }

  static bool _isStop(EditableTextState field) {
    final w = field.widget;
    if (!w.focusNode.canRequestFocus || isSearchField(field)) return false;
    return !w.readOnly ||
        field.context.findAncestorWidgetOfExactType<TextField>()?.onTap != null;
  }

  /// The first field or main button after [field]; null when there is none.
  Object? after(EditableTextState field) {
    final at = _all.indexOf(field);
    if (at < 0) return null;
    return _all
        .skip(at + 1)
        .where((e) => e is _Button || e is EditableTextState && _isStop(e))
        .firstOrNull;
  }
}
