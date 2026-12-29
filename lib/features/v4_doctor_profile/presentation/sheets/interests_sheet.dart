import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../v4_centers/presentation/widgets/choice_row.dart';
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
      isDirty: () => !setEquals(_before, _chosen),
      onSave: _save,
      pinned: options == null ? null : _search(context, options),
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

  Widget _search(BuildContext context, ProfileOptions options) {
    final limit = options.interestsLimit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLTextField(
          key: const ValueKey('interests-search'),
          label: '',
          hint: context.tr('Search'),
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 8),
        Text(
          context
              .tr('{count} of {limit} chosen')
              .replaceAll('{count}', '${_chosen.length}')
              .replaceAll('{limit}', '$limit'),
          key: const ValueKey('interests-count'),
          style: context.nlType.small.copyWith(color: context.nl.muted),
        ),
        const SizedBox(height: 4),
      ],
    );
  }

  Widget _list(BuildContext context, ProfileOptions options) {
    final c = context.nl;
    final type = context.nlType;
    final lang = profileLanguage(context);
    final full = _chosen.length >= options.interestsLimit;
    final shown = options.interests.where(_matches).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              context.tr('Nothing matches'),
              textAlign: TextAlign.center,
              style: type.body.copyWith(color: c.muted),
            ),
          ),
        for (final interest in shown)
          ChoiceRow(
            key: ValueKey('pick-${interest.key}'),
            check: true,
            title: interest.labelFor(lang),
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
