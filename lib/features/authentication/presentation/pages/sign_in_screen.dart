import 'package:egy_akin/app/responsive/auth_split_layout.dart';
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';
import '../widgets/social_login_buttons.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController;
  late final Animation<double> _heroFade;
  late final Animation<Offset> _heroSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _footerFade;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _heroFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _heroSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
      ),
    );
    _cardFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.22, 0.72, curve: Curves.easeOut),
    );
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.22, 0.78, curve: Curves.easeOutCubic),
      ),
    );
    _footerFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
    );

    _introController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = AuthenticationCubit.get(context);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final split = context.isExpandedWindow;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: scaffold,
            body: AuthSplitLayout(
              isDark: isDark,
              brand: FadeTransition(
                opacity: _heroFade,
                child: SlideTransition(
                  position: _heroSlide,
                  child: _SignInHero(
                    isDark: isDark,
                    primary: primary,
                    expanded: split,
                  ),
                ),
              ),
              form: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeTransition(
                    opacity: _cardFade,
                    child: SlideTransition(
                      position: _cardSlide,
                      child: Container(
                        padding: EdgeInsets.fromLTRB(
                          split ? 28 : 16.w,
                          split ? 28 : 18.h,
                          split ? 28 : 16.w,
                          split ? 24 : 16.h,
                        ),
                        decoration: HomeDashboardDecor.card(isDark).copyWith(
                          borderRadius: BorderRadius.circular(split ? 16 : 20.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              context.tr(AppStrings.signIn),
                              style: TextStyle(
                                fontSize: split ? 22 : 16.sp,
                                fontWeight: FontWeight.w800,
                                color: HomeDashboardColors.title(isDark),
                              ),
                            ),
                            SizedBox(height: split ? 6 : 4.h),
                            Text(
                              context.tr(
                                AppStrings.accessYourClinicalWorkspace,
                              ),
                              style: TextStyle(
                                fontSize: split ? 14 : 11.sp,
                                fontWeight: FontWeight.w500,
                                color: HomeDashboardColors.subtitle(isDark),
                              ),
                            ),
                            SizedBox(height: split ? 22 : 16.h),
                            SignInForm(
                              cubit: cubit,
                              isDark: isDark,
                            ),
                            SizedBox(height: split ? 20 : 16.h),
                            SignInBotton(
                              cubit: cubit,
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: split ? 22 : 18.h),
                  FadeTransition(
                    opacity: _footerFade,
                    child: Column(
                      children: [
                        SocialLoginButtons(isDark: isDark),
                        SizedBox(height: split ? 20 : 18.h),
                        DontHaveAnAccountLine(isDark: isDark),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SignInHero extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final bool expanded;

  const _SignInHero({
    required this.isDark,
    required this.primary,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final titleSize = expanded ? 36.0 : 24.sp;
    final bodySize = expanded ? 15.0 : 12.sp;
    final iconSize = expanded ? 88.0 : 72.r;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          padding: EdgeInsets.all(expanded ? 16 : 12.r),
          decoration: BoxDecoration(
            color: HomeDashboardColors.cardBg(isDark),
            borderRadius: BorderRadius.circular(expanded ? 28 : 22.r),
            border: Border.all(
              color: HomeDashboardColors.border(isDark).withValues(alpha: 0.8),
            ),
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: isDark ? 0.28 : 0.16),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Image.asset(
            AppImages.appIcon,
            fit: BoxFit.contain,
          ),
        ),
        SizedBox(height: expanded ? 28 : 16.h),
        Text(
          context.tr(AppStrings.welcomeBack),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: HomeDashboardColors.title(isDark),
          ),
        ),
        SizedBox(height: expanded ? 12 : 6.h),
        Text(
          context.tr(AppStrings.signInToContinueCollaborating),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: bodySize,
            height: 1.45,
            fontWeight: FontWeight.w500,
            color: HomeDashboardColors.subtitle(isDark),
          ),
        ),
        if (expanded) ...[
          const SizedBox(height: 28),
          Image.asset(
            isDark ? AppImages.whiteEgyAkin : AppImages.blackEgyAkin,
            height: 18,
          ),
        ],
      ],
    );
  }
}
