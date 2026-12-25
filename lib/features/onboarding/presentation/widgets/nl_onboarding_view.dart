import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/open_website.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_auth_parts.dart';

import '../../../../exports.dart';

/// First open: three slides. The last one is also the welcome screen, with
/// "Create account" and "Sign in". Skip on slides 1 and 2 jumps to slide 3.
///
/// Used by both the onboarding and the welcome routes. Choosing an account
/// action marks the user as welcomed, as the old welcome button did, so the
/// splash sends them to sign-in next time.
class NLOnboardingView extends StatefulWidget {
  const NLOnboardingView({super.key, this.onWelcomed});

  /// Saves the "welcomed" flag. Defaults to [AppPreferences]; tests swap it.
  final Future<void> Function()? onWelcomed;

  static const int slideCount = 3;

  @override
  State<NLOnboardingView> createState() => _NLOnboardingViewState();
}

class _NLOnboardingViewState extends State<NLOnboardingView> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (NewLookMetrics.reduceMotion(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: NewLookMetrics.page,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _next() => _goTo(_index + 1);
  void _back() => _goTo(_index - 1);
  void _skip() => _goTo(NLOnboardingView.slideCount - 1);

  Future<void> _markWelcomed() async {
    final save = widget.onWelcomed;
    if (save != null) {
      await save();
    } else {
      await sl<AppPreferences>().setBool(AppLocalStrings.isWelcomed, true);
    }
  }

  Future<void> _open(String route) async {
    await _markWelcomed();
    if (!mounted) return;
    Navigator.of(context).pushNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    // The language button is on this page.
    context.watch<LocalizationBloc>();
    return NewLookTheme(
      child: Builder(
        builder: (context) {
          final c = context.nl;
          final size = MediaQuery.sizeOf(context);
          final split =
              size.width >= Breakpoints.expanded ||
              (size.width >= Breakpoints.medium && size.width > size.height);
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
            ),
            child: Scaffold(
              backgroundColor: c.background,
              body: PageView.builder(
                key: const ValueKey('nl-onboarding-pages'),
                controller: _controller,
                itemCount: NLOnboardingView.slideCount,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final slide = _Slide(
                    index: i,
                    onNext: _next,
                    onSkip: _skip,
                    onBack: _back,
                    onCreateAccount: () => _open(AppRoutes.register),
                    onSignIn: () => _open(AppRoutes.signIn),
                  );
                  return split
                      ? _SplitSlide(slide: slide)
                      : _PhoneSlide(slide: slide);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

/// What one slide shows; laid out by [_PhoneSlide] or [_SplitSlide].
class _Slide {
  const _Slide({
    required this.index,
    required this.onNext,
    required this.onSkip,
    required this.onBack,
    required this.onCreateAccount,
    required this.onSignIn,
  });

  final int index;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final VoidCallback onBack;
  final VoidCallback onCreateAccount;
  final VoidCallback onSignIn;

  bool get isLast => index == NLOnboardingView.slideCount - 1;

  String title(BuildContext context) => context.tr(
    const [
      AppStrings.nlOnboardingTitle1,
      AppStrings.nlOnboardingTitle2,
      AppStrings.nlOnboardingTitle3,
    ][index],
  );

  String body(BuildContext context) => context.tr(
    const [
      AppStrings.nlOnboardingBody1,
      AppStrings.nlOnboardingBody2,
      AppStrings.nlOnboardingBody3,
    ][index],
  );

  Widget illustration(BuildContext context, {required bool large}) {
    switch (index) {
      case 0:
        return NLCaseSheetMini(
          width: large ? 440 : 290,
          chartHeight: large ? 132 : 87,
        );
      case 1:
        return Transform.scale(
          scale: large ? 1.4 : 1,
          child: const NLLabReportIllustration(),
        );
      default:
        return NLChatIllustration(
          width: large ? 400 : 290,
          lines: [
            NLChatLine(
              author: context.tr(AppStrings.nlChatDoctorAhmed),
              text: context.tr(AppStrings.nlChatMessage1),
            ),
            NLChatLine(
              author: context.tr(AppStrings.nlChatDoctorMona),
              text: context.tr(AppStrings.nlChatMessage2),
              mine: true,
            ),
            NLChatLine(
              author: context.tr(AppStrings.nlChatDoctorAhmed),
              text: context.tr(AppStrings.nlChatMessage3),
            ),
          ],
        );
    }
  }

  Widget skipLink(BuildContext context, {required Color color}) => NLLink(
    key: ValueKey('nl-onboarding-skip-$index'),
    label: context.tr(AppStrings.nlSkip),
    icon: Icons.redo_rounded,
    onTap: onSkip,
    color: color,
    weight: FontWeight.w500,
  );

  /// Null on the first slide.
  Widget? backLink(BuildContext context, {required Color color}) => index == 0
      ? null
      : NLLink(
          key: ValueKey('nl-onboarding-back-$index'),
          label: context.tr(AppStrings.back),
          icon: Icons.arrow_back_rounded,
          onTap: onBack,
          color: color,
          weight: FontWeight.w500,
        );

  Widget nextButton(BuildContext context) => NLPrimaryButton(
    key: ValueKey('nl-onboarding-next-$index'),
    label: context.tr(AppStrings.nlNext),
    icon: Icons.arrow_forward_rounded,
    onPressed: onNext,
    arrow: false,
    expand: false,
    fontSize: 16,
    height: 52,
  );

  List<Widget> accountButtons(BuildContext context) => [
    NLPrimaryButton(
      key: const ValueKey('nl-onboarding-create'),
      label: context.tr(AppStrings.nlCreateAnAccount),
      onPressed: onCreateAccount,
      icon: Icons.person_add_alt_1_rounded,
    ),
    const SizedBox(height: 12),
    NLSecondaryButton(
      key: const ValueKey('nl-onboarding-signin'),
      label: context.tr(AppStrings.nlHaveAccountSignIn),
      onPressed: onSignIn,
      icon: Icons.login_rounded,
    ),
  ];
}

class _PhoneSlide extends StatelessWidget {
  const _PhoneSlide({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final media = MediaQuery.of(context);
    final headerHeight = (media.size.height * 0.56)
        .clamp(360.0, 520.0)
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: headerHeight,
          child: NLGridPanel(
            padding: EdgeInsets.fromLTRB(20, media.padding.top + 8, 20, 22),
            child: Column(
              children: [
                SizedBox(
                  height: NewLookMetrics.minTap,
                  child: Row(
                    children: [
                      const Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: NLBrandMark(logoSize: 28, fontSize: 15),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const NLLanguageSwitch(),
                      if (!slide.isLast) const SizedBox(width: 12),
                      if (!slide.isLast)
                        slide.skipLink(context, color: c.panelText),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: slide.illustration(context, large: false),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Transform.translate(
            offset: const Offset(0, -22),
            child: Container(
              decoration: BoxDecoration(
                color: c.background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                24,
                28,
                24,
                (media.padding.bottom + 2).clamp(24.0, 60.0).toDouble(),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (slide.isLast) ...[
                            Row(
                              children: [
                                NLPageDots(
                                  count: NLOnboardingView.slideCount,
                                  index: slide.index,
                                ),
                                const Spacer(),
                                ?slide.backLink(context, color: c.muted),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],
                          Text(
                            slide.title(context),
                            style: type.heading1.copyWith(color: c.text),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            slide.body(context),
                            style: type.body.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (slide.isLast)
                    ...slide.accountButtons(context)
                  else
                    Row(
                      children: [
                        NLPageDots(
                          count: NLOnboardingView.slideCount,
                          index: slide.index,
                        ),
                        const Spacer(),
                        slide.nextButton(context),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Web and landscape tablets: dark panel with the illustration on the left
/// (also in Arabic), text and buttons on the right.
class _SplitSlide extends StatelessWidget {
  const _SplitSlide({required this.slide});

  final _Slide slide;

  void _openWebsite(BuildContext context) => goToWebsite(
    WebsiteLinks.url(
      WebsiteLinks.home,
      languageCode: Localizations.maybeLocaleOf(context)?.languageCode,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final textDirection = Directionality.of(context);
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Directionality(
              textDirection: textDirection,
              child: NLGridPanel(
                cell: wide ? 40 : 36,
                padding: EdgeInsets.fromLTRB(
                  wide ? 64 : 40,
                  40 + MediaQuery.paddingOf(context).top,
                  wide ? 64 : 40,
                  40,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const NLBrandMark(
                          logoSize: 40,
                          fontSize: 20,
                          mono: false,
                        ),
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
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: slide.illustration(context, large: true),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Directionality(
              textDirection: textDirection,
              child: ColoredBox(
                color: c.background,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 32,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: NLPageDots(
                              count: NLOnboardingView.slideCount,
                              index: slide.index,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            slide.title(context),
                            style: type.heading1.copyWith(
                              fontSize: wide ? 40 : 32,
                              height: 1.3,
                              color: c.text,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            slide.body(context),
                            style: type.body.copyWith(
                              fontSize: 18,
                              color: c.muted,
                            ),
                          ),
                          const SizedBox(height: 30),
                          if (slide.isLast)
                            ...slide.accountButtons(context)
                          else
                            Row(
                              children: [
                                slide.nextButton(context),
                                const SizedBox(width: 12),
                                slide.skipLink(context, color: c.muted),
                                const Spacer(),
                                ?slide.backLink(context, color: c.muted),
                              ],
                            ),
                          if (slide.isLast) ...[
                            const SizedBox(height: 12),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: slide.backLink(context, color: c.muted),
                            ),
                          ],
                        ],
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
