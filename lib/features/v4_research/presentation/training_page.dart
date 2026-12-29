import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../exports.dart';
import '../data/research_me_api.dart';
import 'video/training_video.dart';

typedef TrainingTrack = void Function(String event, Map<String, Object> props);

/// The training before the first case.
const kFirstCaseTraining = 'first_case';

/// Remembers a passed training on this device, so it is never shown twice.
abstract class TrainingDoneStore {
  bool isDone(String doctorId, String key);
  Future<void> markDone(String doctorId, String key);

  /// Forgets a stale "done" (the server still asks for the training).
  Future<void> clear(String doctorId, String key);
}

class PrefsTrainingDoneStore implements TrainingDoneStore {
  PrefsTrainingDoneStore(this._prefs);

  final SharedPreferences _prefs;

  static String _id(String doctorId, String key) =>
      'v4_training_done_${doctorId}_$key';

  @override
  bool isDone(String doctorId, String key) =>
      _prefs.getBool(_id(doctorId, key)) ?? false;

  @override
  Future<void> markDone(String doctorId, String key) =>
      _prefs.setBool(_id(doctorId, key), true);

  @override
  Future<void> clear(String doctorId, String key) =>
      _prefs.remove(_id(doctorId, key));
}

class MemoryTrainingDoneStore implements TrainingDoneStore {
  final done = <String>{};

  @override
  bool isDone(String doctorId, String key) => done.contains('$doctorId|$key');

  @override
  Future<void> markDone(String doctorId, String key) async =>
      done.add('$doctorId|$key');

  @override
  Future<void> clear(String doctorId, String key) async =>
      done.remove('$doctorId|$key');
}

/// The server refused a new case until [key] is done (403 with
/// `training`): forgets the local "done", then opens the training over
/// the current page so the form keeps what was typed. Returns true when
/// it was passed.
Future<bool> openRequiredTraining(
  BuildContext context, {
  required ResearchMeApi api,
  required String doctorId,
  String key = kFirstCaseTraining,
  TrainingDoneStore? store,
  TrainingTrack? track,
  WidgetBuilder? videoBuilder,
}) async {
  final done = store ?? PrefsTrainingDoneStore(sl<SharedPreferences>());
  final navigator = Navigator.of(context);
  await done.clear(doctorId, key);
  Training? t;
  try {
    t = await api.training(key);
  } catch (_) {
    return false;
  }
  if (t == null || t.questions.isEmpty) return false;
  final training = t;
  final passed = await navigator.push<bool>(
    MaterialPageRoute(
      builder: (page) => NewLookTheme(
        child: TrainingPage(
          training: training,
          api: api,
          track: track,
          videoBuilder: videoBuilder,
          onPassed: () async {
            await done.markDone(doctorId, key);
            if (page.mounted) Navigator.of(page).pop(true);
          },
        ),
      ),
    ),
  );
  return passed == true;
}

/// Shows the training before [child] once, when the server says it is
/// required (spec 5.10, off by setting until the content exists). Any
/// failure to read it lets the doctor through.
class TrainingGate extends StatefulWidget {
  const TrainingGate({
    super.key,
    required this.api,
    required this.doctorId,
    required this.child,
    this.trainingKey = kFirstCaseTraining,
    this.store,
    this.track,
    this.videoBuilder,
  });

  final ResearchMeApi api;
  final String doctorId;
  final String trainingKey;
  final Widget child;
  final TrainingDoneStore? store;
  final TrainingTrack? track;

  /// Tests: stands in for the web view.
  final WidgetBuilder? videoBuilder;

  @override
  State<TrainingGate> createState() => _TrainingGateState();
}

class _TrainingGateState extends State<TrainingGate> {
  late final TrainingDoneStore _store =
      widget.store ?? PrefsTrainingDoneStore(sl<SharedPreferences>());
  Training? _training;
  late bool _checking = !_store.isDone(widget.doctorId, widget.trainingKey);

