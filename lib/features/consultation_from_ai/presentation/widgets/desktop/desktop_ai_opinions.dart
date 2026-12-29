import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/consultation_from_ai/data/models/get_ai_consultation_history_model_response.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../../../exports.dart';
import '../../../../v4_ai/data/ai_api.dart';
import '../../../../v4_ai/presentation/ai_credits_widgets.dart';
import '../../../../v4_patient_api/patient_api_switch.dart';
import '../ai_answer_actions.dart';
import '../ask_ai_box.dart';

/// Desktop Ask AI page: the answers newest first on the left, and the box
/// with the balance, the question and the button on the right (above the
/// list when the content area is narrow).
class DesktopAiOpinions extends StatelessWidget {
  const DesktopAiOpinions({
    super.key,
    required this.isLoading,
    required this.errorMessage,
    required this.opinions,
    required this.isLoadingMore,
    required this.hasMore,
    required this.onLoadMore,
    required this.trialCount,
    required this.isRequesting,
    required this.onRequest,
    required this.onRetry,
    required this.scrollController,
    required this.patientId,
    this.askBox,
    this.cachedId,
    this.patientLine,
  });

  /// Whose case it is, under the title.
  final String? patientLine;

  final bool isLoading;

  /// Set when the history failed to load.
  final String? errorMessage;
  final List<ConsultationData> opinions;
  final bool isLoadingMore;

  /// Older opinions are left to load.
  final bool hasMore;

  /// Loads the next page; also called when the loaded ones fit without
  /// scrolling, since a tall window would never scroll to ask for more.
  final VoidCallback onLoadMore;
  final int trialCount;
  final bool isRequesting;
  final VoidCallback onRequest;
  final VoidCallback onRetry;

  /// Loads older opinions when scrolled to the end.
  final ScrollController? scrollController;

  final String patientId;

  /// v4: the balance, the question and the button in one box.
  final Widget? askBox;

  /// v4: the opinion just served from the saved answer.
  final int? cachedId;

  static const double _sideWidth = 320;
  static const double _twoColumnMinWidth = 900;

  @override
  Widget build(BuildContext context) {
    final title = context.tr(AppStrings.askAi);
    return AppPageBody(
      title: title,
      subtitle: patientLine == null ? null : Text(patientLine!),
      breadcrumbs: [
        AppBreadcrumb(
          context.tr(AppStrings.back),
          onTap: () => Navigator.of(context).maybePop(),
        ),
        AppBreadcrumb(title),
      ],
      maxWidth: ContentWidth.wide,
      scrolls: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final request =
              askBox ??
              _RequestCard(
                trialCount: trialCount,
                isRequesting: isRequesting,
                enabled: !isLoading && errorMessage == null,
                onRequest: onRequest,
              );
          final list = _list(context);
          if (constraints.maxWidth >= _twoColumnMinWidth) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: list),
                const SizedBox(width: AppSpace.xl),
                SizedBox(width: _sideWidth, child: request),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              request,
              const SizedBox(height: AppSpace.lg),
              Expanded(child: list),
            ],
          );
        },
      ),
    );
  }

  Widget _list(BuildContext context) {
    if (isLoading) {
      return const Align(
        alignment: Alignment.topCenter,
        child: NLSkeleton(
          kind: NLSkeletonKind.cards,
          count: 3,
          padding: EdgeInsets.zero,
        ),
      );
    }
    if (errorMessage != null) {
      return AppEmptyState(
        message: errorMessage!,
        actionLabel: context.tr(AppStrings.tryAgain),
        onAction: onRetry,
      );
    }
    if (opinions.isEmpty) {
      return const AskAiEmpty();
    }
    if (hasMore && !isLoadingMore) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final controller = scrollController;
        if (controller != null &&
            controller.hasClients &&
            controller.position.maxScrollExtent <= 0) {
          onLoadMore();
        }
      });
    }
    return ListView.separated(
      key: const ValueKey('ai-opinions-list'),
      controller: scrollController,
      padding: const EdgeInsets.only(bottom: AppSpace.xl),
      itemCount: opinions.length + (isLoadingMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: AppSpace.md),
      itemBuilder: (context, index) {
        if (index == opinions.length) {
          return const NLMoreLoading();
        }
        return _OpinionCard(
          opinion: opinions[index],
          patientId: patientId,
          cached: cachedId != null && opinions[index].id == cachedId,
        );
      },
    );
  }
}

class _OpinionCard extends StatelessWidget {
  const _OpinionCard({
    required this.opinion,
    required this.patientId,
    this.cached = false,
  });

  final String patientId;

  final bool cached;

  final ConsultationData opinion;

  List<AiSection>? get _sections => PatientApiSwitch.useV4
      ? AiSection.parseText(opinion.response ?? '')
      : null;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final body = AppText.table.copyWith(color: t.ink);
    final heading = body.copyWith(fontWeight: FontWeight.w600);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: t.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: t.primaryText,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  context.tr(AppStrings.askAi),
                  style: AppText.secondary.copyWith(
                    color: t.primaryText,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                TimeAgoService.instance.formatTimeAgoFromString(
                  opinion.createdAt.toString(),
                  context,
                ),
                style: AppText.caption.copyWith(color: t.muted),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          if (opinion.asked case final asked?) AiAsked(question: asked),
          // v4: the answer in its four sections (spec AI.2).
          if (_sections case final sections?)
            AiConsultationSections(
              sections: sections,
              cached: cached,
              textColor: t.ink,
              mutedColor: t.muted,
            )
          else
          MarkdownBody(
            data: opinion.response ?? '',
            styleSheet: MarkdownStyleSheet(
              h1: heading.copyWith(fontSize: 17),
              h2: heading.copyWith(fontSize: 16),
              h3: heading.copyWith(fontSize: 15),
              p: body,
              strong: heading,
              listBullet: body,
              blockSpacing: AppSpace.sm,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AiAnswerActions(
              answer: opinion.response ?? '',
              patientId: patientId,
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.trialCount,
    required this.isRequesting,
    required this.enabled,
    required this.onRequest,
  });

  final int trialCount;
  final bool isRequesting;
  final bool enabled;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      key: const ValueKey('ai-request-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(AppStrings.askAi),
            style: AppText.cardTitle.copyWith(color: t.ink),
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            '${context.tr(AppStrings.youHave)} $trialCount '
            '${context.tr(AppStrings.remainingTrial)}',
            style: AppText.secondary.copyWith(color: t.inkSoft),
          ),
          const SizedBox(height: AppSpace.md),
          AppButton(
            key: const ValueKey('ai-request-button'),
            label: context.tr(AppStrings.askAi),
            icon: Icons.auto_awesome_rounded,
            isLoading: isRequesting,
            expand: true,
            onPressed: enabled && trialCount > 0 && !isRequesting
                ? onRequest
                : null,
          ),
        ],
      ),
    );
  }
}
