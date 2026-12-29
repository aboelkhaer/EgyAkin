import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../../exports.dart';
import '../../../v4_ai/data/ai_api.dart';
import '../../../v4_ai/presentation/ai_credits_widgets.dart';
import '../../../v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import '../../../send_consultation/presentation/widgets/consult_look.dart'
    show consultColors;
import 'ai_answer_actions.dart';

class AiOpinionCard extends StatelessWidget {
  final bool isDark;
  final String response;
  final String timeAgo;
  final String patientId;

  /// v4: the question the doctor typed.
  final String? asked;

  /// v4: served from the saved answer (no credit).
  final bool cached;

  const AiOpinionCard({
    super.key,
    required this.isDark,
    required this.response,
    required this.timeAgo,
    required this.patientId,
    this.asked,
    this.cached = false,
  });

  List<AiSection>? get _sections =>
      PatientApiSwitch.useV4 ? AiSection.parseText(response) : null;

  @override
  Widget build(BuildContext context) {
    final primary = HomeDashboardColors.primary(isDark);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: primary.withOpacity(isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: primary.withOpacity(isDark ? 0.35 : 0.2),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/ai.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(
                    Icons.auto_awesome_rounded,
                    size: 18.sp,
                    color: primary,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Container(
                  padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
                  decoration: BoxDecoration(
                    color: consultColors(isDark).surface,
                    borderRadius: const BorderRadiusDirectional.only(
                      topStart: Radius.circular(6),
                      topEnd: Radius.circular(20),
                      bottomStart: Radius.circular(20),
                      bottomEnd: Radius.circular(20),
                    ),
                    border: Border.all(
                      color: consultColors(isDark).hairline,
                    ),
                    boxShadow: homeShadow(consultColors(isDark)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            context.tr(AppStrings.askAi),
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: primary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      if (asked case final asked?) AiAsked(question: asked),
                      // v4: the answer in its four sections (spec AI.2).
                      if (_sections case final sections?)
                        AiConsultationSections(
                          sections: sections,
                          cached: cached,
                          textColor: HomeDashboardColors.title(isDark),
                          mutedColor: HomeDashboardColors.subtitle(isDark),
                        )
                      else
                      MarkdownBody(
                        data: response,
                        styleSheet: MarkdownStyleSheet(
                          h1: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            color: HomeDashboardColors.title(isDark),
                          ),
                          h2: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: HomeDashboardColors.title(isDark),
                          ),
                          h3: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: HomeDashboardColors.title(isDark),
                          ),
                          p: TextStyle(
                            fontSize: 13.sp,
                            height: 1.45,
                            color: HomeDashboardColors.title(isDark),
                          ),
                          strong: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: HomeDashboardColors.title(isDark),
                          ),
                          listBullet: TextStyle(
                            fontSize: 13.sp,
                            color: HomeDashboardColors.title(isDark),
                          ),
                          blockSpacing: 8.h,
                        ),
                      ),
                      AiAnswerActions(answer: response, patientId: patientId),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: 4.w),
              child: Text(
                timeAgo,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w500,
                  color: HomeDashboardColors.subtitle(isDark),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
