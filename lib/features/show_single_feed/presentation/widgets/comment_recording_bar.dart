import 'dart:io';

import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/services/chat_voice_playback_coordinator.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_recorder.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';

/// Records a voice note in the comment bar. Stop hands the file over for a
/// preview; [finish] is what Send calls while the bar is still recording.
class CommentRecordingBar extends StatefulWidget {
  const CommentRecordingBar({
    super.key,
    required this.recorder,
    required this.isDark,
    required this.onReady,
    required this.onCancel,
    required this.onProblem,
  });

  final AiRecorder Function() recorder;
  final bool isDark;
  final ValueChanged<VoiceNoteDraft> onReady;
  final VoidCallback onCancel;
  final ValueChanged<String> onProblem;

  @override
  State<CommentRecordingBar> createState() => CommentRecordingBarState();
}

class CommentRecordingBarState extends State<CommentRecordingBar> {
  late final AiRecorder _recorder = widget.recorder();
  final _watch = Stopwatch();
  Timer? _tick;
  Timer? _end;
  StreamSubscription<bool>? _pausedSub;
  AppLifecycleListener? _lifecycle;
  bool _paused = false;
  bool _stopping = false;
  bool _handed = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _lifecycle = AppLifecycleListener(
        onHide: () {
          if (!_paused && !_stopping) unawaited(_togglePause());
        },
      );
    }
    unawaited(_start());
  }

  Future<void> _start() async {
    await ChatVoicePlaybackCoordinator.instance.stopActive();
    if (!mounted) return;
    String? problem;
    try {
      if (!await _recorder.start()) {
        problem = kIsWeb
            ? 'The microphone is closed for this site. Press the lock beside the address, allow the microphone, then try again.'
            : 'The microphone is closed for this app. Open the phone settings, then EGYAKIN, allow the microphone, then try again.';
      }
    } catch (_) {
      problem =
          'The recording could not start. Close other apps that use the microphone, then try again.';
    }
    if (!mounted) return;
    if (problem != null) {
      widget.onProblem(problem);
      return;
    }
    _watch
      ..reset()
      ..start();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _pausedSub = _recorder.paused.listen((paused) {
      if (mounted && !_stopping && paused != _paused) _showPaused(paused);
    });
    _countDown();
    setState(() {});
  }

  Future<void> _togglePause() async {
    try {
      _paused ? await _recorder.resume() : await _recorder.pause();
    } catch (_) {
      return;
    }
    if (!mounted || _stopping) return;
    _showPaused(!_paused);
  }

  void _showPaused(bool paused) {
    paused ? _watch.stop() : _watch.start();
    setState(() => _paused = paused);
    _countDown();
  }

  /// Stops at the limit, counting only what was recorded.
  void _countDown() {
    _end?.cancel();
    if (_paused) return;
    _end = Timer(
      VoiceNoteLimits.length - _watch.elapsed,
      () => unawaited(finish()),
    );
  }

  /// Stops and returns the recording, or null when nothing usable was kept.
  Future<VoiceNoteDraft?> finish() async {
    if (_stopping) return null;
    _stopping = true;
    _end?.cancel();
    _watch.stop();
    final length = _watch.elapsed;
    File? file;
    try {
      file = await _recorder.stop();
    } catch (_) {
      file = null;
    }
    if (file == null) {
      if (mounted) widget.onCancel();
      return null;
    }
    _handed = true;
    final draft = VoiceNoteDraft(file, length);
    if (!mounted) {
      // The page was closed meanwhile: nobody is left to send it.
      unawaited(draft.discard());
      return null;
    }
    widget.onReady(draft);
    return draft;
  }

  Future<void> _discard() async {
    if (_stopping) return;
    _stopping = true;
    _end?.cancel();
    try {
      final file = await _recorder.stop();
      if (file != null) unawaited(deleteTempCopies([file]));
    } catch (_) {}
    if (mounted) widget.onCancel();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _end?.cancel();
    unawaited(_pausedSub?.cancel());
    _lifecycle?.dispose();
    if (!_handed && !_stopping) {
      unawaited(
        _recorder.stop().then((file) {
          if (file != null) deleteTempCopies([file]);
        }),
      );
    }
    unawaited(_recorder.dispose());
    super.dispose();
  }

  String get _clock {
    final seconds = _watch.elapsed.inSeconds.clamp(
      0,
      VoiceNoteLimits.length.inSeconds,
    );
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.isDark ? AppColors.darkAccent : AppColors.accent;
    return Row(
      key: const ValueKey('comment-recording'),
      children: [
        IconButton(
          key: const ValueKey('comment-record-delete'),
          tooltip: context.tr('Delete'),
          onPressed: _stopping ? null : _discard,
          icon: const Icon(Icons.delete_outline_rounded),
          color: HomeDashboardColors.danger,
        ),
        Text(
          _clock,
          key: const ValueKey('comment-record-time'),
          style: TextStyle(
            fontFamily: 'IBMPlexSans',
            fontFeatures: const [FontFeature.tabularFigures()],
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: HomeDashboardColors.title(widget.isDark),
          ),
        ),
        IconButton(
          key: const ValueKey('comment-record-pause'),
          tooltip: context.tr(_paused ? 'Continue' : 'Pause'),
          onPressed: _stopping ? null : _togglePause,
          icon: Icon(_paused ? Icons.mic_none_rounded : Icons.pause_rounded),
          color: primary,
        ),
        const Spacer(),
        IconButton(
          key: const ValueKey('comment-record-stop'),
          tooltip: context.tr('Stop'),
          onPressed: _stopping ? null : () => unawaited(finish()),
          icon: const Icon(Icons.stop_rounded),
          color: primary,
        ),
      ],
    );
  }
}

/// The recording just stopped: listen, throw it away, or send it.
class CommentVoicePreview extends StatelessWidget {
  const CommentVoicePreview({
    super.key,
    required this.draft,
    required this.onDiscard,
  });

  final VoiceNoteDraft draft;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) => Row(
    key: const ValueKey('comment-voice-preview'),
    children: [
      IconButton(
        key: const ValueKey('comment-record-delete'),
        tooltip: context.tr('Delete'),
        onPressed: onDiscard,
        icon: const Icon(Icons.delete_outline_rounded),
        color: HomeDashboardColors.danger,
      ),
      Expanded(child: VoiceNotePlayer(draft: draft)),
    ],
  );
}
