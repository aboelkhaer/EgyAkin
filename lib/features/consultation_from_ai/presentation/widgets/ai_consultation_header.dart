import '../../../../exports.dart';
import '../../../send_consultation/presentation/widgets/consult_look.dart';

class AiConsultationHeader extends StatelessWidget {
  final bool isDark;
  final String title;
  final String? subtitle;

  /// The old balance; null where the page shows the credits itself.
  final int? trialCount;
  final VoidCallback onBack;

  /// Only the title, while the keyboard is up.
  final bool compact;

  const AiConsultationHeader({
    super.key,
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.trialCount,
    required this.onBack,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) => ConsultHeader(
    isDark: isDark,
    title: title,
    icon: Icons.auto_awesome_rounded,
    onBack: onBack,
    patientLine: subtitle,
    compact: compact,
    badge: trialCount == null
        ? null
        : '$trialCount ${context.tr(AppStrings.leftLabel)}',
  );
}
