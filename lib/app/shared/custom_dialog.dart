import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';

showCustomDialog(
    {required BuildContext context,
    required String title,
    required var description,
    VoidCallback? noColoredButtonOnTap,
    required String coloredButtonText,
    String? noColoredButtonText,
    bool isNoColorShow = true,
    TextInputType textInputType = TextInputType.text,
    bool isWithTextField = false,
    Function(String)? onChangedTextFormField,
    int? textFormFieldMaxLines,
    bool isColoredButtonDisable = false,
    // Delete, block, remove: main button in the darker red.
    bool isDestructive = false,
    IconData? coloredButtonIcon,
    required VoidCallback coloredButtonOnTap}) {
  // Get theme state from context
  final themeBloc = context.read<ThemeBloc>();
  final themeState = themeBloc.state;
  final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

  // New identity: the shared new-look dialog card. Buttons, barrier and
  // callbacks are the same as before.
  return showGeneralDialog(
      barrierColor: Colors.black.withValues(alpha: 0.5),
      transitionBuilder: nlDialogTransition,
      transitionDuration: const Duration(milliseconds: 200),
      barrierDismissible: true,
      barrierLabel: '',
      context: context,
      pageBuilder: (context, animation1, animation2) {
        return NewLookTheme(
          isDark: isDarkMode,
          child: NLDialog(
            primaryDestructive: isDestructive,
            key: const Key('custom-dialog'),
            title: title,
            message: (!isWithTextField && description is String)
                ? description
                : null,
            child: (!isWithTextField && description is String)
                ? null
                : descriptionWidget(
                    description,
                    isWithTextField,
                    onChangedTextFormField,
                    textFormFieldMaxLines,
                    textInputType,
                    isDarkMode),
            primaryLabel: coloredButtonText,
            primaryLeading: coloredButtonIcon ??
                (isDestructive
                    ? Icons.delete_outline_rounded
                    : Icons.check_rounded),
            secondaryLeading: Icons.close_rounded,
            onPrimary: isColoredButtonDisable ? null : coloredButtonOnTap,
            // Many callers pass an empty label for "one button only".
            secondaryLabel:
                isNoColorShow && (noColoredButtonText ?? '').trim().isNotEmpty
                ? noColoredButtonText
                : null,
            onSecondary: noColoredButtonOnTap,
          ),
        );
      });
}

Widget descriptionWidget(
    var description,
    bool isWithTextField,
    Function(String)? onChangedTextFormField,
    int? textFormFieldMaxLines,
    TextInputType textInputType,
    bool isDarkMode) {
  if (isWithTextField) {
    return Column(
      children: [
        Text(
          description,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isDarkMode ? AppColors.darkTitle : AppColors.title,
          ),
        ),
        SizedBox(height: 10.h),
        SizedBox(
          height: 70.h,
          child: CustomTextFormField(
            title: '',
            textInputType: textInputType,
            autoFocus: true,
            validator: (value) => null,
            maxLines: textFormFieldMaxLines,
            onChanged: onChangedTextFormField,
          ),
        ),
      ],
    );
  }
  if (description is String) {
    return Text(
      description,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: isDarkMode ? AppColors.darkTitle : AppColors.title,
      ),
    );
  }

  if (description is List<dynamic>) {
    return SizedBox(
      height: description.length > 10 ? 300 : 100,
      width: double.maxFinite,
      child: ListView.builder(
        shrinkWrap: true,
        physics: const BouncingScrollPhysics(),
        itemCount: description.length,
        padding: EdgeInsets.zero,
        itemBuilder: (context, index) {
          return Text(
            '  ${index + 1} - ${description[index]}',
            style: TextStyle(
              color: isDarkMode ? AppColors.darkTitle : AppColors.title,
            ),
          );
        },
      ),
    );
  }
  return const SizedBox.shrink();
}
