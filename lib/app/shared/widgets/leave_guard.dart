import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_form/data/browser_leave_warning.dart';

import '../../../exports.dart';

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
    this.onBack,
  });

  final bool unsaved;

  /// What is lost, already translated.
  final String message;
  final Widget child;

  /// Takes the back press itself, for example to go one step back. Returns
  /// false to leave it to the question.
  final bool Function()? onBack;

  @override
  State<LeaveGuard> createState() => _LeaveGuardState();
}

class _LeaveGuardState extends State<LeaveGuard> {
  late final BrowserLeaveWarning _browser;

  @override
  void initState() {
    super.initState();
    _browser = BrowserLeaveWarning(() => mounted && widget.unsaved);
    DesktopShellController.instance.addLeaveGuard(_sidebarGuard);
  }

  @override
  void dispose() {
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

  Future<bool> _confirm() async {
    final leave = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionBuilder: nlDialogTransition,
      pageBuilder: (dialogContext, _, _) => NewLookTheme(
        child: Builder(
          builder: (dialogContext) => NLDialog(
            key: const ValueKey('leave-dialog'),
            title: dialogContext.tr('Leave without saving?'),
            message: widget.message,
            icon: Icons.warning_amber_rounded,
            tone: NLDialogTone.warning,
            primaryKey: const ValueKey('leave-stay'),
            primaryLabel: dialogContext.tr('Keep editing'),
            onPrimary: () => Navigator.of(dialogContext).pop(false),
            secondaryKey: const ValueKey('leave-go'),
            secondaryLabel: dialogContext.tr('Leave'),
            onSecondary: () => Navigator.of(dialogContext).pop(true),
          ),
        ),
      ),
    );
    return leave == true;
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
