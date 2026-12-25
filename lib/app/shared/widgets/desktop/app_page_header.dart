import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/routes/page_steps.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_card.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:flutter/material.dart';

/// One step of a breadcrumb. The last one is the current page and is not a
/// link.
class AppBreadcrumb {
  const AppBreadcrumb(this.label, {this.onTap});

  final String label;
  final VoidCallback? onTap;
}

/// Page header: optional breadcrumb or overline, the page title, and actions
/// at the end of the row.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.overline,
    this.breadcrumbs = const [],
    this.actions = const [],
  });

  final String title;

  /// Small muted line above the title (e.g. the date). Ignored when
  /// [breadcrumbs] are shown.
  final String? overline;

  /// Not shown under a [PageTrail], which says where the doctor came from.
  final List<AppBreadcrumb> breadcrumbs;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final muted = AppText.secondary.copyWith(color: t.muted);
    PageNames.report(context, title);
    Widget? above;
    if (breadcrumbs.isNotEmpty && !PageTrail.isShown(context)) {
      final parts = <Widget>[];
      for (var i = 0; i < breadcrumbs.length; i++) {
        final crumb = breadcrumbs[i];
        final last = i == breadcrumbs.length - 1;
        if (i > 0) parts.add(Text(' / ', style: muted));
        parts.add(
          last || crumb.onTap == null
              ? Text(crumb.label, style: muted)
              : AppLink(
                  label: crumb.label,
                  onTap: crumb.onTap,
                  style: AppText.secondary,
                ),
        );
      }
      above = Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: parts,
      );
    } else if (overline != null) {
      above = Text(overline!, style: muted);
    }

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpace.lg,
      runSpacing: AppSpace.md,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (above != null) ...[above, const SizedBox(height: 2)],
            Text(title, style: AppText.pageTitle.copyWith(color: t.ink)),
          ],
        ),
        if (actions.isNotEmpty)
          Wrap(
            spacing: AppSpace.md,
            runSpacing: AppSpace.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          ),
      ],
    );
  }
}
