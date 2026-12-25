import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/functions/profile_post_counts.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_mentions/data/mention.dart';
import '../../../v4_mentions/presentation/mention_fields.dart';
import '../../../v4_mentions/presentation/mention_list.dart';
import '../../../v4_mentions/presentation/mention_picker.dart';
import '../../data/case_models.dart';
import '../../data/cases_api.dart';
import '../cases_links.dart';
import '../share_case_cubit.dart';
import '../widgets/case_card_view.dart';
import '../widgets/case_parts.dart';

/// Opens [ShareCasePage] for a patient of the signed-in doctor, then the
/// post once it is there.
Future<void> openShareCase({
  required CasesApi api,
  required DoctorModel doctor,
  required HomeModelResponse home,
  required String patientId,
  required List<({String id, String name})> episodes,
  String? episodeId,
}) async {
  final postId = await navigatorKey.currentState?.push(
    MaterialPageRoute<int>(
      builder: (_) => NewLookTheme(
        child: ShareCasePage(
          api: api,
          doctor: doctor,
          home: home,
          patientId: patientId,
          episodes: episodes,
          episodeId: episodeId,
        ),
      ),
    ),
  );
  if (postId == null) return;
  unawaited(AppAnalytics.track('case_posted'));
  ProfilePostCounts.onOwnPostCreated();
  if (sl.isRegistered<CommunityCubit>()) {
    final community = sl<CommunityCubit>();
    if (!community.isClosed) {
      unawaited(Future.sync(() => community.getAllFeeds()));
    }
  }
  CasesLinks(doctor: doctor, home: home).openPost(postId);
}

/// Prepares a case for the community. On a phone the doctor writes and
/// chooses first, then reads the whole post; on a wide screen the post is
/// beside the form all the time. Pops the new post's id.
class ShareCasePage extends StatefulWidget {
  const ShareCasePage({
    super.key,
    required this.api,
    required this.doctor,
    required this.home,
    required this.patientId,
    this.episodes = const [],
    this.episodeId,
  });

  final CasesApi api;
  final DoctorModel doctor;
  final HomeModelResponse home;
  final String patientId;

  /// To choose from when the patient has more than one.
  final List<({String id, String name})> episodes;
  final String? episodeId;

  /// The server's own limit.
  static const minText = 10;

  @override
  State<ShareCasePage> createState() => _ShareCasePageState();
}

class _ShareCasePageState extends State<ShareCasePage> {
  late final ShareCaseCubit _cubit = ShareCaseCubit(
    widget.api,
    widget.patientId,
    episodeId: widget.episodeId,
  );
  final _text = HashtagTextEditingController(hashtagStyle: const TextStyle());
  late final _picker = doctorsPicker(
    _text,
    onInserted: (_) => _cubit.textChanged(),
  );

  final _textFocus = FocusNode();
  final _textKey = GlobalKey();
  final _confirmKey = GlobalKey();

  /// Phone: the second step, reading the post.
  bool _reviewing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _text.hashtagStyle = TextStyle(
      color: context.nl.accent,
      fontWeight: FontWeight.w600,
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    _picker?.dispose();
    _textFocus.dispose();
    _text.dispose();
    super.dispose();
  }

  /// Sent as it is counted: without the spaces around it.
  String get _content => _text.text.trim();

  int get _maxText => _cubit.state.preview?.maxText ?? 3000;

  bool get _textFits =>
      _content.runes.length >= ShareCasePage.minText &&
      _content.runes.length <= _maxText;

  bool get _wide =>
      context.isDesktopLayout && MediaQuery.sizeOf(context).width >= 900;

  void _onState(BuildContext context, ShareCaseState state) {
    if (state.postId case final postId?) {
      Navigator.of(context).pop(postId);
      return;
    }
    // The text is corrected where it is written.
    if (state.textErrors.isNotEmpty && _reviewing) _step(reviewing: false);
  }

