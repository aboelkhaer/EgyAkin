import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../app_link.dart';
import '../data/web_tool_models.dart';
import '../data/web_tools_repository.dart';
import '../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel;
import 'calculator_look.dart';
import 'web_tool_cubit.dart';
import 'web_tool_frame.dart';

/// Opens a tool page (`/tools/...`) inside the app.
///
/// The user must feel it is part of the app: only the app's own bar (back +
/// title), the app's loading skeleton during the sign-in hand-off, and
/// native wording for errors and offline. Never a URL, and never the words
/// website or web view.
///
/// [onAppLink] opens the app screen an `egyakin://` link names (the caller
/// has the context a patient screen needs).
Future<void> openWebTool(
  BuildContext context, {
  String? tool,
  String? path,
  required String title,
  ValueChanged<AppLink>? onAppLink,
}) {
  final locale = context.currentLocale?.languageCode;
  final isDark = context.nl.isDark;
  unawaited(
    AppAnalytics.track('web_tool_opened', {
      'tool': tool ?? path?.split('/').where((s) => s.isNotEmpty).last ?? '',
    }),
  );
  return context.pageNavigator.push<void>(
    WebAddress.tag(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: AppRoutes.webTool),
        builder: (_) => BlocProvider(
          create: (_) => WebToolCubit(
            sl<WebToolsRepository>(),
            tool: tool,
            path: path,
            theme: isDark ? 'dark' : 'light',
            locale: locale,
          )..load(),
          child: WebToolScreen(
            title: title,
            // One page inside a tool keeps its own name (a registry, a
            // calculator), not the tool's.
            keepTitle: tool == null && title.isNotEmpty,
            onAppLink: onAppLink,
          ),
        ),
      ),
      tool == null ? null : WebAddress.tool(tool),
    ),
  );
}

class WebToolScreen extends StatefulWidget {
  const WebToolScreen({
    super.key,
    required this.title,
    this.keepTitle = false,
    this.onAppLink,
    this.canShowInside,
    this.openTab,
    this.frame,
  });

  /// Shown until the server's title (from the site_tools row) arrives.
  final String title;

  /// [title] stays, also when the server's arrives.
  final bool keepTitle;
  final ValueChanged<AppLink>? onAppLink;

  /// Tests replace these.
  final bool Function(String url)? canShowInside;
  final void Function(String url)? openTab;
  final Widget Function(
    WebToolHistory history,
    VoidCallback onLoaded,
    VoidCallback onLeaving,
  )?
  frame;

  @override
  State<WebToolScreen> createState() => _WebToolScreenState();
}

class _WebToolScreenState extends State<WebToolScreen> {
  bool _pageLoaded = false;

  /// The tool is on its way from one of its pages to another.
  bool _leaving = false;
  Timer? _leavingLimit;
  final WebToolHistory _history = WebToolHistory();

  @override
  void dispose() {
    _leavingLimit?.cancel();
    _history.dispose();
    super.dispose();
  }

  void _onLoaded() {
    if (!mounted) return;
    _leavingLimit?.cancel();
    if (_pageLoaded && !_leaving) return;
    setState(() {
      _pageLoaded = true;
      _leaving = false;
    });
  }

  void _onLeaving() {
    if (!mounted || !_pageLoaded) return;
    // A page that never reports itself loaded must not stay covered.
    _leavingLimit?.cancel();
    _leavingLimit = Timer(const Duration(seconds: 8), _onLoaded);
    setState(() => _leaving = true);
  }

