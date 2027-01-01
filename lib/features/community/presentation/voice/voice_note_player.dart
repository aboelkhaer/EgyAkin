import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/services/chat_audio_session.dart';
import 'package:egy_akin/features/chat/data/services/chat_voice_playback_coordinator.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/data/models/community_media.dart';
import 'package:just_audio/just_audio.dart';

/// Plays one file. Behind an interface so the player can be tested without
/// the plugin.
abstract class VoicePlayback {
  /// The length, when the file says it.
  Future<Duration?> open(File file);

  /// Starts, and answers at once.
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration to);

  Stream<Duration> get position;

  /// False when it pauses, also by itself: at the end, for a call, or when
  /// another voice note starts.
  Stream<bool> get playing;

  Future<void> dispose();
}

class PluginVoicePlayback implements VoicePlayback {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<Duration?> open(File file) async {
    await ChatAudioSession.prepareVoicePlayback();
    return kIsWeb ? _player.setUrl(file.path) : _player.setFilePath(file.path);
  }

  @override
  Future<void> play() async {
    await ChatVoicePlaybackCoordinator.instance.claim(this, _player);
    // Answers only once the voice note has ended.
    unawaited(_player.play().catchError((_) {}));
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration to) => _player.seek(to);

  @override
  Stream<Duration> get position => _player.positionStream;

  @override
  Stream<bool> get playing => _player.playerStateStream.asyncMap((state) async {
    if (state.processingState == ProcessingState.completed) {
      await _player.pause();
      await _player.seek(Duration.zero);
      return false;
    }
    return state.playing;
  }).distinct();

  @override
  Future<void> dispose() async {
    await _player.dispose().catchError((_) {});
    // Another voice note, or the microphone, may have the sound by now.
    if (ChatVoicePlaybackCoordinator.instance.release(this)) {
      await ChatAudioSession.release();
    }
  }
}

/// A voice note in a post, a comment or a reply, or one not sent yet: play and
/// pause, how far it is, and its length. The file is only fetched on the first
/// press.
class VoiceNotePlayer extends StatefulWidget {
  const VoiceNotePlayer({
    super.key,
    this.note,
    this.draft,
    this.onRemove,
    this.framed = true,
    this.playback = PluginVoicePlayback.new,
    this.open = openCommunityFile,
  }) : assert((note == null) != (draft == null));

  final VoiceNote? note;
  final VoiceNoteDraft? draft;

  /// Shows a button that takes the voice note away.
  final VoidCallback? onRemove;

  /// A sent note sits in its own box. A draft inside the comment pill does not.
  final bool framed;

  final VoicePlayback Function() playback;
  final Future<File> Function({
    required int id,
    required String url,
    String? mimeType,
  })
  open;

  @override
  State<VoiceNotePlayer> createState() => _VoiceNotePlayerState();
}

class _VoiceNotePlayerState extends State<VoiceNotePlayer> {
  VoicePlayback? _playback;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _loading = false;
  bool _playing = false;

  /// What went wrong, before it is translated.
  String? _problem;
  Duration _at = Duration.zero;
  late Duration _length = _knownLength;

  Duration get _knownLength =>
      widget.draft?.length ?? Duration(seconds: widget.note?.seconds ?? 0);

  @override
  void didUpdateWidget(VoiceNotePlayer old) {
    super.didUpdateWidget(old);
    // Lists reuse a card for another post.
    if (old.note?.id != widget.note?.id ||
        old.draft?.file.path != widget.draft?.file.path) {
      _close();
      _loading = _playing = false;
      _problem = null;
      _at = Duration.zero;
      _length = _knownLength;
    }
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  void _close() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    final playback = _playback;
    _playback = null;
    if (playback != null) unawaited(playback.dispose());
  }

  Future<void> _toggle() async {
    if (_loading) return;
    final ready = _playback;
    try {
      if (ready != null) {
        await (_playing ? ready.pause() : ready.play());
        return;
      }
      await _start();
    } catch (error) {
      debugPrint('Voice note failed: $error');
      if (!mounted) return;
      _close();
      setState(() {
        _loading = _playing = false;
        _problem = _reason(error);
      });
    }
  }

