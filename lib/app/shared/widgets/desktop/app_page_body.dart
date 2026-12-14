import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_page_header.dart';
import 'package:flutter/material.dart';

/// Frame of a pushed desktop page: breadcrumb, title and [child] on the page
/// background, at most [maxWidth] wide from the start edge.
///
/// The whole page scrolls unless [scrolls] is false; then [child] gets the
/// height that is left and scrolls on its own.
class AppPageBody extends StatelessWidget {
  const AppPageBody({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.breadcrumbs = const [],
    this.actions = const [],
    this.maxWidth = double.infinity,
    this.scrolls = true,
    this.scrollController,
  });

  final String title;

  /// Muted line (or link) under the title.
  final Widget? subtitle;
  final List<AppBreadcrumb> breadcrumbs;
  final List<Widget> actions;
  final double maxWidth;
  final bool scrolls;
  final ScrollController? scrollController;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final narrow = MediaQuery.sizeOf(context).width < 800;
    final gutter = narrow ? AppSpace.lg : AppSpace.xxl;
    final header = <Widget>[
      AppPageHeader(title: title, breadcrumbs: breadcrumbs, actions: actions),
      if (subtitle != null) ...[
        const SizedBox(height: AppSpace.xs),
        DefaultTextStyle.merge(
          style: AppText.table.copyWith(color: t.muted),
          child: subtitle!,
        ),
      ],
      const SizedBox(height: AppSpace.lg),
    ];
    Widget framed(Widget column) => Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth + 2 * gutter),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            gutter,
            AppSpace.xl,
            gutter,
            scrolls ? AppSpace.xxl : 0,
          ),
          child: column,
        ),
      ),
    );

    return ColoredBox(
      color: t.page,
      child: scrolls
          ? SingleChildScrollView(
              controller: scrollController,
              child: framed(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [...header, child],
                ),
              ),
            )
          : framed(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [...header, Expanded(child: child)],
              ),
            ),
    );
  }
}
