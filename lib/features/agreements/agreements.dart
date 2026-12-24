import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../exports.dart';

/// What a doctor agrees to once, on this device, before using a part of the
/// app. Raise [version] when the text changes in a way they must see again.
enum Agreement {
  /// What is sent to the AI service. The sheet does not name the company or
  /// say how it works (Mohamed, 24 Dec 2026); the Privacy Policy does.
  ai(1),

  /// What may not be posted or sent to other doctors.
  communityRules(1);

  const Agreement(this.version);

  final int version;
}

class Agreements {
  Agreements._();

  /// Set by tests of the screens behind an agreement.
  @visibleForTesting
  static bool assumeAgreed = false;

  static Future<String> _key(Agreement agreement) async {
    final doctor = sl.isRegistered<AppPreferences>()
        ? await sl<AppPreferences>().getDoctorData()
        : null;
    return '${AppLocalStrings.agreed}_${agreement.name}'
        '_v${agreement.version}_${doctor?.id ?? 0}';
  }

  static Future<bool> has(Agreement agreement) async {
    if (assumeAgreed) return true;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(await _key(agreement)) ?? false;
  }

  static Future<void> save(Agreement agreement) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(await _key(agreement), true);
  }

  /// True when the doctor agreed before or agrees now.
  static Future<bool> ensure(BuildContext context, Agreement agreement) async {
    if (await has(agreement)) return true;
    if (!context.mounted) return false;
    final agreed = await showCentersSheet<bool>(
      context,
      builder: (_) => AgreementSheet(agreement: agreement),
    );
    if (agreed != true) return false;
    await save(agreement);
    return true;
  }

  /// The same text to read again, with nothing to accept.
  static Future<void> show(BuildContext context, Agreement agreement) =>
      showCentersSheet<bool>(
        context,
        builder: (_) => AgreementSheet(agreement: agreement, readOnly: true),
      );
}

class AgreementSheet extends StatelessWidget {
  const AgreementSheet({
    super.key,
    required this.agreement,
    this.readOnly = false,
  });

  final Agreement agreement;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final (title, intro, points) = switch (agreement) {
      Agreement.ai => (
        AppStrings.aiConsentTitle,
        AppStrings.aiConsentIntro,
        const [
          (Icons.upload_file_outlined, AppStrings.aiConsentSent),
          (Icons.badge_outlined, AppStrings.aiConsentAsTheyAre),
          (Icons.auto_awesome_outlined, AppStrings.aiConsentAskAi),
          (Icons.fact_check_outlined, AppStrings.aiConsentAllowed),
        ],
      ),
      Agreement.communityRules => (
        AppStrings.communityRules,
        AppStrings.communityRulesIntro,
        const [
          (Icons.lock_outline_rounded, AppStrings.communityRulePatients),
          (Icons.block_rounded, AppStrings.communityRuleAbuse),
          (Icons.report_gmailerrorred_rounded, AppStrings.communityRuleFalse),
          (Icons.flag_outlined, AppStrings.communityRuleReports),
        ],
      ),
    };
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.tr(title),
              style: type.heading2.copyWith(color: c.text),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr(intro),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 16),
          for (final (icon, text) in points)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20, color: c.muted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr(text),
                      style: type.small.copyWith(color: c.text),
                    ),
                  ),
                ],
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NLLink(
              label: context.tr(
                agreement == Agreement.ai
                    ? AppStrings.aiConsentWho
                    : AppStrings.privacyPolicy,
              ),
              onTap: () => launchURL(
                url: 'https://egyakin.com/policy',
                onError: (error) => showErrorDialog(context, error),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (readOnly)
            NLPrimaryButton(
              key: const ValueKey('agreement-close'),
              label: context.tr(AppStrings.done),
              arrow: false,
              height: 50,
              onPressed: () => Navigator.of(context).pop(),
            )
          else ...[
            NLPrimaryButton(
              key: const ValueKey('agreement-agree'),
              label: context.tr(AppStrings.agreeAndContinue),
              arrow: false,
              height: 50,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 10),
            NLSecondaryButton(
              key: const ValueKey('agreement-not-now'),
              label: context.tr(AppStrings.agreementNotNow),
              height: 50,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ],
      ),
    );
  }
}
