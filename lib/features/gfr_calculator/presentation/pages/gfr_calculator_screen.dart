import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_input.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_calculator_theme.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_calculator_ui.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_history_section.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/desktop/desktop_gfr_calculator.dart';

import '../../../../exports.dart';

class GfrCalculatorScreen extends StatelessWidget {
  final HomeModelResponse homeDataModel;
  const GfrCalculatorScreen({super.key, required this.homeDataModel});

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) return const DesktopGfrCalculator();
    final cubit = GfrCalculatorCubit.get(context);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final theme = GfrCalculatorTheme(
          themeState is ThemeLoaded && themeState.isDarkMode,
        );

        return Scaffold(
          backgroundColor: theme.scaffoldBg,
          appBar: AppBar(
            elevation: 0,
            iconTheme: IconThemeData(color: theme.title),
            scrolledUnderElevation: 0,
            backgroundColor: theme.scaffoldBg,
            foregroundColor: theme.title,
            title: Text(
              context.tr(AppStrings.gfrCalculator),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 17.sp,
                color: theme.title,
              ),
            ),
          ),
          body: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
              child: GfrForm(
                cubit: cubit,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
                      builder: (context, _) => GfrFilledNotice(cubit: cubit),
                    ),
                    _EquationSection(cubit: cubit),
                    BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
                      builder: (context, state) {
                        if (cubit.equationType !=
                            GfrCalculatorCubit.equationNkfEgfr) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(top: 12.h),
                          child: _NkfBiomarkerSection(cubit: cubit),
                        );
                      },
                    ),
                    BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
                      builder: (context, state) {
                        if (cubit.equationType != 'Sobh Equation') {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: EdgeInsets.only(top: 12.h),
                          child: _SobhFieldsSection(cubit: cubit),
                        );
                      },
                    ),
                    SizedBox(height: 12.h),
                    _PatientInputsSection(cubit: cubit),
                    SizedBox(height: 20.h),
                    BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
                      builder: (context, _) => ListenableBuilder(
                        listenable: cubit.typed,
                        builder: (context, _) {
                          final missing = cubit.missingInputs(context);
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Its line stays when nothing is missing, or
                              // Calculate would move under the finger.
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  minHeight: 28,
                                ),
                                child: NLMissingLine(missing),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    child: NLSecondaryButton(
                                      key: const ValueKey('gfr-clear'),
                                      label: context.tr(AppStrings.clear),
                                      icon: Icons.backspace_outlined,
                                      onPressed: cubit.resetForm,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 2,
                                    child: NLPrimaryButton(
                                      key: const ValueKey('gfr-calculate'),
                                      label: context.tr(AppStrings.calculate),
                                      icon: Icons.calculate_outlined,
                                      onPressed: missing.isEmpty
                                          ? () => cubit.calculateGFR(context)
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 24.h),
                    BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
                      builder: (context, state) {
                        return GfrHistorySection(history: cubit.gfrHistory);
                      },
                    ),
                    SizedBox(height: 24.h),
                    const GfrCalculatorHeroBanner(),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EquationSection extends StatelessWidget {
  final GfrCalculatorCubit cubit;

  const _EquationSection({required this.cubit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
      builder: (context, state) {
        return GfrSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GfrSectionHeader(
                icon: Icons.functions_outlined,
                title: context.tr(AppStrings.equationType),
              ),
              SizedBox(height: 14.h),
              GfrSelectOption(
                label: context.tr(AppStrings.nkfEgfrCalculator),
                subtitle: context.tr(AppStrings.primaryRaceFreeEquation),
                icon: Icons.medical_services_outlined,
                selected:
                    cubit.equationType == GfrCalculatorCubit.equationNkfEgfr,
                onTap: () => cubit.changeEquationTypeValue(
                  GfrCalculatorCubit.equationNkfEgfr,
                ),
              ),
              SizedBox(height: 8.h),
              GfrSelectOption(
                label: context.tr(AppStrings.sobhEquationLabel),
                subtitle: gfrEquationUse(context, 'Sobh Equation'),
                icon: Icons.straighten_outlined,
                selected: cubit.equationType == 'Sobh Equation',
                onTap: () => cubit.changeEquationTypeValue('Sobh Equation'),
              ),
              SizedBox(height: 8.h),
              GfrSelectOption(
                label: 'MDRD (2006)',
                subtitle: gfrEquationUse(context, 'MDRD'),
                icon: Icons.calculate_outlined,
                selected: cubit.equationType == 'MDRD',
                onTap: () => cubit.changeEquationTypeValue('MDRD'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NkfBiomarkerSection extends StatelessWidget {
  final GfrCalculatorCubit cubit;

  const _NkfBiomarkerSection({required this.cubit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
      builder: (context, state) {
        return GfrSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GfrSectionHeader(
                icon: Icons.biotech_outlined,
                title: context.tr(AppStrings.nkfBiomarker),
                subtitle:
                    context.tr(AppStrings.pleaseEnterCreatinineOrCystatin),
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: GfrChoiceChip(
                      label: context.tr(AppStrings.nkfUseCreatinine),
                      selected: cubit.nkfBiomarkerMode ==
                          GfrCalculatorCubit.nkfBiomarkerCreatinine,
                      onTap: () => cubit.changeNkfBiomarkerMode(
                        GfrCalculatorCubit.nkfBiomarkerCreatinine,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: GfrChoiceChip(
                      label: context.tr(AppStrings.nkfUseCystatin),
                      selected: cubit.nkfBiomarkerMode ==
                          GfrCalculatorCubit.nkfBiomarkerCystatin,
                      onTap: () => cubit.changeNkfBiomarkerMode(
                        GfrCalculatorCubit.nkfBiomarkerCystatin,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: GfrChoiceChip(
                      label: context.tr(AppStrings.nkfUseBoth),
                      selected: cubit.nkfBiomarkerMode ==
                          GfrCalculatorCubit.nkfBiomarkerBoth,
                      onTap: () => cubit.changeNkfBiomarkerMode(
                        GfrCalculatorCubit.nkfBiomarkerBoth,
                      ),
                    ),
                  ),
                ],
              ),
              if (cubit.showNkfCreatinineField ||
                  cubit.showNkfCystatinField) ...[
                SizedBox(height: 14.h),
                if (cubit.showNkfCreatinineField) ...[
                  _CreatinineUnitSelector(cubit: cubit),
                  SizedBox(height: 10.h),
                ],
                if (cubit.showNkfCreatinineField && cubit.showNkfCystatinField)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomTextFormField(
                          key: const ValueKey('gfr-creatinine'),
                          fillColor: GfrCalculatorTheme.of(context).inputFill,
                          title: '${cubit.creatinineFieldTitle(context)} *',
                          textFormFieldController: cubit.box(GfrInput.creatinine),
                          errorMaxLines: 4,
                          textInputType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: gfrCreatinineInputFormatters,
                          validator: (value) =>
                              cubit.inputProblem(context, GfrInput.creatinine, value),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: CustomTextFormField(
                          key: const ValueKey('gfr-cystatin'),
                          fillColor: GfrCalculatorTheme.of(context).inputFill,
                          title: '${context.tr(AppStrings.cystatinCMgL)} *',
                          textFormFieldController: cubit.box(GfrInput.cystatin),
                          errorMaxLines: 4,
                          textInputType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: gfrDecimalInputFormatters,
                          validator: (value) =>
                              cubit.inputProblem(context, GfrInput.cystatin, value),
                        ),
                      ),
                    ],
                  )
                else if (cubit.showNkfCreatinineField)
                  CustomTextFormField(
                    key: const ValueKey('gfr-creatinine'),
                    fillColor: GfrCalculatorTheme.of(context).inputFill,
                    title: '${cubit.creatinineFieldTitle(context)} *',
                    textFormFieldController: cubit.box(GfrInput.creatinine),
                    errorMaxLines: 4,
                    textInputType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: gfrCreatinineInputFormatters,
                    validator: (value) =>
                        cubit.inputProblem(context, GfrInput.creatinine, value),
                  )
                else
                  CustomTextFormField(
                    key: const ValueKey('gfr-cystatin'),
                    fillColor: GfrCalculatorTheme.of(context).inputFill,
                    title: '${context.tr(AppStrings.cystatinCMgL)} *',
                    textFormFieldController: cubit.box(GfrInput.cystatin),
                    errorMaxLines: 4,
                    textInputType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: gfrDecimalInputFormatters,
                    validator: (value) =>
                        cubit.inputProblem(context, GfrInput.cystatin, value),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SobhFieldsSection extends StatelessWidget {
  final GfrCalculatorCubit cubit;

  const _SobhFieldsSection({required this.cubit});

  @override
  Widget build(BuildContext context) {
    return GfrSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GfrSectionHeader(
            icon: Icons.height_outlined,
            title:
                context.tr(AppStrings.heightAndWeight),
          ),
          SizedBox(height: 12.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomTextFormField(
                  key: const ValueKey('gfr-height'),
                  fillColor: GfrCalculatorTheme.of(context).inputFill,
                  title: '${context.tr(AppStrings.heightCm)} *',
                  textFormFieldController: cubit.box(GfrInput.height),
                  errorMaxLines: 4,
                  textInputType: TextInputType.number,
                  inputFormatters: gfrDecimalInputFormatters,
                  validator: (value) =>
                      cubit.inputProblem(context, GfrInput.height, value),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: CustomTextFormField(
                  key: const ValueKey('gfr-weight'),
                  fillColor: GfrCalculatorTheme.of(context).inputFill,
                  title: '${context.tr(AppStrings.weightKg)} *',
                  textFormFieldController: cubit.box(GfrInput.weight),
                  errorMaxLines: 4,
                  textInputType: TextInputType.number,
                  inputFormatters: gfrDecimalInputFormatters,
                  validator: (value) =>
                      cubit.inputProblem(context, GfrInput.weight, value),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PatientInputsSection extends StatelessWidget {
  final GfrCalculatorCubit cubit;

  const _PatientInputsSection({required this.cubit});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
      builder: (context, state) {
        final isNkf = cubit.equationType == GfrCalculatorCubit.equationNkfEgfr;
        final showCreatinine = !isNkf;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GfrSectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GfrSectionHeader(
                    icon: Icons.person_outline,
                    title: context.tr(
                      cubit.asksSex ? AppStrings.genderAndAge : AppStrings.age,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  if (cubit.asksSex) ...[
                    Row(
                      children: [
                        Expanded(
                          child: GfrChoiceChip(
                            label: context.tr(AppStrings.male),
                            selected: cubit.genderForm == 'Male',
                            onTap: () => cubit.changeGenderValue('Male'),
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: GfrChoiceChip(
                            label: context.tr(AppStrings.female),
                            selected: cubit.genderForm == 'Female',
                            onTap: () => cubit.changeGenderValue('Female'),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                  ],
                  CustomTextFormField(
                    key: const ValueKey('gfr-age'),
                    fillColor: GfrCalculatorTheme.of(context).inputFill,
                    title: '${context.tr(AppStrings.age)} *',
                    textFormFieldController: cubit.box(GfrInput.age),
                    errorMaxLines: 4,
                    textInputType: TextInputType.number,
                    inputFormatters: gfrAgeInputFormatters,
                    validator: (value) =>
                        cubit.inputProblem(context, GfrInput.age, value),
                  ),
                ],
              ),
            ),
            if (showCreatinine) ...[
              SizedBox(height: 12.h),
              GfrSectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GfrSectionHeader(
                      icon: Icons.science_outlined,
                      title: cubit.creatinineFieldTitle(context),
                    ),
                    SizedBox(height: 12.h),
                    _CreatinineUnitSelector(cubit: cubit),
                    SizedBox(height: 10.h),
                    CustomTextFormField(
                      key: const ValueKey('gfr-creatinine'),
                      fillColor: GfrCalculatorTheme.of(context).inputFill,
                      title: '${cubit.creatinineFieldTitle(context)} *',
                      textFormFieldController: cubit.box(GfrInput.creatinine),
                      errorMaxLines: 4,
                      textInputType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: gfrCreatinineInputFormatters,
                      validator: (value) =>
                          cubit.inputProblem(context, GfrInput.creatinine, value),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CreatinineUnitSelector extends StatelessWidget {
  const _CreatinineUnitSelector({required this.cubit});

  final GfrCalculatorCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: GfrChoiceChip(
            label: context.tr(AppStrings.creatinineUnitMgDl),
            selected: cubit.creatinineUnit == GfrCalculatorCubit.unitMgDl,
            onTap: () =>
                cubit.changeCreatinineUnit(GfrCalculatorCubit.unitMgDl),
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: GfrChoiceChip(
            label: context.tr(AppStrings.creatinineUnitUmolL),
            selected: cubit.creatinineUnit == GfrCalculatorCubit.unitUmolL,
            onTap: () =>
                cubit.changeCreatinineUnit(GfrCalculatorCubit.unitUmolL),
          ),
        ),
      ],
    );
  }
}
