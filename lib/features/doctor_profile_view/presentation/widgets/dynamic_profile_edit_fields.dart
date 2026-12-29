import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/hightest_degree_list.dart';
import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/cubit/doctor_profile_view_cubit.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/widgets/edit_profile_parts.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_account/presentation/profile_edit_parts.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';

import '../../../../exports.dart';

/// Builds editable profile fields from `/user/me` `profile_fields`.
class DynamicProfileEditFields extends StatelessWidget {
  final DoctorProfileViewCubit cubit;

  const DynamicProfileEditFields({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final lang = LocalizationService.instance.currentLanguageCode;
    final fields = cubit.editableProfileFields();
    final userTypeField = fields.cast<RegistrationFieldModel?>().firstWhere(
          (f) => f?.key == 'user_type',
          orElse: () => null,
        );
    final basic = <RegistrationFieldModel>[];
    final research = <RegistrationFieldModel>[];
    for (final field in fields) {
      if (field.key == 'user_type') continue;
      final types = field.userTypes ?? const <String>[];
      if (types.length == 1 && types.single == 'medical_statistics') {
        research.add(field);
      } else {
        basic.add(field);
      }
    }

    List<Widget> inputsOf(List<RegistrationFieldModel> list) {
      Widget one(RegistrationFieldModel field, {bool paired = false}) =>
          EditProfileField(
            key: ValueKey('edit-profile-${field.key}'),
            label: field.labelFor(lang),
            required: field.isRequired,
            child: _buildInput(context, field, lang, icon: !paired),
          );
      final out = <Widget>[];
      for (var i = 0; i < list.length; i++) {
        final next = i + 1 < list.length ? list[i + 1] : null;
        final pair = (list[i].key, next?.key);
        if (pair == ('name', 'lname') || pair == ('phone', 'age')) {
          out.add(
            EditProfilePair(
              key: ValueKey('edit-profile-${list[i].key}-pair'),
              first: one(list[i], paired: true),
              second: one(next!, paired: true),
            ),
          );
          i++;
        } else {
          out.add(one(list[i]));
        }
      }
      return out;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditProfileRole(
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
          onChanged: cubit.toggleMedicalStatistics,
        ),
        if (basic.isNotEmpty) ...[
          const SizedBox(height: 16),
          EditProfileSection(
            key: const ValueKey('edit-profile-basic'),
            icon: Icons.person_outline_rounded,
            title: context.tr(AppStrings.basicInfo),
            fields: inputsOf(basic),
          ),
        ],
        if (research.isNotEmpty) ...[
          const SizedBox(height: 16),
          EditProfileSection(
            key: const ValueKey('edit-profile-research'),
            icon: Icons.medical_services_outlined,
            title: context.tr(AppStrings.researchDetails),
            subtitle: context.tr(AppStrings.forResearchMembersOnly),
            fields: inputsOf(research),
          ),
        ],
        if (cubit.needsLegacyResearchFields) ...[
          const SizedBox(height: 16),
          _LegacyResearchFallback(cubit: cubit),
        ],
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
    String lang, {
    bool icon = true,
  }) {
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
        return EditProfileSelect(
          key: ValueKey('$key-$parentValue-$current'),
          fieldKey: key,
          value: current,
          options: choices,
          labelOf: (o) => optionLabelFor(
            value: o,
            optionLabels: field.optionLabels,
            languageCode: lang,
          ),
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
          key: ValueKey('$key-$current'),
          title: field.labelFor(lang),
          prefixIcon: Icon(
            Icons.calendar_today_outlined,
            size: 19,
            color: context.nl.muted,
          ),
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
            prefixIcon: icon ? EditProfileFieldIcon(key) : null,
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
          prefixIcon: icon ? EditProfileFieldIcon(key) : null,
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

/// Shown when Research Member is selected but `/user/me` profile_fields
/// omitted the professional research keys.
class _LegacyResearchFallback extends StatelessWidget {
  const _LegacyResearchFallback({required this.cubit});

  final DoctorProfileViewCubit cubit;

  @override
  Widget build(BuildContext context) {
    Widget card(
      String label, {
      required bool required,
      required Widget child,
    }) => EditProfileField(
      key: ValueKey('edit-profile-$label'),
      label: context.tr(label),
      required: required,
      child: child,
    );

    return EditProfileSection(
      icon: Icons.medical_services_outlined,
      title: context.tr(AppStrings.researchDetails),
      subtitle: context.tr(AppStrings.forResearchMembersOnly),
      fields: [
        EditProfilePair(
          first: card(
            AppStrings.phone,
            required: false,
            child: CustomTextFormField(
              title: context.tr(AppStrings.phone),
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
          second: card(
            AppStrings.age,
            required: false,
            child: CustomTextFormField(
              title: context.tr(AppStrings.age),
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
        ),
        card(
          AppStrings.job,
          required: true,
          child: ProfileWordField(
            words: ProfileWords.job,
            title: context.tr(AppStrings.job),
            prefixIcon: const EditProfileFieldIcon('job'),
            initialValue: cubit.job,
            onChanged: (v) => cubit.setProfileValue('job', v),
            validator: (v) => AppValidators.fieldsIsEmptyValidation(v ?? ''),
          ),
        ),
        card(
          AppStrings.workplace,
          required: true,
          child: ProfileWordField(
            words: ProfileWords.workingplace,
            title: context.tr(AppStrings.workplace),
            prefixIcon: const EditProfileFieldIcon('workingplace'),
            initialValue: cubit.workplace,
            onChanged: (v) => cubit.setProfileValue('workingplace', v),
            validator: (v) => AppValidators.fieldsIsEmptyValidation(v ?? ''),
          ),
        ),
        card(
          AppStrings.registrationNumber,
          required: true,
          child: CustomTextFormField(
            title: context.tr(AppStrings.registrationNumber),
            prefixIcon: const EditProfileFieldIcon('registration_number'),
            initialValue: cubit.registrationNumber,
            textInputType: TextInputType.number,
            inputFormatters: syndicateNumberFormatters,
            onChanged: (v) => cubit.setProfileValue('registration_number', v),
            validator: (v) => syndicateNumberError(
              v,
              saved: cubit.originalRegistrationNumber,
            ),
            textInputAction: TextInputAction.next,
          ),
        ),
        card(
          AppStrings.specialty,
          required: true,
          child: ProfileWordField(
            words: ProfileWords.specialty,
            title: context.tr(AppStrings.specialty),
            prefixIcon: const EditProfileFieldIcon('specialty'),
            initialValue: cubit.specialty,
            onChanged: (v) => cubit.setProfileValue('specialty', v),
            validator: (v) => AppValidators.fieldsIsEmptyValidation(v ?? ''),
          ),
        ),
        card(
          AppStrings.highestDegree,
          required: true,
          child: EditProfileSelect(
            fieldKey: 'highestdegree',
            value: cubit.highestDegree,
            options: withSavedOption(highestDegreeList, cubit.highestDegree),
            onChanged: (v) => cubit.setProfileValue('highestdegree', v ?? ''),
            validator: (v) =>
                AppValidators.fieldsIsEmptyValidation(v ?? cubit.highestDegree),
          ),
        ),
      ],
    );
  }
}
