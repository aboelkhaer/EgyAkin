import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../exports.dart';
import '../../v4_ai/data/ai_api.dart' show AiRefusal;
import '../../v4_ai/presentation/ai_credits_widgets.dart' show AiRefusalCard;
import '../../v4_files/presentation/file_error_text.dart';
import '../data/ai_activity.dart';
import '../data/ai_draft_api.dart';
import '../data/ai_inputs.dart';
import '../data/pending_ai_draft.dart';
import '../domain/ai_draft.dart';
import 'ai_draft_review_cubit.dart';
import 'ai_draft_review_page.dart' show AiFullPage, aiFootDecoration;
import 'ai_price_line.dart';
import 'nothing_found.dart';
import 'recording_panel.dart';

/// Guided discharge (spec 4.3): the decision and outcome prompts as a
/// checklist while the doctor records once. The doctor ticks what was said;
/// the time and Stop stay at the foot of the page. Pops the new draft.
class GuidedDischargePage extends StatefulWidget {
  const GuidedDischargePage({
    super.key,
    required this.api,
    required this.patientId,
    required this.recorder,
    this.episodeId,
    this.sectionId,
    this.store,
    this.activity,
    this.track = _noTrack,
    this.deleteCopies = deleteTempCopies,
  });

  final AiDraftApi api;
  final String patientId;
  final String? episodeId;
  final String? sectionId;
  final AiRecorder Function() recorder;
  final PendingAiDraftStore? store;
  final AiActivity? activity;
  final AiTrack track;
  final Future<void> Function(Iterable<File> files) deleteCopies;

  @override
  State<GuidedDischargePage> createState() => _GuidedDischargePageState();
}

void _noTrack(String event, Map<String, Object> props) {}

enum _G { loading, failed, ready, recording, sending, sendFailed, nothing }

class _GuidedDischargePageState extends State<GuidedDischargePage> {
  _G _state = _G.loading;
  List<GuidedPrompt> _prompts = const [];
  final Set<int> _ticked = {};
  File? _audio;
  bool _busy = false;
  Object? _error;

  /// What this recording takes; null until the server said it.
  AiNextPrice? _next;

  /// The answer that found nothing, until the doctor decides.
  AiDraft? _nothing;

  @override
  void initState() {
    super.initState();
    _load();
    unawaited(_readPrice());
  }

  Future<void> _readPrice() async {
    try {
      final queue = await widget.api.waiting(
        widget.patientId,
        episodeId: widget.episodeId,
      );
      if (mounted) setState(() => _next = queue.next);
    } catch (_) {
      // The price is then not shown.
    }
  }

