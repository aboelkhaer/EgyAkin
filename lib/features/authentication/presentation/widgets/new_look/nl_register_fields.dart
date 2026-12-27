import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_account_type_choice.dart';
import 'package:egy_akin/app/shared/functions/hightest_degree_list.dart';
import 'package:egy_akin/app/shared/functions/parent_dependent_options.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';

import '../../../../../exports.dart';

/// Schema keys asked in step 1 (the account). Everything else is step 2.
const nlRegisterStep1Keys = {
  'name',
  'lname',
  'email',
  'password',
  'password_confirmation',
};

const _fieldTypes = {
  'select',
  'multiple',
  'date',
  'string',
  'text',
  'number',
  'email',
  'phone',
  'password',
};

/// Names of the required fields still empty in step 1 or 2, for the button
/// under it. Only fields the step draws count, so nothing can keep the
/// button off without a place to fill it. Formats are checked on the tap.
List<String> nlRegisterMissing(
  BuildContext context,
  AuthenticationCubit cubit, {
  required bool step1,
}) {
  if (!step1 && !cubit.accountTypeChosen) {
    return [context.tr(AppStrings.nlJoiningAs)];
  }
  final password = cubit.registerPasswordController.text;
  if (!cubit.hasDynamicRegistrationForm) {
    return [
      for (final (label, value) in [
        if (step1) ...[
          (AppStrings.firstName, cubit.registerFirstName),
          (AppStrings.lastName, cubit.registerLastName),
          (AppStrings.email, cubit.registerEmail),
          (AppStrings.password, password),
          (AppStrings.confirmPassword, cubit.registerPasswordConformation),
        ] else if (cubit.isMedicalStatistics) ...[
          (AppStrings.job, cubit.registerJop),
          (AppStrings.workplace, cubit.registerWorkplace),
          (
            AppStrings.fullRegisterationNumber,
            cubit.registerRegistrationNumber,
          ),
          (AppStrings.specialty, cubit.registerSpecialty),
          (AppStrings.chooseDegree, cubit.registerHighestDegree),
        ],
      ])
        if (value.trim().isEmpty) context.tr(label),
    ];
  }

  bool empty(String key) {
    final value = cubit.registerValues[key];
    if (value is List) return value.isEmpty;
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) return false;
    return switch (key) {
      'email' => cubit.registerEmail.trim().isEmpty,
      'password' => password.isEmpty,
      _ => true,
    };
  }

  final lang = LocalizationService.instance.currentLanguageCode;
  final fields = cubit.visibleRegistrationFields().where(
    (f) => f.key != 'user_type' && nlRegisterStep1Keys.contains(f.key) == step1,
  );
  final hasPassword = fields.any((f) => f.key == 'password');
  final hasConfirm = fields.any((f) => f.key == 'password_confirmation');
  return [
    for (final f in fields)
      if (f.isRequired &&
          _fieldTypes.contains((f.type ?? 'string').toLowerCase()) &&
          // The confirmation is drawn with the password.
          (f.key != 'password_confirmation' || hasPassword) &&
          empty(f.key!))
        f.labelFor(lang),
    if (hasPassword && !hasConfirm && empty('password_confirmation'))
      context.tr(AppStrings.confirmPassword),
  ];
}

/// Live rules for a new password where the dynamic form is not loaded (reset
/// and change password): [AccountRules], which the fields check too.
List<NLRule> nlAccountPasswordRules(BuildContext context, String password) => [
      NLRule(
        context.trCount(AppStrings.nlRuleMinChars, AccountRules.passwordMinLength),
        AccountRules.isLongEnough(password),
      ),
      NLRule(
        context.tr(AppStrings.passwordValidationUppercase),
        AccountRules.hasCapital(password),
      ),
      NLRule(
        context.tr(AppStrings.nlRuleOneNumber),
        AccountRules.hasNumber(password),
      ),
      NLRule(
        context.tr(AppStrings.passwordValidationSpecial),
        AccountRules.hasSymbol(password),
      ),
    ];

