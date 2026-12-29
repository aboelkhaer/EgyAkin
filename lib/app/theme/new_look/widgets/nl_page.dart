import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../responsive/breakpoints.dart';
import '../../../routes/page_steps.dart';
import '../../../shared/widgets/keyboard_dismisser.dart';
import '../../../shared/widgets/page_trail.dart';
import '../new_look_theme.dart';
import 'nl_own_text.dart';
import 'nl_wine_header.dart';

/// Frame for a signed-in page (v4 screens, change password, email
/// verification).
///
/// Phone and tablet: a plain bar with back and title, then the content
/// centred at up to [maxWidth]. Desktop layout (≥ 900): no bar; the back
/// button sits in the page header beside the title and [actions], and the
/// content starts under the title at up to [desktopMaxWidth]. The page
/// scrolls.
class NLPageScaffold extends StatelessWidget {
  const NLPageScaffold({
    super.key,
    required this.title,
    required this.child,
    this.maxWidth = 520,
    this.desktopMaxWidth,
    this.onBack,
    this.pinned,
    this.actions = const [],
    this.subtitle,
    this.subtitleOnPhone = false,
    this.dragClosesKeyboard = false,
    this.phoneHeader,
  });

  /// Phones and tablets: a dark head of the page's own, drawn up under the
  /// status bar. It holds [pinned] itself.
  final Widget? phoneHeader;

  /// Phones: dragging the page closes the keyboard, for a page with one long
  /// text and more to do under it.
  final bool dragClosesKeyboard;

  /// Content width on desktop; defaults to [maxWidth]. Lists and tables
  /// pass [ContentWidth.dashboard] to use the whole page.
  final double? desktopMaxWidth;

  /// Desktop only: buttons at the end of the header row.
  final List<Widget> actions;

  /// Muted line under the title; on phones and tablets only with
  /// [subtitleOnPhone].
  final String? subtitle;
  final bool subtitleOnPhone;

  /// Stays under the title while the page scrolls.
  final Widget? pinned;

  final String title;
  final Widget child;
  final double maxWidth;

  /// Defaults to `Navigator.maybePop`.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) return _desktop(context);
    final c = context.nl;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final line = subtitleOnPhone ? subtitle : null;
    final head = phoneHeader;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: c.background,
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              head ??
                  NLWineHeader(
                    title: title,
                    subtitle: line,
                    subtitleKey: const ValueKey('nl-page-subtitle'),
                    onBack: onBack,
                    backKey: const ValueKey('nl-page-back'),
                    maxWidth: maxWidth < 720 ? 720 : maxWidth,
                  ),
              if (head == null) ?pinned,
              Expanded(
                child: NotificationListener<ScrollUpdateNotification>(
                  onNotification: (scroll) {
                    // Depth 0: the page, not a list or a text field in it.
                    if (dragClosesKeyboard &&
                        scroll.depth == 0 &&
                        scroll.dragDetails != null) {
                      dismissKeyboard();
                    }
                    return false;
                  },
                  child: SingleChildScrollView(
                    padding: head == null
                        ? EdgeInsets.fromLTRB(20, 24, 20, 32 + bottom)
                        : EdgeInsets.fromLTRB(16, 16, 16, 32 + bottom),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: maxWidth),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _desktop(BuildContext context) {
    final c = context.nl;
    final width = desktopMaxWidth ?? maxWidth;
    Widget framed(Widget child) => Align(
      alignment: AlignmentDirectional.topStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: child,
      ),
    );
    return Scaffold(
      backgroundColor: c.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              NLDesktopPageHeader.gutter,
              24,
              NLDesktopPageHeader.gutter,
              16,
            ),
            child: framed(
              NLDesktopPageHeader(
                title: title,
                subtitle: subtitle,
                onBack: onBack,
                actions: actions,
              ),
            ),
          ),
          if (pinned != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: NLDesktopPageHeader.gutter,
              ),
              child: framed(pinned!),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                NLDesktopPageHeader.gutter,
                8,
                NLDesktopPageHeader.gutter,
                40,
              ),
              child: framed(child),
            ),
          ),
        ],
      ),
    );
  }
}

