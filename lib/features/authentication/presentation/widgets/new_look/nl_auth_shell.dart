import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/open_website.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_auth_parts.dart';

import '../../../../../exports.dart';

/// Which auth page the shell frames. Reset password uses the register
/// bars on phone and tablet and the sign-in panel on wide screens.
enum NLAuthKind { signIn, register, resetPassword }

void _openWebsite(BuildContext context) => goToWebsite(
  WebsiteLinks.url(
    WebsiteLinks.home,
    languageCode: Localizations.maybeLocaleOf(context)?.languageCode,
  ),
);

/// Page frame shared by the new sign-in, register and reset-password
/// screens.
///
/// * 840 and wider: dark grid panel on the left (always left, also in
///   Arabic), form on the right. Only the form scrolls.
/// * 600–839 (tablet upright): dark header on top; sign-in puts the form in a
///   card over it, register uses a thin 76px bar.
/// * Phone: dark header (196 for sign-in, 100 for register) and the form
///   under it; the whole page scrolls.
class NLAuthShell extends StatelessWidget {
  const NLAuthShell({super.key, required this.kind, required this.form});

  final NLAuthKind kind;

  /// The form column (tabs, fields, buttons). Laid out by the shell.
  final Widget form;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final width = MediaQuery.sizeOf(context).width;
    final Widget body;
    if (width >= Breakpoints.expanded) {
      body = _SplitLayout(kind: kind, form: form);
    } else if (width >= Breakpoints.medium) {
      body = kind == NLAuthKind.signIn
          ? _TabletSignIn(form: form)
          : _TabletRegister(form: form);
    } else {
      body = kind == NLAuthKind.signIn
          ? _PhoneSignIn(form: form)
          : _PhoneRegister(form: form);
    }
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The header under the status bar is dark on phone and tablet.
      value: width >= Breakpoints.expanded && !c.isDark
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(backgroundColor: c.background, body: body),
    );
  }
}

class _SplitLayout extends StatelessWidget {
  const _SplitLayout({required this.kind, required this.form});

