import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../responsive/breakpoints.dart';
import '../../../shared/widgets/sheet_guard.dart';
import '../new_look_theme.dart';

/// Opens [builder] the way the screen size expects: a bottom sheet on
/// phones, a centred window with a close button on desktop.
///
/// [anchored] is for a choice made from a field (option lists, units): on
/// desktop it opens right under the field that [context] belongs to, like
/// a normal dropdown.
///
/// [titleBesideClose]: the builder starts with its title and leaves
/// [NLSheetSpace.close] free at the end of that line, so the desktop window
/// has no empty row above it. What scrolls must start under that title.
///
/// Escape closes only the one on top, also when two are open. With typed
/// text inside, every way out but the sheet's own buttons asks first
/// ([SheetGuard]).
Future<T?> showNLSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isScrollControlled = true,
  bool anchored = false,
  double desktopWidth = 560,
  bool titleBesideClose = false,
}) {
  if (!context.isDesktopLayout) {
    return showGuardedBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      // Each home tab has its own navigator, under the floating bottom bar:
      // a sheet opened there has its last button behind the bar.
      useRootNavigator: true,
      showDragHandle: true,
      backgroundColor: context.nl.surface,
      builder: (sheet) => EscapeCloses(child: Builder(builder: builder)),
    );
  }
  final navigator = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final anchor = anchored ? _rectOf(context, navigator) : null;
  return navigator.push<T>(
    RawDialogRoute<T>(
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: anchor == null ? Colors.black54 : Colors.transparent,
      transitionDuration: const Duration(milliseconds: 140),
      pageBuilder: (_, _, _) => themes.wrap(
        EscapeCloses(
          child: SheetGuard(
            child: anchor == null
                ? _Window(
                    width: desktopWidth,
                    titleBesideClose: titleBesideClose,
                    builder: builder,
                  )
                : _Dropdown(anchor: anchor, builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// Where the field is on the navigator, so a resized or scrolled page still
/// opens the list beside it.
Rect? _rectOf(BuildContext context, NavigatorState navigator) {
  final box = context.findRenderObject();
  final host = navigator.context.findRenderObject();
  if (box is! RenderBox || !box.hasSize || host == null) return null;
  return box.localToGlobal(Offset.zero, ancestor: host) & box.size;
}

abstract final class NLSheetSpace {
  /// Room for the window's close button at the end of the title's line;
  /// nothing on a phone, which has none.
  static double close(BuildContext context) => context.isDesktopLayout ? 44 : 0;
}

class _Window extends StatelessWidget {
  const _Window({
    required this.width,
    required this.builder,
    this.titleBesideClose = false,
  });

  final bool titleBesideClose;
  final double width;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width),
            child: Material(
              key: const ValueKey('nl-window'),
              color: c.surface,
              elevation: 12,
              shadowColor: Colors.black26,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: c.border),
              ),
              child: Stack(
                children: [
                  // Under the button, so a long title or scrolled content
                  // never runs behind it.
                  Padding(
                    padding: EdgeInsets.only(top: titleBesideClose ? 4 : 40),
                    child: SizedBox(
                      width: double.infinity,
                      child: Builder(builder: builder),
                    ),
                  ),
                  PositionedDirectional(
                    top: 4,
                    end: 4,
                    child: IconButton(
                      key: const ValueKey('nl-window-close'),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(Icons.close_rounded, size: 20, color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({required this.anchor, required this.builder});

  final Rect anchor;
  final WidgetBuilder builder;

  static const _gap = 4.0, _edge = 12.0, _tallest = 380.0, _narrowest = 240.0;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return LayoutBuilder(
      builder: (context, box) {
        final below = box.maxHeight - anchor.bottom - _gap - _edge;
        final above = anchor.top - _gap - _edge;
        final down = below >= math.min(_tallest, above) || below >= 260;
        final width = math.min(
          math.max(anchor.width, _narrowest),
          box.maxWidth - 2 * _edge,
        );
        final left = anchor.left
            .clamp(_edge, math.max(_edge, box.maxWidth - width - _edge))
            .toDouble();
        return Stack(
          children: [
            Positioned(
              left: left,
              width: width,
              top: down ? anchor.bottom + _gap : null,
              bottom: down ? null : box.maxHeight - anchor.top + _gap,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(
                    120,
                    math.min(_tallest, down ? below : above),
                  ),
                ),
                child: Material(
                  key: const ValueKey('nl-dropdown'),
                  color: c.surface,
                  elevation: 8,
                  shadowColor: Colors.black26,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: c.border),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Builder(builder: builder),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Escape closes the sheet or window on top, wherever the keyboard focus
/// is. The framework's own Escape needs the focus inside that route, which
/// a click on a blank part of the page underneath can take away.
class EscapeCloses extends StatefulWidget {
  const EscapeCloses({required this.child});

  final Widget child;

  @override
  State<EscapeCloses> createState() => _EscapeClosesState();
}

class _EscapeClosesState extends State<EscapeCloses> {
  static final List<_EscapeClosesState> _open = [];

  static KeyEventResult _onKey(KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    for (final state in _open.reversed) {
      // Not the top route: a date picker or a menu above it answers itself.
      if (ModalRoute.of(state.context)?.isCurrent != true) continue;
      Navigator.of(state.context).maybePop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void initState() {
    super.initState();
    if (_open.isEmpty) FocusManager.instance.addEarlyKeyEventHandler(_onKey);
    _open.add(this);
  }

  @override
  void dispose() {
    _open.remove(this);
    if (_open.isEmpty) {
      FocusManager.instance.removeEarlyKeyEventHandler(_onKey);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
