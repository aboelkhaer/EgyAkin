import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

/// One fact of a doctor's account.
typedef DoctorInfoFact = ({IconData icon, String label, String value});

class InformationTab extends StatelessWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;

  /// When true, content participates in a parent [CustomScrollView]
  /// and does not create its own scroll view.
  final bool nestInParentScroll;

  const InformationTab({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.nestInParentScroll = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;

        return BlocBuilder<DoctorInfoViewCubit, DoctorInfoViewState>(
          builder: (context, state) {
            return state.maybeWhen(
              orElse: () => const SizedBox.shrink(),
              loaded: (
                doctorInfo,
                isLoadingScoreHistory,
                isLoadedScoreHistory,
                message,
                scoreHistory,
                changesCounter,
              ) {
                final rows = _rows(context, doctorInfo);

                final content = Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                  child: Column(
                    children: [
                      ...List.generate(rows.length, (index) {
                        final row = rows[index];
                        return TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: Duration(milliseconds: 380 + (index * 70)),
                          curve: Curves.easeOutCubic,
                          builder: (context, t, child) {
                            return Opacity(
                              opacity: t.clamp(0.0, 1.0),
                              child: Transform.translate(
                                offset: Offset(0, (1 - t) * 14),
                                child: child,
                              ),
                            );
                          },
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 10.h),
                            child: _InfoCard(
                              isDark: isDark,
                              data: row,
                            ),
                          ),
                        );
                      }),
                      AdminSide(
                        homeDataModel: homeDataModel,
                        doctorInfo: doctorInfo!,
                        currentDoctorModel: currentDoctorModel,
                      ),
                    ],
                  ),
                );

                if (nestInParentScroll) return content;

                return SingleChildScrollView(
                  controller: context
                      .read<DoctorInfoViewCubit>()
                      .doctorInfoViewScrollController,
                  physics: const BouncingScrollPhysics(),
                  child: content,
                );
              },
            );
          },
        );
      },
    );
  }

  /// The facts this tab lists for [doctorInfo].
  static List<DoctorInfoFact> factsOf(
    BuildContext context,
    DoctorInfoViewModelResponse? doctorInfo,
  ) => [
    for (final r in _rows(context, doctorInfo))
      (icon: r.icon, label: r.label.replaceAll(':', ''), value: r.value),
  ];

  static List<_InfoRowData> _rows(
    BuildContext context,
    DoctorInfoViewModelResponse? doctorInfo,
  ) {
    final data = doctorInfo?.data;
    final lang = LocalizationService.instance.currentLanguageCode;
    final profileFields = doctorInfo?.profileFields;
    final rows = (profileFields != null && profileFields.isNotEmpty)
        ? _rowsFromProfileFields(context, profileFields, lang)
        : <_InfoRowData>[
            _InfoRowData(
              icon: Icons.work_outline_rounded,
              accent: const Color(0xFFD2566A),
              label: context.tr(AppStrings.job),
              value: data?.job ?? context.tr(AppStrings.noData),
            ),
            _InfoRowData(
              icon: Icons.apartment_rounded,
              accent: const Color(0xFF3B78E0),
              label: context.tr(AppStrings.workPlace),
              value:
                  data?.workingplace ?? context.tr(AppStrings.noData),
            ),
            _InfoRowData(
              icon: Icons.biotech_outlined,
              accent: const Color(0xFFD2566A),
              label: context.tr(AppStrings.specialty),
              value:
                  data?.specialty ?? context.tr(AppStrings.noData),
            ),
            _InfoRowData(
              icon: Icons.school_outlined,
              accent: const Color(0xFFC96A12),
              label: context.tr(AppStrings.highestDegree),
              value: data?.highestdegree ??
                  context.tr(AppStrings.noData),
            ),
            _InfoRowData(
              icon: Icons.mail_outline_rounded,
              accent: const Color(0xFF3B78E0),
              label: context.tr(AppStrings.email),
              value: data?.email ?? context.tr(AppStrings.noData),
            ),
            _InfoRowData(
              icon: Icons.phone_outlined,
              accent: const Color(0xFF2E8F5A),
              label: context.tr(AppStrings.phone),
              value: data?.phone ?? context.tr(AppStrings.noData),
            ),
          ];
    return rows;
  }

  static IconData _iconFor(String key) => switch (key) {
    'name' || 'first_name' || 'lname' || 'last_name' =>
      Icons.person_outline_rounded,
    'specialty' => Icons.medical_services_outlined,
    'job' => Icons.work_outline_rounded,
    'workingplace' || 'center_id' => Icons.apartment_rounded,
    'highestdegree' => Icons.school_outlined,
    'email' => Icons.mail_outline_rounded,
    'phone' => Icons.phone_outlined,
    'age' || 'birth_date' => Icons.cake_outlined,
    'gender' => Icons.person_outline_rounded,
    'registration_number' => Icons.badge_outlined,
    'governorate' || 'country' => Icons.place_outlined,
    _ => Icons.info_outline_rounded,
  };

  static List<_InfoRowData> _rowsFromProfileFields(
    BuildContext context,
    List<RegistrationFieldModel> fields,
    String lang,
  ) {
    const accents = <Color>[
      Color(0xFFD2566A),
      Color(0xFF3B78E0),
      Color(0xFFD2566A),
      Color(0xFFC96A12),
      Color(0xFF3B78E0),
      Color(0xFF2E8F5A),
      Color(0xFFD23A4E),
      Color(0xFF6A6470),
    ];
    final rows = <_InfoRowData>[];
    var i = 0;
    for (final field in fields) {
      // Skip account-type switch and password-like keys on the info tab.
      final key = field.key ?? '';
      if (key == 'user_type' ||
          key == 'password' ||
          key == 'password_confirmation') {
        continue;
      }
      if (field.showInProfile == false) continue;

      final raw = field.value;
      String display;
      if (raw == null || raw.toString().trim().isEmpty) {
        display = context.tr(AppStrings.noData);
      } else if ((field.type ?? '').toLowerCase() == 'select' ||
          (field.type ?? '').toLowerCase() == 'multiple') {
        if (raw is List) {
          display = raw
              .map(
                (v) => optionLabelFor(
                  value: v,
                  optionLabels: field.optionLabels,
                  languageCode: lang,
                ),
              )
              .join(', ');
        } else {
          display = optionLabelFor(
            value: raw,
            optionLabels: field.optionLabels,
            languageCode: lang,
          );
        }
      } else {
        display = raw.toString();
      }

      rows.add(
        _InfoRowData(
          icon: _iconFor(key),
          accent: accents[i % accents.length],
          label: field.labelFor(lang),
          value: display,
        ),
      );
      i++;
    }
    return rows;
  }
}

class _InfoRowData {
  final IconData icon;
  final Color accent;
  final String label;
  final String value;

  const _InfoRowData({
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
  });
}

class _InfoCard extends StatelessWidget {
  final bool isDark;
  final _InfoRowData data;

  const _InfoCard({required this.isDark, required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
      decoration: HomeDashboardDecor.card(isDark).copyWith(
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: data.accent.withOpacity(isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(data.icon, size: 18.sp, color: data.accent),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.label.replaceAll(':', ''),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                    color: HomeDashboardColors.subtitle(isDark),
                  ),
                ),
                SizedBox(height: 4.h),
                SelectableText(
                  data.value,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                    color: HomeDashboardColors.title(isDark),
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