/// Live password rules.
///
/// With the dynamic form, the rules come from the server's validation for
/// the password field (min length and the `(?=.*[...])` parts of its regex),
/// so the ticks match what the field will accept. Without it, the app's own
/// rule is shown.
List<NLRule> nlPasswordRules(
  BuildContext context,
  String password, {
  RegistrationFieldModel? field,
}) {
  final validation = field?.validation;
  if (validation == null) return nlAccountPasswordRules(context, password);

  final rules = <NLRule>[];
  final min = validation['min_length'];
  if (min is num && min > 0) {
    rules.add(NLRule(
      context.trCount(AppStrings.nlRuleMinChars, min.toInt()),
      password.length >= min.toInt(),
    ));
  }
  final regex = validation['regex']?.toString() ?? '';
  for (final m in RegExp(r'\(\?=\.\*(\[[^\]]*\])\)').allMatches(regex)) {
    final cls = m.group(1)!;
    final String label;
    if (cls == '[A-Z]') {
      label = context.tr(AppStrings.passwordValidationUppercase);
    } else if (cls == '[a-z]') {
      label = context.tr(AppStrings.nlRuleOneLowercase);
    } else if (cls == '[0-9]' || cls == r'[\d]') {
      label = context.tr(AppStrings.nlRuleOneNumber);
    } else {
      label = context.tr(AppStrings.passwordValidationSpecial);
    }
    bool met;
    try {
      met = RegExp(cls).hasMatch(password);
    } catch (_) {
      continue;
    }
    rules.add(NLRule(label, met));
  }
  return rules;
}

/// Between two fields that keep the place of their error line.
const double _fieldGap = 2;

/// Lays [children] two per row from 600px wide, one per row below.
class _Pairs extends StatelessWidget {
  const _Pairs({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.medium;
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += wide ? 2 : 1) {
      // Each field keeps the place of its error line.
      if (rows.isNotEmpty) rows.add(const SizedBox(height: _fieldGap));
      if (wide && i + 1 < children.length) {
        rows.add(
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children[i]),
              const SizedBox(width: 12),
              Expanded(child: children[i + 1]),
            ],
          ),
        );
      } else {
        rows.add(children[i]);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }
}

/// Password field, its live rules and the confirmation field. While the
/// user types the confirmation, a "don't match" line shows as soon as it
/// can no longer match (it stops being the start of the password, or is as
/// long). The form still validates with [validateConfirm], unchanged.
class _PasswordPair extends StatefulWidget {
  const _PasswordPair({
    required this.cubit,
    required this.passwordLabel,
    required this.confirmLabel,
    required this.validatePassword,
    required this.validateConfirm,
    required this.onPasswordChanged,
    required this.onConfirmChanged,
    required this.initialConfirm,
    this.passwordField,
    this.onSubmit,
    this.passwordRequired = true,
    this.confirmRequired = true,
  });

  final AuthenticationCubit cubit;
  final String passwordLabel;
  final String confirmLabel;
  final FormFieldValidator<String> validatePassword;
  final FormFieldValidator<String> validateConfirm;
  final ValueChanged<String> onPasswordChanged;
  final ValueChanged<String> onConfirmChanged;
  final String initialConfirm;

  /// Enter in the last field.
  final VoidCallback? onSubmit;

  final bool passwordRequired;
  final bool confirmRequired;

  /// Schema field of the password, when the form is dynamic.
  final RegistrationFieldModel? passwordField;

  @override
  State<_PasswordPair> createState() => _PasswordPairState();
}

class _PasswordPairState extends State<_PasswordPair> {
  final _confirmKey = GlobalKey<FormFieldState<String>>();
  late String _confirm = widget.initialConfirm;

  TextEditingController get _password =>
      widget.cubit.registerPasswordController;

  @override
  void initState() {
    super.initState();
    _password.addListener(_onPassword);
  }

  @override
  void dispose() {
    _password.removeListener(_onPassword);
    super.dispose();
  }

  void _onPassword() {
    if (!mounted) return;
    setState(() {});
    // Refresh an error already on screen.
    if (_confirmKey.currentState?.hasError ?? false) {
      _confirmKey.currentState?.validate();
    }
  }

  bool get _liveMismatch {
    final password = _password.text;
    if (_confirm.isEmpty || _confirm == password) return false;
    final stillTyping =
        _confirm.length < password.length && password.startsWith(_confirm);
    return !stillTyping;
  }

