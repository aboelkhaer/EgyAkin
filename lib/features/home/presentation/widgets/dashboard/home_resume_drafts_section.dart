import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/app/shared/functions/name_initials.dart';
import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../../exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'home_case_words.dart';
import 'home_dashboard_shared.dart';

class HomeResumeDraftsSection extends StatelessWidget {
  final bool isDark;
  final List<PatientHomeDataModel> drafts;
  final int draftCount;
  final ValueChanged<PatientHomeDataModel>? onResume;
  final VoidCallback? onViewAll;

  const HomeResumeDraftsSection({
    super.key,
    required this.isDark,
    required this.drafts,
    this.draftCount = 0,
    this.onResume,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    if (drafts.isEmpty && draftCount <= 0) {
      return const SizedBox.shrink();
    }

    final countLabel = draftCount > 0 ? draftCount : drafts.length;
    final primaryDraft = drafts.isNotEmpty ? drafts.first : null;
    final secondary = drafts.length > 1 ? drafts.sublist(1) : const <PatientHomeDataModel>[];

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: HomeLook.of(context).card(color: HomeLook.of(context).tintedCardBg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeSectionHeader(
            title: context.tr(AppStrings.resumeDrafts),
            isDark: isDark,
            leadingIcon: Icons.assignment_outlined,
            badgeText:
                '$countLabel ${context.tr(AppStrings.inProgress)}',
            actionIconOnly: true,
            onAction: onViewAll,
          ),
          if (primaryDraft != null) ...[
            SizedBox(height: 10.h),
            _PrimaryDraftCard(
              isDark: isDark,
              draft: primaryDraft,
              onResume: onResume,
            ),
            ...secondary.map(
              (draft) => Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: _SecondaryDraftRow(
                  isDark: isDark,
                  draft: draft,
                  onResume: onResume,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrimaryDraftCard extends StatelessWidget {
  final bool isDark;
  final PatientHomeDataModel draft;
  final ValueChanged<PatientHomeDataModel>? onResume;

  const _PrimaryDraftCard({
    required this.isDark,
    required this.draft,
    this.onResume,
  });

  @override
  Widget build(BuildContext context) {
    final completed = draft.sectionsCompleted ?? 0;
    final total = (draft.sectionsTotal ?? 0) <= 0 ? 1 : draft.sectionsTotal!;
    final percent = draft.completenessPercent;
    final progress = (percent == null ? completed / total : percent / 100)
        .clamp(0.0, 1.0)
        .toDouble();
    final primary = HomeLook.of(context).primary;
    final name = _patientName(draft);
    // The same time as in the file and in the lists.
    final lastSaved = _relativeLabel(context, draft.updatedAt) ??
        _relativeLabel(context, draft.sectionsLastUpdatedAt);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: _inset(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 44.r,
                height: 44.r,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: HomeEase(
                        value: progress,
                        order: 5,
                        builder: (context, shown) => CircularProgressIndicator(
                          value: shown,
                          strokeWidth: 4,
                          strokeCap: StrokeCap.round,
                          backgroundColor: HomeLook.of(context).soft(primary.withOpacity(0.15)),
                          valueColor: AlwaysStoppedAnimation(primary),
                        ),
                      ),
                    ),
                    Text(
                      percent == null
                          ? '$completed/$total'
                          : '${percent.round()}%',
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: HomeLook.of(context).title,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NLOwnText(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: HomeLook.of(context).title,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      draftProgressWords(context, draft),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: HomeLook.of(context).title,
                      ),
                    ),
                    if (lastSaved != null) ...[
                      SizedBox(height: 3.h),
                      Text(
                        lastSaved,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: HomeLook.of(context).subtitle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 34.h,
            child: ElevatedButton.icon(
              onPressed: onResume == null ? null : () => onResume!(draft),
              style: ElevatedButton.styleFrom(
                backgroundColor: HomeLook.of(context).primaryFill,
                foregroundColor: HomeLook.of(context).onPrimaryFill,
                backgroundBuilder: nlGradientBackground(
                  context.nl.primaryGradient,
                  radius: 10.r,
                ),
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              icon: Icon(Icons.play_arrow_rounded, size: 18.sp),
              label: Text(
                context.tr(AppStrings.resumeThisCase),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryDraftRow extends StatelessWidget {
  final bool isDark;
  final PatientHomeDataModel draft;
  final ValueChanged<PatientHomeDataModel>? onResume;

  const _SecondaryDraftRow({
    required this.isDark,
    required this.draft,
    this.onResume,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeLook.of(context).primary;
    final name = _patientName(draft);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onResume == null ? null : () => onResume!(draft),
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          decoration: _inset(context),
          child: Row(
            children: [
              HomeInitialsAvatar(
                initials: _initialsFromName(name),
                radius: 15,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NLOwnText(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: HomeLook.of(context).title,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      draftProgressWords(context, draft),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: HomeLook.of(context).subtitle,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18.sp,
                color: primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _inset(BuildContext context) {
  final look = HomeLook.of(context);
  final nl = look.nl;
  if (nl == null) return look.card();
  return BoxDecoration(
    color: nl.background,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: nl.hairline.withValues(alpha: .7)),
  );
}

String _patientName(PatientHomeDataModel patient) {
  final name = patient.name?.trim();
  if (name != null && name.isNotEmpty) return name;
  return LocalizationService.instance.translate('Patient #{id}')
      .replaceAll('{id}', '${patient.id ?? ''}');
}

String _initialsFromName(String name) => nameInitials(name, fallback: 'P');

String? _relativeLabel(BuildContext context, String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final dt = DateTime.tryParse(raw)?.toLocal();
  if (dt == null) return null;
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 1) return context.tr(AppStrings.lastSavedJustNow);
  if (diff.inMinutes < 60) return context.trCount('Last saved {n}m ago', diff.inMinutes);
  if (diff.inHours < 24) return context.trCount('Last saved {n}h ago', diff.inHours);
  if (diff.inDays < 7) return context.trCount('Last saved {n}d ago', diff.inDays);
  return context
      .tr('Last saved {date}')
      .replaceAll('{date}', '${dt.day}/${dt.month}/${dt.year}');
}
