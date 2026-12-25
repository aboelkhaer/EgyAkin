import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/page_steps.dart';
import 'package:egy_akin/app/theme/new_look/new_look_theme.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_menu.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

/// Desktop: the way back, over every page that was opened from another one:
/// a Back button, then where the doctor came from and where they are.
/// Nothing on phones, whose headers have their own arrow ([PageFromLine]).
class PageTrail extends StatefulWidget {
  const PageTrail({super.key, required this.route, required this.child});

  static const double height = 52;

  final Route<dynamic>? route;
  final Widget child;

  /// Whether the way back is shown over the page around [context], so that
  /// the page doesn't show a back button of its own as well.
  static bool isShown(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_TrailScope>()?.shown ?? false;

  @override
  State<PageTrail> createState() => _PageTrailState();
}

class _PageTrailState extends State<PageTrail> {
  /// Kept while the page closes, so that the bar leaves together with it.
  List<PageStep> _steps = const [];

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final wide = context.isDesktopLayout && DesktopShellScope.isActive(context);
    return ListenableBuilder(
      listenable: PageNames.changes,
      child: widget.child,
      builder: (context, child) {
        if (route != null && route.isActive) {
          _steps = DesktopShellController.instance.stepsTo(route);
        }
        final shown = wide && _steps.length > 1;
        final media = MediaQuery.of(context);
        return ColoredBox(
          color: shown ? context.nl.background : Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (shown)
                SafeArea(
                  bottom: false,
                  child: SizedBox(
                    height: PageTrail.height,
                    child: _TrailBar(steps: _steps),
                  ),
                ),
              // Keyed, so the page keeps what is typed in it when the window
              // is resized.
              Expanded(
                key: const ValueKey('page-under-trail'),
                child: _TrailScope(
                  shown: shown,
                  child: MediaQuery(
                    data: shown
                        ? media
                              .removePadding(removeTop: true)
                              .copyWith(
                                size: Size(
                                  media.size.width,
                                  media.size.height -
                                      media.padding.top -
                                      PageTrail.height,
                                ),
                              )
                        : media,
                    child: child!,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TrailScope extends InheritedWidget {
  const _TrailScope({required this.shown, required super.child});

  final bool shown;

  @override
  bool updateShouldNotify(_TrailScope old) => shown != old.shown;
}

class _TrailBar extends StatelessWidget {
  const _TrailBar({required this.steps});

  final List<PageStep> steps;

  /// More steps than this are behind a "…" menu.
  static const _most = 4;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final navigator = Navigator.of(context);
    void goTo(PageStep step) =>
        DesktopShellController.instance.backTo(step, navigator: navigator);

    final named = [
      for (final step in steps)
        if (PageNames.of(context, step) case final name?) (step, name),
    ];
    final before = PageNames.of(context, steps[steps.length - 2]);
    final hidden = named.length > _most
        ? named.sublist(1, named.length - 2)
        : const <(PageStep, String)>[];

    Widget arrow() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Icon(Icons.chevron_right_rounded, size: 18, color: c.muted),
    );

    final crumbs = <Widget>[];
    for (final (i, (step, name)) in named.indexed) {
      if (hidden.isNotEmpty && i > 0 && i < named.length - 2) {
        if (i > 1) continue;
        crumbs
          ..add(arrow())
          ..add(
            NLMenuButton(
              key: const ValueKey('page-trail-more'),
              icon: Icons.more_horiz_rounded,
              tooltip: context.tr('Pages in between'),
              items: [
                for (final (step, name) in hidden)
                  NLMenuItem(
                    label: name,
                    icon: Icons.arrow_back_rounded,
                    onTap: () => goTo(step),
                  ),
              ],
            ),
          );
        continue;
      }
      if (i > 0) crumbs.add(arrow());
      final last = identical(step, steps.last);
      crumbs.add(
        Flexible(
          child: last
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.small.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : _Crumb(name: name, onTap: () => goTo(step)),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 10, 28, 4),
      child: Row(
        children: [
          Tooltip(
            message: [
              before == null
                  ? context.tr('Back')
                  : '${context.tr('Back to')} $before',
              'Esc',
            ].join(' · '),
            child: OutlinedButton.icon(
              key: const ValueKey('page-trail-back'),
              onPressed: navigator.maybePop,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                foregroundColor: c.text,
                backgroundColor: c.surface,
                side: BorderSide(color: c.hairline),
                shape: const StadiumBorder(),
                textStyle: type.small.copyWith(fontWeight: FontWeight.w600),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(context.tr('Back')),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              container: true,
              label: context.tr('The way to this page'),
              child: Row(children: crumbs),
            ),
          ),
        ],
      ),
    );
  }
}

class _Crumb extends StatelessWidget {
  const _Crumb({required this.name, required this.onTap});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 34),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: c.muted,
        textStyle: context.nlType.small,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

/// Phones: a small line over a page's title that names the page Back goes to
/// ("Profile ›"). [name] is what this page is called for the pages opened
/// from it.
class PageFromLine extends StatelessWidget {
  const PageFromLine({
    super.key,
    required this.child,
    this.name,
    this.color,
    this.centered = false,
  });

  /// The title.
  final Widget child;
  final String? name;

  /// On a dark or coloured header.
  final Color? color;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    if (name != null) PageNames.report(context, name!);
    return ListenableBuilder(
      listenable: PageNames.changes,
      child: child,
      builder: (context, title) {
        final from = context.isDesktopLayout ? null : PageNames.before(context);
        final color = this.color ?? context.nl.muted;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: centered
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            if (from != null)
              Semantics(
                label: '${context.tr('Back to')} $from',
                excludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        from,
                        key: const ValueKey('page-from'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.nlType.small.copyWith(
                          fontSize: 12,
                          height: 1.3,
                          color: color,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 14, color: color),
                  ],
                ),
              ),
            title!,
          ],
        );
      },
    );
  }
}
