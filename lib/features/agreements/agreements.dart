import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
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
    if (await _agreedElsewhere(agreement)) return true;
    if (!context.mounted) return false;
    final agreed = await showCentersSheet<bool>(
      context,
      builder: (_) => AgreementSheet(agreement: agreement),
    );
    if (agreed != true) return false;
    await save(agreement);
    if (agreement == Agreement.communityRules) unawaited(_tellServer(agreement));
    return true;
  }

  static const _serverName = 'community_rules';

  static AccountApi? get _account =>
      PatientApiSwitch.useV4 && sl.isRegistered<AccountApi>()
      ? sl<AccountApi>()
      : null;

  /// The rules are agreed to once for the account, not once a device. The
  /// consent for AI stays on the device it was given on.
  static Future<bool> _agreedElsewhere(Agreement agreement) async {
    final account = _account;
    if (agreement != Agreement.communityRules || account == null) return false;
    try {
      final agreed = await account.agreements().timeout(
        const Duration(seconds: 4),
      );
      if ((agreed[_serverName] ?? 0) < agreement.version) return false;
    } catch (_) {
      return false;
    }
    await save(agreement);
    return true;
  }

  static Future<void> _tellServer(Agreement agreement) async {
    try {
      await _account?.agree(_serverName, agreement.version);
    } catch (_) {
      // Kept on this device; another one asks again.
    }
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
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.isDark ? c.text.withValues(alpha: .05) : c.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.hairline.withValues(alpha: .8)),
            ),
            child: Column(
              children: [
                for (final (i, (icon, text)) in points.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NLIconTile(icon, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 5),
                            child: Text(
                              context.tr(text),
                              style: type.small.copyWith(color: c.text),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NLLink(
              label: context.tr(
                agreement == Agreement.ai
                    ? AppStrings.aiConsentWho
                    : 'All the community rules',
              ),
              icon: agreement == Agreement.ai ? Icons.info_outline_rounded : Icons.menu_book_outlined,
              onTap: () => launchURL(
                url: agreement == Agreement.ai
                    ? WebsiteLinks.url(
                        WebsiteLinks.policy,
                        languageCode: context.isRTL ? 'ar' : 'en',
                      )
                    : '${WebsiteLinks.url('/terms', languageCode: context.isRTL ? 'ar' : 'en')}#community-rules',
                onError: (error) => showErrorDialog(context, error),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (readOnly)
            NLPrimaryButton(
              key: const ValueKey('agreement-close'),
              label: context.tr(AppStrings.done),
              icon: Icons.check_rounded,
              arrow: false,
              height: 50,
              onPressed: () => Navigator.of(context).pop(),
            )
          else ...[
            NLPrimaryButton(
              key: const ValueKey('agreement-agree'),
              label: context.tr(AppStrings.agreeAndContinue),
              icon: Icons.check_rounded,
              arrow: false,
              height: 50,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 10),
            NLSecondaryButton(
              key: const ValueKey('agreement-not-now'),
              label: context.tr(AppStrings.agreementNotNow),
              leading: Icon(Icons.schedule_rounded, size: 20, color: c.text),
              height: 50,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ],
      ),
    );
  }
}
