import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_dialog.dart';

/// The question that is open now, so that a second press opens no other.
Route<bool>? _openQuestion;

/// Asks before something that others notice or that is hard to take back.
/// True only when the doctor chose [yes].
///
/// Two quick presses count as one: the window takes no answer while it opens,
/// takes one answer only, and is never open twice.
Future<bool> askNLQuestion(
  BuildContext context, {
  required String title,
  required String yes,
  required IconData yesIcon,
  required String no,
  String? message,
  IconData? icon,
  IconData noIcon = Icons.close_rounded,
  NLDialogTone tone = NLDialogTone.warning,
  bool destructive = false,

  /// [no] is the main button: leaving without saving, where staying is safe.
  bool noFirst = false,
}) async {
  if (_openQuestion?.isActive ?? false) return false;
  final question = RawDialogRoute<bool>(
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 250),
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialogContext, opening, _) {
      void answer(bool sure) {
        final route = ModalRoute.of(dialogContext);
        if (route?.isCurrent ?? false) Navigator.of(dialogContext).pop(sure);
      }

      final yesKey = const ValueKey('nl-question-yes');
      final noKey = const ValueKey('nl-question-no');
      return NewLookTheme(
        child: AnimatedBuilder(
          animation: opening,
          builder: (_, window) => PopScope(
            canPop: opening.status != AnimationStatus.forward,
            child: AbsorbPointer(
              absorbing: !opening.isCompleted,
              child: window,
            ),
          ),
          child: NLDialog(
            key: const ValueKey('nl-question'),
            title: title,
            message: message,
            icon: icon ?? yesIcon,
            tone: destructive ? NLDialogTone.danger : tone,
            primaryKey: noFirst ? noKey : yesKey,
            primaryLabel: noFirst ? no : yes,
            primaryLeading: noFirst ? noIcon : yesIcon,
            primaryDestructive: destructive && !noFirst,
            onPrimary: () => answer(!noFirst),
            secondaryKey: noFirst ? yesKey : noKey,
            secondaryLabel: noFirst ? yes : no,
            secondaryLeading: noFirst ? yesIcon : noIcon,
            onSecondary: () => answer(noFirst),
          ),
        ),
      );
    },
  );
  _openQuestion = question;
  final sure = await Navigator.of(context, rootNavigator: true).push(question);
  return sure == true;
}
