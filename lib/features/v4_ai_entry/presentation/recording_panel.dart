import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../app/shared/widgets/leave_guard.dart';
import '../../../exports.dart';
import '../data/ai_inputs.dart';
import 'recording_playback.dart';

/// Timer, level bars, Pause and Stop (spec 4.1 Record, 4.3). Starts on open.
/// After Stop the doctor can listen, record again or send: [onDone] gets the
/// recording and its length on Send, and leaving before that asks first.
class RecordingPanel extends StatefulWidget {
  const RecordingPanel({
    super.key,
    required this.recorder,
    required this.onDone,
    this.onStarted,
    this.onPasteInstead,
    this.price,
    this.bar = false,
    this.limit,
    this.pauseInBackground = false,
    this.doneLabel = 'Send',
    this.doneIcon = Icons.send_rounded,
  });

  final AiRecorder Function() recorder;
  final void Function(File file, Duration length) onDone;
  final VoidCallback? onStarted;

  /// The way on where the microphone is refused; null hides it.
  final VoidCallback? onPasteInstead;

  /// What the reading takes, above Send.
  final Widget? price;

  /// One row that stays at the foot of a page: time, level and Stop.
  final bool bar;

  /// The recording stops by itself here; null has no end.
  final Duration? limit;

  /// The phone hears nothing while the app is behind another, so the
  /// recording waits for the doctor.
  final bool pauseInBackground;

  /// The button that hands the recording over.
  final String doneLabel;
  final IconData doneIcon;

  @override
  State<RecordingPanel> createState() => _RecordingPanelState();
}

enum _Rec { starting, recording, paused, recorded, denied, broken, empty }

class _RecordingPanelState extends State<RecordingPanel> {
  late final AiRecorder _recorder = widget.recorder();
  _Rec _state = _Rec.starting;
  final _watch = Stopwatch();
  Timer? _tick;
  StreamSubscription<double>? _levelSub;
  StreamSubscription<bool>? _pausedSub;
  Timer? _end;
  AppLifecycleListener? _lifecycle;
  final List<double> _levels = List.filled(24, 0.05, growable: true);
  bool _stopping = false;

  /// What was recorded, until it is sent or thrown away.
  File? _file;

  bool get _hasRecording => switch (_state) {
    _Rec.recording || _Rec.paused => true,
    _Rec.recorded => _file != null,
    _ => false,
  };

  @override
  void initState() {
    super.initState();
    if (widget.pauseInBackground && !kIsWeb) {
      _lifecycle = AppLifecycleListener(
        onHide: () {
          if (_state == _Rec.recording) unawaited(_togglePause());
        },
      );
    }
    _start();
  }

  Future<void> _start() async {
    _dropRecording();
    setState(() => _state = _Rec.starting);
    _Rec? problem;
    try {
      if (!await _recorder.start()) problem = _Rec.denied;
    } catch (_) {
      problem = _Rec.broken;
    }
    if (!mounted) return;
    if (problem != null) {
      setState(() => _state = problem!);
      return;
    }
    _watch
      ..reset()
      ..start();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _levelSub = _recorder.levels.listen((v) {
      if (!mounted) return;
      setState(() {
        _levels
          ..removeAt(0)
          ..add(v < 0.05 ? 0.05 : v);
      });
    });
    unawaited(_pausedSub?.cancel());
    _pausedSub = _recorder.paused.listen((paused) {
      final wasPaused = _state == _Rec.paused;
      final live = wasPaused || _state == _Rec.recording;
      if (mounted && live && !_stopping && paused != wasPaused) {
        _showPaused(paused);
      }
    });
    setState(() => _state = _Rec.recording);
    _countDown();
    widget.onStarted?.call();
  }

  Future<void> _togglePause() async {
    final pausing = _state == _Rec.recording;
    try {
      pausing ? await _recorder.pause() : await _recorder.resume();
    } catch (_) {
      return;
    }
    if (!mounted || _stopping) return;
    _showPaused(pausing);
  }

  void _showPaused(bool paused) {
    paused ? _watch.stop() : _watch.start();
    setState(() {
      _state = paused ? _Rec.paused : _Rec.recording;
      if (paused) _levels.fillRange(0, _levels.length, 0.05);
    });
    _countDown();
  }

  /// Stops at [RecordingPanel.limit], counting only what was recorded.
  void _countDown() {
    _end?.cancel();
    final limit = widget.limit;
    if (limit == null || _state != _Rec.recording) return;
    _end = Timer(limit - _watch.elapsed, () => unawaited(_stop()));
  }

  void _dropRecording() {
    final file = _file;
    _file = null;
    if (file != null) unawaited(deleteTempCopies([file]));
  }

  void _send() {
    final file = _file;
    if (file == null) return;
    _file = null;
    widget.onDone(file, _watch.elapsed);
  }

  Future<void> _stop() async {
    if (_stopping) return;
    _stopping = true;
    _watch.stop();
    _tick?.cancel();
    _end?.cancel();
    unawaited(_pausedSub?.cancel());
    _pausedSub = null;
    unawaited(_levelSub?.cancel());
    _levelSub = null;
    File? file;
    try {
      file = await _recorder.stop();
    } catch (_) {
      file = null;
    }
    _stopping = false;
    if (!mounted) {
      // Closed while it was stopping: nobody will send it.
      unawaited(deleteTempCopies([file]));
      return;
    }
    if (file == null) {
      setState(() => _state = _Rec.empty);
      return;
    }
    setState(() {
      _file = file;
      _state = _Rec.recorded;
    });
  }

  @override
  void dispose() {
    _dropRecording();
    _tick?.cancel();
    _end?.cancel();
    _lifecycle?.dispose();
    _pausedSub?.cancel();
    _levelSub?.cancel();
    unawaited(_recorder.dispose());
    super.dispose();
  }

