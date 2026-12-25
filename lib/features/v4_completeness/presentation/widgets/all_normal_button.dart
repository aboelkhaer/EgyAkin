import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/all_normal.dart';

/// "All normal / none" (spec 1.7): shown only when the section allows it.
/// Fills empty questions with their normal value, then offers Undo for 5 s.
class AllNormalButton extends StatelessWidget {
  const AllNormalButton({
    super.key,
    required this.sectionId,
    required this.questions,
    required this.currentAnswers,
    required this.onFill,
    required this.onUndo,
  });

  final String sectionId;
  final List<NormalValueQuestion> questions;
  final Map<String, dynamic> Function() currentAnswers;

  /// Question id → value to set (marked "Set by All normal" until edited).
  final ValueChanged<Map<String, String>> onFill;

  /// Clears the ids that were filled.
  final ValueChanged<Set<String>> onUndo;

  void _apply(BuildContext context) {
    final fills = AllNormal.fillsFor(questions, currentAnswers());
    if (fills.isEmpty) return;
    onFill(fills);
    unawaited(AppAnalytics.track('all_normal_used', {'section': sectionId}));
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        persist: false,
        content: Text(
          context
              .tr(
                AllNormal.isAllNo(questions)
                    ? '{n} answers set to No'
                    : '{n} answers set to normal',
              )
              .replaceAll('{n}', '${fills.length}'),
        ),
        action: SnackBarAction(
          label: context.tr('Undo'),
          onPressed: () => onUndo(fills.keys.toSet()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return NLSecondaryButton(
      key: ValueKey('all-normal-$sectionId'),
      icon: Icons.done_all_rounded,
      label: context.tr(
        AllNormal.isAllNo(questions) ? 'All No' : 'All normal / none',
      ),
      height: NewLookMetrics.denseButtonHeight,
      onPressed: () => _apply(context),
    );
  }
}
