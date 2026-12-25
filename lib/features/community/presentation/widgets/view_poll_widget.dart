import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/poll_voters/presentation/cubit/poll_voters_cubit.dart';
import 'package:egy_akin/features/poll_voters/presentation/pages/poll_voters_screen.dart';
import 'package:egy_akin/features/poll_voters/presentation/widgets/desktop/desktop_poll_voters.dart';
import 'package:egy_akin/features/v4_cases/presentation/widgets/case_parts.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';

import '../../../../exports.dart';
import '../../data/polls_api.dart';
import '../poll_rules.dart';
import '../poll_votes.dart';
import 'poll_option_tile.dart';

/// The poll of a post. The same card in the feed, a search, the saved posts,
/// a doctor's posts, a group and the post's own page: it votes and adds
/// choices by itself, and what is chosen is always the server's answer.
class ViewPollWidget extends StatefulWidget {
  const ViewPollWidget({
    super.key,
    required this.feed,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.whole = false,
    this.api,
  });

  /// Draws nothing for a post without a poll.
  final PostCommunityModel feed;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;

  /// The post's own page shows every choice.
  final bool whole;
  final PollsApi? api;

  @override
  State<ViewPollWidget> createState() => _ViewPollWidgetState();
}

class _ViewPollWidgetState extends State<ViewPollWidget> {
  final TextEditingController _newOption = TextEditingController();
  bool _adding = false;
  late bool _all = widget.whole;

  /// Why the last vote or choice was not saved.
  PatientApiException? _voteProblem;
  String? _addProblem;

  PollsApi get _api => widget.api ?? sl<PollsApi>();
  int get _doctorId => widget.currentDoctorModel.id ?? 0;

  /// Whoever can't see the case can't vote on it.
  bool get _locked => widget.feed.casePost?.locked ?? false;

  @override
  void initState() {
    super.initState();
    _newOption.addListener(_clearAddProblem);
  }

  @override
  void didUpdateWidget(ViewPollWidget old) {
    super.didUpdateWidget(old);
    if (old.feed.poll?.id != widget.feed.poll?.id) {
      _newOption.clear();
      _voteProblem = null;
      _all = widget.whole;
    }
  }

  @override
  void dispose() {
    _newOption.dispose();
    super.dispose();
  }

  void _clearAddProblem() {
    if (_addProblem != null) setState(() => _addProblem = null);
  }

  Future<bool> _ensurePermission(
    AppPermissions permission,
    String deniedMessage,
  ) async {
    final hasPermission = await PermissionHelper.hasPermission(permission);
    if (hasPermission) return true;
    if (!mounted) return false;
    showCustomDialog(
      context: context,
      title: context.tr(AppStrings.attention),
      description: context.tr(deniedMessage),
      coloredButtonText: context.tr(AppStrings.ok),
      coloredButtonOnTap: () => Navigator.of(context).pop(),
      isNoColorShow: false,
    );
    return false;
  }

