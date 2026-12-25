import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_date_picker.dart';
import 'package:egy_akin/app/shared/functions/hightest_degree_list.dart';
import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/cubit/doctor_profile_view_cubit.dart';

import '../../../../../exports.dart';

/// Desktop Edit Profile (≥ 900px): page header, role switch, two-column
/// form cards and a sticky save bar. Phone layout stays as-is.
class DesktopEditProfileView extends StatelessWidget {
  const DesktopEditProfileView({
    super.key,
    required this.cubit,
    required this.hasChanges,
    required this.onSave,
    required this.onBack,
  });

  final DoctorProfileViewCubit cubit;
  final bool hasChanges;
  final VoidCallback onSave;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final memberLabel = context.tr(AppStrings.member);
    final researchLabel = context.tr(AppStrings.researchMember);

    return Material(
      color: t.page,
      child: Column(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
                  children: [
                    AppPageHeader(
                      title: context.tr(AppStrings.editProfile),
                      breadcrumbs: [
                        AppBreadcrumb(
                          context.tr(AppStrings.profile),
                          onTap: onBack,
                        ),
                        AppBreadcrumb(context.tr(AppStrings.editProfile)),
                      ],
                      actions: [
                        AppStatusPill(
                          label: cubit.isMedicalStatistics
                              ? researchLabel
                              : memberLabel,
                          tone: AppStatusTone.info,
                        ),
                        AppButton.secondary(
                          label: context.tr(AppStrings.cancel),
                          icon: Icons.close_rounded,
                          onPressed: onBack,
                        ),
                        AppButton(
                          label: context.tr(AppStrings.save),
                          icon: Icons.check_rounded,
                          onPressed: hasChanges ? onSave : null,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr(
                        AppStrings
                            .updateYourAccountDetailsAndProfessionalInformation,
                      ),
                      style: AppText.table.copyWith(color: t.muted),
                    ),
                    const SizedBox(height: AppSpace.xl),
                    AppCard(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr(AppStrings.account),
                            style: AppText.cardTitle.copyWith(color: t.ink),
                          ),
                          const SizedBox(height: AppSpace.md),
                          _RoleSegment(
                            memberLabel: memberLabel,
                            researchLabel: researchLabel,
                            isResearch: cubit.isMedicalStatistics,
                            onChanged: cubit.toggleMedicalStatistics,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    if (cubit.hasDynamicProfileFields) ...[
                      _DesktopDynamicFields(cubit: cubit),
                      if (cubit.needsLegacyResearchFields) ...[
                        const SizedBox(height: AppSpace.lg),
                        _DesktopLegacyResearchCard(cubit: cubit),
                      ],
                    ] else
                      _DesktopLegacyFields(cubit: cubit),
                  ],
                ),
              ),
            ),
          ),
          _DesktopSaveBar(
            enabled: hasChanges,
            onSave: onSave,
            onCancel: onBack,
          ),
        ],
      ),
    );
  }
}

class _DesktopSaveBar extends StatelessWidget {
  const _DesktopSaveBar({
    required this.enabled,
    required this.onSave,
    required this.onCancel,
  });

