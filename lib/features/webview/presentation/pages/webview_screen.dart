import 'package:egy_akin/app/shared/widgets/web_keyboard_dismiss.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../../exports.dart';

class WebViewScreen extends StatefulWidget {
  final String url;
  final String title;

  const WebViewScreen({
    super.key,
    required this.url,
    required this.title,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController controller;
  bool isLoading = true;

  /// The page itself did not load: a Retry stands in place of a blank page.
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // webview_flutter has no browser implementation; use a real tab.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        openInNewTab(widget.url);
        if (mounted) Navigator.of(context).maybePop();
      });
      return;
    }
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white) // Will be updated in build method
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            // Update loading progress if needed
            if (progress == 100 && mounted) {
              setState(() {
                isLoading = false;
              });
            }
          },
          onPageStarted: (String url) {
            if (!mounted) return;
            setState(() {
              isLoading = true;
            });
          },
          onPageFinished: (String url) {
            if (!mounted) return;
            controller
                .runJavaScript(webKeyboardDismissScript)
                .catchError((_) {});
            setState(() {
              isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            // Handle web resource errors
            debugPrint('WebView error: ${error.description}');
            // A picture or script that is missing does not hide the page.
            if (!mounted || error.isForMainFrame == false) return;
            setState(() {
              isLoading = false;
              _failed = true;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  void _reload() {
    setState(() {
      isLoading = true;
      _failed = false;
    });
    // After a failed first load there may be no page to reload.
    controller.loadRequest(Uri.parse(widget.url));
  }

  void _updateWebViewBackground(bool isDarkMode) {
    controller.setBackgroundColor(
      isDarkMode ? AppColors.darkScaffoldBG : Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) return const Scaffold();
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

        // Update WebView background color based on theme
        _updateWebViewBackground(isDarkMode);

        void refresh() {
          if (_failed) {
            _reload();
            return;
          }
          setState(() {
            isLoading = true;
          });
          controller.reload();
        }

        final c = isDarkMode ? NewLookColors.dark : NewLookColors.light;
        return Scaffold(
          backgroundColor: isDarkMode ? AppColors.darkScaffoldBG : Colors.white,
          appBar: context.isDesktopLayout
              ? AppBar(
                    title: PageFromLine(
                      name: widget.title,
                      child: Text(
                        widget.title,
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: isDarkMode ? AppColors.darkTitle : AppColors.title,
                        ),
                      ),
                    ),
                    systemOverlayStyle: isDarkMode
                        ? SystemUiOverlayStyle.light
                        : SystemUiOverlayStyle.dark,
                    elevation: 0,
                    leading: IconButton(tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      icon: Icon(
                        Icons.arrow_back,
                        color: isDarkMode ? AppColors.darkTitle : AppColors.title,
                      ),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    actions: [
                      IconButton(
                        tooltip: context.tr('Reload'),
                        icon: Icon(
                          Icons.refresh,
                          color: isDarkMode ? AppColors.darkTitle : AppColors.title,
                        ),
                        onPressed: refresh,
                      ),
                    ],
                  )
              : NLWineAppBar(
                  title: widget.title,
                  onBack: () => Navigator.of(context).maybePop(),
                  actions: [
                    NLWineButton(
                      icon: Icons.refresh,
                      tooltip: context.tr('Reload'),
                      onPressed: refresh,
                    ),
                  ],
                ),
          body: Container(
            color: isDarkMode ? AppColors.darkScaffoldBG : Colors.white,
            child: Stack(
              children: [
                // WebView with proper background
                Container(
                  color: isDarkMode ? AppColors.darkScaffoldBG : Colors.white,
                  child: WebViewWidget(controller: controller),
                ),
                if (_failed)
                  Container(
                    color: isDarkMode ? AppColors.darkScaffoldBG : Colors.white,
                    child: LoadErrorView(onRetry: _reload),
                  ),
                // Loading indicator
                if (isLoading)
                  ColoredBox(
                    color: c.background,
                    child: SizedBox.expand(
                      child: NLSkeleton(
                        kind: NLSkeletonKind.cards,
                        count: 4,
                        isDark: isDarkMode,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