/// Desktop page header: a back button, the title (and a muted [subtitle])
/// and [actions] at the end of the same row. Replaces the phone's top bar.
/// Under a [PageTrail] the trail has the back button.
class NLDesktopPageHeader extends StatelessWidget {
  const NLDesktopPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.showBack = true,
  });

  /// Space between the page edges and the content on desktop.
  static const double gutter = 40;

  final String title;
  final String? subtitle;

  /// Defaults to `Navigator.maybePop`.
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    PageNames.report(context, title);
    return Row(
      children: [
        if (showBack && !PageTrail.isShown(context)) ...[
          NLDesktopBackButton(
            key: const ValueKey('nl-page-back'),
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 16),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.heading2.copyWith(color: c.text),
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.small.copyWith(color: c.muted),
                ),
            ],
          ),
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(width: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: actions,
          ),
        ],
      ],
    );
  }
}

/// The desktop back button: a 44px outlined square at the start of a page
/// header.
class NLDesktopBackButton extends StatelessWidget {
  const NLDesktopBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return SizedBox.square(
      dimension: NewLookMetrics.minTap,
      child: Tooltip(
        message: MaterialLocalizations.of(context).backButtonTooltip,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            foregroundColor: c.text,
            backgroundColor: c.surface,
            side: BorderSide(color: c.hairline),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            ),
          ),
          child: Icon(
            Icons.arrow_back_rounded,
            size: 20,
            semanticLabel: MaterialLocalizations.of(
              context,
            ).backButtonTooltip,
          ),
        ),
      ),
    );
  }
}

/// Cards side by side on wide pages: as many columns of at least
/// [minItemWidth] as fit (up to [maxColumns]), each card the same width.
/// One column when the page is narrow.
class NLCardGrid extends StatelessWidget {
  const NLCardGrid({
    super.key,
    required this.children,
    this.minItemWidth = 340,
    this.maxColumns = 3,
    this.spacing = 16,
  });

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final fit = ((width + spacing) / (minItemWidth + spacing)).floor();
        final columns = fit.clamp(1, maxColumns);
        final item = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: item, child: child),
          ],
        );
      },
    );
  }
}

/// The title line of a card: what it is about, as an icon and a name.
class NLCardTitle extends StatelessWidget {
  const NLCardTitle(this.title, {super.key, this.icon, this.color});

  final String title;
  final IconData? icon;

  /// The name's color; the text color when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: color ?? c.accent),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: NLOwnText(
            title,
            style: context.nlType.label.copyWith(
              fontWeight: FontWeight.w700,
              color: color ?? c.text,
            ),
          ),
        ),
      ],
    );
  }
}

/// Card on the page background: surface fill, hairline border, 16 corners.
class NLCard extends StatelessWidget {
  const NLCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(NewLookMetrics.cardRadius + 2);
    // A Material, so fields and ink work wherever the card is placed.
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: c.isDark
            ? null
            : [
                BoxShadow(
                  color: c.primary.withValues(alpha: .05),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: c.hairline.withValues(alpha: .85)),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// An icon on a soft accent tile, at the start of a card or a sheet.
class NLIconTile extends StatelessWidget {
  const NLIconTile(this.icon, {super.key, this.size = 40});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: c.isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size / 2, color: c.accent),
    );
  }
}

/// The top of a sheet: its icon, title and a quieter line under it.
class NLSheetHeader extends StatelessWidget {
  const NLSheetHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Row(
      children: [
        NLIconTile(icon, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: type.heading2.copyWith(fontSize: 19, color: c.text),
                ),
              ),
              if (subtitle case final subtitle?)
                Text(
                  subtitle,
                  style: type.small.copyWith(fontSize: 13, color: c.muted),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
