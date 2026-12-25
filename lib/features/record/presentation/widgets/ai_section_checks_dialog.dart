import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/ai_section_report.dart';

/// After the AI filled a section: lists what the server asks the doctor to
/// look at before saving ([AiSectionReport] carried in [answers]). Shows
/// nothing when there is nothing to check.
Future<void> showAiSectionChecks(
  BuildContext context,
  Map<dynamic, dynamic> answers,
  List<QuestionModel> questions,
) async {
  final report = AiSectionReport.of(answers);
  if (report.isEmpty || !context.mounted) return;

  final themeState = context.read<ThemeBloc>().state;
  final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
  final labels = {
    for (final q in questions)
      if (q.id != null) '${q.id}': (q.question ?? '').trim(),
  };

  await showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.5),
    barrierDismissible: true,
    barrierLabel: '',
    transitionBuilder: nlDialogTransition,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (dialogContext, _, __) => NewLookTheme(
      isDark: isDark,
      child: Builder(
        builder: (context) => NLDialog(
          key: const ValueKey('ai-section-checks'),
          icon: Icons.fact_check_outlined,
          tone: NLDialogTone.warning,
          title: context.tr('Check before you save'),
          message: context.tr(
            'The AI filled the form. Please look at these values first:',
          ),
          primaryLabel: context.tr('OK'),
          primaryLeading: Icons.check_rounded,
          primaryKey: const ValueKey('ai-section-checks-ok'),
          onPrimary: () => Navigator.of(dialogContext).pop(),
          child: AiSectionChecksList(
            report: report,
            answers: answers,
            labels: labels,
          ),
        ),
      ),
    ),
  );
}

/// The lines of the dialog: one per doubt, then the incomplete-read notice.
class AiSectionChecksList extends StatelessWidget {
  const AiSectionChecksList({
    super.key,
    required this.report,
    required this.answers,
    required this.labels,
  });

  final AiSectionReport report;
  final Map<dynamic, dynamic> answers;

  /// Question id → its label.
  final Map<String, String> labels;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final shown = report.shown;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 320),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < shown.length; i++)
              Padding(
                key: ValueKey('ai-section-check-$i'),
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        labels[shown[i].questionId] ?? '',
                        AiSectionReport.valueOf(answers, shown[i]) ?? '',
                      ].where((part) => part.isNotEmpty).join(': '),
                      style: type.body.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      context.tr(shown[i].message!),
                      style: type.small.copyWith(color: c.warning),
                    ),
                  ],
                ),
              ),
            if (report.incomplete)
              Text(
                context.tr(
                  'The report was not read to its end. Check the last rows, or send it again as separate photos.',
                ),
                key: const ValueKey('ai-section-incomplete'),
                style: type.small.copyWith(color: c.warning),
              ),
          ],
        ),
      ),
    );
  }
}