  @override
  void initState() {
    super.initState();
    if (_checking) _check();
  }

  Future<void> _check() async {
    Training? t;
    try {
      t = await widget.api.training(widget.trainingKey);
    } catch (_) {
      t = null;
    }
    if (!mounted) return;
    if (t != null && t.completed) {
      unawaited(_store.markDone(widget.doctorId, widget.trainingKey));
    }
    setState(() {
      _checking = false;
      _training = t != null && t.required && t.questions.isNotEmpty ? t : null;
    });
  }

  Future<void> _passed() async {
    await _store.markDone(widget.doctorId, widget.trainingKey);
    if (mounted) setState(() => _training = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return NewLookTheme(
        child: Builder(
          builder: (context) => Scaffold(
            key: const ValueKey('training-checking'),
            backgroundColor: context.nl.background,
            body: SafeArea(
              child: Align(
                alignment: context.isDesktopLayout
                    ? AlignmentDirectional.topStart
                    : Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: const NLSkeleton(
                    kind: NLSkeletonKind.form,
                    padding: EdgeInsets.fromLTRB(20, 32, 20, 20),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final t = _training;
    if (t == null) return widget.child;
    return NewLookTheme(
      child: TrainingPage(
        training: t,
        api: widget.api,
        onPassed: _passed,
        track: widget.track,
        videoBuilder: widget.videoBuilder,
      ),
    );
  }
}

enum _Step { video, questions, result }

/// Video, then 3–5 questions one per screen, then the result: passed →
/// Continue; not passed → the right answers and Retry.
class TrainingPage extends StatefulWidget {
  const TrainingPage({
    super.key,
    required this.training,
    required this.api,
    required this.onPassed,
    this.track,
    this.videoBuilder,
  });

  final Training training;
  final ResearchMeApi api;
  final VoidCallback onPassed;
  final TrainingTrack? track;
  final WidgetBuilder? videoBuilder;

  @override
  State<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends State<TrainingPage> {
  _Step _step = _Step.video;
  int _index = 0;
  final Map<String, int> _answers = {};
  bool _sending = false;
  bool _sendFailed = false;
  TrainingResult? _result;

  List<TrainingQuestion> get _questions => widget.training.questions;

  void _track(String event, Map<String, Object> props) =>
      (widget.track ?? (e, p) => unawaited(AppAnalytics.track(e, p)))(
        event,
        props,
      );

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _sendFailed = false;
    });
    try {
      final r = await widget.api.answerTraining(widget.training.key, {
        ..._answers,
      });
      if (!mounted) return;
      if (r.passed) _track('training_completed', {'score': r.score});
      setState(() {
        _result = r;
        _step = _Step.result;
      });
    } catch (_) {
      if (mounted) setState(() => _sendFailed = true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _retry() => setState(() {
    _answers.clear();
    _index = 0;
    _result = null;
    _step = _Step.questions;
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.currentLocale?.languageCode ?? 'en';
    final title = widget.training.titleFor(lang);
    return NLPageScaffold(
      title: title.isEmpty ? context.tr('Before your first case') : title,
      maxWidth: 720,
      child: switch (_step) {
        _Step.video => _video(context),
        _Step.questions => _question(context, lang),
        _Step.result => _resultView(context, lang),
      },
    );
  }

  Widget _video(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final url = widget.training.videoUrl;
    final hasVideo = url != null && url.isNotEmpty;
    return Column(
      key: const ValueKey('training-video-step'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr(
            hasVideo
                ? 'A 2-minute video on how to fill a case, then a few questions.'
                : 'A few questions on how to fill a case.',
          ),
          style: type.body.copyWith(color: c.text),
        ),
        const SizedBox(height: 12),
        if (hasVideo)
          ClipRRect(
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            child: KeyedSubtree(
              key: const ValueKey('training-video'),
              child:
                  widget.videoBuilder?.call(context) ?? TrainingVideo(url: url),
            ),
          ),
        const SizedBox(height: 16),
        NLPrimaryButton(
          key: const ValueKey('training-start-questions'),
          label: context.tr('Continue'),
          icon: Icons.arrow_forward_rounded,
          onPressed: () => setState(() => _step = _Step.questions),
        ),
      ],
    );
  }

  Widget _question(BuildContext context, String lang) {
    final c = context.nl;
    final type = context.nlType;
    final q = _questions[_index];
    final picked = _answers[q.id];
    final last = _index == _questions.length - 1;
    final options = q.optionsFor(lang);
    return Column(
      key: ValueKey('training-question-$_index'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context
              .tr('Question {n} of {total}')
              .replaceAll('{n}', '${_index + 1}')
              .replaceAll('{total}', '${_questions.length}'),
          style: type.small.copyWith(color: c.muted),
        ),
        const SizedBox(height: 6),
        Text(q.textFor(lang), style: type.heading2.copyWith(color: c.text)),
        const SizedBox(height: 12),
        for (final (i, option) in options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _Option(
              key: ValueKey('training-option-$i'),
              label: option,
              selected: picked == i,
              onTap: () => setState(() => _answers[q.id] = i),
            ),
          ),
        if (_sendFailed) ...[
          const SizedBox(height: 4),
          NLNotice(
            key: const ValueKey('training-send-failed'),
            text: context.tr("Couldn't save. Try again."),
            kind: NLNoticeKind.warning,
            icon: Icons.warning_amber_rounded,
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            if (_index > 0) ...[
              Expanded(
                child: NLSecondaryButton(
                  key: const ValueKey('training-back'),
                  label: context.tr('Back'),
                  icon: Icons.arrow_back_rounded,
                  onPressed: () => setState(() => _index--),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: NLPrimaryButton(
                key: const ValueKey('training-next'),
                label: context.tr(last ? 'Check my answers' : 'Next'),
                icon: last
                    ? Icons.fact_check_outlined
                    : Icons.arrow_forward_rounded,
                loading: _sending,
                onPressed: picked == null || _sending
                    ? null
                    : last
                    ? _send
                    : () => setState(() => _index++),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _resultView(BuildContext context, String lang) {
    final c = context.nl;
    final type = context.nlType;
    final r = _result!;
    if (r.passed) {
      return Column(
        key: const ValueKey('training-passed'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            text: context.tr('Well done. You can add your first case now.'),
            kind: NLNoticeKind.success,
            icon: Icons.check_circle_outline_rounded,
          ),
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('training-continue'),
            label: context.tr('Continue'),
            icon: Icons.arrow_forward_rounded,
            onPressed: widget.onPassed,
          ),
        ],
      );
    }
    return Column(
      key: const ValueKey('training-not-passed'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLNotice(
          text: context.tr('Not yet. Here are the right answers.'),
          kind: NLNoticeKind.warning,
          icon: Icons.info_outline_rounded,
        ),
        const SizedBox(height: 12),
        for (final q in _questions)
          if (r.correct[q.id] case final right?
              when right >= 0 && right < q.options.length)
            Padding(
              key: ValueKey('training-right-${q.id}'),
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    q.textFor(lang),
                    style: type.body.copyWith(color: c.text),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    q.optionsFor(lang)[right],
                    style: type.body.copyWith(
                      color: c.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        const SizedBox(height: 8),
        NLPrimaryButton(
          key: const ValueKey('training-retry'),
          label: context.tr('Try again'),
          icon: Icons.refresh_rounded,
          onPressed: _retry,
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? context.nlSelected.fill : c.surface,
            border: Border.all(
              color: selected ? context.nlSelected.line : c.fieldBorder,
              width: selected ? 1.5 : 1,
            ),
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
          ),
          child: Row(
            children: [
              NLRadioMark(selected: selected, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label, style: type.body.copyWith(color: c.text)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
