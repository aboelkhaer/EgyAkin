import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/cubit/consultation_from_ai_state.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/widgets/ai_consultation_bottom_cta.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/widgets/ai_consultation_header.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/widgets/ai_consultation_loading.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/widgets/ai_opinion_card.dart';
import 'package:egy_akin/features/consultation_from_ai/presentation/widgets/desktop/desktop_ai_opinions.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_ai/data/ai_api.dart';
import '../../../v4_ai/presentation/ai_credits_widgets.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../../v4_patient_api/patient_api_switch.dart';

class ConsultationFromAiScreen extends StatefulWidget {
  final String patientId;

  /// Whose case it is: name · age · registry.
  final String? patientLine;
  const ConsultationFromAiScreen({
    super.key,
    required this.patientId,
    this.patientLine,
  });

  @override
  State<ConsultationFromAiScreen> createState() =>
      _ConsultationFromAiScreenState();
}

class _ConsultationFromAiScreenState extends State<ConsultationFromAiScreen> {
  ConsultationFromAICubit? _cubit;
  bool showScrollToBottomFAB = false;

  // v4 (spec AI.1/AI.2): balance, refusal messages and the cached pill.
  AiApi? get _aiApi => PatientApiSwitch.useV4 && sl.isRegistered<AiApi>()
      ? sl<AiApi>()
      : null;
  AiCredits? _credits;
  AiRefusal? _refusal;
  int? _cachedId;
  bool _asking = false;

  Future<void> _loadCredits() async {
    final api = _aiApi;
    if (api == null) return;
    try {
      final credits = await api.credits();
      if (mounted) setState(() => _credits = credits);
    } catch (_) {
      // The balance card stays hidden; asking still works.
    }
  }

  Future<void> _ask() async {
    if (!await Agreements.ensure(context, Agreement.ai) || !mounted) return;
    final cubit = context.read<ConsultationFromAICubit>();
    final api = _aiApi;
    if (api == null) {
      cubit.sendAIConsultationRequest(widget.patientId);
      return;
    }
    setState(() {
      _asking = true;
      _refusal = null;
    });
    try {
      final answer = await api.consult(widget.patientId);
      if (!mounted) return;
      setState(() => _cachedId = answer.cached ? answer.id : null);
      cubit.getAIConsultationHistory(widget.patientId);
    } on AiRefusal catch (refusal) {
      if (mounted) setState(() => _refusal = refusal);
    } on PatientApiException catch (e) {
      if (mounted) {
        customSnackBar(
          context: context,
          message: e.message ?? context.tr(AppStrings.somethingWentWrong),
        );
      }
    } finally {
      if (mounted) setState(() => _asking = false);
      unawaited(_loadCredits());
    }
  }

