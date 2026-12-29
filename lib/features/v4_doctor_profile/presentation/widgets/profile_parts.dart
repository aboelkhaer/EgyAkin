import 'package:egy_akin/app/shared/widgets/custom_cached_network_image.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_list_row.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_api/patient_api_exception.dart';

/// The language the screen is in, for texts the server sends in both.
String profileLanguage(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl ? 'ar' : 'en';

/// "Dr." only for a checked syndicate card, as everywhere in the app.
String profileDoctorName(
  BuildContext context,
  String fullName, {
  required bool verified,
}) {
  final titled = RegExp(r'^(dr\b|د\.)', caseSensitive: false);
  if (!verified || fullName.isEmpty || titled.hasMatch(fullName)) {
    return fullName;
  }
  return context.tr('Dr. {name}').replaceAll('{name}', fullName);
}

/// A failed save, in the server's words when it explained why.
String profileErrorText(BuildContext context, Object error) {
  if (error is PatientApiException) {
    if (error.failure == PatientApiFailure.offline) {
      return context.tr('Saving needs internet');
    }
    if (error.failure == PatientApiFailure.invalid) {
      final field = error.errors.values.expand((e) => e).firstOrNull;
      final text = field ?? error.message;
      if (text != null && text.isNotEmpty) return text;
    }
  }
  return context.tr("Couldn't save. Try again.");
}

void showProfileSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// A doctor's photo in a circle, or the initials.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 48,
    this.ring = 0,
  });

  final String name;
  final String? image;
  final double size;

  /// Width of the ring in the card's colour, over the header panel.
  final double ring;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final url = image;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring),
      decoration: BoxDecoration(shape: BoxShape.circle, color: c.surface),
      child: ClipOval(
        child: ColoredBox(
          color: c.segmentTrack,
          child: url != null
              ? CustomCachedNetworkImage(
                  imageUrl: url,
                  width: size,
                  height: size,
                  showLoaderPlaceholder: false,
                )
              : Center(
                  child: Text(
                    AppInitialsAvatar.initialsOf(name),
                    style: context.nlType.label.copyWith(
                      fontSize: size * .34,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: c.isDark ? c.text : c.primary,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// The check mark after the name of a doctor with a verified card.
class VerifiedMark extends StatelessWidget {
  const VerifiedMark({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    Icons.verified_rounded,
    size: size,
    color: context.nl.success,
    semanticLabel: context.tr('Verified clinician'),
  );
}

/// One part of the profile: a card with a title and small actions at its
/// end.
class ProfileSectionCard extends StatelessWidget {
  const ProfileSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.actions = const [],
    this.hiddenFromOthers = false,
  });

  final String title;
  final IconData? icon;
  final List<Widget> actions;
  final Widget child;

  /// My own profile: nobody else sees this part.
  final bool hiddenFromOthers;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return NLCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              children: [
                if (icon != null) ...[
                  NLIconTile(icon!, size: 30),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: type.label.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                      ),
                      if (hiddenFromOthers)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: c.segmentTrack,
                            borderRadius: BorderRadius.circular(
                              NewLookMetrics.pillRadius,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.visibility_off_outlined,
                                size: 13,
                                color: c.muted,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  context.tr('Only you'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.small.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: c.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                ...actions,
              ],
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// A small icon action on a card: edit, add, more.
class ProfileIconAction extends StatelessWidget {
  const ProfileIconAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onTap,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    padding: EdgeInsets.zero,
    // In line with the icons at the end of the rows below.
    alignment: AlignmentDirectional.centerEnd,
    icon: Icon(icon, size: 20, color: context.nl.muted),
  );
}

/// "Couldn't load" with a Retry button.
class ProfileLoadProblem extends StatelessWidget {
  const ProfileLoadProblem({
    super.key,
    required this.onRetry,
    this.text,
    this.offline = false,
  });

  final VoidCallback? onRetry;
  final String? text;
  final bool offline;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLNotice(
        text:
            text ??
            context.tr(
              offline ? 'No internet connection' : "Couldn't load. Try again.",
            ),
        icon: offline ? null : Icons.warning_amber_rounded,
      ),
      if (onRetry != null) ...[
        const SizedBox(height: 12),
        NLSecondaryButton(
          key: const ValueKey('profile-retry'),
          label: context.tr('Retry'),
          icon: Icons.refresh_rounded,
          onPressed: onRetry,
        ),
      ],
    ],
  );
}

/// Grey blocks while something loads for the first time.
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key, required this.heights});

  final List<double> heights;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final height in heights)
        Container(
          height: height,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: context.nl.segmentTrack,
            borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
          ),
        ),
    ],
  );
}
