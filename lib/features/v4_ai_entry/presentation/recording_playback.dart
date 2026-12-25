import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/chat/data/services/chat_audio_session.dart';
import 'package:just_audio/just_audio.dart';

import '../../../exports.dart';

/// Listen to a recording before it is sent: one button, the time and how far
/// it has played. The player is only made on the first press.
class RecordingPlayback extends StatefulWidget {
  const RecordingPlayback({
    super.key,
    required this.file,
    required this.length,
  });

  final File file;

  /// How long it is, in words ("01:25").
  final String length;

  @override
  State<RecordingPlayback> createState() => _RecordingPlaybackState();
}

class _RecordingPlaybackState extends State<RecordingPlayback> {
  AudioPlayer? _player;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _playing = false;
  bool _failed = false;
  double _played = 0;

  Future<AudioPlayer> _open() async {
    if (_player case final player?) return player;
    final player = _player = AudioPlayer();
    _subscriptions
      ..add(
        player.positionStream.listen((at) {
          final all = player.duration?.inMilliseconds ?? 0;
          if (!mounted || all <= 0) return;
          setState(() => _played = (at.inMilliseconds / all).clamp(0, 1));
        }),
      )
      ..add(
        player.playerStateStream.listen((s) async {
          if (!mounted) return;
          if (s.processingState == ProcessingState.completed) {
            await player.pause();
            await player.seek(Duration.zero);
          }
          if (mounted) setState(() => _playing = player.playing);
        }),
      );
    await ChatAudioSession.prepareVoicePlayback();
    await (kIsWeb
        ? player.setUrl(widget.file.path)
        : player.setFilePath(widget.file.path));
    return player;
  }

  Future<void> _toggle() async {
    try {
      final player = await _open();
      if (!mounted) return;
      setState(() => _failed = false);
      // play() only answers once the recording has ended.
      player.playing ? await player.pause() : unawaited(player.play());
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    final player = _player;
    if (player != null) {
      unawaited(player.dispose().catchError((_) {}));
      unawaited(ChatAudioSession.release());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton.icon(
              key: const ValueKey('recording-listen'),
              onPressed: _toggle,
              style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
              icon: Icon(
                _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                color: c.accent,
              ),
              label: Text(
                context.tr(_playing ? 'Pause' : 'Listen'),
                style: type.body.copyWith(
                  color: c.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: LinearProgressIndicator(
                value: _played,
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
                color: c.accent,
                backgroundColor: c.segmentTrack,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              widget.length,
              textDirection: TextDirection.ltr,
              style: type.small.copyWith(color: c.muted),
            ),
          ],
        ),
        if (_failed)
          Text(
            context.tr("The recording can't be played here. You can still send it."),
            style: type.small.copyWith(color: c.warning),
          ),
      ],
    );
  }
}