  /// Balance card and the latest refusal (warning or info, never danger).
  Widget? _v4Panel() {
    if (_aiApi == null) return null;
    final credits = _credits;
    final cost = credits?.feature('case_consultation')?.costNow ?? 1;
    final refusal =
        _refusal ??
        (credits != null && credits.balance <= 0 && cost > 0
            ? const AiRefusal(code: AiRefusal.noCredits, message: '')
            : null);
    if (credits == null && refusal == null) return null;
    return NewLookTheme(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (credits != null)
            AiBalanceCard(
              credits: credits,
              onDetails: () => showAiCreditsSheet(context, credits),
            ),
          if (refusal != null) ...[
            if (credits != null) const SizedBox(height: 8),
            AiRefusalNotice(refusal: refusal),
          ],
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadCredits());
    context
        .read<ConsultationFromAICubit>()
        .getAIConsultationHistory(widget.patientId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<ConsultationFromAICubit>();
      if (!_cubit!.isClosed) {
        _cubit!.scrollController = ScrollController();
        _cubit!.scrollController!.addListener(_onScroll);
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

  void _onScroll() {
    if (_cubit == null || _cubit!.isClosed) return;

    final cubit = context.read<ConsultationFromAICubit>();
    if (cubit.isLastPage || cubit.isLoadingMoreForScroll) return;
    if (cubit.scrollController == null || !cubit.scrollController!.hasClients) {
      return;
    }

    final currentScroll = cubit.scrollController!.position.pixels;
    const threshold = 10.0;
    final maxScroll = cubit.scrollController!.position.maxScrollExtent;

    if (maxScroll - currentScroll <= threshold) {
      cubit.isLoadingMoreForScroll = true;
      cubit.loadMorePatients(widget.patientId);
    }

    if (currentScroll < threshold) {
      if (showScrollToBottomFAB) {
        setState(() => showScrollToBottomFAB = false);
      }
    } else if (currentScroll > threshold) {
      if (!showScrollToBottomFAB) {
        setState(() => showScrollToBottomFAB = true);
      }
    }
  }

  Widget _buildDesktop(BuildContext context) {
    final cubit = ConsultationFromAICubit.get(context);
    return BlocConsumer<ConsultationFromAICubit, ConsultationFromAIState>(
      listener: (context, state) {
        state.maybeWhen(
          orElse: () {},
          loaded: (_, __, ___, message, ____) {
            if (message.isNotEmpty) {
              customSnackBar(context: context, message: message);
            }
          },
        );
      },
      builder: (context, state) {
        final loaded = state.maybeWhen(
          loaded: (response, isRequesting, _, __, isSeeMore) =>
              (response, isRequesting, isSeeMore),
          orElse: () => null,
        );
        final response = loaded?.$1;
        return DesktopAiOpinions(
          patientLine: widget.patientLine,
          isLoading: state.maybeWhen(
            initial: () => true,
            loading: () => true,
            orElse: () => false,
          ),
          errorMessage: state.maybeWhen(
            error: (message) => message,
            orElse: () => null,
          ),
          opinions: response?.history?.data ?? const [],
          isLoadingMore: loaded?.$3 ?? false,
          hasMore: !cubit.isLastPage && (response?.history?.lastPage ?? 1) > 1,
          onLoadMore: () {
            if (cubit.isLoadingMoreForScroll) return;
            cubit.isLoadingMoreForScroll = true;
            cubit.loadMorePatients(widget.patientId);
          },
          trialCount: response?.trialCount ?? 0,
          isRequesting: (loaded?.$2 ?? false) || _asking,
          onRequest: _ask,
          onRetry: () => cubit.getAIConsultationHistory(widget.patientId),
          scrollController: _cubit?.scrollController,
          v4Panel: _v4Panel(),
          cachedId: _cachedId,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) return _buildDesktop(context);
    final cubit = ConsultationFromAICubit.get(context);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);

        return Scaffold(
          backgroundColor: HomeDashboardColors.scaffold(isDark),
          body: BlocConsumer<ConsultationFromAICubit, ConsultationFromAIState>(
            listener: (context, state) {
              state.maybeWhen(
                orElse: () {},
                error: (message) {
                  customSnackBar(context: context, message: message);
                },
                loaded: (
                  aiHistoryResponse,
                  isRequestAIOpinionLoading,
                  isRequestAIOpinionLoaded,
                  message,
                  isSeeMore,
                ) {
                  if (message.isNotEmpty) {
                    customSnackBar(context: context, message: message);
                  }
                },
              );
            },
            builder: (context, state) {
              final trialCount = state.maybeWhen(
                loaded: (response, _, __, ___, ____) =>
                    response.trialCount ?? 0,
                orElse: () => 0,
              );

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AiConsultationHeader(
                    isDark: isDark,
                    title: context.tr(AppStrings.aiOpinions),
                    subtitle: [
                      ?widget.patientLine,
                      context.tr(AppStrings.clinicalInsightsFromPatientRecord),
                    ].join('\n'),
                    trialCount: trialCount,
                    onBack: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: state.maybeWhen(
                      orElse: () => AiConsultationLoadingList(isDark: isDark),
                      error: (message) => Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 28.w),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                size: 36.sp,
                                color: HomeDashboardColors.danger,
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                context.tr(AppStrings.somethingWentWrong),
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w800,
                                  color: HomeDashboardColors.title(isDark),
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                message,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: HomeDashboardColors.subtitle(isDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      loaded: (
                        aiHistoryResponse,
                        isRequestAIOpinionLoading,
                        isRequestAIOpinionLoaded,
                        message,
                        isSeeMore,
                      ) {
                        final items =
                            aiHistoryResponse.history?.data ?? const [];

                        return Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [
                            if (items.isEmpty)
                              AiConsultationEmptyState(isDark: isDark)
                            else
                              ListView.separated(
                                reverse: true,
                                controller: _cubit?.scrollController,
                                itemCount: items.length + (isSeeMore ? 1 : 0),
                                padding: EdgeInsets.fromLTRB(
                                  0,
                                  8.h,
                                  0,
                                  20.h,
                                ),
                                separatorBuilder: (_, __) =>
                                    SizedBox(height: 14.h),
                                itemBuilder: (context, index) {
                                  if (index == items.length && isSeeMore) {
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 16.h,
                                      ),
                                      child: Center(
                                        child: SizedBox(
                                          width: 18.r,
                                          height: 18.r,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: primary,
                                          ),
                                        ),
                                      ),
                                    );
                                  }

                                  final aiHistory = items[index];
                                  return AiOpinionCard(
                                    isDark: isDark,
                                    response: aiHistory.response ?? '',
                                    cached:
                                        _cachedId != null &&
                                        aiHistory.id == _cachedId,
                                    timeAgo: TimeAgoService.instance
                                        .formatTimeAgoFromString(
                                      aiHistory.createdAt.toString(),
                                      context,
                                    ),
                                  );
                                },
                              ),
                            if (showScrollToBottomFAB && items.isNotEmpty)
                              PositionedDirectional(
                                end: 16.w,
                                bottom: 8.h,
                                child: Material(
                                  color: Colors.transparent,
                                  elevation: 0,
                                  child: Semantics(
                                    button: true,
                                    label: context.tr('Scroll to top'),
                                    child: InkWell(
                                    onTap: () {
                                      final controller = cubit.scrollController;
                                      if (controller != null) {
                                        animateToTopOfScreen(controller);
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(14.r),
                                    child: Ink(
                                      width: 40.r,
                                      height: 40.r,
                                      decoration: BoxDecoration(
                                        color: HomeDashboardColors.cardBg(
                                          isDark,
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(14.r),
                                        border: Border.all(
                                          color: HomeDashboardColors.border(
                                            isDark,
                                          ),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              isDark ? 0.25 : 0.08,
                                            ),
                                            blurRadius: 12,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        color: primary,
                                        size: 22.sp,
                                      ),
                                    ),
                                  ),
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                  state.maybeWhen(
                    loaded: (
                      aiHistoryResponse,
                      isRequestAIOpinionLoading,
                      _,
                      __,
                      ___,
                    ) {
                      final panel = _v4Panel();
                      final credits = _credits;
                      final cta = AiConsultationBottomCta(
                        isDark: isDark,
                        trialCount: aiHistoryResponse.trialCount ?? 0,
                        trialsLabel: credits != null
                            ? context
                                  .tr('AI credits: {n}')
                                  .replaceAll('{n}', '${credits.balance}')
                            : '${context.tr(AppStrings.youHave)} ${aiHistoryResponse.trialCount ?? 0} ${context.tr(AppStrings.remainingTrial)}',
                        // Spec AI.1: the cost on the button.
                        actionLabel: credits != null
                            ? '${context.tr(AppStrings.request)} · ${aiCostLabel(context, credits.feature('case_consultation')?.costNow ?? 1)}'
                            : context.tr(AppStrings.request),
                        isLoading: isRequestAIOpinionLoading || _asking,
                        onPressed: _ask,
                      );
                      if (panel == null) return cta;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                            child: panel,
                          ),
                          cta,
                        ],
                      );
                    },
                    orElse: () => const SizedBox.shrink(),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
