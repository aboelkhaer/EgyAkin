import 'package:flutter/widgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

Widget buildTrainingVideo(String url) =>
    _NativeTrainingVideo(key: ValueKey(url), url: url);

class _NativeTrainingVideo extends StatefulWidget {
  const _NativeTrainingVideo({super.key, required this.url});

  final String url;

  @override
  State<_NativeTrainingVideo> createState() => _NativeTrainingVideoState();
}

class _NativeTrainingVideoState extends State<_NativeTrainingVideo> {
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(const Color(0xFF000000))
    ..setNavigationDelegate(
      NavigationDelegate(
        // Stay on the video: no leaving to YouTube or other sites.
        onNavigationRequest: (request) =>
            request.url.startsWith(widget.url.split('?').first)
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
      ),
    )
    ..loadRequest(Uri.parse(widget.url));

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _controller);
}