  @override
  Widget build(BuildContext context) {
    final showLive =
        _liveMismatch && !(_confirmKey.currentState?.hasError ?? false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        NLTextField(
          key: const ValueKey('nl-register-password'),
          label: widget.passwordLabel,
          required: widget.passwordRequired,
          controller: _password,
          obscureText: true,
          showObscureToggle: true,
          keyboardType: TextInputType.visiblePassword,
          autofillHints: const [AutofillHints.newPassword],
          enableSuggestions: false,
          onChanged: widget.onPasswordChanged,
          validator: widget.validatePassword,
        ),
        const SizedBox(height: 10),
        NLPasswordRules(
          rules: nlPasswordRules(
            context,
            _password.text,
            field: widget.passwordField,
          ),
        ),
        const SizedBox(height: 10),
        NLTextField(
          key: const ValueKey('nl-register-confirm'),
          fieldKey: _confirmKey,
          label: widget.confirmLabel,
          required: widget.confirmRequired,
          initialValue: _confirm.isEmpty ? null : _confirm,
          obscureText: true,
          showObscureToggle: true,
          keyboardType: TextInputType.visiblePassword,
          enableSuggestions: false,
          reserveError: true,
          below: !showLive
              ? null
              : NLFieldMessage(
                  key: const ValueKey('nl-register-mismatch'),
                  text: context.tr(AppStrings.nlPasswordsDoNotMatch),
                ),
          onChanged: (value) {
            setState(() => _confirm = value);
            widget.onConfirmChanged(value);
          },
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => widget.onSubmit?.call(),
          validator: widget.validateConfirm,
        ),
      ],
    );
  }
}

/// The code of an invitation e-mail, behind a link: most people have none, and
/// an empty field made them look for one.
class _InviteCode extends StatefulWidget {
  const _InviteCode({required this.cubit});

  final AuthenticationCubit cubit;

  @override
  State<_InviteCode> createState() => _InviteCodeState();
}

class _InviteCodeState extends State<_InviteCode> {
  late bool _open = widget.cubit.registerInviteCode.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final cubit = widget.cubit;
    if (!_open) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: NLLink(
          key: const ValueKey('nl-register-invite-open'),
          label: context.tr('I have an invitation code'),
          icon: Icons.confirmation_number_outlined,
          minHeight: 28,
          onTap: () => setState(() => _open = true),
        ),
      );
    }
    return NLTextField(
      key: const ValueKey('nl-register-invite'),
      label: context.tr(AppStrings.inviteCodeOptional),
      reserveError: true,
      hint: context.tr('The 4 digits in the invitation e-mail'),
      initialValue: cubit.registerInviteCode.isEmpty
          ? null
          : cubit.registerInviteCode,
      enableSuggestions: false,
      onChanged: (value) {
        cubit.registerInviteCode = value;
        cubit.registerFieldErrors.remove('invite_code');
      },
      keyboardType: TextInputType.number,
      inputFormatters: const [LatinDigitsFormatter()],
      ltr: true,
      validator: (_) => cubit.registerFieldErrors['invite_code'],
    );
  }
}

/// Under an e-mail that already has an account: the two ways into it, with
/// the address filled in there.
class _HaveAccount extends StatelessWidget {
  const _HaveAccount(this.cubit);

  final AuthenticationCubit cubit;

  @override
  Widget build(BuildContext context) {
    final email = cubit.registerEmail.trim();
    return Wrap(
      spacing: 20,
      children: [
        NLLink(
          key: const ValueKey('nl-register-sign-in-instead'),
          label: context.tr(AppStrings.nlSignInTab),
          icon: Icons.login_rounded,
          weight: FontWeight.w600,
          onTap: () => Navigator.of(
            context,
          ).pushReplacementNamed(AppRoutes.signIn, arguments: email),
        ),
        NLLink(
          key: const ValueKey('nl-register-forgot'),
          label: context.tr('Forgot password?'),
          icon: Icons.lock_reset_rounded,
          weight: FontWeight.w600,
          onTap: () => Navigator.of(
            context,
          ).pushNamed(AppRoutes.resetPassword, arguments: email),
        ),
      ],
    );
  }
}

/// Step 1: name, email, invitation code, password and confirmation.
class NLRegisterStep1 extends StatelessWidget {
  const NLRegisterStep1({super.key, required this.cubit, this.onSubmit});

  /// Enter in the last field.
  final VoidCallback? onSubmit;

  final AuthenticationCubit cubit;

  @override
  Widget build(BuildContext context) {
    return cubit.hasDynamicRegistrationForm
        ? _dynamic(context)
        : _legacy(context);
  }

