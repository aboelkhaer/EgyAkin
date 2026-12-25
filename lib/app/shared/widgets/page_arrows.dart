import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/theme/new_look/new_look_theme.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

/// Moves [controller] one page to the side the arrow points to: to the right
/// is the next page in English and the one before in Arabic.
void turnPage(
  BuildContext context,
  PageController controller,
  int count, {
  required bool toRight,
}) {
  if (!controller.hasClients) return;
  final rtl = Directionality.of(context) == TextDirection.rtl;
  final now = (controller.page ?? controller.initialPage.toDouble()).round();
  final next = now + (toRight == rtl ? -1 : 1);
  if (next < 0 || next >= count) return;
  if (NewLookMetrics.reduceMotion(context)) {
    controller.jumpToPage(next);
    return;
  }
  controller.animateToPage(
    next,
    duration: NewLookMetrics.tap,
    curve: Curves.easeOutCubic,
  );
}

/// Arrows at the two sides of a [PageView], where a mouse has no way to
/// slide. Lies over the pages in a [Stack]; nothing on phones.
class PageArrows extends StatelessWidget {
  const PageArrows({
    super.key,
    required this.controller,
    required this.count,
    this.size = 24,
  });

  final PageController controller;
  final int count;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (count < 2 || !context.isWideWindow) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        // Before the first layout the controller has no page to tell.
        final laidOut =
            controller.positions.length == 1 &&
            controller.position.haveDimensions;
        final page = laidOut
            ? (controller.page ?? controller.initialPage.toDouble()).round()
            : controller.initialPage;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        Widget arrow({required bool toRight}) {
          final forward = toRight != rtl;
          final there = forward ? page < count - 1 : page > 0;
          if (!there) return const SizedBox.shrink();
          return IconButton(
            key: ValueKey(forward ? 'page-next' : 'page-previous'),
            tooltip: context.tr(forward ? 'Next picture' : 'Previous picture'),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: .55),
              foregroundColor: Colors.white,
              minimumSize: const Size.square(NewLookMetrics.minTap),
            ),
            iconSize: size,
            icon: Icon(
              toRight
                  ? Icons.arrow_forward_ios_rounded
                  : Icons.arrow_back_ios_new_rounded,
              textDirection: TextDirection.ltr,
            ),
            onPressed: () =>
                turnPage(context, controller, count, toRight: toRight),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              arrow(toRight: false),
              const Spacer(),
              arrow(toRight: true),
            ],
          ),
        );
      },
    );
  }
}
