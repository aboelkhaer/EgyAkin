import 'dart:async';

import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/services/kept_form.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_account/presentation/points_guide_sheet.dart';
import '../../../v4_doctor_profile/data/doctor_profile_api.dart';
import '../../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../data/challenge_api.dart';
import '../../data/challenge_models.dart';
import '../challenge_links.dart';
import '../widgets/challenge_parts.dart';
import '../widgets/challenge_quiz.dart';
import '../widgets/challenge_review.dart';
import '../widgets/leaderboard_view.dart';

/// This week's challenge: what it is, the questions once opened, then the
/// result with the explanations. The leaderboard is beside it on wide
/// windows and one tap away on phones.
class ChallengePage extends StatefulWidget {
  const ChallengePage({
    super.key,
    required this.api,
    required this.profiles,
    required this.links,
  });

  final ChallengeApi api;
  final DoctorProfileApi profiles;
  final ChallengeLinks links;

  @override
  State<ChallengePage> createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage> {
  static const _twoColumns = 860.0;

  /// Answers chosen but not sent, by doctor and challenge: the clock goes on
  /// when the page is closed, so coming back must not start from zero.
  static final _unsent = <String, Map<int, int>>{};

  /// The same answers on this device, for when the app or the browser page
  /// is opened again.
  KeptForm? _kept;

  Challenge? _challenge;
  bool _loaded = false;
  Object? _loadError;

  /// Opening the questions, or sending the answers.
  bool _busy = false;
  String? _problem;

  String get _unsentKey => '${widget.links.doctor.id}-${_challenge?.id}';

  Map<int, int> get _answers => _unsent[_unsentKey] ?? const {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loaded = false;
      _loadError = null;
      _problem = null;
    });
    try {
      final challenge = await widget.api.current();
      await _bringBack(challenge);
      if (!mounted) return;
      setState(() {
        _challenge = challenge;
        _loaded = true;
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  Future<void> _bringBack(Challenge? challenge) async {
    if (challenge == null) return;
    final kept = _kept = KeptForm('challenge:${challenge.id}');
    final key = '${widget.links.doctor.id}-${challenge.id}';
    if (challenge.stage != ChallengeStage.started) {
      _unsent.remove(key);
      return kept.remove();
    }
    if (_unsent.containsKey(key)) return;
    final answers = <int, int>{};
    for (final e in (await kept.read() ?? const {}).entries) {
      final options = challenge.questions
          .where((q) => '${q.id}' == e.key)
          .firstOrNull
          ?.options;
      if (e.value case final int option
          when options != null && option >= 0 && option < options.length) {
        answers[int.parse(e.key)] = option;
      }
    }
    if (answers.isNotEmpty) _unsent[key] = answers;
  }

  @override
  void dispose() {
    unawaited(_kept?.flush());
    super.dispose();
  }

  Future<Challenge?> _run(Future<Challenge> Function() action) async {
    if (_busy) return null;
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      final challenge = await action();
      if (mounted) setState(() => _challenge = challenge);
      return challenge;
    } catch (e) {
      if (!mounted) return null;
      final text = challengeErrorText(context, e);
      if (e is PatientApiException && e.challengeChanged) {
        // The week ended, or it was answered on another device.
        showProfileSnack(context, text);
        await _load();
      } else {
        setState(() => _problem = text);
      }
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _start(Challenge challenge) async {
    if (await _run(() => widget.api.start(challenge.id)) != null) {
      unawaited(AppAnalytics.track('challenge_started'));
    }
  }

  Future<void> _send(Challenge challenge) async {
    final key = _unsentKey;
    final marked = await _run(() => widget.api.answer(challenge.id, _answers));
    final result = marked?.result;
    if (result == null) return;
    _unsent.remove(key);
    unawaited(_kept?.remove());
    unawaited(
      AppAnalytics.track('challenge_finished', {
        if (result.total > 0)
          'percent': (result.score * 100 / result.total).round(),
      }),
    );
  }

  void _answer(int question, int option) {
    setState(
      () => _unsent.putIfAbsent(_unsentKey, () => {})[question] = option,
    );
    _kept?.write({for (final e in _answers.entries) '${e.key}': e.value});
  }

  @override
  Widget build(BuildContext context) {
    final challenge = _challenge;
    final error = _loadError;
    final playing =
        _loaded &&
        challenge?.stage == ChallengeStage.started &&
        challenge!.questions.isNotEmpty;
    return NLPageScaffold(
      title: context.tr('Weekly challenge'),
      maxWidth: playing ? 720 : 1100,
      child: error != null
          ? ProfileLoadProblem(
              offline:
                  error is PatientApiException &&
                  error.failure == PatientApiFailure.offline,
              onRetry: _load,
            )
          : !_loaded
          ? const ProfileSkeleton(
              key: ValueKey('challenge-loading'),
              heights: [200, 160],
            )
          : playing
          ? ChallengeQuiz(
              questions: challenge.questions,
              answers: _answers,
              startedAt: challenge.startedAt,
              onAnswer: _answer,
              onSend: () => _send(challenge),
              sending: _busy,
              error: _problem,
            )
          : _withLeaderboard(
              challenge?.stage,
              challenge == null
                  ? _none(context)
                  : challenge.stage == ChallengeStage.finished
                  ? _result(context, challenge)
                  : _intro(context, challenge),
            ),
    );
  }

  Widget _withLeaderboard(ChallengeStage? stage, List<Widget> main) =>
      LayoutBuilder(
        builder: (context, box) {
          final column = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in main.indexed) ...[
                if (i > 0) const SizedBox(height: 16),
                child,
              ],
            ],
          );
          if (box.maxWidth < _twoColumns) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                main.first,
                const SizedBox(height: 16),
                NLSecondaryButton(
                  key: const ValueKey('challenge-leaderboard'),
                  label: context.tr('Leaderboard'),
                  leading: Icon(
                    Icons.leaderboard_outlined,
                    size: 20,
                    color: context.nl.text,
                  ),
                  onPressed: () => unawaited(widget.links.openLeaderboard()),
                ),
                for (final child in main.skip(1)) ...[
                  const SizedBox(height: 16),
                  child,
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: column),
              const SizedBox(width: 24),
              Expanded(
                flex: 2,
                child: LeaderboardView(
                  // My result changes it.
                  key: ValueKey('challenge-board-$stage'),
                  api: widget.api,
                  profiles: widget.profiles,
                  onOpenDoctor: widget.links.openDoctor,
                ),
              ),
            ],
          );
        },
      );

  // ── No challenge ──────────────────────────────────────────────────────────

  List<Widget> _none(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return [
      Padding(
        key: const ValueKey('challenge-none'),
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            Icon(Icons.emoji_events_outlined, size: 40, color: c.muted),
            const SizedBox(height: 12),
            Text(
              context.tr('No challenge this week'),
              textAlign: TextAlign.center,
              style: type.label.copyWith(fontSize: 17, color: c.text),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr('The next one will show here and in Community.'),
              textAlign: TextAlign.center,
              style: type.small.copyWith(color: c.muted),
            ),
          ],
        ),
      ),
    ];
  }

  // ── Before the questions ──────────────────────────────────────────────────

  Widget _panel(BuildContext context, Challenge challenge, Widget bottom) {
    final c = context.nl;
    final type = context.nlType;
    final lang = profileLanguage(context);
    return NLGridPanel(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: NLOwnText(
              challenge.titleFor(lang),
              style: type.heading2.copyWith(color: c.panelText),
            ),
          ),
          if (challenge.sourceNote != null) ...[
            const SizedBox(height: 4),
            NLOwnText(
              challenge.sourceNote!,
              style: type.small.copyWith(color: c.panelMuted),
            ),
          ],
          const SizedBox(height: 16),
          bottom,
        ],
      ),
    );
  }

  List<Widget> _intro(BuildContext context, Challenge challenge) {
    final c = context.nl;
    final type = context.nlType;
    final lastDay = challenge.lastDay;
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _panel(
            context,
            challenge,
            Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _PanelFact(
                  '${challenge.questionsCount}',
                  context.tr('Questions'),
                ),
                if (lastDay != null)
                  _PanelFact(
                    context.nlDates('d MMM').format(lastDay),
                    context.tr('Last day'),
                  ),
                if (challenge.players > 0)
                  _PanelFact(
                    '${challenge.players}',
                    context.tr('Doctors who finished'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final (icon, text) in [
            (
              Icons.timer_outlined,
              'The clock starts when you open the questions, and goes on if you leave.',
            ),
            (Icons.looks_one_outlined, 'You can send your answers only once.'),
            (Icons.star_outline_rounded, 'Each right answer is 1 point.'),
            (
              Icons.menu_book_outlined,
              'The right answers and why show after you send.',
            ),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 20, color: c.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.tr(text),
                      style: type.label.copyWith(
                        fontWeight: FontWeight.w400,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (_problem != null) ...[
            NLNotice(
              key: const ValueKey('challenge-start-problem'),
              icon: Icons.warning_amber_rounded,
              text: _problem!,
            ),
            const SizedBox(height: 8),
          ],
          const PointsGuideLink(),
          const SizedBox(height: 6),
          NLPrimaryButton(
            key: const ValueKey('challenge-start'),
            label: context.tr('Open the questions'),
            icon: Icons.arrow_forward_rounded,
            loading: _busy,
            onPressed: () => _start(challenge),
          ),
        ],
      ),
    ];
  }

  // ── After marking ─────────────────────────────────────────────────────────

  List<Widget> _result(BuildContext context, Challenge challenge) {
    final result = challenge.result;
    final source = challenge.sourceUrl;
    final questions = challenge.questions;
    return [
      _panel(
        context,
        challenge,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (result != null)
              Wrap(
                key: const ValueKey('challenge-result'),
                spacing: 24,
                runSpacing: 12,
                children: [
                  _PanelFact(
                    '${result.score}/${result.total}',
                    context.tr('Right answers'),
                  ),
                  _PanelFact(challengeTime(result.seconds), context.tr('Time')),
                  if (result.rank != null)
                    _PanelFact('${result.rank}', context.tr('Your place')),
                  if (result.points > 0)
                    _PanelFact('+${result.points}', context.tr('Points')),
                ],
              ),
            if (source != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: NLPanelPill(
                  key: const ValueKey('challenge-source'),
                  label: context.tr('Read the guide'),
                  icon: Icons.open_in_new_rounded,
                  onTap: () =>
                      widget.links.openSource(source, profileLanguage(context)),
                ),
              ),
            ],
          ],
        ),
      ),
      if (questions.any((q) => q.isEnglishIn(profileLanguage(context))))
        const QuestionsInEnglish(),
      for (final (i, question) in questions.indexed)
        ChallengeReviewCard(
          key: ValueKey('challenge-review-${question.id}'),
          question: question,
          number: i + 1,
          total: questions.length,
        ),
    ];
  }
}

/// A number over its name, on the dark panel.
class _PanelFact extends StatelessWidget {
  const _PanelFact(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: type.label.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: c.panelText,
            ),
          ),
          Text(
            label,
            style: type.small.copyWith(fontSize: 13, color: c.panelMuted),
          ),
        ],
      ),
    );
  }
}
