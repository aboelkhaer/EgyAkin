import 'package:egy_akin/app/theme/new_look/widgets/nl_date_picker.dart';
import 'package:egy_akin/app/shared/functions/hightest_degree_list.dart';
import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/cubit/doctor_profile_view_cubit.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_account/presentation/profile_edit_parts.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';

import '../../../../exports.dart';

/// Builds editable profile fields from `/user/me` `profile_fields`.
class DynamicProfileEditFields extends StatelessWidget {
  final DoctorProfileViewCubit cubit;
  final bool isDark;
  final Color primary;

  const DynamicProfileEditFields({
    super.key,
    required this.cubit,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final lang = LocalizationService.instance.currentLanguageCode;
    final titleStyle = TextStyle(
      fontSize: 12.sp,
      color: HomeDashboardColors.title(isDark),
    );
    final fields = cubit.editableProfileFields();
    final userTypeField = fields.cast<RegistrationFieldModel?>().firstWhere(
          (f) => f?.key == 'user_type',
          orElse: () => null,
        );
    final others =
        fields.where((f) => f.key != 'user_type').toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _RoleToggle(
          isDark: isDark,
          primary: primary,
          isMedicalStatistics: cubit.isMedicalStatistics,
          memberLabel: _userTypeLabel(
            context,
            userTypeField,
            'normal',
            context.tr(AppStrings.member),
            lang,
          ),
          researchLabel: _userTypeLabel(
            context,
            userTypeField,
            'medical_statistics',
            context.tr(AppStrings.researchMember),
            lang,
          ),
          onMember: () => cubit.toggleMedicalStatistics(false),
          onResearch: () => cubit.toggleMedicalStatistics(true),
        ),
        SizedBox(height: 14.h),
        ...List.generate(others.length, (index) {
          final field = others[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: _ProfileFieldCard(
              isDark: isDark,
              primary: primary,
              step: index + 1,
              title: field.labelFor(lang),
              required: field.isRequired,
              child: _buildInput(context, field, lang, titleStyle),
            ),
          );
        }),
        if (cubit.needsLegacyResearchFields)
          _LegacyResearchFallback(
            cubit: cubit,
            isDark: isDark,
            primary: primary,
            titleStyle: titleStyle,
            startStep: others.length + 1,
          ),
      ],
    );
  }

  String _userTypeLabel(
    BuildContext context,
    RegistrationFieldModel? field,
    String value,
    String fallback,
    String lang,
  ) {
    if (field?.optionLabels == null) return fallback;
    final label = optionLabelFor(
      value: value,
      optionLabels: field!.optionLabels,
      languageCode: lang,
    );
    return label == value ? fallback : label;
  }

  Widget _buildInput(
    BuildContext context,
    RegistrationFieldModel field,
    String lang,
    TextStyle titleStyle,
  ) {
    final type = (field.type ?? 'string').toLowerCase();
    final key = field.key!;
    switch (type) {
      case 'select':
        final parentValue = field.dependsOnKey == null
            ? null
            : cubit.profileValues[field.dependsOnKey!]?.toString();
        final options = optionsForParent(
          byParent: field.valuesByParent,
          dependsOnQuestionId: field.dependsOnQuestionId,
          parentValue: parentValue,
          fallbackValues: field.values,
          savedAnswer: cubit.profileValues[key],
        );
        final current = cubit.profileValues[key]?.toString() ?? '';
        final choices = withSavedOption(
          options.map((o) => o.toString()).toSet(),
          current,
        );
        return DropdownButtonFormField<String>(
          value: current.isEmpty ? null : current,
          decoration: InputDecoration(
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          items: choices
              .map(
                (o) => DropdownMenuItem(
                  value: o,
                  child: Text(
                    optionLabelFor(
                      value: o,
                      optionLabels: field.optionLabels,
                      languageCode: lang,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v == null) return;
            cubit.setProfileValue(key, v);
          },
          validator: (_) =>
              validateRegistrationField(field, cubit.profileValues[key]),
        );
      case 'date':
        final current = cubit.profileValues[key]?.toString() ?? '';
        return CustomTextFormField(
          title: field.labelFor(lang),
          style: titleStyle,
          initialValue: current.isEmpty ? null : current,
          readOnly: true,
          onTextClick: () async {
            final now = DateTime.now();
            final picked = await showNLDatePicker(
              context: context,
              initialDate: DateTime.tryParse(current) ?? now,
              firstDate: DateTime(1900),
              lastDate: key == 'birth_date' ? now : DateTime(now.year + 1),
              birthDate: key == 'birth_date',
            );
            if (picked == null) return;
            final formatted =
                '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
            cubit.setProfileValue(key, formatted);
          },
          textInputType: TextInputType.datetime,
          validator: (_) =>
              validateRegistrationField(field, cubit.profileValues[key]),
          textInputAction: TextInputAction.next,
        );
      default:
        if (key == 'email') {
          return SignInEmailField(
            email: cubit.email,
            onChanged: cubit.emailWasChanged,
          );
        }
        final maxLen = maxLengthForField(field);
        final words = profileWordsOf(key);
        if (words != null) {
          return ProfileWordField(
            words: words,
            title: field.labelFor(lang),
            style: titleStyle,
            initialValue: cubit.profileValues[key]?.toString() ?? '',
            inputFormatters: [
              if (maxLen != null) LengthLimitingTextInputFormatter(maxLen),
            ],
            onChanged: (v) => cubit.setProfileValue(key, v),
            validator: (v) => validateRegistrationField(
              field,
              (v == null || v.isEmpty) ? cubit.profileValues[key] : v,
            ),
          );
        }
        final obscure =
            (field.keyboardType ?? '').toLowerCase() == 'password';
        return CustomTextFormField(
          title: field.labelFor(lang),
          style: titleStyle,
          initialValue: cubit.profileValues[key]?.toString() ?? '',
          obscureText: obscure,
          textInputType: _keyboard(field),
          inputFormatters: [
            if (isDigitsField(field)) const LatinDigitsFormatter(),
            if (maxLen != null) LengthLimitingTextInputFormatter(maxLen),
          ],
          onChanged: (v) => cubit.setProfileValue(key, v),
          validator: (v) => validateRegistrationField(
            field,
            (v == null || v.isEmpty) ? cubit.profileValues[key] : v,
            saved: cubit.originalProfileValues[key]?.toString(),
          ),
          textInputAction: TextInputAction.next,
        );
    }
  }

  TextInputType _keyboard(RegistrationFieldModel field) {
    switch ((field.keyboardType ?? field.type ?? 'text').toLowerCase()) {
      case 'number':
        return TextInputType.number;
      case 'email':
        return TextInputType.emailAddress;
      case 'phone':
        return TextInputType.phone;
      default:
        return TextInputType.text;
    }
  }
}

class _RoleToggle extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final bool isMedicalStatistics;
  final String memberLabel;
  final String researchLabel;
  final VoidCallback onMember;
  final VoidCallback onResearch;

  const _RoleToggle({
    required this.isDark,
    required this.primary,
    required this.isMedicalStatistics,
    required this.memberLabel,
    required this.researchLabel,
    required this.onMember,
    required this.onResearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        color: HomeDashboardColors.surfaceBg(isDark),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: HomeDashboardColors.border(isDark).withOpacity(0.8),
        ),
      ),
      child: Row(
        children: [
          _chip(
            label: memberLabel,
            selected: !isMedicalStatistics,
            onTap: onMember,
            icon: Icons.person_outline_rounded,
          ),
          SizedBox(width: 6.w),
          _chip(
            label: researchLabel,
            selected: isMedicalStatistics,
            onTap: onResearch,
            icon: Icons.analytics_outlined,
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 9.h),
          decoration: BoxDecoration(
            color: selected
                ? primary.withOpacity(isDark ? 0.2 : 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(
              color: selected
                  ? primary
                  : HomeDashboardColors.border(isDark).withOpacity(0.7),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15.sp,
                color: selected ? primary : HomeDashboardColors.subtitle(isDark),
              ),
              SizedBox(width: 5.w),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? primary
                        : HomeDashboardColors.title(isDark),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileFieldCard extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final int step;
  final String title;
  final bool required;
  final Widget child;

  const _ProfileFieldCard({
    required this.isDark,
    required this.primary,
    required this.step,
    required this.title,
    required this.required,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
      decoration: HomeDashboardDecor.card(isDark).copyWith(
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22.r,
                height: 22.r,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: primary.withOpacity(isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(7.r),
                ),
                child: Text(
                  '$step',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  required ? '$title *' : title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: HomeDashboardColors.title(isDark),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          child,
        ],
      ),
    );
  }
}

/// Shown when Research Member is selected but `/user/me` profile_fields
/// omitted the professional research keys.
class _LegacyResearchFallback extends StatelessWidget {
  const _LegacyResearchFallback({
    required this.cubit,
    required this.isDark,
    required this.primary,
    required this.titleStyle,
    required this.startStep,
  });

  final DoctorProfileViewCubit cubit;
  final bool isDark;
  final Color primary;
  final TextStyle titleStyle;
  final int startStep;

  @override
  Widget build(BuildContext context) {
    var step = startStep;
    Widget card({
      required String title,
      required bool required,
      required Widget child,
    }) {
      final current = step++;
      return Padding(
        padding: EdgeInsets.only(bottom: 10.h),
        child: _ProfileFieldCard(
          isDark: isDark,
          primary: primary,
          step: current,
          title: title,
          required: required,
          child: child,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 8.h),
        Text(
          context.tr(AppStrings.researchDetails).toUpperCase(),
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: HomeDashboardColors.subtitle(isDark),
          ),
        ),
        SizedBox(height: 8.h),
        card(
          title: context.tr(AppStrings.phone),
          required: false,
          child: CustomTextFormField(
            title: context.tr(AppStrings.phone),
            style: titleStyle,
            initialValue: cubit.phone,
            textInputType: TextInputType.phone,
            onChanged: (v) => cubit.setProfileValue('phone', v),
            validator: (_) => null,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              const LatinDigitsFormatter(),
              LengthLimitingTextInputFormatter(11),
            ],
          ),
        ),
        card(
          title: context.tr(AppStrings.age),
          required: false,
          child: CustomTextFormField(
            title: context.tr(AppStrings.age),
            style: titleStyle,
            initialValue: cubit.age,
            textInputType: TextInputType.number,
            onChanged: (v) => cubit.setProfileValue('age', v),
            validator: (_) => null,
            textInputAction: TextInputAction.next,
            inputFormatters: [
              const LatinDigitsFormatter(),
              LengthLimitingTextInputFormatter(2),
            ],
          ),
        ),
        card(
          title: context.tr(AppStrings.job),
          required: true,
          child: ProfileWordField(
            words: ProfileWords.job,
            title: context.tr(AppStrings.job),
            style: titleStyle,
            initialValue: cubit.job,
            onChanged: (v) => cubit.setProfileValue('job', v),
            validator: (v) => AppValidators.fieldsIsEmptyValidation(v ?? ''),
          ),
        ),
        card(
          title: context.tr(AppStrings.workplace),
          required: true,
          child: ProfileWordField(
            words: ProfileWords.workingplace,
            title: context.tr(AppStrings.workplace),
            style: titleStyle,
            initialValue: cubit.workplace,
            onChanged: (v) => cubit.setProfileValue('workingplace', v),
            validator: (v) => AppValidators.fieldsIsEmptyValidation(v ?? ''),
          ),
        ),
        card(
          title: context.tr(AppStrings.registrationNumber),
          required: true,
          child: CustomTextFormField(
            title: context.tr(AppStrings.registrationNumber),
            style: titleStyle,
            initialValue: cubit.registrationNumber,
            textInputType: TextInputType.number,
            inputFormatters: syndicateNumberFormatters,
            onChanged: (v) =>
                cubit.setProfileValue('registration_number', v),
            validator: (v) =>
                syndicateNumberError(v, saved: cubit.originalRegistrationNumber),
            textInputAction: TextInputAction.next,
          ),
        ),
        card(
          title: context.tr(AppStrings.specialty),
          required: true,
          child: ProfileWordField(
            words: ProfileWords.specialty,
            title: context.tr(AppStrings.specialty),
            style: titleStyle,
            initialValue: cubit.specialty,
            onChanged: (v) => cubit.setProfileValue('specialty', v),
            validator: (v) => AppValidators.fieldsIsEmptyValidation(v ?? ''),
          ),
        ),
        card(
          title: context.tr(AppStrings.highestDegree),
          required: true,
          child: DropdownButtonFormField<String>(
            value: cubit.highestDegree.isEmpty ? null : cubit.highestDegree,
            decoration: InputDecoration(
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            items: withSavedOption(highestDegreeList, cubit.highestDegree)
                .map(
                  (v) => DropdownMenuItem(
                    value: v,
                    child: Text(v, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) =>
                cubit.setProfileValue('highestdegree', v ?? ''),
            validator: (v) => AppValidators.fieldsIsEmptyValidation(
              v ?? cubit.highestDegree,
            ),
          ),
        ),
      ],
    );
  }
}
