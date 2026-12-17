import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/shared/functions/hightest_degree_list.dart';
import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class RegisterForm extends StatefulWidget {
  final AuthenticationCubit cubit;
  final bool isDark;

  const RegisterForm({
    super.key,
    required this.cubit,
    required this.isDark,
  });

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  @override
  void initState() {
    super.initState();
    if (!widget.cubit.hasDynamicRegistrationForm &&
        !widget.cubit.registrationFormLoading) {
      widget.cubit.loadRegistrationForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = widget.cubit;
    final isDark = widget.isDark;
    final primary = HomeDashboardColors.primary(isDark);
    final titleStyle = TextStyle(
      fontSize: 12.sp,
      color: HomeDashboardColors.title(isDark),
    );

    return BlocBuilder<AuthenticationCubit, AuthenticationState>(
      builder: (context, state) {
        if (cubit.registrationFormLoading && !cubit.hasDynamicRegistrationForm) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 24.h),
            child: Center(
              child: SizedBox(
                width: 28.r,
                height: 28.r,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: primary,
                ),
              ),
            ),
          );
        }

        if (cubit.registrationFormFailed && !cubit.hasDynamicRegistrationForm) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Column(
              children: [
                Text(
                  context.tr(AppStrings.somethingWentWrong),
                  style: titleStyle,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10.h),
                TextButton(
                  onPressed: () => cubit.loadRegistrationForm(forceNetwork: true),
                  child: Text(context.tr(AppStrings.tryAgain)),
                ),
              ],
            ),
          );
        }

        return Form(
          key: cubit.registerFormKey,
          autovalidateMode: cubit.registerErrorValid == 0
              ? AutovalidateMode.disabled
              : AutovalidateMode.onUserInteraction,
          child: cubit.hasDynamicRegistrationForm
              ? _DynamicRegisterFields(
                  cubit: cubit,
                  isDark: isDark,
                  primary: primary,
                  titleStyle: titleStyle,
                )
              : _LegacyRegisterFields(
                  cubit: cubit,
                  isDark: isDark,
                  primary: primary,
                  titleStyle: titleStyle,
                ),
        );
      },
    );
  }
}

class _DynamicRegisterFields extends StatelessWidget {
  final AuthenticationCubit cubit;
  final bool isDark;
  final Color primary;
  final TextStyle titleStyle;

