import 'package:egy_akin/app/shared/widgets/sheet_scroll_controller.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/poll_voters/presentation/cubit/poll_voters_cubit.dart';
import 'package:egy_akin/features/poll_voters/presentation/cubit/poll_voters_state.dart';
import 'package:egy_akin/features/poll_voters/presentation/widgets/desktop/desktop_poll_voters.dart';

import '../../../../exports.dart';

class PollVotersScreen extends StatefulWidget {
  final String pollId;
  final String optionId;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  const PollVotersScreen({
    super.key,
    required this.pollId,
    required this.optionId,
    required this.currentDoctorModel,
    required this.homeDataModel,
  });

  @override
  State<PollVotersScreen> createState() => _PollVotersScreenState();
}

class _PollVotersScreenState extends State<PollVotersScreen> {
  PollVotersCubit? _cubit;

  @override
  void initState() {
    super.initState();
    context
        .read<PollVotersCubit>()
        .getPollVoters(widget.pollId, widget.optionId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<PollVotersCubit>();
      if (!_cubit!.isClosed) {
        _cubit!.scrollController = SheetScrollController();
      }
    });
  }

  @override
  void dispose() {
    if (_cubit != null && !_cubit!.isClosed) {
      _cubit!.scrollController?.dispose();
    }
    super.dispose();
  }

  void _openDoctor(DoctorModel doctorModel) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctorModel.id.toString(),
        currentDoctorModel: widget.currentDoctorModel,
        isSyndicateCardRequired:
            widget.homeDataModel.isSyndicateCardRequired.toString(),
        initialIndex: 0,
        accountVerification: widget.homeDataModel.verified ?? true,
        currentDoctorRole: widget.homeDataModel.role.toString(),
        currentDoctorPoints:
            wholeNumber(widget.homeDataModel.scoreValue),
        homeDataModel: widget.homeDataModel,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) {
      return BlocBuilder<PollVotersCubit, PollVotersState>(
        builder: (context, state) => DesktopPollVoters(
          state: state,
          onOpen: _openDoctor,
          onRetry: () => context
              .read<PollVotersCubit>()
              .getPollVoters(widget.pollId, widget.optionId),
        ),
      );
    }
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final c = isDark ? NewLookColors.dark : NewLookColors.light;
        final type = context.nlType;
        final primary = c.accent;
        final titleColor = c.text;
        final subtitleColor = c.muted;
        final scaffold = c.background;
        final cardBg = c.surface;
        final border = c.hairline;

        return Scaffold(
          backgroundColor: scaffold,
          body: Column(
            children: [
              NLWinePanel(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        height: 4,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .3),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: nlWineGlass(radius: 14),
                          child: Icon(
                            Icons.how_to_vote_outlined,
                            size: 21,
                            color: c.panelText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.tr(AppStrings.voters),
                            style: type.label.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: c.panelText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: BlocBuilder<PollVotersCubit, PollVotersState>(
                  builder: (context, state) {
                    return state.maybeWhen(
                      orElse: () => NLSkeleton(
                        kind: NLSkeletonKind.people,
                        isDark: isDark,
                      ),
                      error: (message) => LoadErrorView(
                        message: message,
                        onRetry: () => context
                            .read<PollVotersCubit>()
                            .getPollVoters(widget.pollId, widget.optionId),
                      ),
                      loaded: (
                        response,
                        snackBarMessage,
                        dialogMessage,
                        isSeeMore,
                        changeCounter,
                      ) {
                        final voters = response.data ?? const <DoctorModel>[];
                        if (voters.isEmpty) {
                          return DashboardEmptyState(
                            isDark: isDark,
                            icon: Icons.how_to_vote_outlined,
                            title: context.tr(AppStrings.noVotesYet),
                            subtitle: context.tr(
                              AppStrings.nobodyHasVotedForThisOption,
                            ),
                            hint: context.tr(
                              AppStrings.checkBackAfterMoreColleaguesVote,
                            ),
                            hintIcon: Icons.groups_outlined,
                          );
                        }

                        return ListView.builder(
                          itemCount: voters.length,
                          controller: _cubit?.scrollController,
                          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 20.h),
                          itemBuilder: (context, index) {
                            final doctorModel = voters[index];
                            return Padding(
                              padding: EdgeInsets.only(bottom: 8.h),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () => _openDoctor(doctorModel),
                                  child: Ink(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: cardBg,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: border.withOpacity(
                                          isDark ? 0.9 : 0.85,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        DoctorCircleAvatar(
                                          doctor: doctorModel,
                                          primary: primary,
                                          size: 40.r,
                                        ),
                                        SizedBox(width: 10.w),
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  doctorDisplayName(
                                                    doctorModel,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: type.label.copyWith(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w700,
                                                    color: titleColor,
                                                  ),
                                                ),
                                              ),
                                              if (doctorIsVerified(doctorModel))
                                                const Padding(
                                                  padding: EdgeInsetsDirectional
                                                      .only(start: 4),
                                                  child: VerificationIcon(
                                                    isSmaller: true,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 18.sp,
                                          color: subtitleColor,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
