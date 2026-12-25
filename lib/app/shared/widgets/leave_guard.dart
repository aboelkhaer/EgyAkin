import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/features/v4_form/data/browser_leave_warning.dart';

import '../../../exports.dart';
import 'sheet_guard.dart';

/// Asks before a page with typed, unsaved work closes: by back, from the
/// desktop sidebar, or by closing the browser tab.
///
/// Build it again when [unsaved] changes, so that back (and the iPhone
/// swipe) stays free while there is nothing to lose.
class LeaveGuard extends StatefulWidget {
  const LeaveGuard({
    super.key,
    required this.unsaved,
    required this.message,
    required this.child,
    this.title,
    this.onBack,
    this.onKeep,
  });

  final bool unsaved;

  /// The question, already translated. Null is "Leave without saving?".
  final String? title;

  /// What is lost, already translated.
  final String message;
  final Widget child;

  /// Takes the back press itself, for example to go one step back. Returns
  /// false to leave it to the question.
  final bool Function()? onBack;

  /// Keeps the work on this device: the question then offers "Keep as draft".
  final Future<void> Function()? onKeep;

  @override
  State<LeaveGuard> createState() => _LeaveGuardState();
}

class _LeaveGuardState extends State<LeaveGuard> {
  late final BrowserLeaveWarning _browser;
  SheetHold? _hold;

  @override
  void initState() {
    super.initState();
    // In a sheet this question takes the place of the sheet's own.
    _hold = SheetGuard.handOver(
      context,
      unsaved: () => widget.unsaved,
      ask: _ask,
    );
    _browser = BrowserLeaveWarning(() => mounted && widget.unsaved);
    DesktopShellController.instance.addLeaveGuard(_sidebarGuard);
  }

  @override
  void dispose() {
    _hold?.dispose();
    _browser.dispose();
    DesktopShellController.instance.removeLeaveGuard(_sidebarGuard);
    super.dispose();
  }

  Future<bool>? _sidebarGuard() =>
      mounted && widget.unsaved ? _confirm() : null;

  Future<void> _ask() async {
    if (widget.onBack?.call() ?? false) return;
    final navigator = Navigator.of(context);
    // Saved while the question was open: nothing is left to lose.
    if (!widget.unsaved || await _confirm()) {
      if (mounted && navigator.mounted) navigator.pop();
    }
  }

  Future<bool> _confirm() {
    final keep = widget.onKeep;
    if (keep == null) {
      return askToLeave(
        context,
        title: widget.title,
        message: widget.message,
      );
    }
    return askToSaveAndLeave(
      context,
      message: widget.message,
      saveLabel: context.tr('Keep as draft'),
      saveIcon: Icons.bookmark_add_outlined,
      save: () async {
        await keep();
        return true;
      },
    );
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !widget.unsaved,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_ask());
    },
    child: widget.child,
  );
}
