import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

Widget buildTrainingVideo(String url) =>
    _WebTrainingVideo(key: ValueKey(url), url: url);

class _WebTrainingVideo extends StatefulWidget {
  const _WebTrainingVideo({super.key, required this.url});

  final String url;

  @override
  State<_WebTrainingVideo> createState() => _WebTrainingVideoState();
}

class _WebTrainingVideoState extends State<_WebTrainingVideo> {
  static int _nextId = 0;
  late final String _viewType = 'egyakin-training-${_nextId++}';

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int _) {
      return web.HTMLIFrameElement()
        ..src = widget.url
        ..allow = 'encrypted-media; picture-in-picture; fullscreen'
        ..allowFullscreen = true
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
    });
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _viewType);
}
