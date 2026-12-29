import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';

import '../../../exports.dart';
import '../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel;
import '../data/account_api.dart';

Color _inset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// "How points work": what gives points now, and the badges.
Future<void> showPointsGuide(BuildContext context, {AccountApi? api}) =>
    showCentersSheet<void>(
      context,
      builder: (_) => NewLookTheme(
        isDark: context.nl.isDark,
        child: PointsGuideSheet(api: api ?? sl<AccountApi>()),
      ),
    );

/// The link that opens it; nothing where the server has no guide.
class PointsGuideLink extends StatelessWidget {
  const PointsGuideLink({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<AccountApi>()) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: NLLink(
        key: const ValueKey('points-guide-link'),
        label: context.tr('How points work'),
        icon: Icons.stars_rounded,
        color: color,
        onTap: () => unawaited(showPointsGuide(context)),
      ),
    );
  }
}

class PointsGuideSheet extends StatefulWidget {
  const PointsGuideSheet({super.key, required this.api});

  final AccountApi api;

  @override
  State<PointsGuideSheet> createState() => _PointsGuideSheetState();
}

class _PointsGuideSheetState extends State<PointsGuideSheet> {
  PointsGuide? _guide;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final guide = await widget.api.pointsGuide();
      if (mounted) setState(() => _guide = guide);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final guide = _guide;
    final error = _error;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: _head(context),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (error != null) ...[
                  NLNotice(
                    icon: Icons.warning_amber_rounded,
                    text: centersErrorText(context, error),
                  ),
                  const SizedBox(height: 12),
                  NLSecondaryButton(
                    label: context.tr(AppStrings.tryAgain),
                    radius: 14,
                    leading: Icon(
                      Icons.refresh_rounded,
                      size: 20,
                      color: c.accent,
                    ),
                    onPressed: _load,
                  ),
                ] else if (guide == null)
                  for (var i = 0; i < 4; i++)
                    Container(
                      height: 56,
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: _inset(c),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    )
                else ...[
                  if (guide.rules.isNotEmpty) ...[
                    _section(
                      context,
                      Icons.bolt_rounded,
                      context.tr('Ways to earn points'),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: _inset(c),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (i, rule) in guide.rules.indexed) ...[
                            if (i > 0) Divider(height: 1, color: c.hairline),
                            _rule(context, rule),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (guide.badges.isNotEmpty) ...[
                    if (guide.rules.isNotEmpty) const SizedBox(height: 20),
                    _section(
                      context,
                      Icons.military_tech_outlined,
                      context.tr('Badges'),
                    ),
                    for (final (i, badge) in guide.badges.indexed)
                      _badge(
                        context,
                        badge,
                        last: i == guide.badges.length - 1,
                      ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _head(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return PatientPanel(
      borderRadius: BorderRadius.circular(20),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: c.paper,
              borderRadius: BorderRadius.circular(15),
              boxShadow: homeShadow(c),
            ),
            child: Icon(Icons.stars_rounded, size: 26, color: c.paperText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    context.tr('How points work'),
                    style: type.heading2.copyWith(
                      fontSize: 19,
                      height: 1.25,
                      color: c.panelText,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  context.tr('Earn points and unlock badges as you take part'),
                  style: type.small.copyWith(fontSize: 13, color: c.panelMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, IconData icon, String title) {
    final c = context.nl;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          NLIconTile(icon, size: 28),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: context.nlType.label.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconOf(String key) => switch (key) {
    'case_submitted' => Icons.task_alt_rounded,
    'case_complete' => Icons.fact_check_outlined,
    'outcome_on_time' => Icons.schedule_rounded,
    'section_saved' => Icons.save_outlined,
    'query_answered' => Icons.question_answer_outlined,
    'challenge_correct' => Icons.quiz_outlined,
    'case_week_vote' => Icons.how_to_vote_outlined,
    'case_week_owner' => Icons.emoji_events_outlined,
    'colleague_joined' => Icons.person_add_alt_outlined,
    _ => Icons.star_outline_rounded,
  };

  Widget _rule(BuildContext context, PointsRule rule) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      key: ValueKey('points-rule-${rule.key}'),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(_iconOf(rule.key), size: 18, color: c.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              rule.text,
              style: type.small.copyWith(
                fontSize: 13.5,
                height: 1.35,
                fontWeight: FontWeight.w500,
                color: c.text,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            constraints: const BoxConstraints(minWidth: 42),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              gradient: c.primaryGradient,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '+${rule.points}',
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
              style: type.label.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: c.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// One step of the badges, joined to the next by a line.
  Widget _badge(BuildContext context, PointsBadge badge, {required bool last}) {
    final c = context.nl;
    final type = context.nlType;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.warning.withValues(alpha: c.isDark ? .18 : .12),
                    border: Border.all(color: c.warning.withValues(alpha: .35)),
                  ),
                  child: Icon(
                    Icons.military_tech_rounded,
                    size: 21,
                    color: c.warning,
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: c.warning.withValues(alpha: .25),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: last ? 0 : 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _inset(c),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NLOwnText(
                    badge.name,
                    style: type.label.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                  if (badge.description case final text?) ...[
                    const SizedBox(height: 2),
                    NLOwnText(
                      text,
                      style: type.small.copyWith(
                        fontSize: 12.5,
                        height: 1.35,
                        color: c.muted,
                      ),
                    ),
                  ],
                  if (badge.score > 0) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: c.warning.withValues(
                            alpha: c.isDark ? .16 : .1,
                          ),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.stars_rounded,
                              size: 13,
                              color: c.warning,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                context
                                    .tr('From {count} points')
                                    .replaceAll('{count}', '${badge.score}'),
                                style: type.small.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: c.isDark ? c.warning : c.text,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