  final NLAuthKind kind;
  final Widget form;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final dir = Directionality.of(context);
    final formWidth = kind == NLAuthKind.register ? 520.0 : 460.0;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: NLGridPanel(
              cell: 40,
              child: SafeArea(
                right: false,
                child: Directionality(
                  textDirection: dir,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 64,
                      vertical: 40,
                    ),
                    child: NLAuthPanelContent(kind: kind),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: ColoredBox(
              color: c.background,
              child: SafeArea(
                left: false,
                child: Directionality(
                  textDirection: dir,
                  child: LayoutBuilder(
                    builder: (context, box) => SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 40,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (box.maxHeight - 80).clamp(0, 1e9),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: formWidth),
                            child: form,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Left panel of the web layout: brand, headline, case sheet, facts.
class NLAuthPanelContent extends StatelessWidget {
  const NLAuthPanelContent({super.key, required this.kind});

  final NLAuthKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final arabic = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        final sheetWidth = box.maxWidth.clamp(260.0, 520.0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const NLBrandMark(logoSize: 40, fontSize: 20, mono: false),
                const Spacer(),
                const NLLanguageSwitch(),
                if (kIsWeb) ...[
                  const SizedBox(width: 10),
                  NLPanelPill(
                    label: 'egyakin.com',
                    onTap: () => _openWebsite(context),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 64),
            Text(
              context.tr(AppStrings.nlAppForDoctors),
              style: type.mono.copyWith(
                fontSize: 14,
                letterSpacing: 1.7,
                color: c.panelAccent,
              ),
            ),
            const SizedBox(height: 18),
            NLHeroHeadline(
              kind: kind,
              style: type.display.copyWith(color: c.panelText),
              arabic: arabic,
            ),
            const SizedBox(height: 44),
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: NLCaseSheetCard(width: sheetWidth - 24),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 28,
              runSpacing: 8,
              children: [
                for (final key in const [
                  AppStrings.nlFree,
                  AppStrings.nlArabicAndEnglish,
                  AppStrings.nlPhoneTabletWeb,
                ])
                  Text(
                    context.tr(key),
                    style: TextStyle(fontSize: 15, color: c.panelMuted),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// "Every AKI case, from admission to *recovery*." on sign-in,
/// "Join the kidney doctors' network." on register.
class NLHeroHeadline extends StatelessWidget {
  const NLHeroHeadline({
    super.key,
    required this.kind,
    required this.style,
    required this.arabic,
  });

  final NLAuthKind kind;
  final TextStyle style;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    if (kind == NLAuthKind.register) {
      return Text(context.tr(AppStrings.nlJoinNetwork), style: style);
    }
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          TextSpan(text: '${context.tr(AppStrings.nlHeroPrefix)} '),
          TextSpan(
            text: context.tr(AppStrings.nlHeroEmphasis),
            style: TextStyle(
              color: context.nl.panelEmphasis,
              fontStyle: arabic ? FontStyle.normal : FontStyle.italic,
            ),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}

class _TabletSignIn extends StatelessWidget {
  const _TabletSignIn({required this.form});

  final Widget form;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final top = MediaQuery.paddingOf(context).top;
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            height: 300 + top,
            width: double.infinity,
            child: NLGridPanel(
              cell: 36,
              padding: EdgeInsets.fromLTRB(56, 40 + top, 56, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _HeaderBar(logoSize: 36, fontSize: 18),
                  const SizedBox(height: 36),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: NLHeroHeadline(
                      kind: NLAuthKind.signIn,
                      style: type.display.copyWith(
                        color: c.panelText,
                        height: 1.12,
                      ),
                      arabic: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -48),
            child: Container(
              width: 560,
              padding: const EdgeInsets.fromLTRB(32, 8, 32, 32),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
                border: Border.all(color: c.hairline),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x24000000),
                    blurRadius: 40,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              child: form,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Text(
              [
                context.tr(AppStrings.nlFree),
                context.tr(AppStrings.nlArabicAndEnglish),
                context.tr(AppStrings.nlSameAccountShort),
              ].join(' · '),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: c.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabletRegister extends StatelessWidget {
  const _TabletRegister({required this.form});

  final Widget form;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            height: 76 + top,
            width: double.infinity,
            child: NLGridPanel(
              cell: 36,
              padding: EdgeInsets.fromLTRB(40, top, 40, 0),
              child: const Center(
                child: _HeaderBar(logoSize: 32, fontSize: 17),
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(width: 560, child: form),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

/// Brand on the start side, "egyakin.com" pill on the end (web only).
class _HeaderBar extends StatelessWidget {
  const _HeaderBar({required this.logoSize, required this.fontSize});

  final double logoSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        NLBrandMark(logoSize: logoSize, fontSize: fontSize, mono: false),
        const Spacer(),
        const NLLanguageSwitch(),
        if (kIsWeb) ...[
          const SizedBox(width: 10),
          NLPanelPill(label: 'egyakin.com', onTap: () => _openWebsite(context)),
        ],
      ],
    );
  }
}

/// "egyakin.com" before the language button in a phone's browser, when both
/// fit beside the brand.
class _PhoneWebsiteLink extends StatelessWidget {
  const _PhoneWebsiteLink();

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb || MediaQuery.sizeOf(context).width < 360) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 10),
      child: NLLink(
        label: 'egyakin.com',
        fontSize: 13,
        weight: FontWeight.w400,
        color: context.nl.panelMuted,
        onTap: () => _openWebsite(context),
      ),
    );
  }
}

class _PhoneSignIn extends StatelessWidget {
  const _PhoneSignIn({required this.form});

  final Widget form;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 152 + top,
            child: NLGridPanel(
              padding: EdgeInsets.fromLTRB(24, top + 8, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const NLBrandMark(logoSize: 32, fontSize: 16),
                      const Spacer(),
                      const _PhoneWebsiteLink(),
                      const NLLanguageSwitch(),
                    ],
                  ),
                  const SizedBox(height: kIsWeb ? 12 : 20),
                  // One line that shrinks at large text sizes, so it never
                  // runs under the form sheet.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      context.tr(AppStrings.nlWelcomeBackDoctor),
                      maxLines: 1,
                      style: type.heading1.copyWith(color: c.panelText),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -20),
            child: Container(
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              padding: EdgeInsets.fromLTRB(24, 4, 24, 4 + bottom),
              child: form,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneRegister extends StatelessWidget {
  const _PhoneRegister({required this.form});

  final Widget form;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 56 + top,
            child: NLGridPanel(
              padding: EdgeInsets.fromLTRB(20, top, 20, 0),
              child: Row(
                children: [
                  const NLBrandMark(logoSize: 28, fontSize: 15),
                  const Spacer(),
                  const _PhoneWebsiteLink(),
                  const NLLanguageSwitch(),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 32 + bottom),
            child: form,
          ),
        ],
      ),
    );
  }
}
