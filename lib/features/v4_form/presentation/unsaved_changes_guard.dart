import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';

import '../../../exports.dart';
import '../data/browser_leave_warning.dart';
import 'data_tab_cubit.dart';
import 'widgets/unsaved_bar.dart';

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

  Future<bool> _confirm() {
    final s = widget.section;
    final forms = [widget.cubit!, ...widget.others];
    final places = [
      for (final form in forms)
        for (final p in unsavedPlaces(form))
          if (s == null ||
              p.episodeId == s.episodeId && p.section.id == s.sectionId)
            p,
    ];
    return askToSaveAndLeave(
      context,
      message: [
        '${unsavedText(context, places)}.',
        context.tr(
          s == null
              ? 'If you leave without saving, they are lost.'
              : 'They stay here until you close the file.',
        ),
      ].join(' '),
      save: () => _save(forms),
      onLeave: s == null ? widget.onLeave : null,
    );
  }

  Future<bool> _save(List<DataTabCubit> forms) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final left = context.tr(
      'Some answers were not saved. Check the marked fields.',
    );
    final s = widget.section;
    var all = true;
    for (final form in forms) {
      if (form.isClosed) continue;
      final saved = s == null
          ? await form.saveAll()
          : await form.saveSection(s.episodeId, s.sectionId);
      all = saved && all;
    }
    if (!all) messenger?.showSnackBar(SnackBar(content: Text(left)));
    return all;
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
