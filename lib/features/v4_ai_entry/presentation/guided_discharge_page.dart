import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../data/ai_draft_api.dart';
import '../data/ai_inputs.dart';
import '../data/pending_ai_draft.dart';
import '../domain/ai_draft.dart';
import 'ai_draft_review_cubit.dart';
import 'ai_draft_review_page.dart' show AiFullPage;
import 'recording_panel.dart';

/// Guided discharge (spec 4.3): the decision and outcome prompts as a
/// checklist while the doctor records once. Pops the new draft.
class GuidedDischargePage extends StatefulWidget {
  const GuidedDischargePage({
    super.key,
    required this.api,
    required this.patientId,
    required this.recorder,
    this.episodeId,
    this.sectionId,
    this.store,
    this.track = _noTrack,
    this.deleteCopies = deleteTempCopies,
  });

  final AiDraftApi api;
  final String patientId;
  final String? episodeId;
  final String? sectionId;
  final AiRecorder Function() recorder;
  final PendingAiDraftStore? store;
  final AiTrack track;
  final Future<void> Function(Iterable<File> files) deleteCopies;

  @override
  State<GuidedDischargePage> createState() => _GuidedDischargePageState();
}

void _noTrack(String event, Map<String, Object> props) {}

enum _G { loading, failed, ready, recording, sending, sendFailed }

class _GuidedDischargePageState extends State<GuidedDischargePage> {
  _G _state = _G.loading;
  List<GuidedPrompt> _prompts = const [];
  final Set<int> _ticked = {};
  File? _audio;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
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
    if (!_busy) unawaited(widget.deleteCopies([?_audio]));
    super.dispose();
  }

  Future<void> _send(File audio) async {
    final previous = _audio;
    if (previous != null && previous.path != audio.path) {
      unawaited(widget.deleteCopies([previous]));
    }
    _audio = audio;
    _busy = true;
    // No partial transcript yet: every prompt is ticked at the end.
    setState(() {
      _ticked.addAll(List.generate(_prompts.length, (i) => i));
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
      await store.write(widget.patientId, draft.id);
      if (mounted) Navigator.of(context).pop(draft);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _G.sendFailed;
        _error = centersErrorText(context, e);
      });
    } finally {
      _busy = false;
      if (!mounted) unawaited(widget.deleteCopies([audio]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final checklist = NLCard(
      key: const ValueKey('guided-checklist'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Say these in one recording'),
            style: type.label.copyWith(color: c.text),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < _prompts.length; i++)
            Padding(
              key: ValueKey('guided-prompt-$i'),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    _ticked.contains(i)
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: _ticked.contains(i) ? c.success : c.muted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _prompts[i].textFor(lang),
                      style: type.body.copyWith(color: c.text),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    final Widget body = switch (_state) {
      _G.loading => const Center(child: CircularProgressIndicator()),
      _G.failed => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
      _G.ready => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_prompts.isNotEmpty) checklist,
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('guided-start'),
            icon: Icons.mic_none_rounded,
            label: context.tr('Start recording'),
            arrow: false,
            onPressed: () => setState(() => _state = _G.recording),
          ),
        ],
      ),
      _G.recording => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_prompts.isNotEmpty) checklist,
          const SizedBox(height: 16),
          RecordingPanel(recorder: widget.recorder, onDone: _send),
        ],
      ),
      _G.sending => Column(
        key: const ValueKey('guided-sending'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_prompts.isNotEmpty) checklist,
          const SizedBox(height: 16),
          LinearProgressIndicator(
            color: c.accent,
            backgroundColor: c.segmentTrack,
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('The AI is reading…'),
            style: type.label.copyWith(color: c.text),
          ),
        ],
      ),
      _G.sendFailed => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            key: const ValueKey('guided-send-failed'),
            kind: NLNoticeKind.warning,
            text:
                _error ??
                context.tr("Couldn't read this. Nothing was changed."),
          ),
          const SizedBox(height: 12),
          NLPrimaryButton(
            key: const ValueKey('guided-send-retry'),
            icon: Icons.refresh_rounded,
            label: context.tr('Try again'),
            onPressed: _audio == null ? null : () => _send(_audio!),
          ),
        ],
      ),
    };
    return AiFullPage(
      title: context.tr('Guided discharge'),
      desktopMaxWidth: ContentWidth.reading,
      child: ListView(padding: const EdgeInsets.all(16), children: [body]),
    );
  }
}
