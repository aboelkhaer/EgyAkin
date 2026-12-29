import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../shared/widgets/page_trail.dart';
import '../new_look_theme.dart';

/// The wine ground of the app's page heads.
class NLWinePanel extends StatelessWidget {
  const NLWinePanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = const BorderRadius.vertical(
      bottom: Radius.circular(24),
    ),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    Widget ring(double size) => IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: .07),
            width: 1.2,
          ),
        ),
      ),
    );
    return ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF24090F), Color(0xFF41131F), Color(0xFF5E1626)],
            stops: [0, .5, 1],
          ),
        ),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const AlignmentDirectional(1, .6),
                      radius: 1.1,
                      colors: [
                        const Color(0xFFC3122F).withValues(alpha: .28),
                        const Color(0xFFC3122F).withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(end: -80, top: -90, child: ring(260)),
            PositionedDirectional(end: -30, top: -40, child: ring(160)),
            Padding(
              padding: padding,
              child: DefaultTextStyle.merge(
                style: TextStyle(color: context.nl.panelText),
                child: IconTheme.merge(
                  data: IconThemeData(color: context.nl.panelText),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An icon button on [NLWinePanel].
class NLWineButton extends StatelessWidget {
  const NLWineButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconKey,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Key? iconKey;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return IconButton(
      key: iconKey,
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(40),
        minimumSize: const Size.square(40),
        padding: EdgeInsets.zero,
        backgroundColor: Colors.white.withValues(alpha: .1),
        disabledBackgroundColor: Colors.white.withValues(alpha: .05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
      icon: Icon(
        icon,
        size: 20,
        color: onPressed == null
            ? c.panelText.withValues(alpha: .4)
            : c.panelText,
      ),
    );
  }
}

/// A glass box on [NLWinePanel].
BoxDecoration nlWineGlass({double radius = 14}) => BoxDecoration(
  color: Colors.white.withValues(alpha: .08),
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: Colors.white.withValues(alpha: .13)),
);

/// The wine head of a phone page: back, title, a quieter line, actions and
/// anything that belongs under them. It reaches under the status bar and
/// keeps the status bar light.
class NLWineHeader extends StatelessWidget {
  const NLWineHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.subtitleKey,
    this.titleWidget,
    this.showBack = true,
    this.onBack,
    this.backKey,
    this.backIcon = Icons.arrow_back_rounded,
    this.backTooltip,
    this.actions = const [],
    this.below,
    this.trail = true,
    this.maxWidth = double.infinity,
  });

  final String title;
  final String? subtitle;
  final Key? subtitleKey;

  /// Drawn in place of [title], e.g. a search field.
  final Widget? titleWidget;
  final bool showBack;

  /// Defaults to `Navigator.maybePop`.
  final VoidCallback? onBack;
  final Key? backKey;
  final IconData backIcon;
  final String? backTooltip;
  final List<Widget> actions;
  final Widget? below;

  /// Shows the page before this one over the title.
  final bool trail;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final line = subtitle;
    final name = Semantics(
      header: true,
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: type.label.copyWith(
          fontSize: 18,
          height: 1.3,
          fontWeight: FontWeight.w700,
          color: c.panelText,
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: NLWinePanel(
        padding: EdgeInsetsDirectional.fromSTEB(
          showBack ? 12 : 18,
          MediaQuery.paddingOf(context).top + 6,
          14,
          14,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      if (showBack) ...[
                        NLWineButton(
                          iconKey: backKey,
                          icon: backIcon,
                          tooltip:
                              backTooltip ??
                              MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                          onPressed:
                              onBack ?? () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child:
                            titleWidget ??
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (trail)
                                  PageFromLine(
                                    name: title,
                                    color: c.panelMuted,
                                    child: name,
                                  )
                                else
                                  name,
                                if (line != null && line.isNotEmpty)
                                  Text(
                                    line,
                                    key: subtitleKey,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: type.small.copyWith(
                                      fontSize: 12.5,
                                      height: 1.35,
                                      color: c.panelMuted,
                                    ),
                                  ),
                              ],
                            ),
                      ),
                      for (final action in actions) ...[
                        const SizedBox(width: 6),
                        action,
                      ],
                    ],
                  ),
                ),
                if (below != null) ...[const SizedBox(height: 10), below!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [NLWineHeader] for `Scaffold.appBar`.
class NLWineAppBar extends StatelessWidget implements PreferredSizeWidget {
  const NLWineAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) =>
      NLWineHeader(title: title, onBack: onBack, actions: actions);
}
