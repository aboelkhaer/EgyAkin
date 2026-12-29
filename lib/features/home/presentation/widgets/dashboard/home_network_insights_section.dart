import 'package:egy_akin/app/utilities/counted_text.dart';
import '../../../../../exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';

class HomeNetworkInsightsSection extends StatelessWidget {
  final bool isDark;
  final ResearchInsightsModel insights;

  const HomeNetworkInsightsSection({
    super.key,
    required this.isDark,
    required this.insights,
  });

  static String _formatNum(num value) {
    if (value % 1 == 0) return value.toInt().toString();
    return value.toStringAsFixed(1);
  }

  static String? _signedDeltaDetail(num? delta, {String suffix = ''}) {
    if (delta == null) return null;
    final sign = delta > 0 ? '▲ +' : (delta < 0 ? '▼ ' : '');
    return '$sign${_formatNum(delta)}$suffix';
  }

  static Color _akiDeltaColor(num? delta, HomeLook look) {
    if (delta == null || delta == 0) {
      return look.subtitle;
    }
    // Higher AKI incidence is worse.
    return delta > 0
        ? look.danger
        : look.success;
  }

  static Color _egfrDeltaColor(num? delta, HomeLook look) {
    if (delta == null || delta == 0) {
      return look.subtitle;
    }
    // Higher eGFR is better.
    return delta > 0
        ? look.success
        : look.danger;
  }

  @override
  Widget build(BuildContext context) {
    final primary = HomeLook.of(context).primary;
    final patients = insights.population?.patientCount ?? 0;
    final hospitals = insights.population?.hospitalCount ?? 0;
    final aki = insights.akiIncidencePct;
    final akiDelta = insights.akiIncidenceDeltaPct;
    final cause = insights.mostCommonCause?.trim();
    final causePct = insights.mostCommonCausePct;
    final avgEgfr = insights.avgEgfrAtAdmission;
    final avgEgfrDelta = insights.avgEgfrAtAdmissionDelta;
    final look = HomeLook.of(context);
    // A line without a number says nothing.
    final rows = [
      if (aki != null)
        _InsightRow(
          isDark: isDark,
          label: context.tr(AppStrings.akiIncidence),
          value: '${_formatNum(aki)}%',
          detail: _signedDeltaDetail(
            akiDelta,
            suffix: context.tr(AppStrings.thisQuarter),
          ),
          detailColor: _akiDeltaColor(akiDelta, look),
        ),
      if (cause != null && cause.isNotEmpty)
        _InsightRow(
          isDark: isDark,
          label: context.tr(AppStrings.mostCommonCause),
          value: cause,
          detail: causePct == null
              ? null
              : '${_formatNum(causePct)}${context.tr(AppStrings.percentOfCases)}',
          detailColor: look.warning,
          valueColor: look.warning,
        ),
      if (avgEgfr != null)
        _InsightRow(
          isDark: isDark,
          label: context.tr(AppStrings.avgEgfrAtAdmission),
          value: _formatNum(avgEgfr),
          detail: avgEgfrDelta == null
              ? null
              : '${_signedDeltaDetail(avgEgfrDelta)} '
                    '${context.tr(AppStrings.vsPriorPeriod)}',
          detailColor: _egfrDeltaColor(avgEgfrDelta, look),
        ),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: HomeLook.of(context).card(color: HomeLook.of(context).tintedCardBg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: HomeLook.of(context).primarySoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(Icons.science_outlined, size: 16, color: primary),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  context.tr(AppStrings.networkInsights),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.2,
                    color: HomeLook.of(context).title,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: HomeLook.of(context).primarySoft,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  context.tr(AppStrings.researchUpper),
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            [
              context.trCount('{n} patients', patients.toInt()),
              if (hospitals > 0)
                '${_formatNum(hospitals)} ${context.tr(AppStrings.hospitals)}',
              context.tr(AppStrings.deIdentified),
            ].join(' · '),
            style: TextStyle(
              fontSize: 10.sp,
              color: HomeLook.of(context).subtitle,
            ),
          ),
          SizedBox(height: 10.h),
          for (final (i, row) in rows.indexed) ...[
            if (i > 0)
              Divider(
                color: look.nl?.hairline ?? look.border,
                height: 20.h,
              ),
            row,
          ],
          if (rows.isEmpty)
            Text(
              context.tr('No numbers yet.'),
              style: TextStyle(
                fontSize: 11.sp,
                color: HomeLook.of(context).subtitle,
              ),
            ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final bool isDark;
  final String label;
  final String value;
  final String? detail;
  final Color detailColor;
  final Color? valueColor;

  const _InsightRow({
    required this.isDark,
    required this.label,
    required this.value,
    required this.detail,
    required this.detailColor,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: HomeLook.of(context).subtitle,
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: valueColor ?? HomeLook.of(context).title,
              ),
            ),
            if (detail != null && detail!.isNotEmpty) ...[
              SizedBox(height: 2.h),
              Text(
                detail!,
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: detailColor,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