  Future<void> _vote(PollModelResponse poll, int optionId, bool voted) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final allowed = await _ensurePermission(
      AppPermissions.votePoll,
      AppStrings.youDontHavePermissionToVoteInPolls,
    );
    if (!allowed || !mounted) return;
    setState(() => _voteProblem = null);
    try {
      await PollVotes.vote(
        _api,
        doctorId: _doctorId,
        poll: poll,
        optionId: optionId,
        voted: voted,
      );
    } on PatientApiException catch (e) {
      if (mounted) setState(() => _voteProblem = e);
    }
  }

  Future<void> _addOption(PollModelResponse poll) async {
    final text = _newOption.text.trim();
    if (text.isEmpty || _adding) return;
    if (PollRules.has([
      for (final o in poll.options ?? const <PollOptionsModelResponse>[])
        o.optionText ?? '',
    ], text)) {
      setState(() => _addProblem = context.tr(PollRules.alreadyThere));
      return;
    }
    setState(() => _adding = true);
    try {
      final allowed = await _ensurePermission(
        AppPermissions.addPollOption,
        AppStrings.youDontHavePermissionToAddPollOptions,
      );
      if (!allowed || !mounted) return;
      if (!await Agreements.ensure(context, Agreement.communityRules) ||
          !mounted) {
        return;
      }
      await PollVotes.addOption(
        _api,
        doctorId: _doctorId,
        pollId: poll.id!,
        text: text,
      );
      if (mounted) _newOption.clear();
    } on PatientApiException catch (e) {
      // The text stays, so it can be changed and sent again.
      if (mounted) setState(() => _addProblem = caseProblemText(context, e));
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _openVoters(PollModelResponse poll, int optionId) async {
    final allowed = await _ensurePermission(
      AppPermissions.viewPollVoters,
      AppStrings.youDontHavePermissionToViewPollVoters,
    );
    if (!allowed || !mounted) return;

    Widget voters(BuildContext context) {
      return BlocProvider(
        create: (context) => PollVotersCubit(sl()),
        child: PollVotersScreen(
          pollId: '${poll.id}',
          optionId: '$optionId',
          currentDoctorModel: widget.currentDoctorModel,
          homeDataModel: widget.homeDataModel,
        ),
      );
    }

    if (context.isDesktopLayout) {
      showAppDialog<void>(
        context: context,
        width: DesktopPollVoters.dialogWidth,
        builder: voters,
      );
      return;
    }
    showCustomBottomSheet(context: context, builder: voters);
  }

  @override
  Widget build(BuildContext context) {
    final loaded = widget.feed.poll;
    if (loaded?.id == null) return const SizedBox.shrink();
    return NewLookTheme(
      child: ValueListenableBuilder(
        valueListenable: PollVotes.changes,
        builder: (context, _, _) =>
            _card(context, PollVotes.latest(_doctorId, loaded!)),
      ),
    );
  }

  Widget _card(BuildContext context, PollModelResponse poll) {
    final c = context.nl;
    final small = context.nlType.small;
    final options = [
      for (final o in poll.options ?? const <PollOptionsModelResponse>[])
        if (o.id != null) o,
    ];
    final many = poll.allowMultipleChoice ?? false;
    final names = poll.showNames ?? false;
    final voters = poll.votersCount ?? 0;
    final shown = _all
        ? options
        : options.take(PollRules.maxOptions).toList();
    return Padding(
      key: ValueKey('poll-${poll.id}'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.how_to_vote_outlined, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr(AppStrings.poll),
                  style: small.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
              ),
            ],
          ),
          if (poll.question case final question? when question.isNotEmpty) ...[
            const SizedBox(height: 8),
            NLOwnText(
              question,
              style: context.nlType.label.copyWith(color: c.text),
            ),
          ],
          const SizedBox(height: 6),
          _Line(
            key: const ValueKey('poll-privacy'),
            icon: names ? Icons.visibility_outlined : Icons.lock_outline,
            text: [
              context.tr(names ? PollRules.namesShow : PollRules.secret),
              if (many) context.tr('You can choose more than one.'),
            ].join(' '),
          ),
          const SizedBox(height: 10),
          for (final option in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: PollOptionTile(
                      key: ValueKey('poll-option-${option.id}'),
                      text: option.optionText ?? '',
                      isMine: option.isVoted ?? false,
                      share: voters > 0
                          ? (option.votesCount ?? 0) / voters
                          : 0,
                      multiple: many,
                      alwaysMark: true,
                      onTap: _locked
                          ? null
                          : () => unawaited(
                              _vote(
                                poll,
                                option.id!,
                                !(option.isVoted ?? false),
                              ),
                            ),
                    ),
                  ),
                  if (names && (option.votesCount ?? 0) > 0)
                    IconButton(
                      key: ValueKey('poll-voters-${option.id}'),
                      tooltip: context.tr('See who chose this'),
                      icon: Icon(Icons.people_alt_outlined, color: c.accent),
                      onPressed: () =>
                          unawaited(_openVoters(poll, option.id!)),
                    ),
                ],
              ),
            ),
          if (options.length > shown.length)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: const ValueKey('poll-more'),
                label:
                    '${context.tr(AppStrings.seeMore)} '
                    '(+${options.length - shown.length})',
                onTap: () => setState(() => _all = true),
              ),
            ),
          if (_voteProblem case final problem?)
            NLFieldMessage(text: caseProblemText(context, problem)),
          if (_locked)
            _Line(
              key: const ValueKey('poll-locked'),
              icon: Icons.lock_outline,
              text: context.tr(PollRules.locked),
            ),
          Text(
            pollVotersText(context, voters),
            key: const ValueKey('poll-count'),
            style: small.copyWith(color: c.muted),
          ),
          if ((poll.allowAddOptions ?? false) && !_locked) ...[
            const SizedBox(height: 10),
            _AddOptionRow(
              isDark: context.nl.isDark,
              primary: HomeDashboardColors.primary(context.nl.isDark),
              controller: _newOption,
              isAdding: _adding,
              maxLength: PollRules.maxOptionLength,
              onAdd: () => unawaited(_addOption(poll)),
            ),
            if (_addProblem case final problem?)
              NLFieldMessage(
                key: const ValueKey('poll-add-problem'),
                text: problem,
              ),
          ],
        ],
      ),
    );
  }
}

