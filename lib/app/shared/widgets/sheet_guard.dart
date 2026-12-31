import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/shared/widgets/sheet_scroll_controller.dart';
import 'package:egy_akin/features/v4_form/data/browser_leave_warning.dart';
import 'package:flutter/scheduler.dart';

import '../../../exports.dart';

/// Keeps what a doctor typed in a sheet or window: Escape, a press outside,
/// the close button and a drag down ask first when a text field holds other
/// words than when it was opened. The shared `show…` functions put it around
/// every sheet, so a sheet need not think of it.
///
/// It sees only typed text. A sheet whose choices count too has its own
/// `LeaveGuard` (or another question), which then takes the place of this
/// one, so nobody is asked twice.
class SheetGuard extends StatefulWidget {
  const SheetGuard({super.key, required this.child})
    : isPage = false,
      alsoUnsaved = false,
      title = null,
      message = null;

  /// The same for a whole page of text fields, which the desktop sidebar can
  /// leave too. [alsoUnsaved] adds what is not typed, such as a picture.
  const SheetGuard.page({
    super.key,
    required this.child,
    this.alsoUnsaved = false,
    this.title,
    this.message,
  }) : isPage = true;

  final Widget child;
  final bool isPage;
  final bool alsoUnsaved;

  /// The question and what is lost, already translated.
  final String? title;
  final String? message;

  /// Leaves the question of this sheet to the caller, until the returned
  /// hold is disposed. Null outside a sheet.
  static SheetHold? handOver(
    BuildContext context, {
    required bool Function() unsaved,
    required Future<void> Function() ask,
  }) {
    final guard = context.findAncestorStateOfType<SheetGuardState>();
    // Another page between the sheet and the caller has its own way out.
    if (guard == null) return null;
    final hold = SheetHold._(guard, unsaved, ask);
    guard._holds.add(hold);
    guard._holdsChanged();
    return hold;
  }

  /// What is written in this sheet was saved, and the sheet stays open.
  static void saved(BuildContext context) =>
      context.findAncestorStateOfType<SheetGuardState>()?._forget();

  @override
  State<SheetGuard> createState() => SheetGuardState();
}

/// A question that took the place of a sheet's own.
class SheetHold {
  SheetHold._(this._guard, this._unsaved, this._ask);

  final SheetGuardState _guard;
  final bool Function() _unsaved;
  final Future<void> Function() _ask;

  void dispose() {
    _guard._holds.remove(this);
    _guard._holdsChanged();
  }
}

class SheetGuardState extends State<SheetGuard> {
  final List<SheetHold> _holds = [];

  /// The text of each field as it was when the doctor first came to it.
  final Map<TextEditingController, String> _before = {};
  bool _typed = false;
  late final BrowserLeaveWarning _browser;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocus);
    _browser = BrowserLeaveWarning(() => mounted && _asks);
    if (widget.isPage) {
      DesktopShellController.instance.addLeaveGuard(_sidebarGuard);
    }
  }

  @override
  void dispose() {
    _browser.dispose();
    if (widget.isPage) {
      DesktopShellController.instance.removeLeaveGuard(_sidebarGuard);
    }
    FocusManager.instance.removeListener(_onFocus);
    for (final controller in _before.keys) {
      controller.removeListener(_compare);
    }
    super.dispose();
  }

  /// This guard's own question, not one that took its place.
  bool get _asks => (_typed || widget.alsoUnsaved) && _holds.isEmpty;

  bool get unsaved => _asks || _holds.any((hold) => hold._unsaved());

  Future<void> ask() async {
    for (final hold in _holds) {
      if (hold._unsaved()) return hold._ask();
    }
    final navigator = Navigator.of(context);
    final leave = !_asks || await _confirm();
    if (leave && mounted && navigator.mounted) navigator.pop();
  }

  Future<bool> _confirm() => askToLeave(
    context,
    title: widget.title,
    message: widget.message ?? context.tr('What you wrote here is not saved.'),
  );

  Future<bool>? _sidebarGuard() => mounted && _asks ? _confirm() : null;

  /// A hold comes and goes while the sheet is being built.
  void _holdsChanged() {
    if (!_typed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _onFocus() {
    final field = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (field == null || !mounted) return;
    final controller = field.widget.controller;
    if (_before.containsKey(controller) ||
        field.widget.readOnly ||
        isSearchField(field) ||
        field.context.findAncestorStateOfType<SheetGuardState>() != this) {
      return;
    }
    _before[controller] = controller.text;
    controller.addListener(_compare);
  }

  void _compare() {
    // A field given a new value from outside changes while it is being built.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _compare();
      });
      return;
    }
    final typed = _before.entries.any(
      (e) => e.key.text.trim() != e.value.trim(),
    );
    if (typed != _typed && mounted) setState(() => _typed = typed);
  }

  void _forget() {
    for (final controller in _before.keys) {
      _before[controller] = controller.text;
    }
    _compare();
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !_asks,
    onPopInvokedWithResult: (didPop, _) {
      // Another scope of the sheet can hold it too: that one answers itself.
      if (!didPop && _asks) unawaited(ask());
    },
    child: widget.child,
  );
}

/// [showModalBottomSheet] with a [SheetGuard] around the content, which a pull
/// down at the top of its list closes ([SheetPull]).
Future<T?> showGuardedBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  Color? barrierColor,
  ShapeBorder? shape,
  bool isScrollControlled = false,
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool? showDragHandle,
  bool useSafeArea = false,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final localizations = MaterialLocalizations.of(context);
  final guard = GlobalKey<SheetGuardState>();
  return navigator.push(
    _GuardedSheetRoute<T>(
      guard: guard,
      builder: (_) => SheetGuard(
        key: guard,
        child: SheetPull(child: Builder(builder: builder)),
      ),
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      isScrollControlled: isScrollControlled,
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(
        localizations.bottomSheetLabel,
      ),
      backgroundColor: backgroundColor,
      shape: shape,
      isDismissible: isDismissible,
      modalBarrierColor:
          barrierColor ?? Theme.of(context).bottomSheetTheme.modalBarrierColor,
      enableDrag: enableDrag,
      showDragHandle: showDragHandle,
      useSafeArea: useSafeArea,
    ),
  );
}

class _GuardedSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _GuardedSheetRoute({
    required this.guard,
    required super.builder,
    required super.isScrollControlled,
    super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.backgroundColor,
    super.shape,
    super.isDismissible,
    super.modalBarrierColor,
    super.enableDrag,
    super.showDragHandle,
    super.useSafeArea,
  });

  final GlobalKey<SheetGuardState> guard;

  /// A drag down closes a sheet without asking anyone, unlike a press outside
  /// or back. It is the one close that comes while the sheet is partly down:
  /// with typed text the sheet goes up again and the question opens.
  @override
  bool didPop(T? result) {
    final sheet = guard.currentState;
    final controller = this.controller;
    if (result == null &&
        controller != null &&
        controller.value < 1 &&
        sheet != null &&
        sheet.unsaved) {
      controller.forward();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (sheet.mounted) unawaited(sheet.ask());
      });
      return false;
    }
    return super.didPop(result);
  }
}

/// Whether [field] is for finding something: its words are no loss, and Enter
/// in it doesn't send a form.
bool isSearchField(EditableTextState field) {
  if (field.widget.textInputAction == TextInputAction.search) return true;
  final icon = field.context
      .findAncestorWidgetOfExactType<InputDecorator>()
      ?.decoration
      .prefixIcon;
  return icon is Icon &&
      (icon.icon == Icons.search || icon.icon == Icons.search_rounded);
}