  void _step({required bool reviewing}) {
    FocusScope.of(context).unfocus();
    setState(() => _reviewing = reviewing);
    if (!reviewing) _cubit.setConfirmed(false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final position = mounted
          ? Scrollable.maybeOf(_topKey.currentContext ?? context)?.position
          : null;
      position?.jumpTo(0);
    });
  }

  final _topKey = GlobalKey();

  void _show(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    unawaited(
      Scrollable.ensureVisible(
        target,
        alignment: .1,
        duration: NewLookMetrics.reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
      ),
    );
  }

  /// What is missing may be off the screen: the button takes the doctor there.
  void _showMissing() {
    if (_textFits) {
      _show(_confirmKey);
      return;
    }
    _textFocus.requestFocus();
    _show(_textKey);
  }

  Future<void> _post() async {
    if (!await Agreements.ensure(context, Agreement.communityRules) ||
        !mounted) {
      return;
    }
    await _cubit.post(_text.written.sent);
  }

  /// The way back on this page: one step, or none while it is being posted.
  bool _stepBack() {
    if (_cubit.state.posting) return true;
    if (!_reviewing || _wide) return false;
    _step(reviewing: false);
    return true;
  }


  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ShareCaseCubit, ShareCaseState>(
        bloc: _cubit,
        listener: _onState,
        builder: (context, state) {
          final wide = _wide;
          return LeaveGuard(
            unsaved:
                state.postId == null &&
                (state.posting || _reviewing || _content.isNotEmpty),
            title: context.tr('Leave without posting?'),
            message: context.tr('What you wrote here is lost.'),
            onBack: _stepBack,
            child: NLPageScaffold(
              title: context.tr(
                _reviewing && !wide ? 'Read your post' : 'Discuss in community',
              ),
              maxWidth: wide ? 1200 : 680,
              onBack: () => Navigator.of(context).maybePop(),
              dragClosesKeyboard: true,
              child: KeyedSubtree(
                key: _topKey,
                child: _body(context, state, wide: wide),
              ),
            ),
          );
        },
      );

  Widget _body(
    BuildContext context,
    ShareCaseState state, {
    required bool wide,
  }) {
    if (state.preview == null) {
      return switch (state.problem) {
        final problem? => CaseProblem(problem: problem, onRetry: _cubit.load),
        null => const CaseLoading(),
      };
    }
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 5, child: _form(context, state)),
          const SizedBox(width: 24),
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _title(context, 'What will be posted'),
                const SizedBox(height: 10),
                _review(context, state),
              ],
            ),
          ),
        ],
      );
    }
    if (_reviewing) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _stepBar(context, 2, 'Read it, then post'),
          _review(context, state),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stepBar(context, 1, 'Write your question'),
        _form(context, state),
        const SizedBox(height: 20),
        ValueListenableBuilder(
          valueListenable: _text,
          builder: (context, _, _) => NLPrimaryButton(
            key: const ValueKey('share-case-next'),
            label: context.tr('Next: read and post'),
            icon: Icons.arrow_forward_rounded,
            loading: state.busy,
            missing: _missingText(context),
            onMissing: _showMissing,
            onPressed:
                _textFits && !state.busy ? () => _step(reviewing: true) : null,
          ),
        ),
      ],
    );
  }

  Widget _stepBar(BuildContext context, int step, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: NLStepIndicator(
          step: step,
          total: 2,
          label: context
              .tr('Step {step} of 2: {name}')
              .replaceAll('{step}', '$step')
              .replaceAll('{name}', context.tr(label)),
        ),
      );

  String _rareNames(BuildContext context, CaseCardPreview preview) => {
        for (final key in preview.rareKeys)
          preview.rareNames[key] ??
              (key.startsWith('medication_')
                  ? context.tr('a medicine')
                  : key == CasePart.ageBand ||
                        key == CasePart.sex ||
                        key == CasePart.classification
                  ? context.tr(CasePart.title(key))
                  : context.tr('another answer')),
      }.join(context.isRTL ? '، ' : ', ');

  /// A text over the limit shows in its counter instead.
  List<String> _missingText(BuildContext context) => [
        if (_content.isEmpty)
          context.tr('Your question to colleagues')
        else if (_content.runes.length < ShareCasePage.minText)
          nlAtLeast(
            context,
            context.tr('Your question to colleagues'),
            ShareCasePage.minText,
          ),
      ];

  Widget _title(BuildContext context, String text, {bool required = false}) =>
      Semantics(
        header: true,
        child: NLFieldLabel(context.tr(text), required: required),
      );

  Widget _form(BuildContext context, ShareCaseState state) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.episodes.length > 1) ...[
          _title(context, 'Which registry?'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in widget.episodes)
                _EpisodeChoice(
                  key: ValueKey('share-episode-${e.id}'),
                  name: e.name,
                  selected: e.id == state.choice.episodeId,
                  onTap: () {
                    if (e.id != state.choice.episodeId) {
                      unawaited(_cubit.setEpisode(e.id));
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        _title(context, 'Your question to colleagues', required: true),
        const SizedBox(height: 8),
        _TextBox(
          key: _textKey,
          focusNode: _textFocus,
          controller: _text,
          picker: _picker,
          maxText: _maxText,
          readOnly: state.posting,
          failed: state.textErrors.isNotEmpty,
          onChanged: (_) => _cubit.textChanged(),
        ),
        for (final error in state.textErrors) NLFieldMessage(text: error),
        const SizedBox(height: 8),
        Text(
          context.tr(
            'Do not write names, places, exact dates or file numbers. Write the day of the illness instead, such as day 3.',
          ),
          style: type.small.copyWith(color: c.muted),
        ),
        const SizedBox(height: 24),
        _title(context, 'Case details'),
        const SizedBox(height: 4),
        Text(
          context.tr(
            'Taken from the file without the patient’s identity. Leave out what you do not want to share.',
          ),
          style: type.small.copyWith(color: c.muted),
        ),
        const SizedBox(height: 10),
        if (state.problem case final problem? when !_wide) ...[
          CaseProblem(problem: problem),
          const SizedBox(height: 10),
        ],
        _Updating(
          busy: state.busy || state.posting,
          child: CaseCardView(
            card: state.preview!.card,
            onLeaveOut: (key, words) => unawaited(_cubit.leaveOut(key, words)),
          ),
        ),
        if (state.preview!.rareKeys.isNotEmpty) ...[
          const SizedBox(height: 10),
          NLNotice(
            key: const ValueKey('share-rare'),
            text: context
                .tr(
                  'Left out, because very few patients share them and they could point to this patient: {names}.',
                )
                .replaceAll('{names}', _rareNames(context, state.preview!)),
            kind: NLNoticeKind.info,
          ),
        ],
        if (state.leftOut.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            context.tr('You left out'),
            style: type.small.copyWith(
              fontWeight: FontWeight.w700,
              color: c.muted,
            ),
          ),
          for (final MapEntry(key: key, value: words) in state.leftOut.entries)
            Row(
              children: [
                Expanded(
                  child: Text(
                    words.en,
                    style: type.small.copyWith(color: c.text),
                  ),
                ),
                NLLink(
                  key: ValueKey('add-back-$key'),
                  label: context.tr('Add back'),
                  icon: Icons.add_rounded,
                  onTap: () {
                    if (!state.busy && !state.posting) {
                      unawaited(_cubit.addBack(key));
                    }
                  },
                ),
              ],
            ),
        ],
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.tr('Show the outcome too'),
                    style: type.label.copyWith(color: c.text),
                  ),
                  Text(
                    context.tr(
                      !state.choice.includeOutcome
                          ? 'Off: colleagues discuss the case without knowing how it ended.'
                          : state.busy ||
                                state.preview!.card.outcome.isNotEmpty ||
                                state.preview!.rareKeys.isNotEmpty ||
                                state.leftOut.isNotEmpty
                          ? 'On: colleagues see how the case ended.'
                          : 'No outcome recorded yet',
                    ),
                    key: const ValueKey('share-outcome-note'),
                    style: type.small.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              label: context.tr('Show the outcome too'),
              child: Switch(
                key: const ValueKey('share-outcome'),
                value: state.choice.includeOutcome,
                onChanged: state.busy || state.posting
                    ? null
                    : (v) => unawaited(_cubit.setIncludeOutcome(v)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The post exactly as readers get it, then the doctor's confirmation.
  Widget _review(BuildContext context, ShareCaseState state) {
    final c = context.nl;
    final type = context.nlType;
    return ValueListenableBuilder(
      valueListenable: _text,
      builder: (context, _, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.cardChanged) ...[
            NLNotice(
              key: const ValueKey('share-card-changed'),
              text: context.tr(
                'The case changed since you read it. This is the new version, please read it again.',
              ),
              icon: Icons.sync_problem_rounded,
            ),
            const SizedBox(height: 12),
          ],
          _Updating(
            busy: state.busy,
            child: _PostPreview(
              doctor: widget.doctor,
              home: widget.home,
              text: _content,
              mentions: _text.mentions,
              card: state.preview!.card,
            ),
          ),
          const SizedBox(height: 14),
          for (final (icon, note) in const [
            (
              Icons.public_rounded,
              'Everyone in the community reads your question. The case details show only to doctors with a verified syndicate card.',
            ),
            (
              Icons.badge_outlined,
              'Your name is on the post, so colleagues may guess the hospital.',
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 18, color: c.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.tr(note),
                      style: type.small.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          IgnorePointer(
            key: _confirmKey,
            ignoring: state.busy || state.posting || !_textFits,
            child: Opacity(
              opacity: state.busy || !_textFits ? .5 : 1,
              child: NLCheckbox(
                key: const ValueKey('share-confirm'),
                value: state.confirmed,
                onChanged: _cubit.setConfirmed,
                label: NLFieldLabel(
                  context.tr(
                    'I read the post above, and nothing in it identifies the patient.',
                  ),
                  required: true,
                  style: type.small.copyWith(color: c.text),
                ),
              ),
            ),
          ),
          if (state.problem case final problem?) ...[
            const SizedBox(height: 12),
            CaseProblem(problem: problem),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('share-post'),
            label: context.tr('Post to the community'),
            icon: Icons.send_rounded,
            arrow: false,
            loading: state.posting,
            loadingLabel: context.tr('Posting'),
            missing: [
              ..._missingText(context),
              if (!state.confirmed) context.tr('Your confirmation'),
            ],
            onMissing: _showMissing,
            onPressed:
                state.canPost && _textFits ? () => unawaited(_post()) : null,
          ),
          if (!_wide) ...[
            const SizedBox(height: 10),
            NLSecondaryButton(
              key: const ValueKey('share-edit'),
              label: context.tr('Edit'),
              leading: Icon(Icons.edit_outlined, size: 20, color: c.text),
              onPressed: state.posting ? null : () => _step(reviewing: false),
            ),
          ],
        ],
      ),
    );
  }
}

/// Dims what is about to be replaced.
class _Updating extends StatelessWidget {
  const _Updating({required this.busy, required this.child});

  final bool busy;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        ignoring: busy,
        child: AnimatedOpacity(
          duration: NewLookMetrics.reduceMotion(context)
              ? Duration.zero
              : NewLookMetrics.tap,
          opacity: busy ? .5 : 1,
          child: child,
        ),
      );
}

class _EpisodeChoice extends StatelessWidget {
  const _EpisodeChoice({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final chosen = context.nlSelected;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? chosen.fill : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          side: BorderSide(color: selected ? chosen.line : c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Text(
              name,
              style: context.nlType.small.copyWith(
                fontWeight: FontWeight.w600,
                color: c.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A few lines of free text with a count under it.
class _TextBox extends StatelessWidget {
  const _TextBox({
    super.key,
    required this.focusNode,
    required this.controller,
    required this.picker,
    required this.maxText,
    required this.readOnly,
    required this.failed,
    required this.onChanged,
  });

  final FocusNode focusNode;
  final TextEditingController controller;
  final MentionPicker? picker;
  final int maxText;
  final bool readOnly;
  final bool failed;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          borderSide: BorderSide(color: color),
        );
    final line = failed ? c.danger : c.fieldBorder;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final length = value.text.trim().runes.length;
        final tooLong = length > maxText;
        final tooShort = length < ShareCasePage.minText;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              label: context.tr('Your question to colleagues'),
              child: MentionKeys(
                picker: picker,
                child: TextField(
                  key: const ValueKey('share-text'),
                  controller: controller,
                  focusNode: focusNode,
                  readOnly: readOnly,
                  onChanged: onChanged,
                  minLines: 4,
                  maxLines: 12,
                  keyboardType: TextInputType.multiline,
                  textDirection: NLOwnText.directionOf(value.text),
                  style: type.body.copyWith(color: c.text),
                  cursorColor: c.accent,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: c.field,
                    hintText: context.tr(
                      'What do you want to ask about this case?',
                    ),
                    hintStyle: type.body.copyWith(color: c.muted),
                    contentPadding: const EdgeInsets.all(14),
                    border: border(line),
                    enabledBorder: border(line),
                    focusedBorder: border(failed ? c.danger : context.nlFocus),
                  ),
                ),
              ),
            ),
            if (picker case final picker?)
              MentionList(
                picker: picker,
                margin: const EdgeInsets.only(top: 8),
              ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: tooShort
                      ? Text(
                          context
                              .tr('Write at least {min} letters.')
                              .replaceAll('{min}', '${ShareCasePage.minText}'),
                          key: const ValueKey('share-too-short'),
                          style: type.small.copyWith(
                            color: length == 0 ? c.muted : c.danger,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(width: 12),
                Text(
                  '\u2066$length / $maxText\u2069',
                  style: type.small.copyWith(
                    color: tooLong ? c.danger : c.muted,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The post with the parts the community draws it with.
class _PostPreview extends StatelessWidget {
  const _PostPreview({
    required this.doctor,
    required this.home,
    required this.text,
    required this.mentions,
    required this.card,
  });

  final DoctorModel doctor;
  final HomeModelResponse home;
  final String text;
  final List<Mention> mentions;
  final CaseCard card;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final author = resolveDoctorForAvatar(doctor) ?? doctor;
    return NLCard(
      key: const ValueKey('share-preview'),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            children: [
              DoctorCircleAvatar(doctor: author, size: 40, primary: c.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  doctorDisplayName(author),
                  style: context.nlType.label.copyWith(color: c.text),
                ),
              ),
            ],
          ),
          if (text.isEmpty)
            Text(
              context.tr('Your question shows here.'),
              style: context.nlType.body.copyWith(color: c.muted),
            )
          else
            // Drawn as in the feed (hashtags, bold, links), not for tapping.
            IgnorePointer(
              child: HashtagText(
                content: text,
                mentions: mentions,
                currentDoctorModel: doctor,
                homeDataModel: home,
                disableTrimLines: true,
              ),
            ),
          CaseCardView(card: card),
        ],
      ),
    );
  }
}