  Future<void> _start() async {
    setState(() {
      _loading = true;
      _problem = null;
    });
    final playback = _playback = widget.playback();
    final note = widget.note;
    final file =
        widget.draft?.file ??
        await widget.open(id: note!.id, url: note.url, mimeType: note.mimeType);
    // Closed, or showing another one, while the file came.
    if (!mounted || !identical(_playback, playback)) return;
    final length = await playback.open(file);
    if (!mounted || !identical(_playback, playback)) return;
    _subscriptions
      ..add(
        playback.position.listen((at) {
          if (mounted) setState(() => _at = at > _length ? _length : at);
        }),
      )
      ..add(
        playback.playing.listen((playing) {
          if (mounted) setState(() => _playing = playing);
        }),
      );
    setState(() {
      _loading = false;
      if (length != null && length > Duration.zero) _length = length;
    });
    await playback.play();
  }

  static String _reason(Object error) {
    if (error is DioException) {
      final status = error.response?.statusCode;
      if (status == 404 || status == 403) {
        return 'This voice note is no longer available.';
      }
      if (error.response == null) {
        return 'No internet connection. Press play to try again.';
      }
    }
    return 'The voice note could not be played. Press play to try again.';
  }

  static String _clock(Duration time) =>
      '${time.inMinutes}:${(time.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final all = _length.inMilliseconds;
    final played = all <= 0 ? 0.0 : (_at.inMilliseconds / all).clamp(0.0, 1.0);
    return Container(
      key: const ValueKey('voice-note'),
      constraints: widget.framed
          ? const BoxConstraints(maxWidth: 420)
          : const BoxConstraints(),
      padding: widget.framed
          ? const EdgeInsetsDirectional.fromSTEB(6, 6, 12, 6)
          : const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 0),
      decoration: widget.framed
          ? BoxDecoration(
              color: c.field,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.hairline),
            )
          : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton.filled(
                key: const ValueKey('voice-note-play'),
                tooltip: context.tr(
                  _playing ? 'Pause the voice note' : 'Play the voice note',
                ),
                onPressed: _toggle,
                style: IconButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  backgroundColor: c.accent,
                  foregroundColor: c.onAccent,
                ),
                icon: _loading
                    ? SizedBox.square(
                        key: const ValueKey('voice-note-loading'),
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: c.onAccent,
                        ),
                      )
                    : Icon(
                        _playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 3,
                    activeTrackColor: c.accent,
                    inactiveTrackColor: c.border,
                    disabledActiveTrackColor: c.accent,
                    disabledInactiveTrackColor: c.border,
                    thumbColor: c.accent,
                    disabledThumbColor: c.accent,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                      disabledThumbRadius: 5,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                  ),
                  child: Slider(
                    key: const ValueKey('voice-note-slider'),
                    value: played,
                    semanticFormatterCallback: (_) => _clock(_at),
                    onChanged: _playback == null || _loading
                        ? null
                        : (to) {
                            final at = _length * to;
                            setState(() => _at = at);
                            unawaited(_playback?.seek(at));
                          },
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                _at > Duration.zero
                    ? '${_clock(_at)} / ${_clock(_length)}'
                    : _clock(_length),
                key: const ValueKey('voice-note-time'),
                textDirection: TextDirection.ltr,
                style: type.small.copyWith(
                  color: c.muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (widget.onRemove case final remove?)
                IconButton(
                  key: const ValueKey('voice-note-remove'),
                  tooltip: context.tr('Remove the voice note'),
                  onPressed: remove,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: c.danger,
                  ),
                ),
            ],
          ),
          if (_problem case final problem?)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 2, 0, 4),
              child: Text(
                context.tr(problem),
                key: const ValueKey('voice-note-problem'),
                style: type.small.copyWith(color: c.warning),
              ),
            ),
        ],
      ),
    );
  }
}
