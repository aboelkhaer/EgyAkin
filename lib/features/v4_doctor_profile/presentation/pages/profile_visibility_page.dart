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
                const SizedBox(height: 16),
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
                    children: [public, const SizedBox(height: 16), ...sections],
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

  Widget _title(BuildContext context, String text) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.nlType.label.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: context.nl.text,
      ),
    ),
  );

  Widget _publicCard(BuildContext context, ProfileSettings settings) {
    final c = context.nl;
    final type = context.nlType;
    final isPublic = _saving[_publicKey] ?? settings.publicProfile;
    final url = settings.publicUrl;
    final preview = settings.previewUrl;
    return NLCard(
      key: const ValueKey('visibility-public'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _title(context, context.tr('Public page'))),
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
          Text(
            context.tr(
              'Anyone with the link can open it without an account, and search engines can find it. Your email, phone and patients are never on it.',
            ),
            style: type.small.copyWith(color: c.muted),
          ),
          if (preview != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('visibility-preview'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  foregroundColor: c.accent,
                ),
                onPressed: () => widget.onOpen(
                  profileLanguage(context) == 'ar'
                      ? '$preview&lang=ar'
                      : preview,
                ),
                icon: const Icon(Icons.visibility_outlined, size: 20),
                label: Text(
                  context.tr('See how it looks'),
                  style: type.label.copyWith(color: c.accent),
                ),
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
            InkWell(
              key: const ValueKey('visibility-url'),
              borderRadius: BorderRadius.circular(6),
              onTap: () => widget.onOpen(url),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    url.replaceFirst(RegExp('^https?://'), ''),
                    textDirection: TextDirection.ltr,
                    style: type.label.copyWith(color: c.accent),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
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
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(context, context.tr('What other doctors see')),
          const SizedBox(height: 4),
          Text(
            context.tr(
              'A part you turn off is hidden from everyone but you, in the app and on the public page.',
            ),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 8),
          if (options == null)
            _failed
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ProfileLoadProblem(onRetry: _load),
                  )
                : const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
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
      padding: const EdgeInsets.only(top: 16),
      child: NLCard(
        key: const ValueKey('visibility-challenge'),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _title(context, context.tr('Weekly challenge')),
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
      constraints: const BoxConstraints(minHeight: 52),
      decoration: BoxDecoration(
        border: first ? null : Border(top: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: type.body.copyWith(color: c.text)),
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
