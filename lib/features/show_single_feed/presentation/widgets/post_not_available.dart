import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';

import '../../../../exports.dart';

/// Shown when a post was deleted or hidden: what happened, and the way back.
class PostNotAvailable extends StatelessWidget {
  const PostNotAvailable({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: t.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.hide_source_rounded, size: 28, color: t.muted),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr('This post is not available'),
            textAlign: TextAlign.center,
            style: context.nlType.heading2.copyWith(color: t.ink),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('It was deleted or hidden.'),
            textAlign: TextAlign.center,
            style: context.nlType.small.copyWith(color: t.muted),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 240,
            child: NLPrimaryButton(
              key: const ValueKey('back-to-community'),
              label: context.tr('Back to Community'),
              icon: Icons.groups_outlined,
              arrow: false,
              onPressed: onBack,
            ),
          ),
        ],
      ),
    );
  }
}

/// Leaves the page and opens Community: its tab on the phone, its own page
/// on the desktop.
void backToCommunity(BuildContext context) {
  final navigator = navigatorKey.currentState ?? Navigator.of(context);
  final home = resolveHomeCubit();
  if (context.isDesktopLayout) {
    HomeActions.openCommunity(home);
    return;
  }
  navigator.popUntil(
    (route) => route.isFirst || RouteLayout.nameOf(route) == AppRoutes.home,
  );
  home.jumpToCommunityTab();
}
