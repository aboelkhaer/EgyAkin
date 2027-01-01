import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import '../../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel;

/// Marks the section page, whose questions stand on cards of their own.
class SectionFormLook extends InheritedWidget {
  const SectionFormLook({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SectionFormLook>() != null;

  /// The fill of a row or a choice inside a card.
  static Color inset(NewLookColors c) =>
      c.isDark ? c.text.withValues(alpha: .06) : c.background;

  @override
  bool updateShouldNotify(SectionFormLook oldWidget) => false;
}

/// The card of one question.
class SectionQuestionCard extends StatelessWidget {
  const SectionQuestionCard({
    super.key,
    required this.child,
    this.highlighted = false,
    this.nested = false,
  });

  final Widget child;
  final bool highlighted;

  /// Shown because of another answer.
  final bool nested;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(18);
    final card = AnimatedContainer(
      duration: NewLookMetrics.reduceMotion(context)
          ? Duration.zero
          : NewLookMetrics.tap,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      decoration: BoxDecoration(
        color: highlighted
            ? c.primary.withValues(alpha: c.isDark ? .18 : .06)
            : c.surface,
        borderRadius: radius,
        border: Border.all(
          color: highlighted
              ? context.nlFocus
              : c.hairline.withValues(alpha: .8),
        ),
        boxShadow: homeShadow(c),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
    if (!nested) return card;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 18),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: -10,
            top: 0,
            bottom: 10,
            child: Container(
              width: 3,
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: .3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          card,
        ],
      ),
    );
  }
}

/// The name of a part of the section.
class SectionPartTitle extends StatelessWidget {
  const SectionPartTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, 12, 2, 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              gradient: c.primaryGradient,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: context.nlType.label.copyWith(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A wide action above the questions.
class SectionActionTile extends StatelessWidget {
  const SectionActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(16);
    return HomePress(
      scale: .98,
      child: Semantics(
        button: true,
        child: Material(
          color: c.accent.withValues(alpha: c.isDark ? .12 : .06),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: c.accent.withValues(alpha: .18)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 9, 10, 9),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: c.accent),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: context.nlType.label.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: c.accent,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 20, color: c.accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The wine head of the section page on a phone.
class SectionFormHeader extends StatelessWidget {
  const SectionFormHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.status,
  });

  final String title;
  final String? subtitle;

  /// Whether the answers are saved.
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final line = subtitle;
    return PatientPanel(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      padding: EdgeInsets.fromLTRB(
        12,
        MediaQuery.paddingOf(context).top + 6,
        16,
        14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('nl-page-back'),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => Navigator.of(context).maybePop(),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(40),
                  minimumSize: const Size.square(40),
                  padding: EdgeInsets.zero,
                  backgroundColor: Colors.white.withValues(alpha: .1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  size: 20,
                  color: c.panelText,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PageFromLine(
                      name: title,
                      color: c.panelMuted,
                      child: Semantics(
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
                      ),
                    ),
                    if (line != null && line.isNotEmpty)
                      Text(
                        line,
                        key: const ValueKey('nl-page-subtitle'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(
                          fontSize: 12.5,
                          color: c.panelMuted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          ?status,
        ],
      ),
    );
  }
}
