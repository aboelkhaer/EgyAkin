import '../../exports.dart';
import '../shared/widgets/desktop/desktop.dart';

/// How many open pages have a box to write in at their bottom. A note then
/// shows above the box, never over it.
int openMessageBoxes = 0;

double get _overMessageBox => openMessageBoxes > 0 ? 96 : 0;

DateTime? _lastSnackBarTime; // Track the last time a SnackBar was shown

/// [message] may be a text of the app in English: it is translated here. Any
/// other text, such as an answer of the server, shows as it is.
void customSnackBar({required BuildContext context, required String message}) {
  // Prefer the nearest ScaffoldMessenger (e.g. the one wrapping a modal
  // bottom sheet) so the bar paints on top of the sheet at its bottom —
  // not on the root scaffold under the modal barrier.
  final scaffoldMessenger = ScaffoldMessenger.maybeOf(context);
  if (scaffoldMessenger == null || !scaffoldMessenger.mounted) {
    return;
  }

  // Prevent repeated SnackBars within a short time frame
  final now = DateTime.now();
  if (_lastSnackBarTime != null &&
      now.difference(_lastSnackBarTime!) <
          const Duration(seconds: AppStrings.snackBarDelay)) {
    return;
  }

  _lastSnackBarTime = now;

  if (context.isDesktopLayout) {
    _showDesktopToast(context, message);
    return;
  }

  scaffoldMessenger.hideCurrentSnackBar();

  final themeBloc = context.read<ThemeBloc>();
  final themeState = themeBloc.state;
  final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

  final snackBar = SnackBar(
    content: Text(
      context.tr(message),
      style: TextStyle(
        color: isDarkMode ? AppColors.darkTitle : Colors.white,
      ),
    ),
    backgroundColor: isDarkMode ? AppColors.darkCardBG : AppColors.darkCardBG,
    // As long as the desktop toast. With an action a bar stays until it is
    // tapped, and it covers the buttons under it.
    duration: const Duration(seconds: 4),
    persist: false,
    // Fixed pins flush to the scaffold bottom (above the sheet content).
    // Wide windows use the theme's floating, width-capped style.
    behavior: Theme.of(context).snackBarTheme.width != null
        ? null
        : openMessageBoxes > 0
        ? SnackBarBehavior.floating
        : SnackBarBehavior.fixed,
    margin:
        openMessageBoxes > 0 &&
            Theme.of(context).snackBarTheme.width == null
        ? EdgeInsets.fromLTRB(12, 0, 12, _overMessageBox)
        : null,
    action: SnackBarAction(
      label: context.tr(AppStrings.ok),
      textColor: isDarkMode ? AppColors.darkPrimaryText : Colors.white,
      onPressed: () {},
    ),
  );

  scaffoldMessenger.showSnackBar(snackBar);
}

OverlayEntry? _desktopToast;

/// Desktop: a toast at the bottom start corner of the window, 360 to 480px
/// wide, for 4 seconds. A new one replaces the one showing.
void _showDesktopToast(BuildContext context, String message) {
  // The navigator's own context (a button of the sidebar) has no overlay
  // above it: the toast goes to the navigator's overlay then.
  final overlay =
      Overlay.maybeOf(context, rootOverlay: true) ??
      navigatorKey.currentState?.overlay;
  if (overlay == null) return;
  _desktopToast?.remove();
  final okLabel = context.tr(AppStrings.ok);
  final text = context.tr(message);
  late final OverlayEntry entry;
  void close() {
    if (_desktopToast == entry) _desktopToast = null;
    if (entry.mounted) entry.remove();
  }

  entry = OverlayEntry(
    builder: (_) => DesktopToast(message: text, okLabel: okLabel, onClose: close),
  );
  _desktopToast = entry;
  overlay.insert(entry);
}

/// The desktop toast from the Components sheet: dark card, message, and an
/// OK link that closes it. It closes itself after 4 seconds.
class DesktopToast extends StatefulWidget {
  const DesktopToast({
    super.key,
    required this.message,
    required this.okLabel,
    required this.onClose,
  });

  final String message;
  final String okLabel;
  final VoidCallback onClose;

  @override
  State<DesktopToast> createState() => _DesktopToastState();
}

class _DesktopToastState extends State<DesktopToast> {
  late final Timer _timer = Timer(const Duration(seconds: 4), widget.onClose);

  @override
  void initState() {
    super.initState();
    _timer;
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The board's dark card in both themes; in dark mode a border keeps
    // its edge off the dark page.
    const card = AppPalette.light;
    final dark = context.tokens == AppPalette.dark;
    final maxWidth = (MediaQuery.sizeOf(context).width - 48).clamp(0.0, 480.0);
    return PositionedDirectional(
      start: 24,
      bottom: 24 + _overMessageBox,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        builder: (_, value, child) => Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: maxWidth < 360 ? maxWidth : 360,
            maxWidth: maxWidth,
          ),
          child: Material(
            color: card.ink,
            elevation: 8,
            shadowColor: Colors.black.withValues(alpha: 0.25),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.card),
              side: dark
                  ? BorderSide(color: AppPalette.dark.border)
                  : BorderSide.none,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: AppSpace.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.message,
                      style: AppText.table.copyWith(color: card.surface),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  InkWell(
                    onTap: widget.onClose,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.xs),
                      child: Text(
                        widget.okLabel,
                        style: AppText.button.copyWith(
                          color: AppPalette.dark.primaryText,
                        ),
                      ),
                    ),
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
