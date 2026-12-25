import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/doctor_profile_api.dart';
import '../cubit/doctor_profile_cubit.dart';
import 'profile_parts.dart';
import 'profile_sections.dart';

/// "My professional profile" on the Profile tab: how full it is, the next
/// step, and my followers. Nothing until the server answers, so the tab is
/// as it was on a server without profiles.
class MyProfileCard extends StatefulWidget {
  const MyProfileCard({
    super.key,
    required this.api,
    required this.onOpen,
    this.padding = EdgeInsets.zero,
    this.photoRevision = 0,
  });

  final DoctorProfileApi api;

  /// Opens my profile; done when the doctor comes back from it.
  final Future<void> Function() onOpen;

  /// Around the card; there is no gap either while it is hidden.
  final EdgeInsetsGeometry padding;

  /// Another number when my photo changed: the next step may be done.
  final int photoRevision;

  @override
  State<MyProfileCard> createState() => _MyProfileCardState();
}

class _MyProfileCardState extends State<MyProfileCard> {
  late final _cubit = DoctorProfileCubit(widget.api);

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  void didUpdateWidget(MyProfileCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoRevision != widget.photoRevision) {
      unawaited(_cubit.load());
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _open() async {
    await widget.onOpen();
    if (mounted) await _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorProfileCubit, DoctorProfileState>(
      bloc: _cubit,
      builder: (context, state) {
        final profile = state.profile;
        if (profile == null) return const SizedBox.shrink();
        final c = context.nl;
        final type = context.nlType;
        final completeness = profile.completeness;
        final next = completeness?.missing.firstOrNull;
        final counts = profile.counts;
        final card = NLCard(
          key: const ValueKey('my-profile-card'),
          padding: EdgeInsets.zero,
          child: InkWell(
            onTap: _open,
            borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.badge_outlined, color: c.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('My professional profile'),
                          style: type.label.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: c.muted),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context
                        .tr('{followers} followers · {following} following')
                        .replaceAll('{followers}', '${counts.followers}')
                        .replaceAll('{following}', '${counts.following}'),
                    style: type.small.copyWith(color: c.muted),
                  ),
                  if (completeness != null && next != null) ...[
                    const SizedBox(height: 10),
                    ProfileProgressBar(percent: completeness.percent),
                    const SizedBox(height: 6),
                    Text(
                      '${completeness.percent}% · '
                      '${next.labelFor(profileLanguage(context))}',
                      style: type.small.copyWith(color: c.text),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
        return Padding(padding: widget.padding, child: card);
      },
    );
  }
}
