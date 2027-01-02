import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/get_started_card.dart';
import 'package:egy_akin/app/shared/widgets/case_status_view.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/profile_patients/presentation/cubit/profile_patients_state.dart';

import '../../../../../exports.dart';

/// How many rows a profile tab shows before its "See all" link.
const int _kPreviewRows = 6;

/// Patients tab of the desktop profile: the doctor's latest patients from the
/// existing profile patients cubit, with a link to the full list.
class DesktopProfilePatientsTab extends StatefulWidget {
  const DesktopProfilePatientsTab({
    super.key,
    required this.doctorId,
    required this.onPatientTap,
    required this.onSeeAll,
  });

  final String doctorId;
  final ValueChanged<PatientHomeDataModel> onPatientTap;
  final VoidCallback onSeeAll;

  @override
  State<DesktopProfilePatientsTab> createState() =>
      _DesktopProfilePatientsTabState();
}

class _DesktopProfilePatientsTabState extends State<DesktopProfilePatientsTab> {
  late final ProfilePatientsCubit _cubit = sl<ProfilePatientsCubit>()
    ..getProfilePatients(widget.doctorId);

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfilePatientsCubit, ProfilePatientsState>(
      bloc: _cubit,
      builder: (context, state) {
        return state.maybeWhen(
          loaded: (response, _) {
            final patients = response.data?.data ?? const [];
            if (patients.isEmpty) {
              return _Empty(context.tr(AppStrings.noPatientsYet));
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final p in patients.take(_kPreviewRows))
                  DesktopProfilePatientRow(
                    patient: p,
                    onTap: () => widget.onPatientTap(p),
                  ),
                _SeeAll(
                  label: context.tr(AppStrings.seeAllPatients),
                  onTap: widget.onSeeAll,
                ),
              ],
            );
          },
          error: (message) =>
              _Empty(patientsWaitFor(context) ?? message),
          orElse: () => const _Loading(),
        );
      },
    );
  }
}

/// One patient row: initials, name, hospital and age, status and update time.
class DesktopProfilePatientRow extends StatelessWidget {
  const DesktopProfilePatientRow({
    super.key,
    required this.patient,
    required this.onTap,
  });

  final PatientHomeDataModel patient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final name = desktopPatientName(patient);
    final meta = [
      if ((patient.hospital?.trim() ?? '').isNotEmpty) patient.hospital!.trim(),
      if (patient.age != null) '${patient.age!.round()}y',
    ].join(' · ');
    final updated = desktopTimeAgo(
      context,
      (patient.updatedAt?.trim().isNotEmpty ?? false)
          ? patient.updatedAt
          : patient.sectionsLastUpdatedAt,
    );
    return AppListRow(
      title: name,
      subtitle: meta,
      leading: AppInitialsAvatar(name: name, size: 36),
      onTap: onTap,
      action: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CaseStatusPill(sections: patient.sections, alignEnd: true),
          if (updated.isNotEmpty) ...[
            const SizedBox(width: AppSpace.md),
            SizedBox(
              width: 92,
              child: Text(
                updated,
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(color: t.muted),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Posts or Saved tab: the first posts of the existing posts cubit as rows,
/// each opening the post, and a link to the full page.
class DesktopProfilePostsTab extends StatelessWidget {
  const DesktopProfilePostsTab({
    super.key,
    required this.posts,
    required this.isLoading,
    required this.emptyMessage,
    required this.seeAllLabel,
    required this.onPostTap,
    required this.onSeeAll,
  });

  /// `null` while nothing is loaded.
  final List<PostCommunityModel>? posts;
  final bool isLoading;
  final String emptyMessage;
  final String seeAllLabel;
  final ValueChanged<PostCommunityModel> onPostTap;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final list = posts;
    if (list == null) {
      return isLoading ? const _Loading() : _Empty(emptyMessage);
    }
    if (list.isEmpty) return _Empty(emptyMessage);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final post in list.take(_kPreviewRows))
          _PostRow(post: post, onTap: () => onPostTap(post)),
        _SeeAll(label: seeAllLabel, onTap: onSeeAll),
      ],
    );
  }
}

class _PostRow extends StatelessWidget {
  const _PostRow({required this.post, required this.onTap});

  final PostCommunityModel post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final author = [
      post.doctor?.firstName?.trim() ?? '',
      post.doctor?.lastName?.trim() ?? '',
    ].where((p) => p.isNotEmpty).join(' ');
    final text = (post.content ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
    final time = desktopTimeAgo(context, post.createdAt);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.divider)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppInitialsAvatar(
                name: author.isEmpty ? '?' : author,
                image: post.doctor?.image,
                size: 36,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (author.isNotEmpty)
                      Text(
                        author,
                        style: AppText.table.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    if (text.isNotEmpty)
                      Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.secondary.copyWith(color: t.inkSoft),
                      ),
                    const SizedBox(height: 4),
                    DefaultTextStyle.merge(
                      style: AppText.caption.copyWith(color: t.muted),
                      child: Row(
                        children: [
                          Icon(
                            Icons.favorite_border_rounded,
                            size: 14,
                            color: t.muted,
                          ),
                          const SizedBox(width: 4),
                          Text('${post.likesCount ?? 0}'),
                          const SizedBox(width: AppSpace.md),
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 14,
                            color: t.muted,
                          ),
                          const SizedBox(width: 4),
                          Text('${post.commentsCount ?? 0}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (time.isNotEmpty) ...[
                const SizedBox(width: AppSpace.md),
                Text(time, style: AppText.caption.copyWith(color: t.muted)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SeeAll extends StatelessWidget {
  const _SeeAll({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.tokens.divider)),
      ),
      alignment: Alignment.center,
      child: AppLink(
        label: label,
        icon: Icons.arrow_forward_rounded,
        onTap: onTap,
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const NLSkeleton(
      kind: NLSkeletonKind.rows,
      count: 4,
      framed: false,
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: t.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome_outlined,
              size: 28,
              color: t.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          AppEmptyState(message: message),
        ],
      ),
    );
  }
}

/// Runs [onInit] once when the tab first shows (to load its list).
class DesktopProfileLoadOnce extends StatefulWidget {
  const DesktopProfileLoadOnce({
    super.key,
    required this.onInit,
    required this.child,
  });

  final VoidCallback onInit;
  final Widget child;

  @override
  State<DesktopProfileLoadOnce> createState() => _DesktopProfileLoadOnceState();
}

class _DesktopProfileLoadOnceState extends State<DesktopProfileLoadOnce> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
