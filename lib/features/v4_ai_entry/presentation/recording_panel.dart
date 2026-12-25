import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../exports.dart';
import '../data/ai_inputs.dart';

/// Timer, level bars and a Stop button (spec 4.1 Record, 4.3). Starts on
/// open; [onDone] gets the recording.
class RecordingPanel extends StatefulWidget {
  const RecordingPanel({
    super.key,
    required this.recorder,
    required this.onDone,
    this.onStarted,
    this.onPasteInstead,
    this.price,
    this.bar = false,
  });

  final AiRecorder Function() recorder;
  final ValueChanged<File> onDone;
  final VoidCallback? onStarted;

  /// The way on where the microphone is refused; null hides it.
  final VoidCallback? onPasteInstead;

  /// What the reading takes, above Stop (which also sends it).
  final Widget? price;

  /// One row that stays at the foot of a page: time, level and Stop.
  final bool bar;

  @override
  State<RecordingPanel> createState() => _RecordingPanelState();
}

enum _Rec { starting, recording, denied, empty }

class _RecordingPanelState extends State<RecordingPanel> {
  late final AiRecorder _recorder = widget.recorder();
  _Rec _state = _Rec.starting;
  final _watch = Stopwatch();
  Timer? _tick;
  StreamSubscription<double>? _levelSub;
  final List<double> _levels = List.filled(24, 0.05, growable: true);
  bool _stopping = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    setState(() => _state = _Rec.starting);
    bool ok;
    try {
      ok = await _recorder.start();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (!ok) {
      setState(() => _state = _Rec.denied);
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
    setState(() => _state = _Rec.recording);
    widget.onStarted?.call();
  }

  Future<void> _stop() async {
    if (_stopping) return;
    _stopping = true;
    _watch.stop();
    _tick?.cancel();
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
    widget.onDone(file);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _levelSub?.cancel();
    unawaited(_recorder.dispose());
    super.dispose();
  }

  String get _time {
    final s = _watch.elapsed.inSeconds;
    return '${(s ~/ 60).toString().padLeft(2, '0')}:'
        '${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    if (_state == _Rec.denied || _state == _Rec.empty) {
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
                : context.tr('Nothing was recorded. Try again.'),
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
    if (widget.bar) return _bar(context);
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
        const SizedBox(height: 12),
        _bars(context, _levels),
        const SizedBox(height: 16),
        ?widget.price,
        Semantics(
          button: true,
          label: context.tr('Stop'),
          child: InkWell(
            key: const ValueKey('recording-stop'),
            customBorder: const CircleBorder(),
            onTap: _state == _Rec.recording ? _stop : null,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: c.danger,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.stop_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(context.tr('Stop'), style: type.small.copyWith(color: c.muted)),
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
    return Row(
      key: const ValueKey('recording-panel'),
      children: [
        Icon(Icons.fiber_manual_record_rounded, size: 14, color: c.danger),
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
        const SizedBox(width: 12),
        FilledButton.icon(
          key: const ValueKey('recording-stop'),
          onPressed: _state == _Rec.recording ? _stop : null,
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
