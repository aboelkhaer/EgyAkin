import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';

const String kAndroidPlayStoreUrl =
    'https://play.google.com/store/apps/details?id=com.incode.EgyAkin';
const String kIosAppStoreUrl = 'https://apps.apple.com/app/id6738606085';

Future<void> showForceUpdateDialog({
  required BuildContext context,
  required bool isAndroid,
  String? storeUrl,
  String? currentVersion,
  String? latestVersion,
  Future<void> Function()? onAndroidInAppUpdate,
}) {
  final themeState = context.read<ThemeBloc>().state;
  final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
  final resolvedStoreUrl = storeUrl?.trim().isNotEmpty == true
      ? storeUrl!
      : (isAndroid ? kAndroidPlayStoreUrl : kIosAppStoreUrl);

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: context.tr(AppStrings.updateRequired),
    barrierColor: Colors.black.withOpacity(0.62),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, animation, secondaryAnimation) {
      return PopScope(
        canPop: false,
        child: _ForceUpdateDialog(
          isDark: isDark,
          isAndroid: isAndroid,
          storeUrl: resolvedStoreUrl,
          currentVersion: currentVersion?.trim() ?? '',
          latestVersion: latestVersion?.trim() ?? '',
          onAndroidInAppUpdate: onAndroidInAppUpdate,
        ),
      );
    },
    transitionBuilder: nlDialogTransition,
  );
}

class _ForceUpdateDialog extends StatefulWidget {
  final bool isDark;
  final bool isAndroid;
  final String storeUrl;
  final String currentVersion;
  final String latestVersion;
  final Future<void> Function()? onAndroidInAppUpdate;

  const _ForceUpdateDialog({
    required this.isDark,
    required this.isAndroid,
    required this.storeUrl,
    required this.currentVersion,
    required this.latestVersion,
    this.onAndroidInAppUpdate,
  });

  @override
  State<_ForceUpdateDialog> createState() => _ForceUpdateDialogState();
}

class _ForceUpdateDialogState extends State<_ForceUpdateDialog> {
  bool _openingStore = false;

  Future<void> _openStore() async {
    if (_openingStore) return;
    setState(() => _openingStore = true);

    try {
      if (widget.isAndroid && widget.onAndroidInAppUpdate != null) {
        try {
          await widget.onAndroidInAppUpdate!();
          return;
        } catch (e) {
          debugPrint('Immediate in-app update failed, opening Play Store: $e');
        }
      }

      await launchURL(
        url: widget.storeUrl,
        externalBrowserOnly: true,
        onError: (error) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr(AppStrings.couldNotLaunchAppStore)),
            ),
          );
        },
      );
    } finally {
      if (mounted) setState(() => _openingStore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NewLookTheme(
      isDark: widget.isDark,
      child: Builder(
        builder: (context) => NLDialog(
          key: const ValueKey('force-update-dialog'),
          icon: Icons.system_update_rounded,
          tone: NLDialogTone.warning,
          title: context.tr(AppStrings.nlUpdateRequiredTitle),
          message: context.tr(AppStrings.nlUpdateRequiredBody),
          primaryLabel: context.tr(AppStrings.updateNow),
          primaryKey: const ValueKey('force-update-now'),
          // Google Play only on Android; the App Store everywhere else.
          primaryLeading: widget.isAndroid ? Icons.shop_rounded : Icons.apple,
          primaryLoading: _openingStore,
          onPrimary: _openStore,
          child: _VersionRow(
            currentVersion: widget.currentVersion,
            latestVersion: widget.latestVersion,
          ),
        ),
      ),
    );
  }
}

/// "Current v1.2.0 → Store v1.3.0".
class _VersionRow extends StatelessWidget {
  final String currentVersion;
  final String latestVersion;

  const _VersionRow({
    required this.currentVersion,
    required this.latestVersion,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Row(
      children: [
        Expanded(
          child: _VersionChip(
            label: context.tr(AppStrings.currentVersionLabel),
            value: currentVersion.isNotEmpty ? 'v$currentVersion' : '—',
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: c.accent,
          ),
        ),
        Expanded(
          child: _VersionChip(
            label: context.tr(AppStrings.storeVersionLabel),
            value: latestVersion.isNotEmpty ? 'v$latestVersion' : '—',
            emphasized: latestVersion.isNotEmpty,
          ),
        ),
      ],
    );
  }
}

class _VersionChip extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const _VersionChip({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        border: Border.all(color: emphasized ? c.accent : c.border),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.small.copyWith(fontSize: 12, color: c.muted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: type.mono.copyWith(
              fontSize: 15,
              letterSpacing: 0.5,
              color: emphasized ? c.accent : c.text,
            ),
          ),
        ],
      ),
    );
  }
}
