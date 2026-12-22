import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_api/patient_api_exception.dart';

/// What to tell the doctor when a case request fails.
String caseProblemText(
  BuildContext context,
  PatientApiException problem,
) => switch (problem.failure) {
  PatientApiFailure.offline => context.tr('No internet connection'),
  PatientApiFailure.notFound => context.tr('This is not available right now.'),
  PatientApiFailure.failed => context.tr('Something went wrong. Try again.'),
  _ => problem.message ?? context.tr('Something went wrong. Try again.'),
};

class CaseProblem extends StatelessWidget {
  const CaseProblem({super.key, required this.problem, this.onRetry});

  final PatientApiException problem;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      NLNotice(
        text: caseProblemText(context, problem),
        kind: NLNoticeKind.danger,
        icon: problem.failure == PatientApiFailure.offline
            ? Icons.wifi_off_rounded
            : null,
      ),
      if (onRetry != null) ...[
        const SizedBox(height: 12),
        NLSecondaryButton(
          key: const ValueKey('case-retry'),
          label: context.tr('Retry'),
          onPressed: onRetry,
        ),
      ],
    ],
  );
}

class CaseLoading extends StatelessWidget {
  const CaseLoading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 48),
    child: Center(child: CircularProgressIndicator()),
  );
}

/// Asks before a step the doctor may not want; true for [yes].
Future<bool> askAboutCase(
  BuildContext context, {
  required String title,
  required String message,
  required String yes,
  required String no,
  IconData icon = Icons.info_outline_rounded,
  bool destructive = false,
}) async {
  final answer = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialog, _, _) => NewLookTheme(
      child: Builder(
        builder: (dialog) => NLDialog(
          title: title,
          message: message,
          icon: icon,
          tone: destructive ? NLDialogTone.warning : NLDialogTone.info,
          primaryKey: const ValueKey('case-dialog-yes'),
          primaryLabel: yes,
          primaryDestructive: destructive,
          onPrimary: () => Navigator.of(dialog).pop(true),
          secondaryKey: const ValueKey('case-dialog-no'),
          secondaryLabel: no,
          onSecondary: () => Navigator.of(dialog).pop(false),
        ),
      ),
    ),
  );
  return answer == true;
}
