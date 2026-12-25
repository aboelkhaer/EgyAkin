import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/hightest_degree_list.dart';
import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_account/presentation/profile_edit_parts.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';

/// Desktop edit-profile page: the fields in two columns inside Basic info
/// and Research details cards, with Cancel and Save under them.
class DesktopEditProfile extends StatefulWidget {
  const DesktopEditProfile({
    super.key,
    required this.cubit,
    required this.doctor,
    required this.isMedicalStatistics,
    required this.hasChanges,
    required this.isSaving,
    required this.onSave,
    required this.onCancel,
    this.onDeleteAccount,
    this.saveError,
  });

  /// Why Save did not go through, said beside it: the wrong field may be far
  /// above.
  final String? saveError;

  final DoctorProfileViewCubit cubit;
  final DoctorModel doctor;
  final bool isMedicalStatistics;
  final bool hasChanges;
  final bool isSaving;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  /// Null hides the delete button.
  final VoidCallback? onDeleteAccount;

  static const double maxWidth = 1000;

  @override
  State<DesktopEditProfile> createState() => _DesktopEditProfileState();
}

class _DesktopEditProfileState extends State<DesktopEditProfile> {
  DoctorProfileViewCubit get _cubit => widget.cubit;

  static const String _research = 'medical_statistics';

