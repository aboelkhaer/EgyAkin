import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_room_background.dart';

enum ChatSelectionIntent { forward, delete }

/// WhatsApp-style top bar while multi-selecting messages.
class ChatSelectionHeader extends StatelessWidget {
  final int selectedCount;
  final ChatSelectionIntent intent;
  final VoidCallback onClose;
  final VoidCallback? onForward;
  final VoidCallback? onDelete;

  const ChatSelectionHeader({
    super.key,
    required this.selectedCount,
    required this.intent,
    required this.onClose,
    this.onForward,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (!context.isDesktopLayout) return _buildPhone(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        final borderColor =
            (isDarkMode ? AppColors.darkBorder : Colors.grey.shade300)
                .withOpacity(0.55);
        final titleColor =
            isDarkMode ? Colors.white : const Color(0xFF211B1E);
        final canAct = selectedCount > 0;
        final showForward = intent == ChatSelectionIntent.forward;
        final showDelete = intent == ChatSelectionIntent.delete;

        return ChatRoomGlassSurface(
          isDark: isDarkMode,
          border: Border(
            bottom: BorderSide(color: borderColor, width: 1),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
              child: Row(
                children: [
                  IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip, 
                    onPressed: onClose,
                    padding: EdgeInsets.zero,
                    constraints:
                        BoxConstraints(minWidth: 40.w, minHeight: 40.h),
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.close_rounded,
                      color: AppColors.brand(context),
                      size: 22.sp,
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.25),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        selectedCount <= 0
                            ? context.tr(AppStrings.selectMessages)
                            : '$selectedCount ${context.tr(AppStrings.selectedLower)}',
                        key: ValueKey('sel_$selectedCount'),
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  if (showForward)
                    IconButton(tooltip: context.tr(AppStrings.forward), 
                      onPressed: canAct ? onForward : null,
                      padding: EdgeInsets.zero,
                      constraints:
                          BoxConstraints(minWidth: 40.w, minHeight: 40.h),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.forward_rounded,
                        color: canAct
                            ? AppColors.brand(context)
                            : AppColors.brand(context).withOpacity(0.35),
                        size: 22.sp,
                      ),
                    ),
                  if (showDelete)
                    IconButton(tooltip: context.tr(AppStrings.delete), 
                      onPressed: canAct ? onDelete : null,
                      padding: EdgeInsets.zero,
                      constraints:
                          BoxConstraints(minWidth: 40.w, minHeight: 40.h),
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: canAct
                            ? const Color(0xFFE5484D)
                            : const Color(0xFFE5484D).withOpacity(0.35),
                        size: 22.sp,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPhone(BuildContext context) {
    final c = context.nl;
    final canAct = selectedCount > 0;
    final label = selectedCount <= 0
        ? context.tr(AppStrings.selectMessages)
        : '$selectedCount ${context.tr(AppStrings.selectedLower)}';
    return NLWinePanel(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 10, 10),
          child: Row(
            children: [
              NLWineButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose,
                icon: Icons.close_rounded,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  layoutBuilder: (current, previous) => Stack(
                    alignment: AlignmentDirectional.centerStart,
                    children: [...previous, if (current != null) current],
                  ),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: Text(
                    label,
                    key: ValueKey('sel_$selectedCount'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.nlType.label.copyWith(
                      color: c.panelText,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (intent == ChatSelectionIntent.forward)
                NLWineButton(
                  tooltip: context.tr(AppStrings.forward),
                  onPressed: canAct ? onForward : null,
                  icon: Icons.forward_rounded,
                ),
              if (intent == ChatSelectionIntent.delete)
                IconButton(
                  tooltip: context.tr(AppStrings.delete),
                  onPressed: canAct ? onDelete : null,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(40),
                    minimumSize: const Size.square(40),
                    padding: EdgeInsets.zero,
                    backgroundColor: c.panelAccent.withValues(alpha: .16),
                    disabledBackgroundColor: Colors.white.withValues(alpha: .05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: canAct
                        ? c.panelAccent
                        : c.panelAccent.withValues(alpha: .4),
                    size: 20,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
