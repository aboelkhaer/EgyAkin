import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import '../widgets/profile_parts.dart';
import 'profile_sheet_frame.dart';

/// Picks my interests from the server's list.
class InterestsSheet extends StatefulWidget {
  const InterestsSheet({super.key, required this.api, required this.selected});

  final DoctorProfileApi api;
  final List<ProfileLabel> selected;

  @override
  State<InterestsSheet> createState() => _InterestsSheetState();
}

class _InterestsSheetState extends State<InterestsSheet> {
  late final Set<String> _before = {for (final i in widget.selected) i.key};
  late final Set<String> _chosen = {..._before};
  ProfileOptions? _options;
  bool _failed = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final options = await widget.api.options();
      if (mounted) setState(() => _options = options);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  bool _matches(ProfileLabel interest) {
    final query = _query.trim().toLowerCase();
    return query.isEmpty ||
        interest.label.toLowerCase().contains(query) ||
        (interest.labelAr ?? '').contains(query);
  }

  Future<DoctorProfile>? _save() {
    final options = _options;
    if (options == null) return null;
    return widget.api.saveProfile(
      interests: [
        for (final interest in options.interests)
          if (_chosen.contains(interest.key)) interest.key,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    return ProfileSheetFrame(
      icon: Icons.interests_outlined,
      title: context.tr('Interests'),
      subtitle: context.tr('Choose the fields you work on'),
      headerBelow: options == null
          ? null
          : _Count(chosen: _chosen.length, limit: options.interestsLimit),
      isDirty: () => !setEquals(_before, _chosen),
      onSave: _save,
      pinned: options == null ? null : _search(context),
      child: options != null
          ? _list(context, options)
          : _failed
          ? ProfileLoadProblem(onRetry: _load)
          : const NLSkeleton(
              kind: NLSkeletonKind.rows,
              count: 4,
              padding: EdgeInsets.zero,
              framed: false,
            ),
    );
  }

  Widget _search(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: NLTextField(
      key: const ValueKey('interests-search'),
      label: '',
      hint: context.tr('Search'),
      icon: Icons.search_rounded,
      soft: true,
      textInputAction: TextInputAction.search,
      onChanged: (v) => setState(() => _query = v),
    ),
  );

  Widget _list(BuildContext context, ProfileOptions options) {
    final c = context.nl;
    final lang = profileLanguage(context);
    final full = _chosen.length >= options.interestsLimit;
    final shown = options.interests.where(_matches).toList();
    if (shown.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          children: [
            const NLIconTile(Icons.search_off_rounded, size: 48),
            const SizedBox(height: 10),
            Text(
              context.tr('Nothing matches'),
              textAlign: TextAlign.center,
              style: context.nlType.body.copyWith(color: c.muted),
            ),
          ],
        ),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final interest in shown)
          _InterestChip(
            key: ValueKey('pick-${interest.key}'),
            label: interest.labelFor(lang),
            selected: _chosen.contains(interest.key),
            // At the limit one has to go before another comes in.
            onTap: full && !_chosen.contains(interest.key)
                ? null
                : () => setState(() {
                    if (!_chosen.remove(interest.key)) {
                      _chosen.add(interest.key);
                    }
                  }),
          ),
      ],
    );
  }
}

/// How many are chosen of how many may be, on the wine head.
class _Count extends StatelessWidget {
  const _Count({required this.chosen, required this.limit});

  final int chosen;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: nlWineGlass(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context
                .tr('{count} of {limit} chosen')
                .replaceAll('{count}', '$chosen')
                .replaceAll('{limit}', '$limit'),
            key: const ValueKey('interests-count'),
            style: context.nlType.label.copyWith(
              fontSize: 13,
              color: c.panelText,
            ),
          ),
          const SizedBox(height: 7),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                  end: limit <= 0 ? 0 : (chosen / limit).clamp(0.0, 1.0),
                ),
                duration: NewLookMetrics.reduceMotion(context)
                    ? Duration.zero
                    : NewLookMetrics.page,
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 5,
                  color: c.panelAccent,
                  backgroundColor: Colors.white.withValues(alpha: .14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One field of work to switch on or off. Null [onTap]: no room for it.
class _InterestChip extends StatelessWidget {
  const _InterestChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final shape = BorderRadius.circular(NewLookMetrics.pillRadius);
    final ink = selected
        ? c.onPrimary
        : onTap == null
        ? c.muted
        : c.text;
    return Semantics(
      button: true,
      checked: selected,
      enabled: onTap != null,
      child: AnimatedContainer(
        duration: NewLookMetrics.reduceMotion(context)
            ? Duration.zero
            : NewLookMetrics.tap,
        decoration: BoxDecoration(
          color: selected ? null : c.field,
          gradient: selected ? c.primaryGradient : null,
          borderRadius: shape,
          border: Border.all(color: selected ? Colors.transparent : c.border),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: NewLookMetrics.minTap,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 16, 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      selected ? Icons.check_rounded : Icons.add_rounded,
                      size: 17,
                      color: selected || onTap == null ? ink : c.accent,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        label,
                        style: context.nlType.label.copyWith(
                          fontSize: 14,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