  const _DynamicRegisterFields({
    required this.cubit,
    required this.isDark,
    required this.primary,
    required this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    final lang = LocalizationService.instance.currentLanguageCode;
    final fields = cubit.visibleRegistrationFields();
    final userTypeField = fields.cast<RegistrationFieldModel?>().firstWhere(
          (f) => f?.key == 'user_type',
          orElse: () => null,
        );
    final otherFields =
        fields.where((f) => f.key != 'user_type').toList(growable: false);

    return Column(
      children: [
        _UserTypeChips(
          cubit: cubit,
          isDark: isDark,
          primary: primary,
          field: userTypeField,
          lang: lang,
        ),
        SizedBox(height: 12.h),
        ..._buildFieldWidgets(
          context,
          otherFields,
          lang: lang,
        ),
        // Invite code stays outside the schema.
        SizedBox(height: 8.h),
        CustomTextFormField(
          title: context.tr(AppStrings.inviteCodeOptional),
          style: titleStyle,
          enableSuggestions: false,
          onChanged: (value) {
            cubit.registerInviteCode = value;
          },
          textInputType: TextInputType.number,
          validator: (_) => null,
          textInputAction: TextInputAction.next,
        ),
        // Password confirmation when schema has password but no confirmation.
        if (!_hasKey(otherFields, 'password_confirmation') &&
            _hasKey(otherFields, 'password')) ...[
          SizedBox(height: 8.h),
          CustomTextFormField(
            title: '${context.tr(AppStrings.confirmPassword)} *',
            style: titleStyle,
            onChanged: (value) {
              cubit.registerPasswordConformation = value;
              cubit.registerValues['password_confirmation'] = value;
            },
            textInputType: TextInputType.visiblePassword,
            obscureText: true,
            validator: (value) => AppValidators.confirmPassword(
              value ?? '',
              cubit.registerPasswordController.text,
            ),
            textInputAction: TextInputAction.next,
          ),
        ],
        if (_hasKey(otherFields, 'password')) ...[
          SizedBox(height: 10.h),
          TranslatablePasswordValidator(
            controller: cubit.registerPasswordController,
            minLength: 6,
            uppercaseCharCount: 1,
            numericCharCount: 2,
            specialCharCount: 1,
            width: double.infinity,
            onSuccess: () {},
            onFail: () {},
          ),
        ],
      ],
    );
  }

  bool _hasKey(List<RegistrationFieldModel> fields, String key) =>
      fields.any((f) => f.key == key);

  List<Widget> _buildFieldWidgets(
    BuildContext context,
    List<RegistrationFieldModel> fields, {
    required String lang,
  }) {
    final widgets = <Widget>[];
    final used = <String>{};

    for (var i = 0; i < fields.length; i++) {
      final field = fields[i];
      final key = field.key!;
      if (used.contains(key)) continue;

      // Pair name + lname on one row when adjacent.
      if (key == 'name' &&
          i + 1 < fields.length &&
          fields[i + 1].key == 'lname') {
        widgets.add(SizedBox(height: widgets.isEmpty ? 0 : 8.h));
        widgets.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildOne(context, field, lang)),
            SizedBox(width: 10.w),
            Expanded(child: _buildOne(context, fields[i + 1], lang)),
          ],
        ));
        used.addAll([key, 'lname']);
        continue;
      }
      if (key == 'lname' && used.contains('lname')) continue;

      // Pair password + confirmation when adjacent.
      if (key == 'password' &&
          i + 1 < fields.length &&
          fields[i + 1].key == 'password_confirmation') {
        widgets.add(SizedBox(height: widgets.isEmpty ? 0 : 8.h));
        widgets.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildOne(context, field, lang)),
            SizedBox(width: 10.w),
            Expanded(child: _buildOne(context, fields[i + 1], lang)),
          ],
        ));
        used.addAll([key, 'password_confirmation']);
        continue;
      }
      if (key == 'password_confirmation' &&
          used.contains('password_confirmation')) {
        continue;
      }

      widgets.add(SizedBox(height: widgets.isEmpty ? 0 : 8.h));
      widgets.add(_buildOne(context, field, lang));
      used.add(key);
    }
    return widgets;
  }

  Widget _buildOne(
    BuildContext context,
    RegistrationFieldModel field,
    String lang,
  ) {
    final type = (field.type ?? 'string').toLowerCase();
    switch (type) {
      case 'select':
        return _SelectField(
          cubit: cubit,
          field: field,
          isDark: isDark,
          primary: primary,
          titleStyle: titleStyle,
          lang: lang,
        );
      case 'multiple':
        return _MultiSelectField(
          cubit: cubit,
          field: field,
          isDark: isDark,
          primary: primary,
          titleStyle: titleStyle,
          lang: lang,
        );
      case 'date':
        return _DateField(
          cubit: cubit,
          field: field,
          isDark: isDark,
          titleStyle: titleStyle,
          lang: lang,
        );
      case 'string':
      case 'text':
      case 'number':
      case 'email':
      case 'phone':
      case 'password':
        return _StringField(
          cubit: cubit,
          field: field,
          titleStyle: titleStyle,
          lang: lang,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _UserTypeChips extends StatelessWidget {
  final AuthenticationCubit cubit;
  final bool isDark;
  final Color primary;
  final RegistrationFieldModel? field;
  final String lang;

  const _UserTypeChips({
    required this.cubit,
    required this.isDark,
    required this.primary,
    required this.field,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    String memberLabel = context.tr(AppStrings.member);
    String researchLabel = context.tr(AppStrings.researchMember);
    if (field?.optionLabels != null) {
      memberLabel = optionLabelFor(
        value: 'normal',
        optionLabels: field!.optionLabels,
        languageCode: lang,
      );
      if (memberLabel == 'normal') {
        memberLabel = context.tr(AppStrings.member);
      }
      researchLabel = optionLabelFor(
        value: 'medical_statistics',
        optionLabels: field!.optionLabels,
        languageCode: lang,
      );
      if (researchLabel == 'medical_statistics') {
        researchLabel = context.tr(AppStrings.researchMember);
      }
    }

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
          _OptionChip(
            label: memberLabel,
            icon: Icons.person_outline_rounded,
            selected: !cubit.isMedicalStatistics,
            isDark: isDark,
            primary: primary,
            onTap: () => cubit.toggleMedicalStatistics(false),
          ),
          SizedBox(width: 6.w),
          _OptionChip(
            label: researchLabel,
            icon: Icons.analytics_outlined,
            selected: cubit.isMedicalStatistics,
            isDark: isDark,
            primary: primary,
            onTap: () => cubit.toggleMedicalStatistics(true),
          ),
        ],
      ),
    );
  }
}

class _StringField extends StatelessWidget {
  final AuthenticationCubit cubit;
  final RegistrationFieldModel field;
  final TextStyle titleStyle;
  final String lang;

  const _StringField({
    required this.cubit,
    required this.field,
    required this.titleStyle,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final key = field.key!;
    final label = field.labelFor(lang);
    final requiredMark = field.isRequired ? ' *' : '';
    final keyboard = _keyboardFor(field);
    final obscure = (field.keyboardType ?? field.type)?.toLowerCase() ==
            'password' ||
        key == 'password' ||
        key == 'password_confirmation';
    final maxLen = maxLengthForField(field);
    final lockedEmail = key == 'email' && cubit.inviteEmailLocked;
    final initial = cubit.registerValues[key]?.toString() ??
        (key == 'email' ? cubit.registerEmail : '');

    return CustomTextFormField(
      title: '$label$requiredMark',
      style: titleStyle,
      initialValue: initial.isEmpty ? null : initial,
      textFormFieldController:
          key == 'password' ? cubit.registerPasswordController : null,
      readOnly: lockedEmail,
      enabled: !lockedEmail,
      obscureText: obscure,
      enableSuggestions: !obscure,
      onChanged: lockedEmail
          ? null
          : (value) {
              cubit.setRegisterValue(key, value);
              if (key == 'password') {
                // keep controller in sync for TranslatablePasswordValidator
              }
            },
      textInputType: keyboard,
      inputFormatters: [
        if (maxLen != null) LengthLimitingTextInputFormatter(maxLen),
      ],
      validator: (value) {
        final serverError = cubit.registerFieldErrors[key];
        if (serverError != null) return serverError;
        final raw = (value == null || value.isEmpty)
            ? cubit.registerValues[key]
            : value;
        return validateRegistrationField(
          field,
          raw,
          confirmPassword: key == 'password_confirmation'
              ? cubit.registerPasswordController.text
              : null,
        );
      },
      textInputAction: TextInputAction.next,
    );
  }

  TextInputType _keyboardFor(RegistrationFieldModel field) {
    final kb = (field.keyboardType ?? field.type ?? 'text').toLowerCase();
    switch (kb) {
      case 'number':
        return TextInputType.number;
      case 'email':
        return TextInputType.emailAddress;
      case 'phone':
        return TextInputType.phone;
      case 'password':
        return TextInputType.visiblePassword;
      default:
        return TextInputType.text;
    }
  }
}

class _SelectField extends StatelessWidget {
  final AuthenticationCubit cubit;
  final RegistrationFieldModel field;
  final bool isDark;
  final Color primary;
  final TextStyle titleStyle;
  final String lang;

  const _SelectField({
    required this.cubit,
    required this.field,
    required this.isDark,
    required this.primary,
    required this.titleStyle,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final key = field.key!;
    final label = field.labelFor(lang);
    final requiredMark = field.isRequired ? ' *' : '';
    final parentValue = field.dependsOnKey == null
        ? null
        : cubit.registerValues[field.dependsOnKey!]?.toString();
    final options = optionsForParent(
      byParent: field.valuesByParent,
      dependsOnQuestionId: field.dependsOnQuestionId,
      parentValue: parentValue,
      fallbackValues: field.values,
      savedAnswer: cubit.registerValues[key],
    );
    final current = cubit.registerValues[key]?.toString() ?? '';
    final displayOptions = options
        .map((o) => optionLabelFor(
              value: o,
              optionLabels: field.optionLabels,
              languageCode: lang,
            ))
        .toList();
    final valueLabels = <String, String>{};
    for (var i = 0; i < options.length; i++) {
      valueLabels[options[i].toString()] = displayOptions[i];
    }

    return _RegisterDropdownField(
      hint: '$label$requiredMark',
      value: current,
      displayValue: current.isEmpty
          ? ''
          : (valueLabels[current] ??
              optionLabelFor(
                value: current,
                optionLabels: field.optionLabels,
                languageCode: lang,
              )),
      options: options.map((e) => e.toString()).toList(),
      optionLabels: valueLabels,
      isDark: isDark,
      primary: primary,
      titleStyle: titleStyle,
      onSelected: (value) => cubit.setRegisterValue(key, value),
      validator: (_) {
        final serverError = cubit.registerFieldErrors[key];
        if (serverError != null) return serverError;
        return validateRegistrationField(field, cubit.registerValues[key]);
      },
    );
  }
}

class _MultiSelectField extends StatelessWidget {
  final AuthenticationCubit cubit;
  final RegistrationFieldModel field;
  final bool isDark;
  final Color primary;
  final TextStyle titleStyle;
  final String lang;

  const _MultiSelectField({
    required this.cubit,
    required this.field,
    required this.isDark,
    required this.primary,
    required this.titleStyle,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final key = field.key!;
    final label = field.labelFor(lang);
    final requiredMark = field.isRequired ? ' *' : '';
    final selected = <String>[
      if (cubit.registerValues[key] is List)
        ...(cubit.registerValues[key] as List).map((e) => e.toString())
      else if (cubit.registerValues[key] is String &&
          (cubit.registerValues[key] as String).isNotEmpty)
        cubit.registerValues[key] as String,
    ];
    final options = (field.values ?? const []).map((e) => e.toString()).toList();

    return FormField<List<String>>(
      initialValue: selected,
      validator: (_) {
        final serverError = cubit.registerFieldErrors[key];
        if (serverError != null) return serverError;
        return validateRegistrationField(
          field,
          cubit.registerValues[key],
        );
      },
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$label$requiredMark', style: titleStyle),
            SizedBox(height: 6.h),
            Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: options.map((option) {
                final isOn = selected.contains(option);
                final chipLabel = optionLabelFor(
                  value: option,
                  optionLabels: field.optionLabels,
                  languageCode: lang,
                );
                return FilterChip(
                  selected: isOn,
                  label: Text(chipLabel, style: TextStyle(fontSize: 11.sp)),
                  onSelected: (on) {
                    final next = List<String>.from(selected);
                    if (on) {
                      next.add(option);
                    } else {
                      next.remove(option);
                    }
                    cubit.setRegisterValue(key, next);
                    state.didChange(next);
                  },
                  selectedColor: primary.withOpacity(isDark ? 0.25 : 0.15),
                  checkmarkColor: primary,
                );
              }).toList(),
            ),
            if (state.hasError)
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Text(
                  state.errorText!,
                  style: TextStyle(color: context.tokens.danger, fontSize: 11.sp),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DateField extends StatelessWidget {
  final AuthenticationCubit cubit;
  final RegistrationFieldModel field;
  final bool isDark;
  final TextStyle titleStyle;
  final String lang;

  const _DateField({
    required this.cubit,
    required this.field,
    required this.isDark,
    required this.titleStyle,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final key = field.key!;
    final label = field.labelFor(lang);
    final requiredMark = field.isRequired ? ' *' : '';
    final current = cubit.registerValues[key]?.toString() ?? '';

    return CustomTextFormField(
      title: '$label$requiredMark',
      style: titleStyle,
      initialValue: current.isEmpty ? null : current,
      readOnly: true,
      onTextClick: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(current) ?? now,
          firstDate: DateTime(1900),
          lastDate: DateTime(now.year + 1),
        );
        if (picked == null) return;
        final formatted =
            '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
        cubit.setRegisterValue(key, formatted);
      },
      textInputType: TextInputType.datetime,
      validator: (_) {
        final serverError = cubit.registerFieldErrors[key];
        if (serverError != null) return serverError;
        return validateRegistrationField(field, cubit.registerValues[key]);
      },
      textInputAction: TextInputAction.next,
    );
  }
}

/// Fallback when the registration schema is unavailable.
class _LegacyRegisterFields extends StatelessWidget {
  final AuthenticationCubit cubit;
  final bool isDark;
  final Color primary;
  final TextStyle titleStyle;

  const _LegacyRegisterFields({
    required this.cubit,
    required this.isDark,
    required this.primary,
    required this.titleStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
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
              _OptionChip(
                label: context.tr(AppStrings.member),
                icon: Icons.person_outline_rounded,
                selected: !cubit.isMedicalStatistics,
                isDark: isDark,
                primary: primary,
                onTap: () => cubit.toggleMedicalStatistics(false),
              ),
              SizedBox(width: 6.w),
              _OptionChip(
                label: context.tr(AppStrings.researchMember),
                icon: Icons.analytics_outlined,
                selected: cubit.isMedicalStatistics,
                isDark: isDark,
                primary: primary,
                onTap: () => cubit.toggleMedicalStatistics(true),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: CustomTextFormField(
                title: '${context.tr(AppStrings.firstName)} *',
                style: titleStyle,
                textInputType: TextInputType.text,
                onChanged: (value) {
                  cubit.registerFirstName = value;
                },
                enableSuggestions: true,
                validator: (value) => AppValidators.firstAndLastNameValidation(
                  value!,
                  context,
                ),
                textInputAction: TextInputAction.next,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: CustomTextFormField(
                title: '${context.tr(AppStrings.lastName)} *',
                style: titleStyle,
                onChanged: (value) {
                  cubit.registerLastName = value;
                },
                enableSuggestions: true,
                textInputType: TextInputType.text,
                validator: (value) => AppValidators.firstAndLastNameValidation(
                  value!,
                  context,
                ),
                textInputAction: TextInputAction.next,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        CustomTextFormField(
          title: '${context.tr(AppStrings.email)} *',
          style: titleStyle,
          enableSuggestions: true,
          initialValue:
              cubit.registerEmail.isEmpty ? null : cubit.registerEmail,
          readOnly: cubit.inviteEmailLocked,
          enabled: !cubit.inviteEmailLocked,
          onChanged: cubit.inviteEmailLocked
              ? null
              : (value) {
                  cubit.registerEmail = value;
                },
          textInputType: TextInputType.emailAddress,
          validator: (value) => AppValidators.emailValidator(
            (value == null || value.isEmpty) ? cubit.registerEmail : value,
          ),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(height: 8.h),
        CustomTextFormField(
          title: context.tr(AppStrings.inviteCodeOptional),
          style: titleStyle,
          enableSuggestions: false,
          onChanged: (value) {
            cubit.registerInviteCode = value;
          },
          textInputType: TextInputType.number,
          validator: (_) => null,
          textInputAction: TextInputAction.next,
        ),
        SizedBox(height: 8.h),
        Row(
          children: [
            Expanded(
              child: CustomTextFormField(
                title: '${context.tr(AppStrings.password)} *',
                style: titleStyle,
                textFormFieldController: cubit.registerPasswordController,
                obscureText: true,
                textInputType: TextInputType.visiblePassword,
                validator: (value) => AppValidators.passwordValidateForRegister(
                  value!,
                  context,
                ),
                textInputAction: TextInputAction.next,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: CustomTextFormField(
                title: '${context.tr(AppStrings.confirmPassword)} *',
                style: titleStyle,
                onChanged: (value) {
                  cubit.registerPasswordConformation = value;
                },
                textInputType: TextInputType.visiblePassword,
                obscureText: true,
                validator: (value) => AppValidators.confirmPassword(
                  value!,
                  cubit.registerPasswordController.text,
                ),
                textInputAction: TextInputAction.next,
              ),
            ),
          ],
        ),
        SizedBox(height: 10.h),
        TranslatablePasswordValidator(
          controller: cubit.registerPasswordController,
          minLength: 6,
          uppercaseCharCount: 1,
          numericCharCount: 2,
          specialCharCount: 1,
          width: double.infinity,
          onSuccess: () {},
          onFail: () {},
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: cubit.isMedicalStatistics
              ? Column(
                  children: [
                    SizedBox(height: 10.h),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextFormField(
                            title: context.tr(AppStrings.phone),
                            textInputType: TextInputType.phone,
                            style: titleStyle,
                            onChanged: (value) {
                              cubit.registerPhone = value;
                            },
                            validator: (value) => null,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(11),
                            ],
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: CustomTextFormField(
                            title: context.tr(AppStrings.age),
                            textInputType: TextInputType.number,
                            style: titleStyle,
                            onChanged: (value) {
                              cubit.registerAge = value;
                            },
                            validator: (value) => null,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              LengthLimitingTextInputFormatter(2),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextFormField(
                            title: '${context.tr(AppStrings.job)} *',
                            style: titleStyle,
                            onChanged: (value) {
                              cubit.registerJop = value;
                            },
                            textInputType: TextInputType.text,
                            validator: (value) =>
                                AppValidators.fieldsIsEmptyValidation(
                              value ?? '',
                            ),
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: CustomTextFormField(
                            title: '${context.tr(AppStrings.workplace)} *',
                            style: titleStyle,
                            onChanged: (value) {
                              cubit.registerWorkplace = value;
                            },
                            textInputType: TextInputType.text,
                            validator: (value) =>
                                AppValidators.fieldsIsEmptyValidation(
                              value ?? '',
                            ),
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    CustomTextFormField(
                      title:
                          '${context.tr(AppStrings.fullRegisterationNumber)} *',
                      style: titleStyle,
                      onChanged: (value) {
                        cubit.registerRegistrationNumber = value;
                      },
                      textInputType: TextInputType.number,
                      validator: (value) =>
                          AppValidators.fieldsIsEmptyValidation(value ?? ''),
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextFormField(
                            title: '${context.tr(AppStrings.specialty)} *',
                            style: titleStyle,
                            onChanged: (value) {
                              cubit.registerSpecialty = value;
                            },
                            textInputType: TextInputType.text,
                            validator: (value) =>
                                AppValidators.fieldsIsEmptyValidation(
                              value ?? '',
                            ),
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _RegisterDropdownField(
                            hint: '${context.tr(AppStrings.chooseDegree)} *',
                            value: cubit.registerHighestDegree,
                            displayValue: cubit.registerHighestDegree,
                            options: highestDegreeList,
                            optionLabels: const {},
                            isDark: isDark,
                            primary: primary,
                            titleStyle: titleStyle,
                            onSelected: (value) {
                              cubit.registerHighestDegree = value;
                              cubit.refreshScreen();
                            },
                            validator: (_) =>
                                AppValidators.fieldsIsEmptyValidation(
                              cubit.registerHighestDegree,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _RegisterDropdownField extends StatefulWidget {
  final String hint;
  final String value;
  final String displayValue;
  final List<String> options;
  final Map<String, String> optionLabels;
  final bool isDark;
  final Color primary;
  final TextStyle titleStyle;
  final ValueChanged<String> onSelected;
  final String? Function(String?) validator;

  const _RegisterDropdownField({
    required this.hint,
    required this.value,
    required this.displayValue,
    required this.options,
    required this.optionLabels,
    required this.isDark,
    required this.primary,
    required this.titleStyle,
    required this.onSelected,
    required this.validator,
  });

  @override
  State<_RegisterDropdownField> createState() => _RegisterDropdownFieldState();
}

class _RegisterDropdownFieldState extends State<_RegisterDropdownField> {
  final GlobalKey _fieldKey = GlobalKey();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.displayValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _RegisterDropdownField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.displayValue) {
      _controller.text = widget.displayValue;
    }
  }

  Future<void> _openDropdown() async {
    final box = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final offset = box.localToGlobal(Offset.zero);
    final size = box.size;
    final selected = await showMenu<String>(
      context: context,
      color: HomeDashboardColors.cardBg(widget.isDark),
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: BorderSide(
          color: HomeDashboardColors.border(widget.isDark).withOpacity(0.7),
        ),
      ),
      constraints: BoxConstraints(
        minWidth: size.width,
        maxWidth: size.width,
      ),
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height + 4,
        offset.dx + size.width,
        offset.dy,
      ),
      items: widget.options.map((option) {
        final isSelected = option == widget.value;
        final label = widget.optionLabels[option] ?? option;
        return PopupMenuItem<String>(
          value: option,
          height: 40.h,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? widget.primary
                        : HomeDashboardColors.title(widget.isDark),
                  ),
                ),
              ),
              if (isSelected)
                Icon(
                  Icons.check_rounded,
                  size: 16.sp,
                  color: widget.primary,
                ),
            ],
          ),
        );
      }).toList(),
    );

    if (selected == null || !mounted) return;
    _controller.text = widget.optionLabels[selected] ?? selected;
    widget.onSelected(selected);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _fieldKey,
      alignment: AlignmentDirectional.centerEnd,
      children: [
        CustomTextFormField(
          title: widget.hint,
          textFormFieldController: _controller,
          style: widget.titleStyle,
          readOnly: true,
          onTextClick: _openDropdown,
          contentPadding: const EdgeInsets.only(
            left: 11,
            right: 28,
            top: 14,
            bottom: 14,
          ),
          textInputType: TextInputType.text,
          textInputAction: TextInputAction.done,
          validator: widget.validator,
        ),
        IgnorePointer(
          child: Padding(
            padding: EdgeInsetsDirectional.only(end: 6.w),
            child: Icon(
              Icons.arrow_drop_down_rounded,
              size: 22.sp,
              color: HomeDashboardColors.subtitle(widget.isDark),
            ),
          ),
        ),
      ],
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool isDark;
  final Color primary;
  final VoidCallback onTap;

  const _OptionChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isDark,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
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
                color: selected
                    ? primary
                    : HomeDashboardColors.subtitle(isDark),
              ),
              SizedBox(width: 5.w),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? primary
                        : HomeDashboardColors.title(isDark),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