  /// Nothing to type when the invitation's link was opened: it says it all.
  List<Widget> _invite(BuildContext context) => [
    if (cubit.registerInviteToken == null) ...[
      const SizedBox(height: 12),
      _InviteCode(cubit: cubit),
    ],
  ];

  Widget _dynamic(BuildContext context) {
    final lang = LocalizationService.instance.currentLanguageCode;
    final fields = cubit
        .visibleRegistrationFields()
        .where((f) => nlRegisterStep1Keys.contains(f.key))
        .toList();
    RegistrationFieldModel? byKey(String key) => fields
        .cast<RegistrationFieldModel?>()
        .firstWhere((f) => f?.key == key, orElse: () => null);

    final names = [
      for (final key in const ['name', 'lname'])
        if (byKey(key) != null)
          NLDynamicField(cubit: cubit, field: byKey(key)!, lang: lang),
    ];
    final email = byKey('email');
    final password = byKey('password');
    final confirm = byKey('password_confirmation');
    final others = fields
        .where(
          (f) => !const {
            'name',
            'lname',
            'email',
            'password',
            'password_confirmation',
          }.contains(f.key),
        )
        .map((f) => NLDynamicField(cubit: cubit, field: f, lang: lang))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (names.isNotEmpty) _Pairs(children: names),
        if (email != null) ...[
          const SizedBox(height: _fieldGap),
          // Made again when the invitation fills it in.
          KeyedSubtree(
            key: ValueKey('email-${cubit.inviteEmail}'),
            child: NLDynamicField(cubit: cubit, field: email, lang: lang),
          ),
          if (cubit.registerFieldErrors['email'] != null) _HaveAccount(cubit),
        ],
        // Invite code stays outside the schema.
        ..._invite(context),
        for (final w in others) ...[const SizedBox(height: _fieldGap), w],
        if (password != null) ...[
          const SizedBox(height: _fieldGap),
          _PasswordPair(
            onSubmit: onSubmit,
            cubit: cubit,
            passwordLabel: password.labelFor(lang),
            passwordRequired: password.isRequired,
            confirmLabel:
                confirm?.labelFor(lang) ??
                context.tr(AppStrings.confirmPassword),
            confirmRequired: confirm?.isRequired ?? true,
            initialConfirm: cubit.registerPasswordConformation,
            passwordField: password,
            onPasswordChanged: (value) =>
                cubit.setRegisterValue('password', value),
            onConfirmChanged: confirm != null
                ? (value) =>
                      cubit.setRegisterValue('password_confirmation', value)
                : (value) {
                    cubit.registerPasswordConformation = value;
                    cubit.registerValues['password_confirmation'] = value;
                    cubit.refreshScreen();
                  },
            validatePassword: (value) {
              final serverError = cubit.registerFieldErrors['password'];
              if (serverError != null) return serverError;
              final raw = (value == null || value.isEmpty)
                  ? cubit.registerValues['password']
                  : value;
              return validateRegistrationField(password, raw);
            },
            validateConfirm: confirm != null
                ? (value) {
                    final serverError =
                        cubit.registerFieldErrors['password_confirmation'];
                    if (serverError != null) return serverError;
                    final raw = (value == null || value.isEmpty)
                        ? cubit.registerValues['password_confirmation']
                        : value;
                    return validateRegistrationField(
                      confirm,
                      raw,
                      confirmPassword: cubit.registerPasswordController.text,
                    );
                  }
                : (value) => AppValidators.confirmPassword(
                    value ?? '',
                    cubit.registerPasswordController.text,
                  ),
          ),
        ],
      ],
    );
  }

  Widget _legacy(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Pairs(
          children: [
            NLTextField(
              reserveError: true,
              label: context.tr(AppStrings.firstName),
              required: true,
              initialValue: cubit.registerFirstName.isEmpty
                  ? null
                  : cubit.registerFirstName,
              onChanged: (value) {
                cubit.registerFirstName = value;
                cubit.refreshScreen();
              },
              autofillHints: const [AutofillHints.givenName],
              validator: (value) =>
                  AppValidators.firstAndLastNameValidation(value!, context),
            ),
            NLTextField(
              reserveError: true,
              label: context.tr(AppStrings.lastName),
              required: true,
              initialValue: cubit.registerLastName.isEmpty
                  ? null
                  : cubit.registerLastName,
              onChanged: (value) {
                cubit.registerLastName = value;
                cubit.refreshScreen();
              },
              autofillHints: const [AutofillHints.familyName],
              validator: (value) =>
                  AppValidators.firstAndLastNameValidation(value!, context),
            ),
          ],
        ),
        const SizedBox(height: _fieldGap),
        NLTextField(
          key: ValueKey('email-${cubit.inviteEmail}'),
          label: context.tr(AppStrings.email),
          required: true,
          initialValue: cubit.registerEmail.isEmpty
              ? null
              : cubit.registerEmail,
          readOnly: cubit.inviteEmailLocked,
          enabled: !cubit.inviteEmailLocked,
          ltr: true,
          autofillHints: const [AutofillHints.email],
          onChanged: cubit.inviteEmailLocked
              ? null
              : (value) {
                  cubit.registerEmail = value;
                  cubit.registerFieldErrors.remove('email');
                  cubit.refreshScreen();
                },
          keyboardType: TextInputType.emailAddress,
          validator: (value) =>
              cubit.registerFieldErrors['email'] ??
              AppValidators.emailValidator(
                (value == null || value.isEmpty) ? cubit.registerEmail : value,
              ),
        ),
        if (cubit.registerFieldErrors['email'] != null) _HaveAccount(cubit),
        ..._invite(context),
        const SizedBox(height: _fieldGap),
        _PasswordPair(
          onSubmit: onSubmit,
          cubit: cubit,
          passwordLabel: context.tr(AppStrings.password),
          confirmLabel: context.tr(AppStrings.confirmPassword),
          initialConfirm: cubit.registerPasswordConformation,
          onPasswordChanged: (_) => cubit.refreshScreen(),
          onConfirmChanged: (value) {
            cubit.registerPasswordConformation = value;
            cubit.refreshScreen();
          },
          validatePassword: (value) =>
              AppValidators.passwordValidateForRegister(value!, context),
          validateConfirm: (value) => AppValidators.confirmPassword(
            value!,
            cubit.registerPasswordController.text,
          ),
        ),
      ],
    );
  }
}

