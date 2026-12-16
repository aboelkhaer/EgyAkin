import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/utilities/open_website.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Desktop/tablet auth shell: brand panel + form panel.
/// Below [Breakpoints.expanded] it falls back to a centered single column.
class AuthSplitLayout extends StatelessWidget {
  const AuthSplitLayout({
    super.key,
    required this.isDark,
    required this.brand,
    required this.form,
    this.topBar,
    this.formMaxWidth = ContentWidth.form,
  });

  final bool isDark;
  final Widget brand;
  final Widget form;
  final Widget? topBar;
  final double formMaxWidth;

  @override
  Widget build(BuildContext context) {
    final wide = context.isExpandedWindow;
    final scaffold = HomeDashboardColors.scaffold(isDark);
    final primary = HomeDashboardColors.primary(isDark);

    if (!wide) {
      return ColoredBox(
        color: scaffold,
        child: Stack(
          children: [
            _AuthAmbientBlobs(isDark: isDark, primary: primary),
            SafeArea(
              child: Column(
                children: [
                  if (topBar != null) topBar!,
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: formMaxWidth),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              brand,
                              const SizedBox(height: 22),
                              form,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: scaffold,
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          Color(0xFF15131C),
                          Color(0xFF1E1A2A),
                          Color(0xFF121018),
                        ]
                      : [
                          primary.withValues(alpha: 0.10),
                          const Color(0xFFF7F5FB),
                          primary.withValues(alpha: 0.06),
                        ],
                ),
              ),
              child: Stack(
                children: [
                  _AuthAmbientBlobs(isDark: isDark, primary: primary),
                  SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          child: brand,
                        ),
                      ),
                    ),
                  ),
                  if (kIsWeb)
                    PositionedDirectional(
                      top: 24,
                      start: 24,
                      child: SafeArea(
                        child: _WebsiteLink(isDark: isDark, primary: primary),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: ColoredBox(
              color: scaffold,
              child: SafeArea(
                child: Column(
                  children: [
                    if (topBar != null) topBar!,
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(40, 24, 40, 32),
                          child: ConstrainedBox(
                            constraints:
                                BoxConstraints(maxWidth: formMaxWidth),
                            child: form,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Web only: the way back to egyakin.com for someone who reached the web
/// app's sign-in without knowing EGYAKIN yet.
class _WebsiteLink extends StatelessWidget {
  const _WebsiteLink({required this.isDark, required this.primary});

  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    final color = isDark ? Colors.white : primary;
    return TextButton.icon(
      onPressed: () => goToWebsite(WebsiteLinks.url(
        WebsiteLinks.home,
        languageCode: Localizations.maybeLocaleOf(context)?.languageCode,
      )),
      icon: Icon(Icons.arrow_back_rounded, size: 18, color: color),
      label: Text(
        'egyakin.com',
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        backgroundColor: color.withValues(alpha: 0.08),
        shape: const StadiumBorder(),
      ),
    );
  }
}

class _AuthAmbientBlobs extends StatelessWidget {
  const _AuthAmbientBlobs({required this.isDark, required this.primary});

  final bool isDark;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -90,
            right: -50,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primary.withValues(alpha: isDark ? 0.22 : 0.14),
                    primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: -70,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primary.withValues(alpha: isDark ? 0.12 : 0.08),
                    primary.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
