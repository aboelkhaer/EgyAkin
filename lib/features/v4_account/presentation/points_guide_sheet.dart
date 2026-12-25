import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';

import '../../../exports.dart';
import '../data/account_api.dart';

/// "How points work": what gives points now, and the badges.
Future<void> showPointsGuide(BuildContext context, {AccountApi? api}) =>
    showCentersSheet<void>(
      context,
      titleBesideClose: true,
      builder: (_) => PointsGuideSheet(api: api ?? sl<AccountApi>()),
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
    final type = context.nlType;
    final guide = _guide;
    final error = _error;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.tr('How points work'),
              style: type.heading2.copyWith(color: c.text),
            ),
          ),
          const SizedBox(height: 12),
          if (error != null) ...[
            NLNotice(
              icon: Icons.warning_amber_rounded,
              text: centersErrorText(context, error),
            ),
            const SizedBox(height: 12),
            NLSecondaryButton(
              label: context.tr(AppStrings.tryAgain),
              leading: Icon(Icons.refresh_rounded, size: 20, color: c.text),
              onPressed: _load,
            ),
          ] else if (guide == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            for (final rule in guide.rules) _rule(context, rule),
            if (guide.badges.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                context.tr('Badges'),
                style: type.label.copyWith(color: c.text),
              ),
              const SizedBox(height: 4),
              for (final badge in guide.badges) _badge(context, badge),
            ],
          ],
        ],
      ),
    );
  }

  Widget _rule(BuildContext context, PointsRule rule) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      key: ValueKey('points-rule-${rule.key}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              rule.text,
              style: type.small.copyWith(color: c.text),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '+${rule.points}',
            textDirection: TextDirection.ltr,
            style: type.label.copyWith(
              fontWeight: FontWeight.w700,
              color: c.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, PointsBadge badge) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.military_tech_outlined, size: 22, color: c.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NLOwnText(
                  badge.name,
                  style: type.label.copyWith(color: c.text),
                ),
                if (badge.description case final text?)
                  NLOwnText(text, style: type.small.copyWith(color: c.muted)),
              ],
            ),
          ),
          if (badge.score > 0) ...[
            const SizedBox(width: 12),
            Text(
              context
                  .tr('From {count} points')
                  .replaceAll('{count}', '${badge.score}'),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
        ],
      ),
    );
  }
}