  Future<void> _load() async {
    setState(() => _state = _G.loading);
    try {
      final list = await widget.api.guided(
        widget.patientId,
        sectionId: widget.sectionId,
        episodeId: widget.episodeId,
      );
      if (mounted) {
        setState(() {
          _prompts = list;
          _state = _G.ready;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _state = _G.failed);
    }
  }

  @override
  void dispose() {
    _dropNothing();
    if (!_busy) unawaited(widget.deleteCopies([?_audio]));
    super.dispose();
  }

  /// A draft with nothing in it is not left behind on the server.
  void _dropNothing() {
    final draft = _nothing;
    _nothing = null;
    if (draft == null) return;
    unawaited(
      widget.api.discard(widget.patientId, draft.id).catchError((_) {}),
    );
  }

  Future<void> _send(File audio) async {
    if (_busy) return;
    _busy = true;
    _dropNothing();
    final activity = widget.activity?..started();
    Object? unseen;
    final previous = _audio;
    if (previous != null && previous.path != audio.path) {
      unawaited(widget.deleteCopies([previous]));
    }
    _audio = audio;
    setState(() {
      _state = _G.sending;
      _error = null;
    });
    widget.track('guided_discharge_used', {'questions_ticked': _ticked.length});
    final sections = {
      for (final p in _prompts) ?p.sectionId,
      ?widget.sectionId,
    }.toList();
    final store = widget.store ?? const PrefsPendingAiDraftStore();
    try {
      final draft = await widget.api.create(
        widget.patientId,
        AiDraftInput(
          audio: audio,
          guided: true,
          episodeId: widget.episodeId,
          sectionIds: sections,
          language: context.currentLocale?.languageCode,
        ),
      );
      if (mounted && draft.foundNothing) {
        setState(() {
          _nothing = draft;
          _state = _G.nothing;
        });
        return;
      }
      await store.write(widget.patientId, draft.id);
      if (mounted) Navigator.of(context).pop(draft);
    } catch (e) {
      if (!mounted) {
        unseen = e;
        return;
      }
      setState(() {
        _state = _G.sendFailed;
        _error = e;
      });
    } finally {
      _busy = false;
      activity?.finished(unseenFailure: unseen);
      if (!mounted) unawaited(widget.deleteCopies([audio]));
    }
  }

  void _record() {
    _dropNothing();
    setState(() {
      _error = null;
      _state = _G.recording;
    });
  }

  @override
  Widget build(BuildContext context) {
    final body = switch (_state) {
      _G.loading => const Align(
        alignment: Alignment.topCenter,
        child: NLSkeleton(kind: NLSkeletonKind.rows),
      ),
      _G.failed => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          NLNotice(
            key: const ValueKey('guided-failed'),
            kind: NLNoticeKind.warning,
            text: context.tr("Couldn't load. Try again."),
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('guided-retry'),
            icon: Icons.refresh_rounded,
            label: context.tr('Try again'),
            onPressed: _load,
          ),
        ],
      ),
      _G.nothing => ListView(
        key: const ValueKey('guided-nothing'),
        padding: const EdgeInsets.all(16),
        children: [
          NothingFound(
            draft: _nothing!,
            canKeepFiles: false,
            onKeepFiles: () {},
            onSendAgain: () => _send(_audio!),
            onChange: _record,
            changeLabel: 'Record again',
            changeIcon: Icons.mic_none_rounded,
          ),
        ],
      ),
      _ => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              key: const ValueKey('guided-checklist'),
              padding: const EdgeInsets.all(16),
              children: _checklist(context),
            ),
          ),
          _foot(context),
        ],
      ),
    };
    return AiFullPage(
      title: context.tr('Guided discharge'),
      desktopMaxWidth: ContentWidth.reading,
      child: body,
    );
  }

  /// The points, one card for each section of the form.
  List<Widget> _checklist(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    if (_prompts.isEmpty) return const [];
    final groups = <String?, List<int>>{};
    for (final (i, p) in _prompts.indexed) {
      groups.putIfAbsent(p.sectionId, () => []).add(i);
    }
    final phone = !context.isDesktopLayout;
    final intro = [
      Text(
        context.tr('Say these in one recording'),
        style: type.label.copyWith(
          color: c.text,
          fontWeight: phone ? FontWeight.w700 : null,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        context.tr('Tap a point once you have said it.'),
        style: type.small.copyWith(color: c.muted),
      ),
    ];
    Widget count(List<int> points) {
      final text = Text(
        '${points.where(_ticked.contains).length}/${points.length}',
        textDirection: TextDirection.ltr,
        style: type.small.copyWith(
          color: phone ? c.accent : c.muted,
          fontWeight: phone ? FontWeight.w700 : null,
        ),
      );
      if (!phone) return text;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: c.accent.withValues(alpha: c.isDark ? .16 : .08),
          borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
        ),
        child: text,
      );
    }

    return [
      if (phone)
        Row(
          children: [
            const NLIconTile(Icons.mic_none_rounded, size: 44),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: intro,
              ),
            ),
          ],
        )
      else
        ...intro,
      for (final MapEntry(key: id, value: points) in groups.entries) ...[
        const SizedBox(height: 12),
        NLCard(
          key: ValueKey('guided-section-${id ?? 'medicines'}'),
          padding: EdgeInsets.all(phone ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (phone) ...[
                    NLIconTile(
                      id == null
                          ? Icons.medication_outlined
                          : Icons.checklist_rounded,
                      size: 32,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        _prompts[points.first].section ??
                            context.tr(id == null ? 'Medicines' : 'Section'),
                        style: type.label.copyWith(
                          color: c.text,
                          fontWeight: phone ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  count(points),
                ],
              ),
              SizedBox(height: phone ? 8 : 4),
              for (final i in points) _point(context, i),
            ],
          ),
        ),
      ],
    ];
  }

  Widget _point(BuildContext context, int i) {
    final c = context.nl;
    final on = _ticked.contains(i);
    final lang = context.currentLocale?.languageCode ?? 'en';
    return Semantics(
      checked: on,
      child: InkWell(
        key: ValueKey('guided-prompt-$i'),
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        onTap: () => setState(() => on ? _ticked.remove(i) : _ticked.add(i)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Icon(
                on
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 20,
                color: on ? c.success : c.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _prompts[i].textFor(lang),
                  style: context.nlType.body.copyWith(color: c.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Start, then the time and Stop, then what happens to the recording:
  /// always in sight, however long the list is.
  Widget _foot(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      key: const ValueKey('guided-foot'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: aiFootDecoration(context),
      child: switch (_state) {
        _G.recording => RecordingPanel(
          recorder: widget.recorder,
          onDone: (file, _) => _send(file),
          bar: true,
        ),
        _G.sending => Column(
          key: const ValueKey('guided-sending'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              color: c.accent,
              backgroundColor: c.segmentTrack,
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('The AI is reading…'),
              style: type.label.copyWith(color: c.text),
            ),
            Text(
              context.tr('You can leave. The draft is kept for you.'),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
        ),
        _G.sendFailed => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error case final AiRefusal refusal)
              AiRefusalCard(refusal: refusal)
            else ...[
              NLNotice(
                key: const ValueKey('guided-send-failed'),
                kind: NLNoticeKind.warning,
                text: fileErrorText(context, _error ?? ''),
              ),
              const SizedBox(height: 12),
              NLPrimaryButton(
                key: const ValueKey('guided-send-retry'),
                icon: Icons.refresh_rounded,
                label: context.tr('Send it again'),
                onPressed: _audio == null ? null : () => _send(_audio!),
              ),
            ],
            const SizedBox(height: 8),
            NLSecondaryButton(
              key: const ValueKey('guided-record-again'),
              icon: Icons.mic_none_rounded,
              label: context.tr('Record again'),
              onPressed: _record,
            ),
          ],
        ),
        _ => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AiPriceLine(next: _next),
            NLPrimaryButton(
              key: const ValueKey('guided-start'),
              icon: Icons.mic_none_rounded,
              label: context.tr('Start recording'),
              arrow: false,
              onPressed: _record,
            ),
          ],
        ),
      },
    );
  }
}
