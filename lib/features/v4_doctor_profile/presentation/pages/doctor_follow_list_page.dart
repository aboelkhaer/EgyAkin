import 'dart:async';

import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_api/patient_api_models.dart' show PageMeta;
import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import '../../data/follow_changes.dart';
import '../widgets/doctor_card_row.dart';
import '../widgets/profile_parts.dart';
import '../widgets/suggested_doctors_card.dart';

/// Who follows a doctor, or who the doctor follows.
class DoctorFollowListPage extends StatefulWidget {
  const DoctorFollowListPage({
    super.key,
    required this.api,
    required this.doctorId,
    required this.list,
    required this.isMine,
    required this.onOpenDoctor,
  });

  final DoctorProfileApi api;
  final String doctorId;
  final FollowList list;

  /// My own lists: an empty one suggests doctors to follow.
  final bool isMine;
  final ValueChanged<int> onOpenDoctor;

  @override
  State<DoctorFollowListPage> createState() => _DoctorFollowListPageState();
}

class _DoctorFollowListPageState extends State<DoctorFollowListPage> {
  late FollowList _list = widget.list;
  List<DoctorCard> _doctors = const [];
  PageMeta _meta = const PageMeta();
  bool _loading = true;
  bool _failed = false;
  int _request = 0;
  late final StreamSubscription<FollowChange> _follows;

  @override
  void initState() {
    super.initState();
    _follows = FollowChanges.stream.listen(_onFollowChange);
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_follows.cancel());
    super.dispose();
  }

  void _onFollowChange(FollowChange change) {
    if (!mounted) return;
    setState(
      () => _doctors = [
        for (final d in _doctors)
          d.id == change.doctorId ? d.withFollowing(change.following) : d,
      ],
    );
  }

  Future<void> _load({int page = 1}) async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _failed = false;
      if (page == 1) _doctors = const [];
    });
    try {
      final result = await widget.api.doctors(_list, widget.doctorId, page);
      if (!mounted || request != _request) return;
      final known = {for (final d in _doctors) d.id};
      setState(() {
        // Someone new on page 1 pushes a doctor already shown to page 2.
        _doctors = [
          ..._doctors,
          ...result.items.where((d) => !known.contains(d.id)),
        ];
        _meta = result.meta;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || request != _request) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  void _show(int index) {
    final list = FollowList.values[index];
    if (list == _list) return;
    _list = list;
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final titles = [
      context.tr('Followers'),
      context.tr(widget.isMine ? 'Doctors I follow' : 'Following'),
    ];
    return NLPageScaffold(
      title: titles[_list.index],
      maxWidth: 680,
      desktopMaxWidth: ContentWidth.dashboard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLSegmented(
            key: const ValueKey('follow-list-tabs'),
            options: titles,
            selected: _list.index,
            onSelect: _show,
          ),
          const SizedBox(height: 16),
          ..._body(context),
        ],
      ),
    );
  }

  Widget _row(DoctorCard doctor) => DoctorCardRow(
    key: ValueKey('doctor-${doctor.id}'),
    api: widget.api,
    doctor: doctor,
    source: _list.name,
    onOpen: widget.onOpenDoctor,
  );

  List<Widget> _body(BuildContext context) {
    final c = context.nl;
    if (_doctors.isEmpty) {
      if (_loading) {
        return const [
          ProfileSkeleton(
            key: ValueKey('follow-list-loading'),
            heights: [64, 64, 64],
          ),
        ];
      }
      if (_failed) return [ProfileLoadProblem(onRetry: _load)];
      return [
        Padding(
          key: const ValueKey('follow-list-empty'),
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Column(
            children: [
              Icon(Icons.group_outlined, size: 40, color: c.muted),
              const SizedBox(height: 12),
              Text(
                context.tr(
                  _list == FollowList.followers
                      ? 'No followers yet'
                      : 'Not following anyone yet',
                ),
                textAlign: TextAlign.center,
                style: context.nlType.label.copyWith(color: c.text),
              ),
            ],
          ),
        ),
        if (widget.isMine && _list == FollowList.following)
          SuggestedDoctorsCard(
            api: widget.api,
            onOpenDoctor: widget.onOpenDoctor,
          ),
      ];
    }
    return [
      if (context.isDesktopLayout)
        NLCardGrid(
          minItemWidth: 380,
          children: [
            for (final doctor in _doctors)
              NLCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: _row(doctor),
              ),
          ],
        )
      else
        NLCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, doctor) in _doctors.indexed) ...[
                if (i > 0) Divider(height: 1, color: c.hairline),
                _row(doctor),
              ],
            ],
          ),
        ),
      if (_loading)
        const Padding(
          padding: EdgeInsets.all(20),
          child: Center(child: CircularProgressIndicator()),
        )
      else if (_failed)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: ProfileLoadProblem(
            onRetry: () => _load(page: _meta.currentPage + 1),
          ),
        )
      else if (_meta.hasMore)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: NLSecondaryButton(
            key: const ValueKey('follow-list-more'),
            label: context.tr('Show more'),
            icon: Icons.expand_more_rounded,
            onPressed: () => _load(page: _meta.currentPage + 1),
          ),
        ),
    ];
  }
}