  static String _clock(Duration length) {
    final s = length.inSeconds;
    return '${(s ~/ 60).toString().padLeft(2, '0')}:'
        '${(s % 60).toString().padLeft(2, '0')}';
  }

  String get _time => _clock(_watch.elapsed);

  @override
  Widget build(BuildContext context) => LeaveGuard(
    unsaved: _hasRecording,
    message: context.tr('The recording was not sent. It will be lost.'),
    child: _panel(context),
  );

  Widget _panel(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    if (_state == _Rec.denied ||
        _state == _Rec.broken ||
        _state == _Rec.empty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            key: const ValueKey('recording-problem'),
            kind: NLNoticeKind.warning,
            text: _state == _Rec.denied
                ? context.tr(
                    kIsWeb
                        ? 'The microphone is closed for this site. Press the lock beside the address, allow the microphone, then try again.'
                        : 'The microphone is closed for this app. Open the phone settings, then EGYAKIN, allow the microphone, then try again.',
                  )
                : context.tr(
                    _state == _Rec.broken
                        ? 'The recording could not start. Close other apps that use the microphone, then try again.'
                        : 'Nothing was recorded. Try again.',
                  ),
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('recording-retry'),
            icon: Icons.refresh_rounded,
            label: context.tr('Try again'),
            onPressed: _start,
          ),
          if (widget.onPasteInstead case final paste?) ...[
            const SizedBox(height: 8),
            NLSecondaryButton(
              key: const ValueKey('recording-paste'),
              icon: Icons.content_paste_rounded,
              label: context.tr('Paste text instead'),
              onPressed: paste,
            ),
          ],
        ],
      );
    }
    if (_file case final file?) return _recorded(context, file);
    if (widget.bar) return _bar(context);
    final paused = _state == _Rec.paused;
    final live = paused || _state == _Rec.recording;
    return Column(
      key: const ValueKey('recording-panel'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          _time,
          key: const ValueKey('recording-time'),
          style: type.heading2.copyWith(
            color: c.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (widget.limit case final limit?)
          Text(
            context
                .tr('Up to {time}')
                .replaceAll('{time}', _clock(limit)),
            style: type.small.copyWith(color: c.muted),
          ),
        const SizedBox(height: 12),
        _bars(context, _levels),
        const SizedBox(height: 12),
        Text(
          context.tr("Leave out the patient's name and ID."),
          style: type.small.copyWith(color: c.muted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _RoundButton(
              key: const ValueKey('recording-pause'),
              icon: paused ? Icons.mic_none_rounded : Icons.pause_rounded,
              label: context.tr(paused ? 'Continue' : 'Pause'),
              color: c.field,
              iconColor: c.text,
              onTap: live ? _togglePause : null,
            ),
            const SizedBox(width: 24),
            _RoundButton(
              key: const ValueKey('recording-stop'),
              icon: Icons.stop_rounded,
              label: context.tr('Stop'),
              color: c.danger,
              iconColor: Colors.white,
              onTap: live ? _stop : null,
            ),
          ],
        ),
      ],
    );
  }

  /// After Stop: nothing is sent until the doctor says so.
  Widget _recorded(BuildContext context, File file) {
    final again = NLSecondaryButton(
      key: const ValueKey('recording-again'),
      icon: Icons.mic_none_rounded,
      label: context.tr('Record again'),
      onPressed: _start,
    );
    final send = NLPrimaryButton(
      key: const ValueKey('recording-send'),
      icon: widget.doneIcon,
      arrow: false,
      label: context.tr(widget.doneLabel),
      onPressed: _send,
    );
    return Column(
      key: const ValueKey('recording-ready'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecordingPlayback(file: file, length: _time),
        const SizedBox(height: 12),
        ?widget.price,
        Row(
          children: [
            Expanded(child: again),
            const SizedBox(width: 12),
            Expanded(child: send),
          ],
        ),
      ],
    );
  }

  Widget _bars(BuildContext context, List<double> levels) => Directionality(
    textDirection: TextDirection.ltr,
    child: SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (final v in levels)
            Container(
              width: 4,
              height: 40 * v,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: context.nl.accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _bar(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final paused = _state == _Rec.paused;
    final live = paused || _state == _Rec.recording;
    return Row(
      key: const ValueKey('recording-panel'),
      children: [
        Icon(
          paused
              ? Icons.pause_circle_outline_rounded
              : Icons.fiber_manual_record_rounded,
          size: 14,
          color: paused ? c.muted : c.danger,
        ),
        const SizedBox(width: 6),
        Text(
          _time,
          key: const ValueKey('recording-time'),
          style: type.label.copyWith(
            fontSize: 18,
            color: c.text,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: ClipRect(child: _bars(context, _levels.sublist(12)))),
        const SizedBox(width: 8),
        IconButton.outlined(
          key: const ValueKey('recording-pause'),
          tooltip: context.tr(paused ? 'Continue' : 'Pause'),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: live ? _togglePause : null,
          icon: Icon(
            paused ? Icons.mic_none_rounded : Icons.pause_rounded,
            color: c.text,
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          key: const ValueKey('recording-stop'),
          onPressed: live ? _stop : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            backgroundColor: c.destructive,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            ),
          ),
          icon: const Icon(Icons.stop_rounded, size: 22),
          label: Text(
            context.tr('Stop'),
            style: type.label.copyWith(color: Colors.white),
          ),
        ),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: c.hairline),
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 8),
            Text(label, style: context.nlType.small.copyWith(color: c.muted)),
          ],
        ),
      ),
    );
  }
}
