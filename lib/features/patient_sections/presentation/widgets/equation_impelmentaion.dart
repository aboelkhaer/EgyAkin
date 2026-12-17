import '../../../../exports.dart';

class EquationImplementation extends StatelessWidget {
  final String equationName;
  final String? currentCreatinineValue;
  final String? basalCreatinineValue;
  final String? creatinineOnDischargeValue;
  final String? currentCreatinineLocalization;
  final String? basalCreatinineLocalization;
  final String? creatinineOnDischargeLocalization;

  const EquationImplementation({
    super.key,
    required this.equationName,
    this.currentCreatinineValue,
    this.basalCreatinineValue,
    this.creatinineOnDischargeValue,
    this.currentCreatinineLocalization,
    this.basalCreatinineLocalization,
    this.creatinineOnDischargeLocalization,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final cardBg = isDark ? AppColors.darkCardBG : Colors.white;
        final titleColor = isDark ? AppColors.darkTitle : const Color(0xFF16131A);
        final labelColor =
            isDark ? AppColors.darkDescription : const Color(0xFF6A6470);
        final headerBg = isDark
            ? AppColors.darkPrimary.withOpacity(0.18)
            : const Color(0xFFEFE9DE);
        final border = isDark ? AppColors.darkBorder : const Color(0xFFEFE9DE);

        return Container(
          width: 190.w,
          margin: EdgeInsetsDirectional.only(end: 10.w),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: border),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
                color: headerBg,
                child: Text(
                  equationName.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: isDark ? AppColors.darkPrimaryText : AppColors.primary,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(10.w, 6.h, 10.w, 6.h),
                  child: Column(
                    children: [
                      Expanded(
                        child: _EqRow(
                          // Server sends English labels; translate the known ones.
                          label: context.tr(
                              currentCreatinineLocalization ?? AppStrings.currentGfr),
                          value: currentCreatinineValue ?? '—',
                          labelColor: labelColor,
                          valueColor: titleColor,
                        ),
                      ),
                      Expanded(
                        child: _EqRow(
                          // Server sends English labels; translate the known ones.
                          label: context.tr(
                              basalCreatinineLocalization ?? AppStrings.basalCrGfr),
                          value: basalCreatinineValue ?? '—',
                          labelColor: labelColor,
                          valueColor: titleColor,
                        ),
                      ),
                      Expanded(
                        child: _EqRow(
                          // Server sends English labels; translate the known ones.
                          label: context.tr(
                              creatinineOnDischargeLocalization ?? AppStrings.dischargeGfr),
                          value: creatinineOnDischargeValue ?? '—',
                          labelColor: labelColor,
                          valueColor: titleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EqRow extends StatelessWidget {
  final String label;
  final String value;
  final Color labelColor;
  final Color valueColor;

  const _EqRow({
    required this.label,
    required this.value,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.5.sp,
              height: 1.15,
              fontWeight: FontWeight.w500,
              color: labelColor,
            ),
          ),
        ),
        SizedBox(width: 6.w),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5.sp,
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