/// Step 2: membership type and professional details.
class NLRegisterStep2 extends StatelessWidget {
  const NLRegisterStep2({super.key, required this.cubit});

  final AuthenticationCubit cubit;

  @override
  Widget build(BuildContext context) {
    final lang = LocalizationService.instance.currentLanguageCode;
    final userTypeField = cubit.hasDynamicRegistrationForm
        ? cubit.registrationFields.cast<RegistrationFieldModel?>().firstWhere(
            (f) => f?.key == 'user_type',
            orElse: () => null,
          )
        : null;
    String memberLabel = context.tr(AppStrings.member);
    String researchLabel = context.tr(AppStrings.researchMember);
    if (userTypeField?.optionLabels != null) {
      final m = optionLabelFor(
        value: 'normal',
        optionLabels: userTypeField!.optionLabels,
        languageCode: lang,
      );
      if (m != 'normal') memberLabel = m;
      final r = optionLabelFor(
        value: 'medical_statistics',
        optionLabels: userTypeField.optionLabels,
        languageCode: lang,
      );
      if (r != 'medical_statistics') researchLabel = r;
    }

    final c = context.nl;
    final type = context.nlType;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.tr(AppStrings.nlJoiningAs),
          style: type.label.copyWith(color: c.text),
        ),
        const SizedBox(height: 6),
        NLAccountTypeChoice(
          key: const ValueKey('nl-register-user-type'),
          doctorLabel: researchLabel,
          memberLabel: memberLabel,
          isDoctor: cubit.accountTypeChosen ? cubit.isMedicalStatistics : null,
          onSelect: cubit.toggleMedicalStatistics,
        ),
        AnimatedSize(
          duration: NewLookMetrics.reduceMotion(context)
              ? Duration.zero
              : NewLookMetrics.page,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: !cubit.accountTypeChosen
              ? const SizedBox(width: double.infinity)
              : cubit.hasDynamicRegistrationForm
              ? _dynamic(context, lang)
              : _legacy(context),
        ),
      ],
    );
  }

  Widget _dynamic(BuildContext context, String lang) {
    final fields = cubit
        .visibleRegistrationFields()
        .where(
          (f) => f.key != 'user_type' && !nlRegisterStep1Keys.contains(f.key),
        )
        .toList();
    if (fields.isEmpty) return const SizedBox(width: double.infinity);
    final singles = <Widget>[];
    final widgets = <Widget>[];
    void flush() {
      if (singles.isEmpty) return;
      widgets.add(SizedBox(height: widgets.isEmpty ? 16 : _fieldGap));
      widgets.add(_Pairs(children: List.of(singles)));
      singles.clear();
    }

    for (final field in fields) {
      final widget = NLDynamicField(cubit: cubit, field: field, lang: lang);
      if ((field.type ?? '').toLowerCase() == 'multiple') {
        flush();
        widgets
          ..add(SizedBox(height: widgets.isEmpty ? 16 : _fieldGap))
          ..add(widget);
      } else {
        singles.add(widget);
      }
    }
    flush();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }

  Widget _legacy(BuildContext context) {
    if (!cubit.isMedicalStatistics) {
      return const SizedBox(width: double.infinity);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 16),
        _Pairs(
          children: [
            NLTextField(
              reserveError: true,
              label: context.tr(AppStrings.phone),
              initialValue: cubit.registerPhone.isEmpty
                  ? null
                  : cubit.registerPhone,
              keyboardType: TextInputType.phone,
              ltr: true,
              onChanged: (value) {
                cubit.registerPhone = value;
                cubit.refreshScreen();
              },
              validator: (value) => null,
              inputFormatters: [
                const LatinDigitsFormatter(),
                LengthLimitingTextInputFormatter(11),
              ],
            ),
            NLTextField(
              reserveError: true,
              label: context.tr(AppStrings.age),
              initialValue: cubit.registerAge.isEmpty
                  ? null
                  : cubit.registerAge,
              keyboardType: TextInputType.number,
              ltr: true,
              onChanged: (value) {
                cubit.registerAge = value;
                cubit.refreshScreen();
              },
              validator: (value) => null,
              inputFormatters: [LengthLimitingTextInputFormatter(2)],
            ),
            NLTextField(
              reserveError: true,
              label: context.tr(AppStrings.job),
              required: true,
              initialValue: cubit.registerJop.isEmpty
                  ? null
                  : cubit.registerJop,
              onChanged: (value) {
                cubit.registerJop = value;
                cubit.refreshScreen();
              },
              validator: (value) =>
                  AppValidators.fieldsIsEmptyValidation(value ?? ''),
            ),
            NLTextField(
              reserveError: true,
              label: context.tr(AppStrings.workplace),
              required: true,
              initialValue: cubit.registerWorkplace.isEmpty
                  ? null
                  : cubit.registerWorkplace,
              onChanged: (value) {
                cubit.registerWorkplace = value;
                cubit.refreshScreen();
              },
              validator: (value) =>
                  AppValidators.fieldsIsEmptyValidation(value ?? ''),
            ),
          ],
        ),
        const SizedBox(height: _fieldGap),
        NLTextField(
          reserveError: true,
          label: context.tr(AppStrings.fullRegisterationNumber),
          required: true,
          initialValue: cubit.registerRegistrationNumber.isEmpty
              ? null
              : cubit.registerRegistrationNumber,
          keyboardType: TextInputType.number,
          inputFormatters: syndicateNumberFormatters,
          ltr: true,
          onChanged: (value) {
            cubit.registerRegistrationNumber = value;
            cubit.registerFieldErrors.remove('registration_number');
            cubit.refreshScreen();
          },
          validator: (value) =>
              cubit.registerFieldErrors['registration_number'] ??
              syndicateNumberError(value),
        ),
        const SizedBox(height: 16),
        _Pairs(
          children: [
            NLTextField(
              reserveError: true,
              label: context.tr(AppStrings.specialty),
              required: true,
              initialValue: cubit.registerSpecialty.isEmpty
                  ? null
                  : cubit.registerSpecialty,
              onChanged: (value) {
                cubit.registerSpecialty = value;
                cubit.refreshScreen();
              },
              validator: (value) =>
                  AppValidators.fieldsIsEmptyValidation(value ?? ''),
            ),
            NLSelectField(
              label: context.tr(AppStrings.chooseDegree),
              required: true,
              value: cubit.registerHighestDegree,
              displayValue: cubit.registerHighestDegree,
              options: highestDegreeList,
              optionLabels: const {},
              onSelected: (value) {
                cubit.registerHighestDegree = value;
                cubit.refreshScreen();
              },
              validator: (_) => AppValidators.fieldsIsEmptyValidation(
                cubit.registerHighestDegree,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One field of the registration schema (string, select, multiple, date),
/// with the same values, labels and validation as before.
class NLDynamicField extends StatelessWidget {
  const NLDynamicField({
    super.key,
    required this.cubit,
    required this.field,
    required this.lang,
  });

  final AuthenticationCubit cubit;
  final RegistrationFieldModel field;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final type = (field.type ?? 'string').toLowerCase();
    switch (type) {
      case 'select':
        return _select(context);
      case 'multiple':
        return _multiple(context);
      case 'date':
        return _date(context);
      case 'string':
      case 'text':
      case 'number':
      case 'email':
      case 'phone':
      case 'password':
        return _string(context);
      default:
        return const SizedBox.shrink();
    }
  }

  String get _label => field.labelFor(lang);

  TextInputType _keyboard() {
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

  Widget _string(BuildContext context) {
    final key = field.key!;
    final obscure =
        (field.keyboardType ?? field.type)?.toLowerCase() == 'password' ||
        key == 'password' ||
        key == 'password_confirmation';
    final maxLen = maxLengthForField(field);
    final lockedEmail = key == 'email' && cubit.inviteEmailLocked;
    final initial =
        cubit.registerValues[key]?.toString() ??
        (key == 'email' ? cubit.registerEmail : '');
    final keyboard = _keyboard();
    final ltr =
        keyboard == TextInputType.emailAddress ||
        keyboard == TextInputType.phone ||
        keyboard == TextInputType.number;

    return NLTextField(
      key: ValueKey('nl-field-$key'),
      label: _label,
      required: field.isRequired,
      initialValue: initial.isEmpty ? null : initial,
      readOnly: lockedEmail,
      enabled: !lockedEmail,
      obscureText: obscure,
      showObscureToggle: obscure,
      enableSuggestions: !obscure,
      ltr: ltr,
      // The invitation link sits under the e-mail, so an empty error line
      // would open a gap there.
      reserveError: key != 'email',
      autofillHints: switch (key) {
        'email' => const [AutofillHints.email],
        'name' => const [AutofillHints.givenName],
        'lname' => const [AutofillHints.familyName],
        'phone' => const [AutofillHints.telephoneNumber],
        _ => null,
      },
      onChanged: lockedEmail
          ? null
          : (value) => cubit.setRegisterValue(key, value),
      keyboardType: keyboard,
      inputFormatters: [
        if (isDigitsField(field)) const LatinDigitsFormatter(),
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
    );
  }

  Widget _select(BuildContext context) {
    final key = field.key!;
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
    final valueLabels = <String, String>{
      for (final o in options)
        o.toString(): optionLabelFor(
          value: o,
          optionLabels: field.optionLabels,
          languageCode: lang,
        ),
    };
    return NLSelectField(
      key: ValueKey('nl-field-$key'),
      label: _label,
      required: field.isRequired,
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
      onSelected: (value) => cubit.setRegisterValue(key, value),
      validator: (_) {
        final serverError = cubit.registerFieldErrors[key];
        if (serverError != null) return serverError;
        return validateRegistrationField(field, cubit.registerValues[key]);
      },
    );
  }

  Widget _multiple(BuildContext context) {
    final key = field.key!;
    final c = context.nl;
    final type = context.nlType;
    final selected = <String>[
      if (cubit.registerValues[key] is List)
        ...(cubit.registerValues[key] as List).map((e) => e.toString())
      else if (cubit.registerValues[key] is String &&
          (cubit.registerValues[key] as String).isNotEmpty)
        cubit.registerValues[key] as String,
    ];
    final options = (field.values ?? const [])
        .map((e) => e.toString())
        .toList();

    return FormField<List<String>>(
      key: ValueKey('nl-field-$key'),
      initialValue: selected,
      validator: (_) {
        final serverError = cubit.registerFieldErrors[key];
        if (serverError != null) return serverError;
        return validateRegistrationField(field, cubit.registerValues[key]);
      },
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            NLFieldLabel(_label, required: field.isRequired),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((option) {
                final isOn = selected.contains(option);
                return FilterChip(
                  selected: isOn,
                  showCheckmark: true,
                  label: Text(
                    optionLabelFor(
                      value: option,
                      optionLabels: field.optionLabels,
                      languageCode: lang,
                    ),
                    style: type.small.copyWith(
                      color: isOn ? c.onPrimary : c.text,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  backgroundColor: c.field,
                  selectedColor: c.primary,
                  checkmarkColor: c.onPrimary,
                  side: BorderSide(color: isOn ? c.primary : c.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                  ),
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
                );
              }).toList(),
            ),
            if (state.hasError)
              NLFieldMessage(text: state.errorText!)
            else
              const NLFieldMessageSpace(),
          ],
        );
      },
    );
  }

  Widget _date(BuildContext context) {
    final key = field.key!;
    return _NLDateField(
      key: ValueKey('nl-field-$key'),
      label: _label,
      required: field.isRequired,
      value: cubit.registerValues[key]?.toString() ?? '',
      onPicked: (formatted) => cubit.setRegisterValue(key, formatted),
      validator: (_) {
        final serverError = cubit.registerFieldErrors[key];
        if (serverError != null) return serverError;
        return validateRegistrationField(field, cubit.registerValues[key]);
      },
    );
  }
}

class _NLDateField extends StatefulWidget {
  const _NLDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPicked,
    required this.validator,
    this.required = false,
  });

  final String label;
  final bool required;
  final String value;
  final ValueChanged<String> onPicked;
  final FormFieldValidator<String> validator;

  @override
  State<_NLDateField> createState() => _NLDateFieldState();
}

class _NLDateFieldState extends State<_NLDateField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(covariant _NLDateField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.value) _controller.text = widget.value;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NLTextField(
      label: widget.label,
      required: widget.required,
      controller: _controller,
      readOnly: true,
      reserveError: true,
      ltr: true,
      suffixIcon: Icon(
        Icons.calendar_today_outlined,
        size: 18,
        color: context.nl.muted,
      ),
      onTap: () async {
        final now = DateTime.now();
        final picked = await showNLDatePicker(
          context: context,
          initialDate: DateTime.tryParse(widget.value) ?? now,
          firstDate: DateTime(1900),
          lastDate: DateTime(now.year + 1),
        );
        if (picked == null) return;
        final formatted =
            '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
        _controller.text = formatted;
        widget.onPicked(formatted);
      },
      keyboardType: TextInputType.datetime,
      validator: widget.validator,
    );
  }
}

