import 'package:egy_akin/app/services/native_theme_sync.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../../exports.dart';

/// Shows "No internet…" while the device is offline. Uses the app's
/// [NetworkInfo]; shows nothing when it is not registered (tests).
class NLOfflineLine extends StatefulWidget {
  const NLOfflineLine({super.key, this.networkInfo});

  /// For tests; defaults to [connectionProbe].
  final NetworkInfo? networkInfo;

  @override
  State<NLOfflineLine> createState() => _NLOfflineLineState();
}

class _NLOfflineLineState extends State<NLOfflineLine> {
  StreamSubscription<bool>? _sub;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    final info =
        widget.networkInfo ??
        (sl.isRegistered<NetworkInfo>() ? connectionProbe() : null);
    if (info == null) return;
    info.isConnected
        .then((online) {
          if (mounted) setState(() => _offline = !online);
        })
        .catchError((_) {});
    _sub = info.onConnectivityChanged.listen((online) {
      if (mounted) setState(() => _offline = !online);
    }, onError: (_) {});
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_offline) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: NLNotice(
        key: const ValueKey('nl-offline'),
        text: context.tr(AppStrings.nlOffline),
        kind: NLNoticeKind.warning,
      ),
    );
  }
}

enum NLSocialProvider { google, apple }

/// Remembers which social sign-in was used last, in the app's preferences.
abstract final class NLLastUsedStore {
  static Future<NLSocialProvider?> read() async {
    if (!sl.isRegistered<AppPreferences>()) return null;
    try {
      final value = await sl<AppPreferences>().getString(
        AppLocalStrings.lastSocialSignIn,
      );
      return switch (value) {
        'google' => NLSocialProvider.google,
        'apple' => NLSocialProvider.apple,
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }

  static Future<void> write(NLSocialProvider provider) async {
    if (!sl.isRegistered<AppPreferences>()) return;
    await sl<AppPreferences>().setData(
      AppLocalStrings.lastSocialSignIn,
      provider.name,
    );
  }
}

/// Google (and on iOS and web, Apple) buttons. The one used last carries a
/// "Last used" badge. Taps run the same cubit calls as before.
class NLSocialButtons extends StatelessWidget {
  const NLSocialButtons({
    super.key,
    required this.isDark,
    required this.enabled,
    required this.lastUsed,
    required this.onStart,
    this.showApple,
  });

  final bool isDark;
  final bool enabled;
  final NLSocialProvider? lastUsed;

  /// Called with the provider just before its sign-in starts.
  final ValueChanged<NLSocialProvider> onStart;

  /// Defaults to iOS or web, as before. No Apple button on Android.
  final bool? showApple;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final apple = showApple ?? (AppPlatform.isIOS || kIsWeb);
    final badge = NLBadge(label: context.tr(AppStrings.nlLastUsed));

    final google = NLSecondaryButton(
      key: const ValueKey('nl-google'),
      label: context.tr(AppStrings.continueWithGoogle),
      height: 50,
      fontSize: 15,
      weight: FontWeight.w600,
      highlighted: lastUsed == NLSocialProvider.google,
      badge: lastUsed == NLSocialProvider.google ? badge : null,
      leading: Image.asset(
        'assets/images/google_logo.png',
        width: 20,
        height: 20,
      ),
      onPressed: !enabled
          ? null
          : () async {
              try {
                // Keep Google account picker in sync with app theme.
                await NativeThemeSync.sync(
                  isDark ? ThemeMode.dark : ThemeMode.light,
                );
                if (!context.mounted) return;
                onStart(NLSocialProvider.google);
                AuthenticationCubit.get(context).signInWithGoogle();
              } catch (e) {
                debugPrint('Error in Google Sign-In button: $e');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.tr(AppStrings.failedToStartGoogleSignIn),
                      ),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              }
            },
    );

    // An account made this way has no "I agree" tick, so the line says it.
    final privacy = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(
          context.tr(AppStrings.byContinuingYouAgreeToThe),
          textAlign: TextAlign.center,
          style: context.nlType.small.copyWith(color: c.muted),
        ),
        NLLink(
          key: const ValueKey('nl-social-privacy'),
          label: context.tr(AppStrings.privacyPolicy),
          minHeight: 0,
          fontSize: context.nlType.small.fontSize ?? 14,
          onTap: () => launchURL(
            url: 'https://egyakin.com/policy',
            onError: (error) => showErrorDialog(context, error),
          ),
        ),
      ],
    );

    if (!apple) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [google, const SizedBox(height: 12), privacy],
      );
    }

    final appleButton = NLSecondaryButton(
      key: const ValueKey('nl-apple'),
      label: context.tr(AppStrings.continueWithApple),
      height: 50,
      fontSize: 15,
      weight: FontWeight.w600,
      highlighted: lastUsed == NLSocialProvider.apple,
      badge: lastUsed == NLSocialProvider.apple ? badge : null,
      leading: Icon(Icons.apple, size: 20, color: c.text),
      onPressed: !enabled
          ? null
          : () {
              try {
                onStart(NLSocialProvider.apple);
                AuthenticationCubit.get(context).signInWithApple();
              } catch (e) {
                debugPrint('Error in Apple Sign-In button: $e');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        context.tr(
                          AppStrings.failedToStartAppleSignInPleaseTryAgain,
                        ),
                      ),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              }
            },
    );

    // One under the other: Apple's rules want the whole "Continue with Apple"
    // on its button, and it does not fit half a phone's width.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        appleButton,
        const SizedBox(height: 12),
        google,
        const SizedBox(height: 12),
        privacy,
      ],
    );
  }
}
