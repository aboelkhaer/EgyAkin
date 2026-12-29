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
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
        ),
      ],
    ],
  );
}

class CaseLoading extends StatelessWidget {
  const CaseLoading({
    super.key,
    this.kind = NLSkeletonKind.cards,
    this.more = false,
  });

  final NLSkeletonKind kind;

  /// The next page under cases already shown.
  final bool more;

  @override
  Widget build(BuildContext context) => more
      ? const NLMoreLoading()
      : NLSkeleton(kind: kind, padding: EdgeInsets.zero);
}
