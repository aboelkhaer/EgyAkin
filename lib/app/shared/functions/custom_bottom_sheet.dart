import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/widgets/keyboard_dismisser.dart';
import 'package:egy_akin/app/shared/widgets/sheet_guard.dart';
import 'package:egy_akin/exports.dart';

/// Opens [builder] as a bottom sheet on phones. On desktop (≥ 900px) it
/// opens in a side panel from the end edge instead, full height.
void showCustomBottomSheet({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isFilter = false,
  double? heightFactor,
}) {
  if (context.isDesktopLayout) {
    showAppSidePanel<void>(
      context: context,
      width: 460,
      builder: (panelContext) => ScaffoldMessenger(
        // Own messenger, so snackbars from the content show in the panel
        // and not under the barrier.
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: builder(panelContext),
        ),
      ),
    );
    return;
  }
  showGuardedBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
    useSafeArea: false,
    // Sit above the tab bar / nested navigators so MediaQuery is clean.
    useRootNavigator: true,
    builder: (sheetContext) {
      // Allow compact sheets (e.g. 1 post like) without a huge empty gap.
      final factor = heightFactor != null
          ? heightFactor.clamp(0.26, 0.92)
          : isFilter
              ? 0.92
              : 0.5;

      return BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
          final sheetColor = isDarkMode
              ? AppColors.darkScaffoldBG
              : const Color(0xFFFBF8F2);

          // Keep the sheet pinned to the physical bottom of the screen.
          // Keyboard avoidance is handled inside the sheet content (footer),
          // so we do NOT pad/lift the whole sheet — that was leaving a dark
          // empty band between the actions and the keyboard.
          final sheetHeight = MediaQuery.sizeOf(context).height * factor;

          // Local messenger + full-screen Scaffold so snackbars (e.g. accept-
          // member errors) paint at the physical bottom, ON TOP of the sheet
          // — not on the root scaffold under the modal barrier.
          return ScaffoldMessenger(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              resizeToAvoidBottomInset: false,
              body: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(sheetContext).maybePop(),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: GestureDetector(
                    // Keep taps on the sheet from closing it.
                    onTap: dismissKeyboard,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      child: Material(
                        color: sheetColor,
                        child: SizedBox(
                          width: double.infinity,
                          height: sheetHeight,
                          child: builder(sheetContext),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}
