import 'package:flutter/widgets.dart';

/// Reports this widget's own width as the screen width, so children that
/// size themselves from [MediaQuery] (bubbles, image grids, tab content) fit
/// the pane or column they're in rather than the whole window.
class LayoutWidthMediaQuery extends StatelessWidget {
  const LayoutWidthMediaQuery({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            size: Size(constraints.maxWidth, media.size.height),
          ),
          child: child,
        );
      },
    );
  }
}
