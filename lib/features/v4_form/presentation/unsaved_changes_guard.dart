import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import 'data_tab_cubit.dart';

/// Asks before the route closes while [cubit] holds unsaved answers: all of
/// them for the patient file, one section's for a section page. A null
/// [cubit] (the Data tab was never opened) never asks.
class UnsavedChangesGuard extends StatelessWidget {
  const UnsavedChangesGuard({
    super.key,
    required this.cubit,
    required this.child,
    this.section,
    this.others = const [],
  });

  final DataTabCubit? cubit;
  final Widget child;

  /// Only this section's edits count; leaving it keeps them in the file.
  final ({String episodeId, String sectionId})? section;

  /// More forms of the same page, not on screen (a study's other visits).
  final Iterable<DataTabCubit> others;

  bool _unsaved(DataTabCubit cubit) {
    if (others.any((c) => !c.isClosed && c.hasUnsaved)) return true;
    final s = section;
    return s == null
        ? cubit.hasUnsaved
        : cubit.pendingItems(s.episodeId, s.sectionId).isNotEmpty;
  }

  Future<void> _ask(BuildContext context) async {
    final navigator = Navigator.of(context);
    // A save that ended off screen left nothing to lose.
    final cubit = this.cubit;
    if (cubit == null || cubit.isClosed || !_unsaved(cubit)) {
      return navigator.pop();
    }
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
              section == null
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
    if (leave == true && navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = this.cubit;
    // The same tree with and without a cubit, so the page keeps its state
    // when the Data tab opens.
    return StreamBuilder<DataTabState>(
      stream: cubit?.stream,
      builder: (context, _) {
        final unsaved = cubit != null && !cubit.isClosed && _unsaved(cubit);
        return PopScope<Object?>(
          canPop: !unsaved,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(_ask(context));
          },
          child: child,
        );
      },
    );
  }
}