  void _handleLink(Uri uri) {
    final link = AppLink.parse(uri);
    if (link != null) widget.onAppLink?.call(link);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return BlocConsumer<WebToolCubit, WebToolState>(
      listener: (context, state) {
        if (state is! WebToolReady) {
          _pageLoaded = false;
          _leaving = false;
          _leavingLimit?.cancel();
          _history.clear();
        }
      },
      builder: (context, state) {
        final language = context.currentLocale?.languageCode;
        final title = state is WebToolReady && !widget.keepTitle
            ? state.code.titleFor(language).ifEmpty(widget.title)
            : widget.title;
        final cubit = context.read<WebToolCubit>();
        final calculator = isCalculatorTool(
          tool: cubit.tool ?? (state is WebToolReady ? state.code.tool : null),
          path: cubit.path,
        );
        final panel = !context.isDesktopLayout;
        final screen = AnnotatedRegion<SystemUiOverlayStyle>(
          value: c.isDark || panel
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: c.background,
            body: SafeArea(
              top: !panel,
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    excludeFromSemantics: true,
                    onTap: () => _history.closeKeyboard?.call(),
                    child: WebToolBar(title: title, panel: panel),
                  ),
                  Expanded(
                    child: switch (state) {
                      WebToolLoading() => const WebToolSkeleton(),
                      WebToolFailed(:final failure) => WebToolProblem(
                        failure: failure,
                        onRetry: cubit.retry,
                      ),
                      WebToolReady(:final code)
                          when !(widget.canShowInside ?? canShowInsideApp)(
                            code.url,
                          ) =>
                        WebToolOtherTab(
                          onOpen: () {
                            (widget.openTab ?? openInNewTab)(code.url);
                            // The code in the address works once.
                            cubit.retry();
                          },
                        ),
                      WebToolReady(:final code) => Stack(
                        children: [
                          Positioned.fill(
                            child:
                                widget.frame?.call(
                                  _history,
                                  _onLoaded,
                                  _onLeaving,
                                ) ??
                                WebToolFrame(
                                  url: code.url,
                                  isDark: c.isDark,
                                  onLoaded: _onLoaded,
                                  onLeaving: _onLeaving,
                                  history: _history,
                                  onCodeExpired: cubit.codeExpired,
                                  onFailed: cubit.pageFailed,
                                  onAppLink: _handleLink,
                                  calculatorLook: calculator,
                                ),
                          ),
                          Positioned.fill(
                            child: WebToolCover(
                              covered: !_pageLoaded || _leaving,
                              // The first page has the screen's own
                              // transition; on desktop a whole panel that
                              // slides is too much.
                              slides: _pageLoaded && !context.isDesktopLayout,
                              child: const WebToolSkeleton(),
                            ),
                          ),
                          _BackSwipe(history: _history),
                        ],
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
        );
        // Back goes to the tool's page before this one, then out of the tool.
        return ListenableBuilder(
          listenable: _history,
          builder: (context, child) => PopScope<void>(
            canPop: !_history.canGoBack,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _history.goBack();
            },
            child: child!,
          ),
          child: screen,
        );
      },
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

/// The app's own 56 px bar: back + title (same look as NLPageScaffold).
class WebToolBar extends StatelessWidget {
  const WebToolBar({super.key, required this.title, this.panel = false});

  final String title;

  /// Drawn on the wine panel, up under the status bar.
  final bool panel;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    if (panel) {
      return PatientPanel(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        padding: EdgeInsetsDirectional.fromSTEB(
          12,
          MediaQuery.paddingOf(context).top + 6,
          16,
          12,
        ),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('web-tool-back'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
              style: IconButton.styleFrom(
                fixedSize: const Size.square(40),
                minimumSize: const Size.square(40),
                padding: EdgeInsets.zero,
                backgroundColor: Colors.white.withValues(alpha: .1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              icon: Icon(
                Icons.arrow_back_rounded,
                size: 20,
                color: c.panelText,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PageFromLine(
                name: title,
                color: c.panelMuted,
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.nlType.label.copyWith(
                      fontSize: 17,
                      height: 1.3,
                      fontWeight: FontWeight.w700,
                      color: c.panelText,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: c.background,
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          if (PageTrail.isShown(context))
            const SizedBox(width: 24)
          else ...[
            IconButton(
              key: const ValueKey('web-tool-back'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(Icons.arrow_back_rounded, color: c.text),
            ),
            const SizedBox(width: 4),
          ],
          Expanded(
            child: PageFromLine(
              name: title,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.nlType.label.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: c.text,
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

/// Loading: grey blocks in the shape of a tool page, no spinner.
class WebToolSkeleton extends StatelessWidget {
  const WebToolSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget block(double height, {double widthFactor = 1}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: widthFactor,
        child: NLSkeletonBlock(height),
      ),
    );
    return ColoredBox(
      color: c.background,
      child: Semantics(
        label: context.tr('Loading'),
        child: ListView(
          key: const ValueKey('web-tool-skeleton'),
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            block(22, widthFactor: 0.5),
            block(14, widthFactor: 0.8),
            const SizedBox(height: 12),
            for (var i = 0; i < 5; i++) block(64),
          ],
        ),
      ),
    );
  }
}

/// Lays [child] over the page while [covered]: it slides in from the end
/// side, as the app's own pages do, and fades away once the page is there.
class WebToolCover extends StatefulWidget {
  const WebToolCover({
    super.key,
    required this.covered,
    required this.slides,
    required this.child,
  });

  final bool covered;

  /// False: it only fades.
  final bool slides;
  final Widget child;

  @override
  State<WebToolCover> createState() => _WebToolCoverState();
}

class _WebToolCoverState extends State<WebToolCover>
    with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: widget.covered ? 1 : 0,
  );
  late final AnimationController _shown = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    value: widget.covered ? 1 : 0,
  );
  bool _slides = false;

  @override
  void didUpdateWidget(covariant WebToolCover old) {
    super.didUpdateWidget(old);
    if (old.covered != widget.covered) unawaited(_move());
  }

  Future<void> _move() async {
    final still = NewLookMetrics.reduceMotion(context);
    if (widget.covered) {
      _slides = widget.slides && !still;
      if (still) {
        _enter.value = _shown.value = 1;
      } else if (_slides) {
        _shown.value = 1;
        await _enter.forward(from: 0).orCancel.catchError((_) {});
      } else {
        _enter.value = 1;
        await _shown.forward().orCancel.catchError((_) {});
      }
      return;
    }
    // A page that is there at once still lets the slide end.
    if (_enter.isAnimating) {
      await _enter.forward().orCancel.catchError((_) {});
    }
    if (!mounted || widget.covered) return;
    if (still) {
      _shown.value = 0;
    } else {
      await _shown.reverse().orCancel.catchError((_) {});
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge([_enter, _shown]),
    child: widget.child,
    builder: (context, child) {
      if (_shown.value == 0) return const SizedBox.shrink();
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final left = 1 - Curves.easeOutCubic.transform(_enter.value);
      return ClipRect(
        child: FractionalTranslation(
          translation: Offset(_slides ? (rtl ? -left : left) : 0, 0),
          child: Opacity(opacity: _shown.value, child: child),
        ),
      );
    },
  );
}

/// iOS: a swipe from the start edge goes back inside the tool. While there
/// is a page to go back to, the app's own swipe is off.
class _BackSwipe extends StatelessWidget {
  const _BackSwipe({required this.history});

  final WebToolHistory history;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) {
      return const SizedBox.shrink();
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ListenableBuilder(
      listenable: history,
      builder: (context, _) => !history.canGoBack
          ? const SizedBox.shrink()
          : PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: 20,
              child: GestureDetector(
                key: const ValueKey('web-tool-back-swipe'),
                behavior: HitTestBehavior.translucent,
                excludeFromSemantics: true,
                onHorizontalDragEnd: (drag) {
                  final speed = drag.primaryVelocity ?? 0;
                  if (rtl ? speed < -200 : speed > 200) history.goBack();
                },
              ),
            ),
    );
  }
}

/// The web app shows a tool inside itself only when both come from one
/// address: the server refuses to be framed by any other, and the browser
/// then draws an empty page. Phones and desktop builds always can.
bool canShowInsideApp(String url) =>
    !kIsWeb || Uri.tryParse(url)?.origin == Uri.base.origin;

/// The tool can't be drawn inside the app here: it opens beside it.
class WebToolOtherTab extends StatelessWidget {
  const WebToolOtherTab({super.key, required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.nl.background,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        NLNotice(
          text: context.tr('This page opens in a new tab.'),
          kind: NLNoticeKind.info,
        ),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: IntrinsicWidth(
            child: NLPrimaryButton(
              key: const ValueKey('web-tool-open-tab'),
              label: context.tr('Open in a new tab'),
              icon: Icons.open_in_new_rounded,
              onPressed: onOpen,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Could not open: native wording only.
class WebToolProblem extends StatelessWidget {
  const WebToolProblem({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  final WebToolFailure failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (failure == WebToolFailure.forbidden) {
      final closed = NoAccessView.ofAccount(context);
      if (closed != null) {
        return ColoredBox(
          color: context.nl.background,
          child: SizedBox.expand(child: SingleChildScrollView(child: closed)),
        );
      }
    }
    final (message, kind, canRetry) = switch (failure) {
      WebToolFailure.offline => (
        'No internet connection. Check your connection and try again.',
        NLNoticeKind.warning,
        true,
      ),
      WebToolFailure.signedOut => (
        'Sign in again to open this page.',
        NLNoticeKind.danger,
        false,
      ),
      WebToolFailure.forbidden => (
        "You can't open this page.",
        NLNoticeKind.danger,
        false,
      ),
      WebToolFailure.notFound => (
        "This page isn't available.",
        NLNoticeKind.danger,
        false,
      ),
      WebToolFailure.failed => (
        "Couldn't load this page. Please try again.",
        NLNoticeKind.danger,
        true,
      ),
    };
    return ColoredBox(
      color: context.nl.background,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          NLNotice(
            text: context.tr(message),
            kind: kind,
            icon: failure == WebToolFailure.offline
                ? Icons.wifi_off_rounded
                : null,
          ),
          if (canRetry) ...[
            const SizedBox(height: 16),
            NLSecondaryButton(
              key: const ValueKey('web-tool-retry'),
              icon: Icons.refresh_rounded,
              label: context.tr(
                failure == WebToolFailure.offline ? 'Retry' : 'try_again',
              ),
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}