/// "1 doctor voted".
String pollVotersText(BuildContext context, int voters) => switch (voters) {
  0 => context.tr('No votes yet'),
  1 => context.tr('1 doctor voted'),
  2 => context.tr('2 doctors voted'),
  _ => context.trCount('{count} doctors voted', voters),
};

class _Line extends StatelessWidget {
  const _Line({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 16, color: context.nl.muted),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: context.nlType.small.copyWith(color: context.nl.muted),
          ),
        ),
      ],
    ),
  );
}

class _AddOptionRow extends StatefulWidget {
  final bool isDark;
  final Color primary;
  final TextEditingController controller;
  final bool isAdding;
  final int maxLength;
  final VoidCallback onAdd;

  const _AddOptionRow({
    required this.isDark,
    required this.primary,
    required this.controller,
    required this.isAdding,
    required this.maxLength,
    required this.onAdd,
  });

  @override
  State<_AddOptionRow> createState() => _AddOptionRowState();
}

class _AddOptionRowState extends State<_AddOptionRow>
    with WidgetsBindingObserver {
  late final FocusNode _focusNode;
  bool _focused = false;
  bool _didScrollForFocus = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focusNode = FocusNode()
      ..addListener(() {
        if (!mounted) return;
        final focused = _focusNode.hasFocus;
        setState(() => _focused = focused);
        if (focused) {
          try {
            ShowSingleFeedCubit.get(context).commentFocusNode.unfocus();
          } catch (_) {}
          _didScrollForFocus = false;
          _scrollAfterKeyboardOpens();
        } else {
          _didScrollForFocus = false;
        }
      });
  }

  @override
  void didChangeMetrics() {
    // Fallback if focus fired before keyboard inset existed.
    if (_focused && !_didScrollForFocus) {
      _scrollAfterKeyboardOpens();
    }
  }

  Future<void> _scrollAfterKeyboardOpens() async {
    // Keyboard open animation is ~250–300ms; wait for final inset once.
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted || !_focused || _didScrollForFocus) return;
    if (MediaQuery.viewInsetsOf(context).bottom <= 0) return;
    _didScrollForFocus = true;
    // Layout spacer/padding with final keyboard height, then scroll.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_focused) return;
    await _scrollFieldAboveKeyboard();
  }

  Future<void> _scrollFieldAboveKeyboard() async {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    if (keyboard <= 0) return;

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final scrollableState = Scrollable.maybeOf(context);
    if (scrollableState == null) return;
    final position = scrollableState.position;
    if (!position.hasPixels) return;

    // Ensure comment composer doesn't steal focus / rise with keyboard.
    try {
      final feedCubit = ShowSingleFeedCubit.get(context);
      if (feedCubit.commentFocusNode.hasFocus) {
        feedCubit.commentFocusNode.unfocus();
      }
    } catch (_) {}

    final fieldTop = renderObject.localToGlobal(Offset.zero).dy;
    final fieldBottom = fieldTop + renderObject.size.height;
    // Comment bar stays behind the keyboard while this field is focused.
    final desiredBottom = media.size.height - keyboard - 12;
    final delta = fieldBottom - desiredBottom;
    if (delta <= 1) return;

    final target = (position.pixels + delta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    await position.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.primary;
    final isDark = widget.isDark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      height: 48.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _focused
              ? [
                  primary.withOpacity(isDark ? 0.22 : 0.12),
                  primary.withOpacity(isDark ? 0.1 : 0.05),
                ]
              : [
                  isDark
                      ? Colors.white.withOpacity(0.06)
                      : const Color(0xFFF6F2EA),
                  isDark
                      ? Colors.white.withOpacity(0.03)
                      : const Color(0xFFF6F2EA),
                ],
        ),
        border: Border.all(
          color: _focused
              ? primary
              : primary.withOpacity(isDark ? 0.32 : 0.2),
          width: _focused ? 1.5 : 1,
        ),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: primary.withOpacity(0.16),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ]
            : [
                BoxShadow(
                  color: primary.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: 8.w),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 30.r,
            height: 30.r,
            decoration: BoxDecoration(
              color: primary.withOpacity(_focused ? 0.2 : 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.add_rounded,
              size: 18.sp,
              color: primary,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Theme(
              data: Theme.of(context).copyWith(
                inputDecorationTheme: const InputDecorationTheme(
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  isDense: true,
                ),
              ),
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                maxLength: widget.maxLength,
                textAlign: TextAlign.start,
                textAlignVertical: TextAlignVertical.center,
                textInputAction: TextInputAction.done,
                scrollPadding: EdgeInsets.zero,
                onTapOutside: (_) {
                  FocusManager.instance.primaryFocus?.unfocus();
                },
                onSubmitted: (_) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  widget.onAdd();
                },
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  fontFamily: 'IBMPlexSansArabic',
                  color: HomeDashboardColors.title(isDark),
                ),
                decoration: InputDecoration(
                  filled: false,
                  isDense: true,
                  counterText: '',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  hintText: context.tr(AppStrings.addANewOption),
                  hintStyle: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                    color: HomeDashboardColors.subtitle(isDark),
                  ),
                  contentPadding: EdgeInsets.symmetric(vertical: 14.h),
                ),
              ),
            ),
          ),
          SizedBox(width: 6.w),
          Material(
            color: Colors.transparent,
            child: Semantics(
              button: true,
              label: context.tr('Send'),
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: widget.controller,
                builder: (context, value, button) => Opacity(
                  opacity: value.text.trim().isEmpty && !widget.isAdding
                      ? 0.35
                      : 1,
                  child: IgnorePointer(
                    ignoring: value.text.trim().isEmpty,
                    child: button,
                  ),
                ),
                child: InkWell(
              onTap: widget.isAdding
                  ? null
                  : () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      widget.onAdd();
                    },
              borderRadius: BorderRadius.circular(12.r),
              child: Ink(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppColors.brandGradientColors(context),
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: widget.isAdding
                        ? SizedBox(
                            key: const ValueKey('loading'),
                            width: 14.r,
                            height: 14.r,
                            child: const CircularProgressIndicator(
                              strokeWidth: 1.8,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            Icons.arrow_upward_rounded,
                            key: const ValueKey('send'),
                            color: Colors.white,
                            size: 18.sp,
                          ),
                  ),
                ),
              ),
                ),
              ),
            ),
          ),
          SizedBox(width: 6.w),
        ],
      ),
    );
  }
}