  @override
  Widget build(BuildContext context) {
    // Save stays in view under the page; Delete Account is far from it.
    return Form(
      key: _cubit.formKey,
      child: AbsorbPointer(
        absorbing: widget.isSaving,
        child: Column(
          children: [
            Expanded(
              child: AppPageBody(
                title: context.tr(AppStrings.editProfile),
                maxWidth: DesktopEditProfile.maxWidth,
                breadcrumbs: [
                  AppBreadcrumb(
                    context.tr(AppStrings.profile),
                    onTap: widget.onCancel,
                  ),
                  AppBreadcrumb(context.tr(AppStrings.editProfile)),
                ],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._cubit.hasDynamicProfileFields
                        ? _serverSections(context)
                        : _fixedSections(context),
                    if (widget.onDeleteAccount != null) ...[
                      const SizedBox(height: AppSpace.xl),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppButton(
                          label: context.tr(AppStrings.deleteAccount),
                          icon: Icons.delete_outline_rounded,
                          variant: AppButtonVariant.danger,
                          onPressed: widget.onDeleteAccount,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            _footer(context),
          ],
        ),
      ),
    );
  }

  Widget _footer(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.xxl,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr(
                widget.isSaving
                    ? AppStrings.savingProfile
                    : widget.saveError ?? AppStrings.saveChangesToYourProfile,
              ),
              key: const ValueKey('profile-save-line'),
              style: AppText.secondary.copyWith(
                color: widget.saveError != null && !widget.isSaving
                    ? t.danger
                    : t.muted,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          AppButton.secondary(
            label: context.tr(AppStrings.cancel),
            icon: Icons.close_rounded,
            onPressed: widget.onCancel,
          ),
          const SizedBox(width: 10),
          AppButton(
            key: const ValueKey('profile-save'),
            label: context.tr(AppStrings.save),
            icon: Icons.check_rounded,
            isLoading: widget.isSaving,
            onPressed: widget.hasChanges ? widget.onSave : null,
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    required List<Widget> fields,
    String? subtitle,
    Widget? trailing,
  }) {
    return AppSectionCard(
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
        child: _TwoColumns(fields: fields),
      ),
    );
  }

  Widget _roleSwitch(String memberLabel, String researchLabel) {
    return AppSegmentedTabs(
      labels: [memberLabel, researchLabel],
      selectedIndex: widget.isMedicalStatistics ? 1 : 0,
      onChanged: (index) => _cubit.toggleMedicalStatistics(index == 1),
    );
  }

  // Fixed fields, used when the server sends no field list.

  List<Widget> _fixedSections(BuildContext context) {
    final doctor = widget.doctor;
    return [
      _section(
        title: context.tr(AppStrings.basicInfo),
        trailing: _roleSwitch(
          context.tr(AppStrings.member),
          context.tr(AppStrings.researchMember),
        ),
        fields: [
          _text(
            AppStrings.firstName,
            doctor.firstName,
            (v) => _cubit.firstName = v,
            validator: (v) =>
                AppValidators.firstAndLastNameValidation(v ?? '', context),
          ),
          _text(
            AppStrings.lastName,
            doctor.lastName,
            (v) => _cubit.lastName = v,
            validator: (v) =>
                AppValidators.firstAndLastNameValidation(v ?? '', context),
          ),
          AppFieldLabel(
            label: context.tr(AppStrings.email),
            child: _emailField(),
          ),
        ],
      ),
      if (widget.isMedicalStatistics) ...[
        const SizedBox(height: AppSpace.lg),
        _section(
          title: context.tr(AppStrings.researchDetails),
          subtitle: context.tr(AppStrings.forResearchMembersOnly),
          fields: _researchFields((key, value) {
            _assignResearchValue(key, value);
            _cubit.checkForChanges();
          }),
        ),
      ],
    ];
  }

  Widget _emailField() => SignInEmailField(
    email: _cubit.email,
    onChanged: _cubit.emailWasChanged,
  );

  /// Stores a fixed research answer in the cubit's matching value.
  void _assignResearchValue(String key, String value) {
    switch (key) {
      case 'phone':
        _cubit.phone = value;
      case 'age':
        _cubit.age = value;
      case 'job':
        _cubit.job = value;
      case 'workingplace':
        _cubit.workplace = value;
      case 'registration_number':
        _cubit.registrationNumber = value;
      case 'specialty':
        _cubit.specialty = value;
      case 'highestdegree':
        _cubit.highestDegree = value;
    }
  }

  /// The fixed research questions. [store] saves a value under its
  /// server key.
  List<Widget> _researchFields(void Function(String key, String value) store) {
    String? notEmpty(String? value) => AppValidators.fieldsIsEmptyValidation(
      value ?? '',
    );
    return [
        _text(
          AppStrings.phone,
          _cubit.phone,
          (v) => store('phone', v),
          keyboard: TextInputType.phone,
          maxLength: 11,
        ),
        _text(
          AppStrings.age,
          _cubit.age,
          (v) => store('age', v),
          keyboard: TextInputType.number,
          maxLength: 2,
        ),
        _text(
          AppStrings.job,
          _cubit.job,
          (v) => store('job', v),
          validator: notEmpty,
          words: ProfileWords.job,
        ),
        _text(
          AppStrings.workplace,
          _cubit.workplace,
          (v) => store('workingplace', v),
          validator: notEmpty,
          words: ProfileWords.workingplace,
        ),
        _text(
          AppStrings.registrationNumber,
          _cubit.registrationNumber,
          (v) => store('registration_number', v),
          keyboard: TextInputType.number,
          formatters: syndicateNumberFormatters,
          validator: (v) => syndicateNumberError(
            v,
            saved: _cubit.originalRegistrationNumber,
          ),
        ),
        _text(
          AppStrings.specialty,
          _cubit.specialty,
          (v) => store('specialty', v),
          validator: notEmpty,
          words: ProfileWords.specialty,
        ),
        AppFieldLabel(
          label: context.tr(AppStrings.highestDegree),
          isRequired: true,
          child: AppSelectField<String>(
            items: withSavedOption(highestDegreeList, _cubit.highestDegree),
            value: _cubit.highestDegree,
            labelOf: (degree) => degree,
            hint: context.tr(AppStrings.choose),
            validator: notEmpty,
            onChanged: (degree) => store('highestdegree', degree ?? ''),
          ),
        ),
    ];
  }

  /// A fixed text field; required when it has a [validator].
  Widget _text(
    String label,
    String? initial,
    ValueChanged<String> store, {
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
    int? maxLength,
    List<TextInputFormatter> formatters = const [],
    ProfileWords? words,
  }) {
    if (words != null) {
      return AppFieldLabel(
        key: ValueKey(label),
        label: context.tr(label),
        isRequired: validator != null,
        child: ProfileWordField(
          words: words,
          title: context.tr(label),
          initialValue: initial ?? '',
          validator: validator,
          onChanged: (value) {
            store(value);
            _cubit.checkForChanges();
          },
        ),
      );
    }
    return AppFieldLabel(
      key: ValueKey(label),
      label: context.tr(label),
      isRequired: validator != null,
      child: CustomTextFormField(
        title: context.tr(label),
        initialValue: initial ?? '',
        textInputType: keyboard,
        enableSuggestions: true,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          if (keyboard == TextInputType.phone ||
              keyboard == TextInputType.number)
            const LatinDigitsFormatter(),
          ...formatters,
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        validator: validator ?? (_) => null,
        onChanged: (value) {
          store(value);
          _cubit.checkForChanges();
        },
      ),
    );
  }

  // Fields from the server's own list.

  List<Widget> _serverSections(BuildContext context) {
    final lang = LocalizationService.instance.currentLanguageCode;
    final all = _cubit.editableProfileFields();
    RegistrationFieldModel? roleField;
    final basic = <RegistrationFieldModel>[];
    final research = <RegistrationFieldModel>[];
    for (final field in all) {
      final types = field.userTypes ?? const <String>[];
      if (field.key == 'user_type') {
        roleField = field;
      } else if (types.length == 1 && types.single == _research) {
        research.add(field);
      } else {
        basic.add(field);
      }
    }

    String roleLabel(String value, String fallback) {
      final labels = roleField?.optionLabels;
      if (labels == null) return fallback;
      final label = optionLabelFor(
        value: value,
        optionLabels: labels,
        languageCode: lang,
      );
      return label == value ? fallback : label;
    }

    return [
      _section(
        title: context.tr(AppStrings.basicInfo),
        trailing: _roleSwitch(
          roleLabel('normal', context.tr(AppStrings.member)),
          roleLabel(_research, context.tr(AppStrings.researchMember)),
        ),
        fields: [for (final field in basic) _serverField(field, lang)],
      ),
      if (research.isNotEmpty) ...[
        const SizedBox(height: AppSpace.lg),
        _section(
          title: context.tr(AppStrings.researchDetails),
          subtitle: context.tr(AppStrings.forResearchMembersOnly),
          fields: [for (final field in research) _serverField(field, lang)],
        ),
      ] else if (_cubit.needsLegacyResearchFields) ...[
        // The server's list has no research questions for a research
        // member: ask the fixed ones, stored with the server's keys.
        const SizedBox(height: AppSpace.lg),
        _section(
          title: context.tr(AppStrings.researchDetails),
          subtitle: context.tr(AppStrings.forResearchMembersOnly),
          fields: _researchFields((key, value) {
            // The fields read the cubit's own values, so keep both in step.
            _assignResearchValue(key, value);
            _set(key, value);
          }),
        ),
      ],
    ];
  }

  void _set(String key, dynamic value) {
    _cubit.setProfileValue(key, value);
    // The state may be equal to the last one; options that depend on this
    // value still have to refresh.
    setState(() {});
  }

  Widget _serverField(RegistrationFieldModel field, String lang) {
    final key = field.key!;
    return KeyedSubtree(
      key: ValueKey('profile-$key'),
      child: AppFieldLabel(
        label: field.labelFor(lang),
        isRequired: field.isRequired,
        child: switch ((field.type ?? 'string').toLowerCase()) {
          'select' => _select(field, key, lang),
          'date' => _date(field, key, lang),
          _ => _input(field, key, lang),
        },
      ),
    );
  }

  Widget _select(RegistrationFieldModel field, String key, String lang) {
    final parentKey = field.dependsOnKey;
    final parent = parentKey == null
        ? null
        : _cubit.profileValues[parentKey]?.toString();
    final offered = optionsForParent(
      byParent: field.valuesByParent,
      dependsOnQuestionId: field.dependsOnQuestionId,
      parentValue: parent,
      fallbackValues: field.values,
      savedAnswer: _cubit.profileValues[key],
    ).map((option) => option.toString()).toSet();
    final current = _cubit.profileValues[key]?.toString();
    // What is saved now can stay, also when the list does not have it.
    final options = withSavedOption(offered, current);
    String labelOf(String option) => optionLabelFor(
      value: option,
      optionLabels: field.optionLabels,
      languageCode: lang,
    );
    String? validate(_) =>
        validateRegistrationField(field, _cubit.profileValues[key]);

    if (AppChoiceRules.useSegmented(options.length)) {
      return FormField<String>(
        validator: validate,
        builder: (state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSegmentedChoice(
              options: options.map(labelOf).toList(),
              selected: options.contains(current) ? labelOf(current!) : null,
              hasError: state.hasError,
              onChanged: (label) {
                if (label == null) return;
                _set(key, options.firstWhere((o) => labelOf(o) == label));
                state.didChange(label);
              },
            ),
            if (state.hasError) ...[
              const SizedBox(height: 6),
              Text(
                state.errorText!,
                style: AppText.caption.copyWith(color: context.tokens.danger),
              ),
            ],
          ],
        ),
      );
    }
    return AppSelectField<String>(
      // A new parent value brings new options.
      key: ValueKey('$key-$parent'),
      items: options,
      value: current,
      labelOf: labelOf,
      hint: context.tr(AppStrings.choose),
      validator: validate,
      onChanged: (value) {
        if (value != null) _set(key, value);
      },
    );
  }

  Widget _date(RegistrationFieldModel field, String key, String lang) {
    final current = _cubit.profileValues[key]?.toString() ?? '';
    return CustomTextFormField(
      // Rebuilt with the picked date.
      key: ValueKey('$key-$current'),
      title: field.labelFor(lang),
      initialValue: current,
      readOnly: true,
      textInputType: TextInputType.datetime,
      textInputAction: TextInputAction.next,
      validator: (_) =>
          validateRegistrationField(field, _cubit.profileValues[key]),
      onTextClick: () async {
        final now = DateTime.now();
        final picked = await showNLDatePicker(
          context: context,
          initialDate: DateTime.tryParse(current) ?? now,
          firstDate: DateTime(1900),
          lastDate: key == 'birth_date' ? now : DateTime(now.year + 1),
          birthDate: key == 'birth_date',
        );
        if (picked == null || !mounted) return;
        String two(int n) => n.toString().padLeft(2, '0');
        _set(
          key,
          '${picked.year.toString().padLeft(4, '0')}-'
          '${two(picked.month)}-${two(picked.day)}',
        );
      },
    );
  }

  Widget _input(RegistrationFieldModel field, String key, String lang) {
    if (key == 'email') return _emailField();
    final maxLength = maxLengthForField(field);
    final words = profileWordsOf(key);
    if (words != null) {
      return ProfileWordField(
        words: words,
        title: field.labelFor(lang),
        initialValue: _cubit.profileValues[key]?.toString() ?? '',
        inputFormatters: [
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        onChanged: (value) => _cubit.setProfileValue(key, value),
        validator: (value) => validateRegistrationField(
          field,
          (value == null || value.isEmpty) ? _cubit.profileValues[key] : value,
        ),
      );
    }
    final kind = (field.keyboardType ?? field.type ?? 'text').toLowerCase();
    return CustomTextFormField(
      title: field.labelFor(lang),
      initialValue: _cubit.profileValues[key]?.toString() ?? '',
      obscureText: kind == 'password',
      textInputType: switch (kind) {
        'number' => TextInputType.number,
        'email' => TextInputType.emailAddress,
        'phone' => TextInputType.phone,
        _ => TextInputType.text,
      },
      textInputAction: TextInputAction.next,
      inputFormatters: [
        if (isDigitsField(field)) const LatinDigitsFormatter(),
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      onChanged: (value) => _cubit.setProfileValue(key, value),
      validator: (value) => validateRegistrationField(
        field,
        (value == null || value.isEmpty) ? _cubit.profileValues[key] : value,
        saved: _cubit.originalProfileValues[key]?.toString(),
      ),
    );
  }
}

/// Lays [fields] out two per row, or one when the card is narrow.
class _TwoColumns extends StatelessWidget {
  const _TwoColumns({required this.fields});

  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 20.0;
        final columns = constraints.maxWidth >= 560 ? 2 : 1;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 18,
          children: [
            for (final field in fields)
              SizedBox(key: field.key, width: width, child: field),
          ],
        );
      },
    );
  }
}
