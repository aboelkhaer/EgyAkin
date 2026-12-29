import 'dart:async';

import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import '../cubit/doctor_profile_cubit.dart';
import '../widgets/profile_parts.dart';

/// Who sees my profile: the public page, and each part inside the app. Every
/// switch saves at once and goes back if the save fails.
class ProfileVisibilityPage extends StatefulWidget {
  const ProfileVisibilityPage({
    super.key,
    required this.api,
    required this.cubit,
    required this.onShare,
    required this.onOpen,
    this.contributorSwitch,
  });

  final DoctorProfileApi api;

  /// My profile; also shows what is saved here on the page behind.
  final DoctorProfileCubit cubit;
  final Future<void> Function(String url) onShare;
  final ValueChanged<String> onOpen;

  /// The other public choice: my name on the contributors page.
  final Widget? contributorSwitch;

  @override
  State<ProfileVisibilityPage> createState() => _ProfileVisibilityPageState();
}

class _ProfileVisibilityPageState extends State<ProfileVisibilityPage> {
  static const _publicKey = 'public_profile';

  ProfileOptions? _options;
  bool _failed = false;

  /// The switch being saved, and the value it is going to.
  final Map<String, bool> _saving = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_failed) setState(() => _failed = false);
    try {
      final options = await widget.api.options();
      if (mounted) setState(() => _options = options);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save(
    String key,
    bool value,
    Future<DoctorProfile> Function() save,
  ) async {
    // One at a time: each answer is the whole profile.
    if (_saving.isNotEmpty) return;
    setState(() => _saving[key] = value);
    try {
      final profile = await save();
      if (!mounted) return;
      widget.cubit.show(profile);
      setState(() => _saving.remove(key));
      showProfileSnack(context, context.tr('Saved'));
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving.remove(key));
      showProfileSnack(context, profileErrorText(context, e));
    }
  }

  void _setPublic(bool value) => unawaited(
    _save(_publicKey, value, () async {
      final profile = await widget.api.saveProfile(publicProfile: value);
      unawaited(
        AppAnalytics.track('profile_public_changed', {
          'type': value ? 'on' : 'off',
        }),
      );
      return profile;
    }),
  );

  void _setShown(String section, bool value) => unawaited(
    _save(
      section,
      value,
      () => widget.api.saveProfile(shownSections: {section: value}),
    ),
  );

  Future<void> _copy(String url) async {
    final copied = context.tr('Link copied');
    await Clipboard.setData(ClipboardData(text: url));
    if (mounted) showProfileSnack(context, copied);
  }

  @override
  Widget build(BuildContext context) {
    return NLPageScaffold(
      title: context.tr('Who sees my profile'),
      maxWidth: 640,
      desktopMaxWidth: ContentWidth.wide,
      child: BlocBuilder<DoctorProfileCubit, DoctorProfileState>(
        bloc: widget.cubit,
        builder: (context, state) {
          final settings = state.profile?.settings;
          if (settings == null) {
            return const ProfileSkeleton(heights: [160, 320]);
          }
          final public = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _publicCard(context, settings),
              if (widget.contributorSwitch case final contributor?) ...[
                const SizedBox(height: 14),
                contributor,
              ],
            ],
          );
          final sections = [
            _sectionsCard(context, settings),
            ?_challengeCard(context, settings),
          ];
          return LayoutBuilder(
            builder: (context, box) => box.maxWidth < 760
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [public, const SizedBox(height: 14), ...sections],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: public),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: sections,
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _title(BuildContext context, IconData icon, String text) => Row(
    children: [
      NLIconTile(icon, size: 38),
      const SizedBox(width: 12),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: context.nlType.label.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.nl.text,
            ),
          ),
        ),
      ),
    ],
  );

  static IconData _iconOf(String section) => switch (section) {
    ProfileSection.about => Icons.notes_rounded,
    ProfileSection.positions => Icons.work_outline_rounded,
    ProfileSection.education => Icons.school_outlined,
    ProfileSection.interests => Icons.interests_outlined,
    ProfileSection.research => Icons.insights_rounded,
    ProfileSection.papers => Icons.article_outlined,
    ProfileSection.certificates => Icons.workspace_premium_outlined,
    ProfileSection.achievements => Icons.emoji_events_outlined,
    ProfileSection.posts => Icons.forum_outlined,
    ProfileSection.leaderboard => Icons.leaderboard_outlined,
    _ => Icons.visibility_outlined,
  };

  Widget _publicCard(BuildContext context, ProfileSettings settings) {
    final c = context.nl;
    final type = context.nlType;
    final isPublic = _saving[_publicKey] ?? settings.publicProfile;
    final url = settings.publicUrl;
    final preview = settings.previewUrl;
    return NLCard(
      key: const ValueKey('visibility-public'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _title(
                  context,
                  Icons.public_rounded,
                  context.tr('Public page'),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                label: context.tr('Public page'),
                child: Switch.adaptive(
                  key: const ValueKey('visibility-public-switch'),
                  value: isPublic,
                  // One that is on can be turned off without a verified card.
                  onChanged:
                      _saving.isNotEmpty ||
                          (!settings.canPublish && !settings.publicProfile)
                      ? null
                      : _setPublic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(
              'Anyone with the link can open it without an account, and search engines can find it. Your email, phone and patients are never on it.',
            ),
            style: type.small.copyWith(fontSize: 13.5, color: c.muted),
          ),
          if (preview != null) ...[
            const SizedBox(height: 14),
            NLSecondaryButton(
              key: const ValueKey('visibility-preview'),
              label: context.tr('See how it looks'),
              icon: Icons.visibility_outlined,
              height: NewLookMetrics.denseButtonHeight,
              fontSize: 14,
              weight: FontWeight.w600,
              onPressed: () => widget.onOpen(
                profileLanguage(context) == 'ar' ? '$preview&lang=ar' : preview,
              ),
            ),
          ],
          if (!settings.canPublish) ...[
            const SizedBox(height: 12),
            NLNotice(
              key: const ValueKey('visibility-card-needed'),
              kind: NLNoticeKind.info,
              icon: Icons.badge_outlined,
              text: context.tr(
                'Your syndicate card must be verified before your profile can be public.',
              ),
            ),
          ],
          if (url != null) ...[
            const SizedBox(height: 12),
            Material(
              color: c.background,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: c.hairline),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const ValueKey('visibility-url'),
                onTap: () => widget.onOpen(url),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.link_rounded, size: 18, color: c.accent),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          url.replaceFirst(RegExp('^https?://'), ''),
                          textDirection: TextDirection.ltr,
                          style: type.label.copyWith(
                            fontSize: 14,
                            color: c.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: NLSecondaryButton(
                    key: const ValueKey('visibility-share'),
                    label: context.tr('Share'),
                    icon: Icons.ios_share_rounded,
                    height: NewLookMetrics.denseButtonHeight,
                    fontSize: 15,
                    onPressed: () => unawaited(widget.onShare(url)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: NLSecondaryButton(
                    key: const ValueKey('visibility-copy'),
                    label: context.tr('Copy link'),
                    icon: Icons.link_rounded,
                    height: NewLookMetrics.denseButtonHeight,
                    fontSize: 15,
                    onPressed: () => unawaited(_copy(url)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectionsCard(BuildContext context, ProfileSettings settings) {
    final c = context.nl;
    final type = context.nlType;
    final options = _options;
    return NLCard(
      key: const ValueKey('visibility-sections'),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(
            context,
            Icons.visibility_outlined,
            context.tr('What other doctors see'),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr(
              'A part you turn off is hidden from everyone but you, in the app and on the public page.',
            ),
            style: type.small.copyWith(fontSize: 13.5, color: c.muted),
          ),
          const SizedBox(height: 8),
          if (options == null)
            _failed
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ProfileLoadProblem(onRetry: _load),
                  )
                : const NLSkeleton(
                    kind: NLSkeletonKind.rows,
                    count: 3,
                    padding: EdgeInsets.zero,
                    framed: false,
                  )
          else
            for (final (i, section)
                in options.sections
                    .where((s) => s.key != ProfileSection.leaderboard)
                    .indexed)
              _sectionRow(
                context,
                settings,
                section,
                first: i == 0,
                appOnlyNote: !options.publicSections.contains(section.key),
              ),
        ],
      ),
    );
  }

  /// My name on the challenge leaderboard: a switch like the others, but not
  /// a part of the profile page.
  Widget? _challengeCard(BuildContext context, ProfileSettings settings) {
    final section = _options?.sections
        .where((s) => s.key == ProfileSection.leaderboard)
        .firstOrNull;
    if (section == null) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: NLCard(
        key: const ValueKey('visibility-challenge'),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _title(
              context,
              Icons.emoji_events_outlined,
              context.tr('Weekly challenge'),
            ),
            const SizedBox(height: 8),
            _sectionRow(context, settings, section, first: true),
          ],
        ),
      ),
    );
  }

  Widget _sectionRow(
    BuildContext context,
    ProfileSettings settings,
    ProfileLabel section, {
    required bool first,
    bool appOnlyNote = false,
  }) {
    final c = context.nl;
    final type = context.nlType;
    final label = section.labelFor(profileLanguage(context));
    return Container(
      key: ValueKey('visibility-${section.key}'),
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: c.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: c.hairline),
            ),
            child: Icon(_iconOf(section.key), size: 17, color: c.muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: type.label.copyWith(
                    fontWeight: FontWeight.w500,
                    color: c.text,
                  ),
                ),
                if (appOnlyNote)
                  Text(
                    context.tr('In the app only, never on the public page'),
                    style: type.small.copyWith(fontSize: 13, color: c.muted),
                  ),
              ],
            ),
          ),
          Semantics(
            label: label,
            child: Switch.adaptive(
              key: ValueKey('visibility-${section.key}-switch'),
              value: _saving[section.key] ?? settings.isShown(section.key),
              onChanged: _saving.isNotEmpty
                  ? null
                  : (value) => _setShown(section.key, value),
            ),
          ),
        ],
      ),
    );
  }
}
