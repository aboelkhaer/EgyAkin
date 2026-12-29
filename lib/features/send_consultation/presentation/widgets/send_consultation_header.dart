import '../../../../exports.dart';
import 'consult_look.dart';

class SendConsultationHeader extends StatelessWidget {
  final bool isDark;
  final String title;
  final String subtitle;
  final VoidCallback onBack;

  /// Whose case it is, shown above [subtitle].
  final String? patientLine;

  /// Only the title, while the keyboard is up.
  final bool compact;

  const SendConsultationHeader({
    super.key,
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.onBack,
    this.patientLine,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) => ConsultHeader(
    isDark: isDark,
    title: title,
    icon: Icons.medical_services_outlined,
    onBack: onBack,
    patientLine: patientLine,
    hint: subtitle,
    compact: compact,
  );
}
