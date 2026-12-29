import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/widgets/account_type_change_dialog.dart';
import 'package:egy_akin/app/shared/functions/first_form_error.dart';
import 'package:egy_akin/app/shared/functions/registration_field_validation.dart';
import 'package:egy_akin/app/shared/functions/hightest_degree_list.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/cubit/doctor_profile_view_state.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/widgets/desktop/desktop_edit_profile.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/widgets/dynamic_profile_edit_fields.dart';
import 'package:egy_akin/features/doctor_profile_view/presentation/widgets/edit_profile_parts.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';

import '../../../../exports.dart';
import 'package:egy_akin/features/v4_account/data/account_api.dart';
import 'package:egy_akin/features/v4_account/presentation/profile_edit_parts.dart';

class DoctorProfileViewScreen extends StatefulWidget {
  const DoctorProfileViewScreen({super.key});

  @override
  State<DoctorProfileViewScreen> createState() =>
      _DoctorProfileViewScreenState();
}

class _DoctorProfileViewScreenState extends State<DoctorProfileViewScreen> {
  /// Why the last Save did not go through, shown beside the button.
  String? _saveError;

  Future<void> _save(DoctorProfileViewCubit cubit) async {
    if (!(cubit.formKey.currentState?.validate() ?? false)) {
      setState(() => _saveError = 'Some fields need a correction. See above.');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final form = cubit.formKey.currentContext;
        if (form != null && form.mounted) showFirstFormError(form);
      });
      return;
    }
    setState(() => _saveError = null);
    if (cubit.isMedicalStatistics != cubit.originalIsMedicalStatistics) {
      final confirmed = await confirmAccountTypeChange(
        context,
        toDoctor: cubit.isMedicalStatistics,
        cardStatus: resolveHomeCubit().homeDataModel.isSyndicateCardRequired,
      );
      if (!confirmed || !mounted) return;
    }
    cubit.updateDoctorProfile();
  }

  /// Email verification replaces the whole stack with this page, so there
  /// may be nothing to go back to.
  void _leave() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      unawaited(navigator.maybePop());
    } else {
      navigator.pushReplacementNamed(AppRoutes.home, arguments: 4);
    }
  }

  void _openDeleteAccount() =>
      navigatorKey.currentState?.pushNamed(AppRoutes.deleteAccount);

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<DoctorProfileViewCubit, DoctorProfileViewState>(
        builder: (context, state) => LeaveGuard(
          unsaved: state.maybeWhen(
            loaded: (_, hasChanged, __, ___, ____, _____) => hasChanged,
            orElse: () => false,
          ),
          message: context.tr('The changes you made are lost.'),
          child: _page(context),
        ),
      );

  Widget _page(BuildContext context) {
    final cubit = DoctorProfileViewCubit.get(context);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);
        final look = isDark ? NewLookColors.dark : NewLookColors.light;
        final scaffold = context.isDesktopLayout
            ? HomeDashboardColors.scaffold(isDark)
            : look.background;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light
                  .copyWith(statusBarColor: Colors.transparent)
              : SystemUiOverlayStyle.dark
                  .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: scaffold,
            body: BlocConsumer<DoctorProfileViewCubit, DoctorProfileViewState>(
              listener: (context, state) {
                state.maybeWhen(
                  orElse: () {},
                  loaded: (currentDoctorModel, isProfileHasChanged, message,
                      isUpdating, isSubmit, isMedicalStatistics) async {
                    if (message.isNotEmpty) {
                      setState(() => _saveError = isSubmit ? null : message);
                      customSnackBar(
                        context: context,
                        message: context.tr(message),
                      );
                      // The form keeps what was typed after a failed save, so
                      // let Save work again.
                      if (!isSubmit) cubit.checkForChanges();
                    }
                    if (isSubmit) {
                      // Sync role + land on Profile before nav shrinks to 3 tabs
                      // (avoids RangeError on index 4 and Community redirect).
                      final homeCubit = context.read<HomeCubit>();
                      final emailChanged = cubit.lastEmailChanged;
                      final userTypeChanged = cubit.lastUserTypeChanged;
                      cubit.lastEmailChanged = false;
                      cubit.lastUserTypeChanged = false;
                      await homeCubit.applyProfileUpdateAndOpenProfile(
                        emailChanged: emailChanged,
                        userTypeChanged: userTypeChanged,
                      );
                      if (context.mounted) {
                        context.read<ProfileCubit>().getDoctorDataFromLocal();
                      }
                      final nav = navigatorKey.currentState;
                      if (nav != null && nav.canPop()) {
                        nav.pop();
                      } else {
                        nav?.pushReplacementNamed(
                          AppRoutes.home,
                          arguments: 4,
                        );
                      }
                    }
                  },
                );
              },
              builder: (context, state) {
                return state.maybeWhen(
                  orElse: () => _ProfileLoadingView(
                    isDark: isDark,
                    primary: primary,
                    message: context.tr(AppStrings.loadingProfile),
                  ),
                  loaded: (currentDoctorModel, isProfileHasChanged, message,
                      isUpdating, isSubmit, isMedicalStatistics) {
                    if (context.isDesktopLayout) {
                      return DesktopEditProfile(
                        cubit: cubit,
                        doctor: currentDoctorModel,
                        isMedicalStatistics: isMedicalStatistics,
                        hasChanges: isProfileHasChanged,
                        isSaving: isUpdating || isSubmit,
                        onSave: () => _save(cubit),
                        onCancel: _leave,
                        onDeleteAccount: _openDeleteAccount,
                        saveError: _saveError,
                      );
                    }
                    Widget field(
                      String label,
                      Widget child, {
                      bool required = true,
                    }) => EditProfileField(
                      key: ValueKey('edit-profile-$label'),
                      label: context.tr(label),
                      required: required,
                      child: child,
                    );
                    String? filled(String? value) =>
                        AppValidators.fieldsIsEmptyValidation(value ?? '');
                    Widget word(
                      ProfileWords words,
                      String key,
                      String label,
                      String? initial,
                      ValueChanged<String> store,
                    ) => field(
                      label,
                      ProfileWordField(
                        words: words,
                        title: context.tr(label),
                        prefixIcon: EditProfileFieldIcon(key),
                        initialValue: initial ?? '',
                        onChanged: (value) {
                          store(value);
                          cubit.checkForChanges();
                        },
                        validator: filled,
                      ),
                    );
                    final form = NewLookTheme(
                      isDark: isDark,
                      child: NewLookFields(
                        child: Column(
                          children: [
                            _ProfileHeader(
                              isMedicalStatistics: isMedicalStatistics,
                            ),
                            Expanded(
                              child: Form(
                                key: cubit.formKey,
                                child: SingleChildScrollView(
                                  physics: const BouncingScrollPhysics(
                                    parent: AlwaysScrollableScrollPhysics(),
                                  ),
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    16,
                                    16,
                                    28,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 560,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _ProfileBanner(
                                            doctor: currentDoctorModel,
                                          ),
                                          const SizedBox(height: 16),
                                          if (cubit.hasDynamicProfileFields)
                                            DynamicProfileEditFields(
                                              cubit: cubit,
                                            )
                                          else ...[
                                            EditProfileRole(
                                              isMedicalStatistics:
                                                  isMedicalStatistics,
                                              memberLabel: context.tr(
                                                AppStrings.member,
                                              ),
                                              researchLabel: context.tr(
                                                AppStrings.researchMember,
                                              ),
                                              onChanged:
                                                  cubit.toggleMedicalStatistics,
                                            ),
                                            const SizedBox(height: 16),
                                            EditProfileSection(
                                              key: const ValueKey(
                                                'edit-profile-basic',
                                              ),
                                              icon:
                                                  Icons.person_outline_rounded,
                                              title: context.tr(
                                                AppStrings.basicInfo,
                                              ),
                                              fields: [
                                                EditProfilePair(
                                                  first: field(
                                                    AppStrings.firstName,
                                                    CustomTextFormField(
                                                      title: context.tr(
                                                        AppStrings.firstName,
                                                      ),
                                                      initialValue:
                                                          currentDoctorModel
                                                              .firstName ??
                                                          '',
                                                      textInputType:
                                                          TextInputType.text,
                                                      onChanged: (value) {
                                                        cubit.firstName = value;
                                                        cubit.checkForChanges();
                                                      },
                                                      validator: (value) =>
                                                          AppValidators
                                                              .firstAndLastNameValidation(
                                                                value ?? '',
                                                                context,
                                                              ),
                                                      textInputAction:
                                                          TextInputAction.next,
                                                    ),
                                                  ),
                                                  second: field(
                                                    AppStrings.lastName,
                                                    CustomTextFormField(
                                                      title: context.tr(
                                                        AppStrings.lastName,
                                                      ),
                                                      initialValue:
                                                          currentDoctorModel
                                                              .lastName ??
                                                          '',
                                                      onChanged: (value) {
                                                        cubit.lastName = value;
                                                        cubit.checkForChanges();
                                                      },
                                                      textInputType:
                                                          TextInputType.text,
                                                      validator: (value) =>
                                                          AppValidators
                                                              .firstAndLastNameValidation(
                                                                value ?? '',
                                                                context,
                                                              ),
                                                      textInputAction:
                                                          TextInputAction.next,
                                                    ),
                                                  ),
                                                ),
                                                field(
                                                  AppStrings.email,
                                                  SignInEmailField(
                                                    email: cubit.email,
                                                    onChanged:
                                                        cubit.emailWasChanged,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (isMedicalStatistics) ...[
                                              const SizedBox(height: 16),
                                              EditProfileSection(
                                                key: const ValueKey(
                                                  'edit-profile-research',
                                                ),
                                                icon: Icons
                                                    .medical_services_outlined,
                                                title: context.tr(
                                                  AppStrings.researchDetails,
                                                ),
                                                subtitle: context.tr(
                                                  AppStrings
                                                      .forResearchMembersOnly,
                                                ),
                                                fields: [
                                                  EditProfilePair(
                                                    first: field(
                                                      AppStrings.phone,
                                                      required: false,
                                                      CustomTextFormField(
                                                        title: context.tr(
                                                          AppStrings.phone,
                                                        ),
                                                        initialValue:
                                                            currentDoctorModel
                                                                .phone ??
                                                            '',
                                                        onChanged: (value) {
                                                          cubit.phone = value;
                                                          cubit
                                                              .checkForChanges();
                                                        },
                                                        textInputType:
                                                            TextInputType.phone,
                                                        validator: (value) =>
                                                            null,
                                                        textInputAction:
                                                            TextInputAction
                                                                .next,
                                                        inputFormatters: [
                                                          const LatinDigitsFormatter(),
                                                          LengthLimitingTextInputFormatter(
                                                            11,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    second: field(
                                                      AppStrings.age,
                                                      required: false,
                                                      CustomTextFormField(
                                                        title: context.tr(
                                                          AppStrings.age,
                                                        ),
                                                        initialValue:
                                                            currentDoctorModel
                                                                .age ??
                                                            '',
                                                        onChanged: (value) {
                                                          cubit.age = value;
                                                          cubit
                                                              .checkForChanges();
                                                        },
                                                        textInputType:
                                                            TextInputType
                                                                .number,
                                                        validator: (value) =>
                                                            null,
                                                        textInputAction:
                                                            TextInputAction
                                                                .next,
                                                        inputFormatters: [
                                                          const LatinDigitsFormatter(),
                                                          LengthLimitingTextInputFormatter(
                                                            2,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                  word(
                                                    ProfileWords.job,
                                                    'job',
                                                    AppStrings.job,
                                                    currentDoctorModel.job,
                                                    (v) => cubit.job = v,
                                                  ),
                                                  word(
                                                    ProfileWords.workingplace,
                                                    'workingplace',
                                                    AppStrings.workplace,
                                                    currentDoctorModel
                                                        .workingplace,
                                                    (v) => cubit.workplace = v,
                                                  ),
                                                  field(
                                                    AppStrings
                                                        .registrationNumber,
                                                    CustomTextFormField(
                                                      title: context.tr(
                                                        AppStrings
                                                            .registrationNumber,
                                                      ),
                                                      prefixIcon:
                                                          const EditProfileFieldIcon(
                                                            'registration_number',
                                                          ),
                                                      onChanged: (value) {
                                                        cubit.registrationNumber =
                                                            value;
                                                        cubit.checkForChanges();
                                                      },
                                                      initialValue:
                                                          currentDoctorModel
                                                              .registrationNumber ??
                                                          '',
                                                      textInputType:
                                                          TextInputType.number,
                                                      inputFormatters:
                                                          syndicateNumberFormatters,
                                                      validator: (value) =>
                                                          syndicateNumberError(
                                                            value,
                                                            saved: cubit
                                                                .originalRegistrationNumber,
                                                          ),
                                                      textInputAction:
                                                          TextInputAction.next,
                                                    ),
                                                  ),
                                                  word(
                                                    ProfileWords.specialty,
                                                    'specialty',
                                                    AppStrings.specialty,
                                                    currentDoctorModel
                                                        .specialty,
                                                    (v) => cubit.specialty = v,
                                                  ),
                                                  field(
                                                    AppStrings.highestDegree,
                                                    EditProfileSelect(
                                                      fieldKey: 'highestdegree',
                                                      value: currentDoctorModel
                                                          .highestdegree,
                                                      options: withSavedOption(
                                                        highestDegreeList,
                                                        currentDoctorModel
                                                            .highestdegree,
                                                      ),
                                                      onChanged: (val) {
                                                        cubit.highestDegree =
                                                            val ?? '';
                                                        cubit.checkForChanges();
                                                      },
                                                      validator: filled,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ],
                                          const SizedBox(height: 20),
                                          _DangerButton(
                                            label: context.tr(
                                              AppStrings.deleteAccount,
                                            ),
                                            onTap: _openDeleteAccount,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            _SaveFooter(
                              enabled: isProfileHasChanged,
                              error: _saveError,
                              onSave: () => _save(cubit),
                            ),
                          ],
                        ),
                      ),
                    );
                    // The form stays while it is saved: a save that fails
                    // must not lose what was typed.
                    return Stack(
                      children: [
                        AbsorbPointer(
                          absorbing: isUpdating,
                          child: Opacity(
                            opacity: isUpdating ? .35 : 1,
                            child: form,
                          ),
                        ),
                        if (isUpdating)
                          _ProfileLoadingView(
                            isDark: isDark,
                            primary: primary,
                            message: context.tr(AppStrings.savingProfile),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final bool isMedicalStatistics;

  const _ProfileHeader({required this.isMedicalStatistics});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final title = context.tr(AppStrings.editProfile);
    return SafeArea(
      bottom: false,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 16, 0),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.hairline)),
        ),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('edit-profile-back'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(Icons.arrow_back_rounded, color: c.text),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: PageFromLine(
                name: title,
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.label.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: c.isDark ? .16 : .08),
                borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
              ),
              child: Text(
                isMedicalStatistics
                    ? context.tr(AppStrings.research)
                    : context.tr(AppStrings.member),
                style: type.label.copyWith(fontSize: 12, color: c.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Who is being edited, over the fields.
class _ProfileBanner extends StatelessWidget {
  final DoctorModel doctor;

  const _ProfileBanner({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: c.primaryGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -40,
            top: -50,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .08),
                  width: 18,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.surface,
                  ),
                  child: DoctorCircleAvatar(
                    doctor: doctor,
                    size: 54,
                    primary: c.primary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctorDisplayName(doctor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.label.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.tr(
                          AppStrings
                              .updateYourAccountDetailsAndProfessionalInformation,
                        ),
                        style: type.small.copyWith(
                          fontSize: 12.5,
                          height: 1.4,
                          color: Colors.white.withValues(alpha: .8),
                        ),
                      ),
                    ],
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

class _SaveFooter extends StatelessWidget {
  final bool enabled;
  final VoidCallback onSave;

  /// Why the last Save did not go through.
  final String? error;

  const _SaveFooter({required this.enabled, required this.onSave, this.error});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (error case final reason?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: NLFieldMessage(
                        key: const ValueKey('profile-save-line'),
                        text: context.tr(reason),
                      ),
                    ),
                  NLPrimaryButton(
                    key: const ValueKey('edit-profile-save'),
                    label: context.tr(AppStrings.save),
                    icon: Icons.check_rounded,
                    arrow: false,
                    height: 50,
                    fontSize: 16,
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

class _DangerButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DangerButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Material(
      color: c.dangerFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.danger.withValues(alpha: .25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 20, color: c.danger),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: context.nlType.label.copyWith(
                    fontSize: 14,
                    color: c.danger,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 20, color: c.danger),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileLoadingView extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final String message;

  const _ProfileLoadingView({
    required this.isDark,
    required this.primary,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 28.w,
            height: 28.w,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: primary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            message,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: HomeDashboardColors.subtitle(isDark),
            ),
          ),
        ],
      ),
    );
  }
}
