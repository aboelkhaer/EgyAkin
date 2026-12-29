import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import '../../../doctor_info_view/presentation/widgets/admin_side/admin_action_card.dart'
    show AdminToolsLook;
import '../../../doctor_info_view/presentation/widgets/admin_side/block_user_for_admin_side.dart';
import '../../../doctor_info_view/presentation/widgets/admin_side/verify_email_for_admin.dart';
import '../../../doctor_info_view/presentation/widgets/admin_side/verify_syndicate_card_for_admin.dart';
import '../../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;
import 'profile_parts.dart';

Color _inset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// The account details of a doctor and the tools of an administrator, under
/// the doctor's profile. Needs a [DoctorInfoViewCubit] above it.
class ProfileAccountDetails extends StatefulWidget {
  const ProfileAccountDetails({
    super.key,
    required this.doctorId,
    required this.homeData,
    required this.onPatients,
    this.onPoints,
    this.onPosts,
    this.onChanged,
    this.toCardReview = false,
    this.toDetails = false,
  });

  final String doctorId;
  final HomeModelResponse homeData;
  final VoidCallback onPatients;

  /// Null when the head of the profile already shows these numbers.
  final VoidCallback? onPoints;
  final VoidCallback? onPosts;

  /// An administrator changed something about this doctor.
  final VoidCallback? onChanged;

  /// Scrolls to the syndicate card once it is here.
  final bool toCardReview;

  /// Scrolls here once the details are here.
  final bool toDetails;

  @override
  State<ProfileAccountDetails> createState() => _ProfileAccountDetailsState();
}

