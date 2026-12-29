import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

/// The icons of the three steps of a new patient.
const addPatientStepIcons = [
  Icons.person_outline_rounded,
  Icons.folder_copy_outlined,
  Icons.verified_user_outlined,
];

/// The phone's wine header: back, the title and where the doctor is.
class AddPatientHeader extends StatelessWidget {
  const AddPatientHeader({
    super.key,
    required this.onBack,
    required this.step,
    required this.titles,
    this.typing = false,
  });

  /// The keyboard is up: the steps wait until it is gone.
  final bool typing;

  final VoidCallback onBack;
  final int step;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final ink = c.onPrimary;
    final top = MediaQuery.paddingOf(context).top;
    const radius = BorderRadius.vertical(bottom: Radius.circular(26));
    Widget ring(double size) => IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ink.withValues(alpha: .08), width: 1.2),
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: c.isDark
                ? const [
                    Color(0xFF2E0D16),
                    Color(0xFF5C1727),
                    Color(0xFF7A1E31),
                  ]
                : [
                    const Color(0xFF2A0B13),
                    c.primary,
                    Color.lerp(c.primary, c.accent, .45)!,
                  ],
            stops: const [0, .55, 1],
          ),
          borderRadius: radius,
          boxShadow: homeShadow(c, tint: c.primary),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              PositionedDirectional(end: -70, top: -80, child: ring(230)),
              PositionedDirectional(end: -25, top: -35, child: ring(140)),
              Padding(
                padding: EdgeInsets.fromLTRB(16, top + 6, 16, 14),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              key: const ValueKey('add-top-back'),
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                              onPressed: onBack,
                              style: IconButton.styleFrom(
                                fixedSize: const Size.square(42),
                                backgroundColor: ink.withValues(alpha: .12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(13),
                                ),
                              ),
                              icon: Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                                color: ink,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: PageFromLine(
                                color: ink.withValues(alpha: .7),
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    context.tr('New patient'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: type.heading2.copyWith(
                                      fontSize: 19,
                                      height: 1.25,
                                      color: ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: ink.withValues(alpha: .12),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(
                                  color: ink.withValues(alpha: .16),
                                ),
                              ),
                              child: Text(
                                context
                                    .tr('Step {step} of {total}')
                                    .replaceAll('{step}', '${step + 1}')
                                    .replaceAll('{total}', '${titles.length}'),
                                style: type.label.copyWith(
                                  fontSize: 11.5,
                                  color: ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                        AnimatedSize(
                          duration: NewLookMetrics.reduceMotion(context)
                              ? Duration.zero
                              : NewLookMetrics.tap,
                          alignment: Alignment.topCenter,
                          child: typing
                              ? const SizedBox(width: double.infinity)
                              : Padding(
                                  padding: const EdgeInsets.only(top: 14),
                                  child: _Steps(step: step, titles: titles),
                                ),
                        ),
                      ],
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
}

class _Steps extends StatelessWidget {
  const _Steps({required this.step, required this.titles});

  final int step;
  final List<String> titles;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final ink = c.onPrimary;
    final type = context.nlType.label;
    final duration = NewLookMetrics.reduceMotion(context)
        ? Duration.zero
        : NewLookMetrics.page;
    return Semantics(
      label: titles[step],
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, title) in titles.indexed)
            Expanded(
              child: Column(
                children: [
                  SizedBox(
                    height: 30,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 2,
                                color: i == 0
                                    ? Colors.transparent
                                    : ink.withValues(
                                        alpha: i <= step ? .8 : .18,
                                      ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 2,
                                color: i == titles.length - 1
                                    ? Colors.transparent
                                    : ink.withValues(
                                        alpha: i < step ? .8 : .18,
                                      ),
                              ),
                            ),
                          ],
                        ),
                        AnimatedContainer(
                          duration: duration,
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i <= step
                                ? ink
                                : Color.alphaBlend(
                                    ink.withValues(alpha: .14),
                                    c.isDark
                                        ? const Color(0xFF5C1727)
                                        : c.primary,
                                  ),
                            border: Border.all(
                              color: ink.withValues(alpha: i <= step ? 1 : .25),
                            ),
                          ),
                          child: i < step
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: c.primary,
                                )
                              : Text(
                                  '${i + 1}',
                                  style: type.copyWith(
                                    fontSize: 13,
                                    height: 1,
                                    fontWeight: FontWeight.w700,
                                    color: i == step
                                        ? c.primary
                                        : ink.withValues(alpha: .75),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.copyWith(
                        fontSize: 11.5,
                        height: 1.25,
                        fontWeight: i == step
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: ink.withValues(alpha: i <= step ? 1 : .65),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A group of fields on the phone.
class AddPatientSection extends StatelessWidget {
  const AddPatientSection({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.trailing,
  });

  final IconData icon;

  /// Words, or a label of its own.
  final Object title;
  final List<Widget> children;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final title = this.title;
    return HomeSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              NLIconTile(icon, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: title is Widget
                    ? title
                    : Text(
                        '$title',
                        style: context.nlType.label.copyWith(
                          fontSize: 15.5,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: c.text,
                        ),
                      ),
              ),
              ?trailing,
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              height: 1,
              thickness: 1,
              color: c.hairline.withValues(alpha: .7),
            ),
          ),
          ...children,
        ],
      ),
    );
  }
}

/// A quiet line on a tinted strip.
class AddPatientHint extends StatelessWidget {
  const AddPatientHint({super.key, required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: c.isDark ? c.text.withValues(alpha: .05) : c.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 15, color: c.muted),
          ),
          const SizedBox(width: 8),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// The box of a choice that can be on or off.
BoxDecoration addPatientChoice(BuildContext context, bool on) {
  final c = context.nl;
  final line = context.nlSelected.line;
  return BoxDecoration(
    color: on
        ? Color.alphaBlend(
            c.accent.withValues(alpha: c.isDark ? .12 : .05),
            c.surface,
          )
        : c.surface,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: on ? line : c.hairline, width: on ? 1.5 : 1),
    boxShadow: on ? null : homeShadow(c),
  );
}

/// Fades and lifts each new step into place.
class AddPatientEntrance extends StatelessWidget {
  const AddPatientEntrance({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (NewLookMetrics.reduceMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 14),
          child: child,
        ),
      ),
    );
  }
}
