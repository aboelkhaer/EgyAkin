import 'package:flutter/widgets.dart';

import 'training_video_native.dart'
    if (dart.library.js_interop) 'training_video_web.dart'
    as impl;

/// The training video inside the app (spec 5.10): an unlisted YouTube video
/// through the privacy embed, with no YouTube or site chrome around it.
/// Phones and desktop builds use a web view; the web app an iframe.
class TrainingVideo extends StatelessWidget {
  const TrainingVideo({super.key, required this.url});

  final String url;

  /// `youtube.com/watch?v=ID`, `youtu.be/ID`, `/shorts/ID` or `/embed/ID`
  /// → the privacy embed; any other link is used as it is.
  static String embedUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return url;
    final host = uri.host.replaceFirst('www.', '').replaceFirst('m.', '');
    String? id;
    if (host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
      id = uri.pathSegments.first;
    } else if (host.endsWith('youtube.com') ||
        host.endsWith('youtube-nocookie.com')) {
      final seg = uri.pathSegments;
      if (uri.queryParameters['v'] case final v?) {
        id = v;
      } else if (seg.length >= 2 &&
          (seg.first == 'embed' || seg.first == 'shorts')) {
        id = seg[1];
      }
    }
    if (id == null || id.isEmpty) return url;
    return 'https://www.youtube-nocookie.com/embed/$id'
        '?rel=0&modestbranding=1&playsinline=1&fs=1';
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 16 / 9,
    child: impl.buildTrainingVideo(embedUrl(url)),
  );
}