class _ProfileAccountDetailsState extends State<ProfileAccountDetails> {
  static const _few = 6;
  bool _all = false;
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    _onState(context, context.read<DoctorInfoViewCubit>().state);
  }

  void _onState(BuildContext context, DoctorInfoViewState state) {
    final loaded = state.maybeWhen(
      loaded: (info, _, _, _, _, _) => info?.data != null,
      orElse: () => false,
    );
    if (!loaded || _scrolled) return;
    _scrolled = true;
    if (widget.toCardReview) {
      final cubit = context.read<DoctorInfoViewCubit>();
      // After the page has come in and the tools have their permissions.
      Future<void>.delayed(const Duration(milliseconds: 280), () {
        if (!mounted) return;
        final target = cubit.syndicateCardSectionKey.currentContext;
        if (target == null || !target.mounted) {
          cubit.scrollToSyndicateCardSection();
          WidgetsBinding.instance.scheduleFrame();
          return;
        }
        unawaited(
          Scrollable.ensureVisible(
            target,
            alignment: .12,
            duration: NewLookMetrics.reduceMotion(target)
                ? Duration.zero
                : const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
          ),
        );
      });
    } else if (widget.toDetails) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          Scrollable.ensureVisible(
            context,
            duration: NewLookMetrics.reduceMotion(context)
                ? Duration.zero
                : NewLookMetrics.page,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DoctorInfoViewCubit, DoctorInfoViewState>(
      listener: _onState,
      builder: (context, state) => state.maybeWhen(
        orElse: () => const ProfileSkeleton(heights: [90, 220]),
        error: (message) => ProfileLoadProblem(
          key: const ValueKey('profile-details-problem'),
          text: message.isEmpty ? null : message,
          onRetry: () => context.read<DoctorInfoViewCubit>().getDoctorInfo(
            widget.doctorId,
          ),
        ),
        loaded: (info, _, _, _, _, _) {
          final data = info?.data;
          if (info == null || data == null) return const SizedBox.shrink();
          final tools = _AdminTools(
            info: info,
            data: data,
            homeData: widget.homeData,
            onChanged: widget.onChanged,
          );
          return LayoutBuilder(
            key: const ValueKey('profile-details'),
            builder: (context, box) => box.maxWidth >= 760
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _information(context, info)),
                      const SizedBox(width: 16),
                      Expanded(child: tools),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _information(context, info),
                      const SizedBox(height: 12),
                      tools,
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget? _metrics(BuildContext context, DoctorInfoViewModelResponse info) {
    final c = context.nl;
    final verified = isVerifiedUser(info.data?.isSyndicateCardRequired);
    final items = [
      if (verified && info.patientCount != null)
        (
          Icons.people_alt_outlined,
          c.accent,
          info.patientCount!,
          AppStrings.patients,
          widget.onPatients,
        ),
      if (verified && widget.onPoints != null)
        (
          Icons.workspace_premium_outlined,
          c.warning,
          info.scoreValue ?? '0',
          AppStrings.score,
          widget.onPoints!,
        ),
      if (widget.onPosts != null)
        (
          Icons.dynamic_feed_rounded,
          c.success,
          info.postsCount ?? '0',
          AppStrings.allPosts,
          widget.onPosts!,
        ),
    ];
    if (items.isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (icon, tint, value, label, onTap))
                in items.indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _Metric(
                  key: ValueKey('profile-metric-$i'),
                  icon: icon,
                  tint: tint,
                  value: value,
                  label: context.tr(label),
                  onTap: onTap,
                  compact: items.length > 2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _information(BuildContext context, DoctorInfoViewModelResponse info) {
    final c = context.nl;
    final facts = InformationTab.factsOf(context, info);
    final shown = _all ? facts : facts.take(_few).toList();
    return ProfileSectionCard(
      key: const ValueKey('profile-information'),
      title: context.tr(AppStrings.information),
      icon: Icons.badge_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?_metrics(context, info),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: _inset(c),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, fact) in shown.indexed) ...[
                  if (i > 0) Divider(height: 1, color: c.hairline),
                  _Fact(fact),
                ],
              ],
            ),
          ),
          if (facts.length > _few)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: const ValueKey('profile-information-more'),
                label: context.tr(_all ? 'Show less' : 'Show more'),
                icon: _all
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                fontSize: 14,
                onTap: () => setState(() => _all = !_all),
              ),
            ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    super.key,
    required this.icon,
    required this.tint,
    required this.value,
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final Color tint;
  final String value;
  final String label;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final mark = Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: c.isDark ? .2 : .12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 17, color: tint),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: type.label.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: type.small.copyWith(fontSize: 12, color: c.muted),
          ),
        ),
      ],
    );
    return HomePress(
      scale: .97,
      child: Material(
        color: tint.withValues(alpha: c.isDark ? .1 : .06),
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: compact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [mark, const SizedBox(height: 6), words],
                    )
                  : Row(
                      children: [
                        mark,
                        const SizedBox(width: 10),
                        Expanded(child: words),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: c.muted,
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.fact);

  final DoctorInfoFact fact;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final empty = fact.value == context.tr(AppStrings.noData);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(fact.icon, size: 16, color: c.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fact.label,
                  style: type.small.copyWith(fontSize: 12, color: c.muted),
                ),
                SelectableText(
                  fact.value,
                  style: type.label.copyWith(
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: empty ? FontWeight.w500 : FontWeight.w600,
                    color: empty ? c.muted : c.text,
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

class _AdminTools extends StatelessWidget {
  const _AdminTools({
    required this.info,
    required this.data,
    required this.homeData,
    this.onChanged,
  });

  final DoctorInfoViewModelResponse info;
  final DoctorModel data;
  final HomeModelResponse homeData;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cubit = DoctorInfoViewCubit.get(context);
    final none = context.tr(AppStrings.noData);
    Widget meta(IconData icon, String label, String value) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: _inset(c),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: c.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(label).replaceAll(':', ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.small.copyWith(fontSize: 11.5, color: c.muted),
                ),
                SelectableText(
                  value,
                  style: type.label.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    Widget pair(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: a),
          const SizedBox(width: 8),
          Expanded(child: b),
        ],
      ),
    );
    return BlocListener<DoctorInfoViewCubit, DoctorInfoViewState>(
      listenWhen: (a, b) => _changes(a) != null && _changes(a) != _changes(b),
      listener: (_, _) => onChanged?.call(),
      child: HomeSurface(
        key: const ValueKey('profile-admin'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PatientPanel(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: panelGlass(radius: 12),
                    child: Icon(
                      Icons.admin_panel_settings_outlined,
                      size: 20,
                      color: c.panelText,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            context.tr(AppStrings.adminSide),
                            style: type.label.copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: c.panelText,
                            ),
                          ),
                        ),
                        Text(
                          context.tr(AppStrings.restrictedModerationTools),
                          style: type.small.copyWith(
                            fontSize: 12,
                            color: c.panelMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.paper,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      context.tr(AppStrings.adminBadge),
                      style: type.small.copyWith(
                        fontSize: 10.5,
                        letterSpacing: .6,
                        fontWeight: FontWeight.w700,
                        color: c.paperText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: AdminToolsLook(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    pair(
                      meta(
                        Icons.cake_outlined,
                        AppStrings.age,
                        data.age ?? none,
                      ),
                      meta(Icons.badge_outlined, AppStrings.id, '${data.id}'),
                    ),
                    const SizedBox(height: 8),
                    pair(
                      meta(
                        Icons.event_available_outlined,
                        AppStrings.joinUs,
                        data.createdAt == null
                            ? none
                            : TimeAgoService.instance.formatTimeAgoFromString(
                                data.createdAt.toString(),
                                context,
                              ),
                      ),
                      meta(
                        Icons.numbers_rounded,
                        AppStrings.registrationNumber,
                        data.registrationNumber ?? none,
                      ),
                    ),
                    VerifyEmailForAdmin(
                      homeDataModel: homeData,
                      doctorInfo: info,
                      isDarkMode: c.isDark,
                      cubit: cubit,
                    ),
                    KeyedSubtree(
                      key: cubit.syndicateCardSectionKey,
                      child: VerifySyndicateCardForAdmin(
                        homeDataModel: homeData,
                        doctorInfo: info,
                        isDarkMode: c.isDark,
                        cubit: cubit,
                      ),
                    ),
                    BlockUserForAdminSide(
                      homeDataModel: homeData,
                      doctorInfo: info,
                      isDarkMode: c.isDark,
                      cubit: cubit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static int? _changes(DoctorInfoViewState s) => s.maybeWhen(
    loaded: (_, _, _, _, _, changes) => changes,
    orElse: () => null,
  );
}
