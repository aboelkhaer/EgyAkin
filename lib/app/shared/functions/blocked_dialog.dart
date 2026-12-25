import 'package:egy_akin/app/services/blocked_account_note.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';

bool _isDialogOpen = false;

void showBlockedDialog({
  required BuildContext context,
  required VoidCallback onDismissed,
}) {
  if (_isDialogOpen) return;
  _isDialogOpen = true;
  // The sign-in page comes after it, and says the same.
  unawaited(BlockedAccountNote.keep());

  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: LocalizationService.instance.translate(AppStrings.close),
    barrierColor: Colors.black.withOpacity(0.55),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const _BlockedAccountDialog();
    },
    transitionBuilder: nlDialogTransition,
  ).then((_) {
    _isDialogOpen = false;
    onDismissed();
  });
}

/// Writes to support, or copies the address where no mail app opens.
Future<void> openSupportEmail(BuildContext context) async {
  final email = SupportContact.email;
  final uri = Uri(
    scheme: 'mailto',
    path: email,
  );

  var opened = false;
  try {
    if (await canLaunchUrl(uri)) {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  } catch (_) {
    opened = false;
  }

  if (opened) return;
  if (!context.mounted) return;

  // iOS Simulator / devices without a mail app: copy email instead.
  await Clipboard.setData(ClipboardData(text: email));
  if (!context.mounted) return;

  _showThemedSnackBar(
    context,
    LocalizationService.instance.translate(AppStrings.supportEmailCopied),
  );
}

void _showThemedSnackBar(BuildContext context, String message) {
  final themeState = context.read<ThemeBloc>().state;
  final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
  final messenger = ScaffoldMessenger.maybeOf(context) ??
      (navigatorKey.currentContext != null
          ? ScaffoldMessenger.maybeOf(navigatorKey.currentContext!)
          : null);
  if (messenger == null) return;

  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      persist: false,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
      backgroundColor:
          isDark ? AppColors.darkCardBG : const Color(0xFF16131A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(
          color: isDark
              ? AppColors.darkBorder
              : Colors.white.withOpacity(0.08),
        ),
      ),
      content: Text(
        message,
        style: TextStyle(
          color: isDark ? AppColors.darkTitle : Colors.white,
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      action: SnackBarAction(
        label: LocalizationService.instance.translate(AppStrings.ok),
        textColor: isDark ? AppColors.darkPrimaryText : Colors.white,
        onPressed: () {},
      ),
    ),
  );
}

class _BlockedAccountDialog extends StatelessWidget {
  const _BlockedAccountDialog();

  @override
  Widget build(BuildContext context) {
    return NewLookTheme(
      child: Builder(
        builder: (context) {
          final c = context.nl;
          final type = context.nlType;
          return NLDialog(
            key: const ValueKey('blocked-dialog'),
            icon: Icons.block_rounded,
            tone: NLDialogTone.danger,
            title: context.tr(AppStrings.nlAccountBlockedTitle),
            message: context.tr(AppStrings.nlAccountBlockedBody),
            primaryLabel: context.tr(AppStrings.nlContactSupport),
            primaryLeading: Icons.mail_outline_rounded,
            primaryKey: const ValueKey('blocked-contact-support'),
            onPrimary: () => openSupportEmail(context),
            secondaryLabel: context.tr(AppStrings.close),
            secondaryLeading: Icons.close_rounded,
            secondaryKey: const ValueKey('blocked-close'),
            onSecondary: () => Navigator.of(context).pop(),
            child: Semantics(
              button: true,
              label: SupportContact.email,
              excludeSemantics: true,
              child: InkWell(
                onTap: () => openSupportEmail(context),
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: NewLookMetrics.minTap,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: c.background,
                    borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.support_agent_rounded,
                          size: 18, color: c.muted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          SupportContact.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.ltr,
                          textAlign:
                              Directionality.of(context) == TextDirection.rtl
                                  ? TextAlign.right
                                  : TextAlign.left,
                          style: type.label.copyWith(color: c.text),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
