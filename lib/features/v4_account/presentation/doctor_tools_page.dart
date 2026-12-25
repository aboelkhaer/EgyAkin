import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_ai/data/ai_api.dart';
import 'package:egy_akin/features/v4_ai/presentation/ai_credits_widgets.dart';
import 'package:egy_akin/features/v4_centers/data/centers_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/profile_center_card.dart';
import 'package:egy_akin/features/v4_medications/data/medications_api.dart';
import 'package:egy_akin/features/v4_medications/data/templates_api.dart';
import 'package:egy_akin/features/v4_medications/presentation/my_templates_page.dart';
import 'package:egy_akin/features/v4_research/data/research_api.dart';
import 'package:egy_akin/features/v4_research/data/research_me_api.dart';
import 'package:egy_akin/features/v4_research/presentation/certificate_card.dart';
import 'package:egy_akin/features/v4_research/presentation/research_profile_card.dart';

/// A doctor's center, AI credits, templates, certificate and research: what is
/// not personal data and saves by itself.
class DoctorToolsPage extends StatelessWidget {
  const DoctorToolsPage({super.key});

  static Future<void> open() async {
    await navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => const NewLookTheme(child: DoctorToolsPage()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cards = [
      ProfileCenterCard(api: sl<CentersApi>()),
      if (sl.isRegistered<AiApi>()) AiCreditsRow(api: sl<AiApi>()),
      ProfileTemplatesCard(
        api: sl<TemplatesApi>(),
        medicationsApi: sl<MedicationsApi>(),
      ),
      CertificateCard(api: sl<ResearchMeApi>()),
      ResearchProfileCard(api: sl<ResearchApi>()),
    ];
    return NLPageScaffold(
      title: context.tr('Center, templates and research'),
      maxWidth: 640,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, card) in cards.indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            card,
          ],
        ],
      ),
    );
  }
}
