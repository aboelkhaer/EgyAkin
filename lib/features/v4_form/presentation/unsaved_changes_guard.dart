import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/browser_leave_warning.dart';
import 'data_tab_cubit.dart';

/// Asks before the route closes while [cubit] holds unsaved answers: all of
/// them for the patient file, one section's for a section page. A null
/// [cubit] (the Data tab was never opened) never asks. The desktop sidebar
/// asks too before it closes the page.
///
/// Around a whole file it also covers leaving the app: the browser asks
/// before the tab closes or refreshes, and on a phone the answers are saved
/// when the app goes to the background, where the system may close it.
class UnsavedChangesGuard extends StatefulWidget {
  const UnsavedChangesGuard({
    super.key,
    required this.cubit,
    required this.child,
    this.section,
    this.others = const [],
    this.onLeave,
  });

  final DataTabCubit? cubit;
  final Widget child;

  /// Only this section's edits count; leaving it keeps them in the file.
  final ({String episodeId, String sectionId})? section;

  /// More forms of the same page, not on screen (a study's other visits).
  final Iterable<DataTabCubit> others;

  /// The doctor chose to leave a whole file without saving.
  final VoidCallback? onLeave;

  @override
  State<UnsavedChangesGuard> createState() => _UnsavedChangesGuardState();
}

class _UnsavedChangesGuardState extends State<UnsavedChangesGuard> {
  BrowserLeaveWarning? _browser;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    // A section page sits over its file, which covers every section.
    if (widget.section == null) {
      _browser = BrowserLeaveWarning(() => mounted && _hasUnsaved);
      if (!kIsWeb) _lifecycle = AppLifecycleListener(onPause: _saveAll);
    }
    DesktopShellController.instance.addLeaveGuard(_sidebarGuard);
  }

  @override
  void dispose() {
    _browser?.dispose();
    _lifecycle?.dispose();
    DesktopShellController.instance.removeLeaveGuard(_sidebarGuard);
    super.dispose();
  }

  /// A section page leaves it to its file, which closes with it and holds
  /// every section's edits.
  Future<bool>? _sidebarGuard() =>
      mounted && widget.section == null && _hasUnsaved ? _confirm() : null;

  void _saveAll() {
    final cubit = widget.cubit;
    if (!mounted || cubit == null || !_hasUnsaved) return;
    for (final form in {cubit, ...widget.others}) {
      if (!form.isClosed) unawaited(form.saveAll());
    }
  }

  bool get _hasUnsaved {
    final cubit = widget.cubit;
    return cubit != null && !cubit.isClosed && _unsaved(cubit);
  }

  bool _unsaved(DataTabCubit cubit) {
    if (widget.others.any((c) => !c.isClosed && c.hasUnsaved)) return true;
    final s = widget.section;
    return s == null
        ? cubit.hasUnsaved
        : cubit.pendingItems(s.episodeId, s.sectionId).isNotEmpty;
  }

  Future<void> _ask() async {
    final navigator = Navigator.of(context);
    // A save that ended off screen left nothing to lose.
    if (!_hasUnsaved || await _confirm()) {
      if (navigator.mounted) navigator.pop();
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
            key: const ValueKey('unsaved-dialog'),
            title: dialogContext.tr('Leave without saving?'),
            message: dialogContext.tr(
              widget.section == null
                  ? 'Some answers in this file are not saved. If you leave now, they are lost.'
                  : 'Some answers in this section are not saved. They stay here until you close the file.',
            ),
            icon: Icons.warning_amber_rounded,
            tone: NLDialogTone.warning,
            primaryKey: const ValueKey('unsaved-stay'),
            primaryLabel: dialogContext.tr('Keep editing'),
            onPrimary: () => Navigator.of(dialogContext).pop(false),
            secondaryKey: const ValueKey('unsaved-leave'),
            secondaryLabel: dialogContext.tr('Leave'),
            onSecondary: () => Navigator.of(dialogContext).pop(true),
          ),
        ),
      ),
    );
    if (leave == true && widget.section == null) widget.onLeave?.call();
    return leave == true;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = widget.cubit;
    // The same tree with and without a cubit, so the page keeps its state
    // when the Data tab opens.
    return StreamBuilder<DataTabState>(
      stream: cubit?.stream,
      builder: (context, _) {
        final unsaved = _hasUnsaved;
        return PopScope<Object?>(
          canPop: !unsaved,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(_ask());
          },
          child: widget.child,
        );
      },
    );
  }
}
