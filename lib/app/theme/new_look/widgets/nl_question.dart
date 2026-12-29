import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_dialog.dart';

/// The question that is open now, so that a second press opens no other.
Route<Object?>? _openQuestion;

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
  final answer = await _ask(
    context,
    title: title,
    message: message,
    icon: icon ?? yesIcon,
    tone: destructive ? NLDialogTone.danger : tone,
    destructive: destructive && !noFirst,
    first: noFirst ? _no(no, noIcon) : _yes(yes, yesIcon),
    second: noFirst ? _yes(yes, yesIcon) : _no(no, noIcon),
  );
  return answer == NLLeave.leave;
}

/// Two ways to go on: true for [yes], false for [no], null when the window
/// was closed without an answer.
Future<bool?> askNLChoice(
  BuildContext context, {
  required String title,
  required String yes,
  required IconData yesIcon,
  required String no,
  required IconData noIcon,
  String? message,
  IconData? icon,
}) async {
  final answer = await _ask(
    context,
    title: title,
    message: message,
    icon: icon ?? yesIcon,
    tone: NLDialogTone.info,
    destructive: false,
    first: _yes(yes, yesIcon),
    second: _no(no, noIcon),
  );
  return answer == null ? null : answer == NLLeave.leave;
}

/// What to do with work that is not saved.
enum NLLeave { save, stay, leave }

/// [askNLQuestion] with saving as a third way: null when the window was
/// closed without an answer, which means to stay.
Future<NLLeave?> askNLLeave(
  BuildContext context, {
  required String title,
  required String message,
  required String save,
  required String stay,
  required String leave,
  IconData leaveIcon = Icons.logout_rounded,
  IconData saveIcon = Icons.check_rounded,
}) => _ask(
  context,
  title: title,
  message: message,
  icon: Icons.warning_amber_rounded,
  tone: NLDialogTone.warning,
  first: (
    answer: NLLeave.save,
    key: const ValueKey('nl-question-save'),
    label: save,
    icon: saveIcon,
  ),
  second: _no(stay, Icons.edit_outlined),
  third: _yes(leave, leaveIcon),
);

typedef _Way = ({NLLeave answer, Key key, String label, IconData icon});

_Way _yes(String label, IconData icon) => (
  answer: NLLeave.leave,
  key: const ValueKey('nl-question-yes'),
  label: label,
  icon: icon,
);

_Way _no(String label, IconData icon) => (
  answer: NLLeave.stay,
  key: const ValueKey('nl-question-no'),
  label: label,
  icon: icon,
);

Future<NLLeave?> _ask(
  BuildContext context, {
  required String title,
  required String? message,
  required IconData icon,
  required NLDialogTone tone,
  required _Way first,
  required _Way second,
  _Way? third,
  bool destructive = false,
}) async {
  if (_openQuestion?.isActive ?? false) return null;
  final question = RawDialogRoute<NLLeave>(
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 250),
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialogContext, opening, _) {
      void answer(_Way way) {
        final route = ModalRoute.of(dialogContext);
        if (route?.isCurrent ?? false) {
          Navigator.of(dialogContext).pop(way.answer);
        }
      }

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
            icon: icon,
            tone: tone,
            primaryKey: first.key,
            primaryLabel: first.label,
            primaryLeading: first.icon,
            primaryDestructive: destructive,
            onPrimary: () => answer(first),
            secondaryKey: second.key,
            secondaryLabel: second.label,
            secondaryLeading: second.icon,
            onSecondary: () => answer(second),
            thirdKey: third?.key,
            thirdLabel: third?.label,
            thirdLeading: third?.icon,
            onThird: third == null ? null : () => answer(third),
            featured: third != null,
          ),
        ),
      );
    },
  );
  _openQuestion = question;
  return Navigator.of(context, rootNavigator: true).push(question);
}