  final bool enabled;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      child: SafeArea(
        top: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(28, 14, 28, 14),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: t.divider)),
          ),
          child: Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr(AppStrings.saveChangesToYourProfile),
                      style: AppText.secondary.copyWith(color: t.muted),
                    ),
                  ),
                  AppButton.secondary(
                    label: context.tr(AppStrings.cancel),
                    icon: Icons.close_rounded,
                    onPressed: onCancel,
                  ),
                  const SizedBox(width: 10),
                  AppButton(
                    label: context.tr(AppStrings.save),
                    icon: Icons.check_rounded,
                    onPressed: enabled ? onSave : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Legacy fixed fields ────────────────────────────────────────────────────

class _DesktopLegacyFields extends StatelessWidget {
  const _DesktopLegacyFields({required this.cubit});

  final DoctorProfileViewCubit cubit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpace.lg + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr(AppStrings.basicInfo),
                style: AppText.cardTitle.copyWith(color: t.ink),
              ),
              const SizedBox(height: AppSpace.lg),
              _TwoCol(
                left: _LabeledField(
                  label: context.tr(AppStrings.firstName),
                  required: true,
                  child: CustomTextFormField(
                    title: context.tr(AppStrings.firstName),
                    initialValue: cubit.firstName,
                    textInputType: TextInputType.text,
                    enableSuggestions: true,
                    onChanged: (v) {
                      cubit.firstName = v;
                      cubit.checkForChanges();
                    },
                    validator: (v) =>
                        AppValidators.firstAndLastNameValidation(
                      v ?? '',
                      context,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                ),
                right: _LabeledField(
                  label: context.tr(AppStrings.lastName),
                  required: true,
                  child: CustomTextFormField(
                    title: context.tr(AppStrings.lastName),
                    initialValue: cubit.lastName,
                    textInputType: TextInputType.text,
                    enableSuggestions: true,
                    onChanged: (v) {
                      cubit.lastName = v;
                      cubit.checkForChanges();
                    },
                    validator: (v) =>
                        AppValidators.firstAndLastNameValidation(
                      v ?? '',
                      context,
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              _LabeledField(
                label: context.tr(AppStrings.email),
                required: true,
                child: CustomTextFormField(
                  title: context.tr(AppStrings.email),
                  initialValue: cubit.email,
                  textInputType: TextInputType.emailAddress,
                  enableSuggestions: true,
                  onChanged: (v) {
                    cubit.email = v;
                    cubit.checkForChanges();
                  },
                  validator: (v) => AppValidators.emailValidator(v ?? ''),
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
        ),
        if (cubit.isMedicalStatistics) ...[
          const SizedBox(height: AppSpace.lg),
          _DesktopLegacyResearchCard(cubit: cubit),
        ],
      ],
    );
  }
}

/// Research Member professional fields (legacy path / dynamic fallback).
class _DesktopLegacyResearchCard extends StatelessWidget {
  const _DesktopLegacyResearchCard({required this.cubit});

  final DoctorProfileViewCubit cubit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr(AppStrings.researchDetails),
            style: AppText.cardTitle.copyWith(color: t.ink),
          ),
          const SizedBox(height: AppSpace.lg),
          _TwoCol(
            left: _LabeledField(
              label: context.tr(AppStrings.phone),
              child: CustomTextFormField(
                title: context.tr(AppStrings.phone),
                initialValue: cubit.phone,
                textInputType: TextInputType.phone,
                inputFormatters: [
                  const LatinDigitsFormatter(),
                  LengthLimitingTextInputFormatter(11),
                ],
                onChanged: (v) => cubit.setProfileValue('phone', v),
                validator: (_) => null,
                textInputAction: TextInputAction.next,
              ),
            ),
            right: _LabeledField(
              label: context.tr(AppStrings.age),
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
          const SizedBox(height: AppSpace.md),
          _TwoCol(
            left: _LabeledField(
              label: context.tr(AppStrings.job),
              required: true,
              child: CustomTextFormField(
                title: context.tr(AppStrings.job),
                initialValue: cubit.job,
                textInputType: TextInputType.text,
                onChanged: (v) => cubit.setProfileValue('job', v),
                validator: (v) =>
                    AppValidators.fieldsIsEmptyValidation(v ?? ''),
                textInputAction: TextInputAction.next,
              ),
            ),
            right: _LabeledField(
              label: context.tr(AppStrings.workplace),
              required: true,
              child: CustomTextFormField(
                title: context.tr(AppStrings.workplace),
                initialValue: cubit.workplace,
                textInputType: TextInputType.text,
                onChanged: (v) => cubit.setProfileValue('workingplace', v),
                validator: (v) =>
                    AppValidators.fieldsIsEmptyValidation(v ?? ''),
                textInputAction: TextInputAction.next,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          _LabeledField(
            label: context.tr(AppStrings.registrationNumber),
            required: true,
            child: CustomTextFormField(
              title: context.tr(AppStrings.registrationNumber),
              initialValue: cubit.registrationNumber,
              textInputType: TextInputType.number,
              inputFormatters: [
                const LatinDigitsFormatter(),
                LengthLimitingTextInputFormatter(10),
              ],
              onChanged: (v) =>
                  cubit.setProfileValue('registration_number', v),
              validator: (v) =>
                  AppValidators.fieldsIsEmptyValidation(v ?? ''),
              textInputAction: TextInputAction.next,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          _TwoCol(
            left: _LabeledField(
              label: context.tr(AppStrings.specialty),
              required: true,
              child: CustomTextFormField(
                title: context.tr(AppStrings.specialty),
                initialValue: cubit.specialty,
                textInputType: TextInputType.text,
                onChanged: (v) => cubit.setProfileValue('specialty', v),
                validator: (v) =>
                    AppValidators.fieldsIsEmptyValidation(v ?? ''),
                textInputAction: TextInputAction.next,
              ),
            ),
            right: _LabeledField(
              label: context.tr(AppStrings.highestDegree),
              required: true,
              child: _DesktopDegreeDropdown(
                value: cubit.highestDegree,
                onChanged: (v) =>
                    cubit.setProfileValue('highestdegree', v ?? ''),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Dynamic profile_fields ─────────────────────────────────────────────────

class _DesktopDynamicFields extends StatelessWidget {
  const _DesktopDynamicFields({required this.cubit});

  final DoctorProfileViewCubit cubit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final lang = LocalizationService.instance.currentLanguageCode;
    final fields = cubit
        .editableProfileFields()
        .where((f) => f.key != null && f.key != 'user_type')
        .toList(growable: false);

    // Split roughly: identity-ish keys in first card, rest in second.
    const identityKeys = {
      'name',
      'lname',
      'email',
      'phone',
      'age',
    };
    final basic = fields
        .where((f) => identityKeys.contains(f.key))
        .toList(growable: false);
    final rest = fields
        .where((f) => !identityKeys.contains(f.key))
        .toList(growable: false);

    Widget card(String title, List<RegistrationFieldModel> list) {
      if (list.isEmpty) return const SizedBox.shrink();
      return AppCard(
        padding: const EdgeInsets.all(AppSpace.lg + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: AppText.cardTitle.copyWith(color: t.ink)),
            const SizedBox(height: AppSpace.lg),
            ..._paired(context, list, lang),
          ],
        ),
      );
    }

    return Column(
      children: [
        card(context.tr(AppStrings.basicInfo), basic.isEmpty ? fields : basic),
        if (basic.isNotEmpty && rest.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          card(
            cubit.isMedicalStatistics
                ? context.tr(AppStrings.researchDetails)
                : context.tr(AppStrings.basicInfo),
            rest,
          ),
        ],
      ],
    );
  }

  List<Widget> _paired(
    BuildContext context,
    List<RegistrationFieldModel> fields,
    String lang,
  ) {
    final out = <Widget>[];
    for (var i = 0; i < fields.length; i++) {
      final a = fields[i];
      final b = i + 1 < fields.length ? fields[i + 1] : null;
      final pairable = b != null &&
          _isShort(a) &&
          _isShort(b) &&
          a.type?.toLowerCase() != 'multiple' &&
          b.type?.toLowerCase() != 'multiple';
      if (pairable) {
        out.add(
          _TwoCol(
            left: _field(context, a, lang),
            right: _field(context, b, lang),
          ),
        );
        out.add(const SizedBox(height: AppSpace.md));
        i++;
      } else {
        out.add(_field(context, a, lang));
        out.add(const SizedBox(height: AppSpace.md));
      }
    }
    if (out.isNotEmpty) out.removeLast();
    return out;
  }

  bool _isShort(RegistrationFieldModel f) {
    final key = f.key ?? '';
    return key == 'name' ||
        key == 'lname' ||
        key == 'phone' ||
        key == 'age' ||
        key == 'job' ||
        key == 'specialty' ||
        key == 'highestdegree' ||
        (f.type?.toLowerCase() == 'select');
  }

  Widget _field(
    BuildContext context,
    RegistrationFieldModel field,
    String lang,
  ) {
    return _LabeledField(
      label: field.labelFor(lang),
      required: field.isRequired,
      child: _DesktopDynamicInput(cubit: cubit, field: field, lang: lang),
    );
  }
}

class _DesktopDynamicInput extends StatelessWidget {
  const _DesktopDynamicInput({
    required this.cubit,
    required this.field,
    required this.lang,
  });

  final DoctorProfileViewCubit cubit;
  final RegistrationFieldModel field;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final key = field.key!;
    final type = (field.type ?? 'string').toLowerCase();
    final t = context.tokens;

    if (type == 'select') {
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
      return DropdownButtonFormField<String>(
        initialValue: current.isEmpty ||
                !options.map((e) => e.toString()).contains(current)
            ? null
            : current,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: t.surface,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
            borderSide: BorderSide(color: t.inputBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
            borderSide: BorderSide(color: t.inputBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
            borderSide: BorderSide(color: t.primary),
          ),
        ),
        items: options
            .map(
              (o) => DropdownMenuItem(
                value: o.toString(),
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
    }

    if (type == 'date') {
      final current = cubit.profileValues[key]?.toString() ?? '';
      return CustomTextFormField(
        title: field.labelFor(lang),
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
    }

    final maxLen = maxLengthForField(field);
    final kb = (field.keyboardType ?? field.type ?? 'text').toLowerCase();
    return CustomTextFormField(
      title: field.labelFor(lang),
      initialValue: cubit.profileValues[key]?.toString() ?? '',
      obscureText: kb == 'password',
      textInputType: switch (kb) {
        'number' => TextInputType.number,
        'email' => TextInputType.emailAddress,
        'phone' => TextInputType.phone,
        _ => TextInputType.text,
      },
      inputFormatters: [
        if (isDigitsField(field)) const LatinDigitsFormatter(),
        if (maxLen != null) LengthLimitingTextInputFormatter(maxLen),
      ],
      onChanged: (v) => cubit.setProfileValue(key, v),
      validator: (v) => validateRegistrationField(
        field,
        (v == null || v.isEmpty) ? cubit.profileValues[key] : v,
      ),
      textInputAction: TextInputAction.next,
    );
  }
}

// ─── Shared bits ────────────────────────────────────────────────────────────

class _RoleSegment extends StatelessWidget {
  const _RoleSegment({
    required this.memberLabel,
    required this.researchLabel,
    required this.isResearch,
    required this.onChanged,
  });

  final String memberLabel;
  final String researchLabel;
  final bool isResearch;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget chip({
      required String label,
      required IconData icon,
      required bool selected,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Material(
          color: selected ? t.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.control),
            onTap: onTap,
            child: Container(
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.control),
                border: Border.all(
                  color: selected ? t.primaryBorder : Colors.transparent,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? t.primaryText : t.muted,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.button.copyWith(
                        color: selected ? t.primaryText : t.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.control + 2),
        border: Border.all(color: t.border),
      ),
      child: Row(
        children: [
          chip(
            label: memberLabel,
            icon: Icons.person_outline_rounded,
            selected: !isResearch,
            onTap: () => onChanged(false),
          ),
          const SizedBox(width: 4),
          chip(
            label: researchLabel,
            icon: Icons.analytics_outlined,
            selected: isResearch,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    this.required = false,
  });

  final String label;
  final Widget child;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: label,
            style: AppText.secondary.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w600,
            ),
            children: [
              if (required)
                TextSpan(
                  text: ' *',
                  style: AppText.secondary.copyWith(
                    color: t.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _TwoCol extends StatelessWidget {
  const _TwoCol({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(
            children: [
              left,
              const SizedBox(height: AppSpace.md),
              right,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: AppSpace.lg),
            Expanded(child: right),
          ],
        );
      },
    );
  }
}

class _DesktopDegreeDropdown extends StatelessWidget {
  const _DesktopDegreeDropdown({
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final current =
        value.isNotEmpty && highestDegreeList.contains(value) ? value : null;
    return DropdownButtonFormField<String>(
      initialValue: current,
      items: highestDegreeList
          .map((v) => DropdownMenuItem(value: v, child: Text(v)))
          .toList(),
      onChanged: onChanged,
      validator: (v) => AppValidators.fieldsIsEmptyValidation(v ?? ''),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: t.surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: t.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: t.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          borderSide: BorderSide(color: t.primary),
        ),
      ),
    );
  }
}
