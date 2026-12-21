import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../app_link.dart';
import '../data/web_tool_models.dart';
import '../data/web_tools_repository.dart';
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
  return Navigator.of(context).push<void>(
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
          child: WebToolScreen(title: title, onAppLink: onAppLink),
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
    this.onAppLink,
    this.canShowInside,
    this.openTab,
  });

  /// Shown until the server's title (from the site_tools row) arrives.
  final String title;
  final ValueChanged<AppLink>? onAppLink;

  /// Tests replace these.
  final bool Function(String url)? canShowInside;
  final void Function(String url)? openTab;

  @override
  State<WebToolScreen> createState() => _WebToolScreenState();
}

class _WebToolScreenState extends State<WebToolScreen> {
  bool _pageLoaded = false;

  void _handleLink(Uri uri) {
    final link = AppLink.parse(uri);
    if (link != null) widget.onAppLink?.call(link);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return BlocConsumer<WebToolCubit, WebToolState>(
      listener: (context, state) {
        if (state is! WebToolReady) _pageLoaded = false;
      },
      builder: (context, state) {
        final language = context.currentLocale?.languageCode;
        final title = state is WebToolReady
            ? state.code.titleFor(language).ifEmpty(widget.title)
            : widget.title;
        final cubit = context.read<WebToolCubit>();
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: c.isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: c.background,
            body: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WebToolBar(title: title),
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
                            child: WebToolFrame(
                              url: code.url,
                              isDark: c.isDark,
                              onLoaded: () {
                                if (mounted && !_pageLoaded) {
                                  setState(() => _pageLoaded = true);
                                }
                              },
                              onCodeExpired: cubit.codeExpired,
                              onFailed: cubit.pageFailed,
                              onAppLink: _handleLink,
                            ),
                          ),
                          if (!_pageLoaded)
                            const Positioned.fill(child: WebToolSkeleton()),
                        ],
                      ),
                    },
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

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}

/// The app's own 56 px bar: back + title (same look as NLPageScaffold).
class WebToolBar extends StatelessWidget {
  const WebToolBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: c.background,
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('web-tool-back'),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.arrow_back_rounded, color: c.text),
          ),
          const SizedBox(width: 4),
          Expanded(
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
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: c.segmentTrack,
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          ),
        ),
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
          NLNotice(text: context.tr(message), kind: kind),
          if (canRetry) ...[
            const SizedBox(height: 16),
            NLSecondaryButton(
              key: const ValueKey('web-tool-retry'),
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