/// Read-only field that opens a menu of [options] under itself.
class NLSelectField extends StatefulWidget {
  const NLSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.displayValue,
    required this.options,
    required this.optionLabels,
    required this.onSelected,
    required this.validator,
    this.required = false,
  });

  final String label;
  final bool required;
  final String value;
  final String displayValue;
  final List<String> options;
  final Map<String, String> optionLabels;
  final ValueChanged<String> onSelected;
  final FormFieldValidator<String> validator;

  @override
  State<NLSelectField> createState() => _NLSelectFieldState();
}

class _NLSelectFieldState extends State<NLSelectField> {
  final GlobalKey _fieldKey = GlobalKey();
  late final TextEditingController _controller = TextEditingController(
    text: widget.displayValue,
  );

  @override
  void didUpdateWidget(covariant NLSelectField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.text != widget.displayValue) {
      _controller.text = widget.displayValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final box = _fieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final c = context.nl;
    final type = context.nlType;
    final offset = box.localToGlobal(Offset.zero);
    final size = box.size;
    final selected = await showMenu<String>(
      context: context,
      color: c.surface,
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        side: BorderSide(color: c.border),
      ),
      constraints: BoxConstraints(minWidth: size.width, maxWidth: size.width),
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height + 4,
        offset.dx + size.width,
        offset.dy,
      ),
      items: widget.options.map((option) {
        final isSelected = option == widget.value;
        return PopupMenuItem<String>(
          value: option,
          height: 44,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.optionLabels[option] ?? option,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(
                    height: 1.3,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    color: c.text,
                  ),
                ),
              ),
              if (isSelected)
                Icon(Icons.check_rounded, size: 18, color: c.accent),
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
    return KeyedSubtree(
      key: _fieldKey,
      child: NLTextField(
        label: widget.label,
        required: widget.required,
        controller: _controller,
        readOnly: true,
        hint: context.tr(AppStrings.choose),
        reserveError: true,
        onTap: _open,
        suffixIcon: Icon(Icons.expand_more_rounded, color: context.nl.muted),
        validator: widget.validator,
      ),
    );
  }
}
