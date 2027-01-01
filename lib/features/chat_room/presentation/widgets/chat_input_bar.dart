import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/app/shared/functions/icon_semantic_label.dart';
import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/app/shared/functions/permission_refused.dart';
import 'package:egy_akin/app/utilities/chat_voice_web_encode.dart';
import 'package:egy_akin/features/chat/data/services/chat_audio_session.dart';
import 'package:egy_akin/features/chat/data/services/chat_typing_sound.dart';
import 'package:egy_akin/features/chat/data/services/chat_voice_feedback.dart';
import 'package:egy_akin/features/chat/data/services/chat_voice_playback_coordinator.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_link_preview.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_room_background.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_list.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_picker.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

typedef VoiceRecordedCallback =
    FutureOr<void> Function(File file, Duration duration);

/// Chat composer with:
/// - tap mic → locked recording (tap send / trash)
/// - hold mic → record while held (release to send, slide left to cancel)
class ChatInputBar extends StatefulWidget {
  final TextEditingController controller;

  /// Names offered after an `@` in a group chat.
  final MentionPicker? mentions;
  final VoidCallback onAttach;
  final VoidCallback onSendText;
  final VoiceRecordedCallback? onVoiceRecorded;
  final bool hasText;
  final bool isEditing;
  final bool attachmentPanelOpen;
  final bool emojiPanelOpen;

  /// When false, skip home-indicator padding (panel open, keyboard open, or
  /// bridging panel → keyboard). Prevents the composer from jumping.
  final bool reserveBottomSafeArea;

  /// How far the keyboard, or a panel in its place, has risen. The emergency
  /// line gives up that much of its height, so the composer never dips
  /// below its resting place.
  final double emergencyLineCover;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEmoji;
  final FocusNode? focusNode;
  final VoidCallback? onOpenKeyboard;
  final VoidCallback? onRecordingStarted;
  final VoidCallback? onRecordingStopped;

  /// Where the small windows of a wide window open.
  final Key? attachButtonKey;
  final Key? emojiButtonKey;

  const ChatInputBar({
    super.key,
    required this.controller,
    this.mentions,
    required this.onAttach,
    required this.onSendText,
    required this.hasText,
    this.isEditing = false,
    this.onVoiceRecorded,
    this.attachmentPanelOpen = false,
    this.emojiPanelOpen = false,
    this.reserveBottomSafeArea = true,
    this.emergencyLineCover = 0,
    this.onOpenKeyboard,
    this.onChanged,
    this.onEmoji,
    this.focusNode,
    this.onRecordingStarted,
    this.onRecordingStopped,
    this.attachButtonKey,
    this.emojiButtonKey,
  });

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar>
    with SingleTickerProviderStateMixin {
  /// The round buttons, and one line of text beside them.
  static const double _barHeight = 38;

  /// Between the edge of the pill and what is in it.
  static const double _pillInset = 3;
  static const double _pillLine = 1.2;

  /// The pill at rest; the recording row takes exactly its place.
  static const double _pillHeight = _barHeight + (_pillInset + _pillLine) * 2;

  /// Grow with long messages so Arabic/English lines are not clipped.
  static const int _maxInputLines = 5;
  static const double _cancelThreshold = 72;
  static const Duration _minDuration = Duration(milliseconds: 800);
  static const Duration _maxDuration = Duration(minutes: 2);

  final AudioRecorder _recorder = AudioRecorder();
  late final AnimationController _pulse;
  late TextDirection _textDirection;

  bool _recording = false;
  bool _starting = false;
  bool _finishing = false;
  bool _lockedMode = false; // tap-to-record
  bool _holdMode = false; // hold-to-record
  bool _willCancel = false;
  bool _pointerActive = false;
  bool _holdArmed = false;
  bool _sendPressed = false;

  /// Finger released while hold recording was still starting.
  bool _finishHoldWhenReady = false;
  bool _cancelHoldWhenReady = false;
  double _slideDx = 0;
  Offset? _pointerStart;
  Duration _elapsed = Duration.zero;
  Timer? _tick;
  Timer? _holdArmTimer;
  StreamSubscription<Amplitude>? _ampSub;
  double _amp = 0;
  String? _path;
  DateTime? _startedAt;

  String? _previewUrl;
  ChatLinkMeta? _previewMeta;
  bool _previewLoading = false;
  String? _dismissedPreviewUrl;
  int _previewRequestId = 0;

  @override
  void initState() {
    super.initState();
    _textDirection = TextDirection.ltr;
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    widget.controller.addListener(_syncTextDirection);
    widget.controller.addListener(_onComposerTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncTextDirection();
      _onComposerTextChanged();
    });
  }

  @override
  void didUpdateWidget(covariant ChatInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncTextDirection);
      oldWidget.controller.removeListener(_onComposerTextChanged);
      widget.controller.addListener(_syncTextDirection);
      widget.controller.addListener(_onComposerTextChanged);
      _syncTextDirection();
      _onComposerTextChanged();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncTextDirection);
    widget.controller.removeListener(_onComposerTextChanged);
    _tick?.cancel();
    _holdArmTimer?.cancel();
    _ampSub?.cancel();
    _pulse.dispose();
    unawaited(_safeStopAndDiscard());
    _recorder.dispose();
    super.dispose();
  }

  /// Same rule as create-post / [HashtagText]: Arabic-aware direction.
  TextDirection _directionFor(String value) {
    return ChatTextDirection.resolve(
      value,
      fallback: context.isRTL ? TextDirection.rtl : TextDirection.ltr,
    );
  }

  void _syncTextDirection() {
    final next = _directionFor(widget.controller.text);
    if (next == _textDirection || !mounted) return;
    setState(() => _textDirection = next);
  }

  /// Desktop keyboards send with Enter and add a line with Shift+Enter, like
  /// WhatsApp Desktop. Touch keyboards (phones, tablets, mobile browsers)
  /// keep Enter as a new line.
  KeyEventResult _onComposerKey(FocusNode node, KeyEvent event) {
    // Enter picks an offered name before it sends.
    if (widget.mentions?.onKey(event) == KeyEventResult.handled) {
      return KeyEventResult.handled;
    }
    final desktop = switch (defaultTargetPlatform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
    final enter =
        event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (!desktop ||
        !enter ||
        event is KeyUpEvent ||
        HardwareKeyboard.instance.isShiftPressed ||
        // An IME uses Enter to confirm what it's composing.
        widget.controller.value.composing.isValid) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent && widget.hasText) widget.onSendText();
    return KeyEventResult.handled;
  }

  void _onComposerTextChanged() {
    final url = firstChatUrl(widget.controller.text);
    if (url == null) {
      if (_previewUrl != null ||
          _previewMeta != null ||
          _previewLoading ||
          _dismissedPreviewUrl != null) {
        setState(() {
          _previewUrl = null;
          _previewMeta = null;
          _previewLoading = false;
          _dismissedPreviewUrl = null;
        });
      }
      return;
    }
    if (url == _dismissedPreviewUrl) return;
    if (url == _previewUrl &&
        _previewMeta?.imageUrl != null &&
        !_previewLoading) {
      return;
    }
    _loadComposerPreview(url);
  }

  Future<void> _loadComposerPreview(String url) async {
    final requestId = ++_previewRequestId;
    final cached = chatLinkMetaCache[url];
    final needsFetch = cached == null || cached.imageUrl == null;
    setState(() {
      _previewUrl = url;
      _previewMeta = cached;
      _previewLoading = needsFetch;
      _dismissedPreviewUrl = null;
    });
    if (!needsFetch) return;
    final meta = await fetchChatLinkMeta(url);
    if (!mounted || requestId != _previewRequestId || _previewUrl != url) {
      return;
    }
    setState(() {
      _previewMeta = meta;
      _previewLoading = false;
    });
  }

  void _dismissComposerPreview() {
    setState(() {
      _dismissedPreviewUrl = _previewUrl;
      _previewUrl = null;
      _previewMeta = null;
      _previewLoading = false;
    });
  }

  Future<void> _safeStopAndDiscard() async {
    try {
      if (await _recorder.isRecording()) {
        final path = await _recorder.stop();
        if (path != null && !kIsWeb) {
          final file = File(path);
          if (await file.exists()) await file.delete();
        }
      }
    } catch (_) {}
  }

  String _format(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _startRecording({required bool locked}) async {
    if (_starting || _recording || widget.onVoiceRecorded == null) return;
    _starting = true;

    try {
      // Free the audio session — typing clicks / voice playback block the mic.
      ChatTypingSound.stopPeerTypingClicks();
      await ChatVoicePlaybackCoordinator.instance.stopActive();

      final allowed = await _recorder.hasPermission();
      if (!allowed) {
        if (!mounted) return;
        showPermissionRefused(context, AppStrings.microphonePermissionRequired);
        return;
      }

      FocusManager.instance.primaryFocus?.unfocus();

      // Click + haptic first — never while the mic is already open.
      await ChatVoiceFeedback.recordStart();
      if (!mounted) return;

      await ChatAudioSession.prepareRecording();

      // Browsers record into a blob URL and ignore the path.
      final path = kIsWeb
          ? ''
          : '${(await getTemporaryDirectory()).path}/chat_voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      // Browser MP4 recordings sniff as video/mp4, which the API rejects as a
      // voice; WAV is accepted.
      const config = RecordConfig(
        encoder: kIsWeb ? AudioEncoder.wav : AudioEncoder.aacLc,
        bitRate: 128000,
        sampleRate: 44100,
        numChannels: 1,
      );

      try {
        await _recorder.start(config, path: path);
      } catch (e) {
        // Session races (permission dialog / soft audio interrupt) — one retry.
        debugPrint('Chat voice start retry after: $e');
        await _safeStopAndDiscard();
        await ChatAudioSession.prepareRecording();
        await _recorder.start(config, path: path);
      }

      _path = path;
      _startedAt = DateTime.now();
      _elapsed = Duration.zero;
      _amp = 0;
      _slideDx = 0;
      _willCancel = false;
      _lockedMode = locked;
      _holdMode = !locked;

      _tick?.cancel();
      _tick = Timer.periodic(const Duration(milliseconds: 200), (_) {
        if (!mounted || _startedAt == null) return;
        final next = DateTime.now().difference(_startedAt!);
        setState(() => _elapsed = next);
        if (next >= _maxDuration) {
          unawaited(_finishRecording(send: true));
        }
      });

      await _ampSub?.cancel();
      _ampSub = _recorder
          .onAmplitudeChanged(const Duration(milliseconds: 120))
          .listen((a) {
            if (!mounted) return;
            final db = a.current;
            final norm = ((db + 45) / 45).clamp(0.0, 1.0);
            setState(() => _amp = norm);
          });

      if (!mounted) return;
      setState(() => _recording = true);
      _pulse.repeat(reverse: true);
      // Presence/Ably side effects must never abort an open mic session.
      try {
        widget.onRecordingStarted?.call();
      } catch (e) {
        debugPrint('Chat voice onRecordingStarted failed: $e');
      }

      // Hold released while we were still starting → finish/cancel now.
      if (!locked && (_finishHoldWhenReady || _cancelHoldWhenReady)) {
        final send =
            _finishHoldWhenReady && !_cancelHoldWhenReady && !_willCancel;
        _finishHoldWhenReady = false;
        _cancelHoldWhenReady = false;
        unawaited(_finishRecording(send: send));
      }
    } catch (e) {
      debugPrint('Chat voice start failed: $e');
      _lockedMode = false;
      _holdMode = false;
      _finishHoldWhenReady = false;
      _cancelHoldWhenReady = false;
      if (mounted) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.somethingWentWrong),
        );
      }
    } finally {
      _starting = false;
    }
  }

  Future<void> _finishRecording({required bool send}) async {
    if (_finishing) return;
    if (!_recording && !_starting) return;
    _finishing = true;

    if (send) {
      unawaited(ChatVoiceFeedback.send());
    }

    String? path = _path;
    final startedAt = _startedAt;
    final elapsed = startedAt == null
        ? _elapsed
        : DateTime.now().difference(startedAt);

    _tick?.cancel();
    _tick = null;
    unawaited(_ampSub?.cancel());
    _ampSub = null;
    _pulse.stop();
    _pulse.reset();
    _sendPressed = false;
    _finishHoldWhenReady = false;
    _cancelHoldWhenReady = false;
    _holdArmed = false;
    _pointerActive = false;

    // Collapse recording UI immediately — don't wait for file finalize/upload.
    if (mounted) {
      setState(() {
        _recording = false;
        _lockedMode = false;
        _holdMode = false;
        _willCancel = false;
        _slideDx = 0;
        _amp = 0;
        _elapsed = Duration.zero;
        _path = null;
        _startedAt = null;
      });
    } else {
      _recording = false;
      _lockedMode = false;
      _holdMode = false;
      _path = null;
      _startedAt = null;
    }
    widget.onRecordingStopped?.call();

    try {
      try {
        final stopped = await _recorder.stop();
        if (stopped != null && stopped.isNotEmpty) path = stopped;
      } catch (e) {
        debugPrint('Chat voice stop failed: $e');
      }

      // Playback session restore can happen in parallel with send.
      unawaited(ChatAudioSession.release());

      if (path == null || path.isEmpty) return;
      var file = File(path);
      // On web [path] is a blob URL: nothing to check, copy or delete.
      if (!kIsWeb && !await file.exists()) return;

      if (!send || elapsed < _minDuration) {
        try {
          if (!kIsWeb && await file.exists()) await file.delete();
        } catch (_) {}
        if (kIsWeb) unawaited(deleteTempCopies([file]));
        if (send && mounted && elapsed < _minDuration) {
          customSnackBar(
            context: context,
            message: context.tr(AppStrings.recordingTooShort),
          );
        }
        return;
      }

      if (kIsWeb) {
        // Snapshot blob bytes, then transcode WAV→MP3. The chat API lists wav
        // as allowed but returns HTTP 500 when processing it; mp3/m4a work.
        try {
          final bytes = await LocalFiles.readBytes(file);
          if (bytes.isEmpty) return;
          final stamp = DateTime.now().millisecondsSinceEpoch;
          final mp3 = await wavToMp3ForUpload(bytes);
          if (mp3 != null && mp3.isNotEmpty) {
            file = LocalFiles.fromBytes(
              mp3,
              name: 'chat_voice_$stamp.mp3',
              mimeType: 'audio/mpeg',
            );
          } else {
            // Last resort — may still 500 on the server.
            file = LocalFiles.fromBytes(
              bytes,
              name: 'chat_voice_$stamp.wav',
              mimeType: 'audio/wav',
            );
          }
          // The message keeps its own copy.
          unawaited(deleteTempCopies([File(path)]));
        } catch (e) {
          debugPrint('Chat voice web snapshot failed: $e');
          return;
        }
      } else {
        // Prefer a stable copy, but don't stall send on long iOS flush waits.
        try {
          if (await file.length() == 0) {
            await Future<void>.delayed(const Duration(milliseconds: 80));
          }
          final dir = await getTemporaryDirectory();
          final stable =
              '${dir.path}/chat_voice_ready_${DateTime.now().millisecondsSinceEpoch}.m4a';
          file = await file.copy(stable);
          try {
            await File(path).delete();
          } catch (_) {}
        } catch (_) {}

        if (!await file.exists() || await file.length() == 0) return;
      }

      // Fire-and-forget so upload never blocks the composer.
      final cb = widget.onVoiceRecorded;
      if (cb != null) {
        unawaited(
          Future<void>(() async {
            try {
              await cb(file, elapsed);
            } catch (e) {
              debugPrint('Chat voice send callback failed: $e');
            }
          }),
        );
      }
    } finally {
      _finishing = false;
    }
  }

  void _requestHoldFinish({required bool send}) {
    if (_starting && !_recording) {
      _finishHoldWhenReady = send;
      _cancelHoldWhenReady = !send;
      return;
    }
    if (_holdMode && (_recording || _starting)) {
      unawaited(_finishRecording(send: send));
    }
  }

  void _updateHoldSlide(Offset globalPosition) {
    if (!_recording || !_holdMode || _pointerStart == null) return;
    final dx = (globalPosition.dx - _pointerStart!.dx).clamp(-160.0, 0.0);
    final cancel = dx.abs() >= _cancelThreshold;
    if (cancel != _willCancel) {
      HapticFeedback.selectionClick();
    }
    setState(() {
      _slideDx = dx;
      _willCancel = cancel;
    });
  }

  void _onCancelTap() {
    unawaited(_finishRecording(send: false));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        final look = isDarkMode ? NewLookColors.dark : NewLookColors.light;
        final textColor = isDarkMode ? AppColors.darkTitle : AppColors.title;

        final controller = widget.controller;
        if (controller is HashtagTextEditingController) {
          controller.hashtagStyle = TextStyle(
            color: isDarkMode ? AppColors.darkAccent : AppColors.accent,
            fontWeight: FontWeight.w700,
            fontSize: 15.sp,
            height: 1.2,
            fontFamily: 'IBMPlexSansArabic',
            fontFamilyFallback: const [
              'Apple Color Emoji',
              'Segoe UI Emoji',
              'Noto Color Emoji',
              'Android Emoji',
            ],
          );
        }

        // Keep the idle mic Listener mounted during hold-recording so the
        // active pointer is never cancelled by a rebuild (that was aborting send).
        // Bottom safe-area / keyboard gap lives in the parent spacer — not here.
        final bottomPad = 8.h;

        return ChatRoomGlassSurface(
          isDark: isDarkMode,
          border: Border(top: BorderSide(color: look.hairline)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.mentions case final mentions? when !_recording)
                MentionList(
                  picker: mentions,
                  margin: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 0),
                ),
              if (_previewUrl != null && !_recording)
                ChatLinkComposerPreview(
                  url: _previewUrl!,
                  meta: _previewMeta,
                  loading: _previewLoading,
                  isDark: isDarkMode,
                  onDismiss: _dismissComposerPreview,
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(10.w, 8.h, 10.w, bottomPad),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Idle composer stays in tree (invisible) while holding.
                    Offstage(
                      offstage: _recording && !_holdMode,
                      child: Opacity(
                        opacity: _recording ? 0 : 1,
                        child: _buildIdleRow(
                          isDarkMode: isDarkMode,
                          look: look,
                          textColor: textColor,
                        ),
                      ),
                    ),
                    if (_recording)
                      IgnorePointer(
                        // Hold: let events fall through to the still-mounted mic.
                        ignoring: _holdMode,
                        child: _buildRecordingRow(isDarkMode: isDarkMode),
                      ),
                  ],
                ),
              ),
              // Nobody is sure to read a message in time.
              _CoveredLine(
                cover: widget.emergencyLineCover,
                child: Padding(
                  key: const ValueKey('chat-emergency-line'),
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.call_outlined,
                        size: 13,
                        color: context.tokens.muted,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          context.tr(
                            "For an emergency, call. Don't rely on a message.",
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: AppText.caption.copyWith(
                            fontSize: 11,
                            color: context.tokens.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIdleRow({
    required bool isDarkMode,
    required NewLookColors look,
    required Color textColor,
  }) {
    final isRtlLocale = context.isRTL;

    // WhatsApp-style: +/-/send stay on the bottom edge as the field grows.
    final lineHeight = 15.sp * 1.25;
    final maxFieldHeight = _barHeight + (lineHeight * (_maxInputLines - 1));

    final row = Row(
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        IgnorePointer(
          ignoring: _recording || widget.isEditing,
          child: Opacity(
            opacity: widget.isEditing ? 0.35 : 1,
            child: _CircleIconButton(
              key: widget.attachButtonKey,
              size: _barHeight,
              label: context.tr(
                widget.attachmentPanelOpen ? 'Keyboard' : 'Attach',
              ),
              onPressed: widget.isEditing ? () {} : widget.onAttach,
              look: look,
              icon: widget.attachmentPanelOpen
                  ? Icons.keyboard_rounded
                  : Icons.add_rounded,
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final fieldStyle = TextStyle(
                fontSize: 15.sp,
                height: 1.25,
                color: textColor,
                fontWeight: FontWeight.w500,
                fontFamily: 'IBMPlexSansArabic',
                fontFamilyFallback: const [
                  'Apple Color Emoji',
                  'Segoe UI Emoji',
                  'Noto Color Emoji',
                  'Android Emoji',
                ],
              );
              final textDir = widget.hasText
                  ? _textDirection
                  : (isRtlLocale ? TextDirection.rtl : TextDirection.ltr);

              // Draw the pill ourselves and keep emoji outside InputDecoration.
              // suffixIcon + expands both break equal top/bottom text inset.
              final verticalPad = ((_barHeight - lineHeight) / 2).clamp(
                0.0,
                16.0,
              );
              return IgnorePointer(
                ignoring: _recording,
                child: AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.center,
                  child: Container(
                    width: constraints.maxWidth,
                    constraints: BoxConstraints(
                      minHeight: _barHeight,
                      maxHeight: maxFieldHeight,
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Focus(
                              canRequestFocus: false,
                              skipTraversal: true,
                              onKeyEvent: _onComposerKey,
                              child: TextField(
                                controller: widget.controller,
                                focusNode: widget.focusNode,
                                onTap:
                                    (widget.attachmentPanelOpen ||
                                        widget.emojiPanelOpen)
                                    ? widget.onOpenKeyboard
                                    : null,
                                onChanged: (value) {
                                  _syncTextDirection();
                                  widget.onChanged?.call(value);
                                },
                                onSubmitted: (_) {
                                  if (widget.hasText) {
                                    widget.onSendText();
                                  }
                                },
                                textInputAction: TextInputAction.newline,
                                keyboardType: TextInputType.multiline,
                                minLines: 1,
                                maxLines: _maxInputLines,
                                textDirection: textDir,
                                // start follows textDirection (RTL/LTR) so
                                // mixed Arabic + emoji stay tightly packed.
                                textAlign: TextAlign.start,
                                textAlignVertical: TextAlignVertical.center,
                                cursorOpacityAnimates: true,
                                enableSuggestions: true,
                                contextMenuBuilder: (context, editableTextState) {
                                  if (SystemContextMenu.isSupported(context)) {
                                    return SystemContextMenu.editableText(
                                      editableTextState: editableTextState,
                                    );
                                  }
                                  final items = List<ContextMenuButtonItem>.of(
                                    editableTextState.contextMenuButtonItems,
                                  );
                                  final hasPaste = items.any(
                                    (item) =>
                                        item.type ==
                                        ContextMenuButtonType.paste,
                                  );
                                  if (!hasPaste) {
                                    items.insert(
                                      0,
                                      ContextMenuButtonItem(
                                        type: ContextMenuButtonType.paste,
                                        onPressed: () {
                                          editableTextState.pasteText(
                                            SelectionChangedCause.toolbar,
                                          );
                                        },
                                      ),
                                    );
                                  }
                                  return AdaptiveTextSelectionToolbar.buttonItems(
                                    anchors:
                                        editableTextState.contextMenuAnchors,
                                    buttonItems: items,
                                  );
                                },
                                style: fieldStyle,
                                strutStyle: StrutStyle(
                                  fontSize: 15.sp,
                                  height: 1.25,
                                  forceStrutHeight: true,
                                  leadingDistribution:
                                      TextLeadingDistribution.even,
                                ),
                                cursorColor: AppColors.brand(context),
                                decoration: InputDecoration(
                                  isCollapsed: true,
                                  isDense: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  filled: false,
                                  hintText: context.tr('Write a message'),
                                  hintStyle: fieldStyle.copyWith(
                                    color: look.muted,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  hintMaxLines: 1,
                                  // Equal top/bottom so glyphs sit centered
                                  // inside the fixed pill height.
                                  contentPadding: EdgeInsets.fromLTRB(
                                    10.w,
                                    verticalPad,
                                    2.w,
                                    verticalPad,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            key: widget.emojiButtonKey,
                            width: _barHeight,
                            height: _barHeight,
                            child: IconButton(
                              tooltip: context.tr(
                                widget.emojiPanelOpen ? 'Keyboard' : 'Emoji',
                              ),
                              onPressed: widget.onEmoji ?? () {},
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: _barHeight,
                                minHeight: _barHeight,
                              ),
                              icon: Icon(
                                widget.emojiPanelOpen
                                    ? Icons.keyboard_rounded
                                    : Icons.emoji_emotions_outlined,
                                color: widget.emojiPanelOpen
                                    ? look.accent
                                    : look.muted,
                                size: 21,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        widget.hasText
            ? IgnorePointer(
                ignoring: _recording,
                child: _CircleIconButton(
                  size: _barHeight,
                  label: context.tr(widget.isEditing ? 'Save' : 'Send'),
                  onPressed: widget.onSendText,
                  look: look,
                  filled: true,
                  icon: widget.isEditing
                      ? Icons.check_rounded
                      : Icons.send_rounded,
                ),
              )
            // Mic Listener must stay mounted + hittable during hold-to-send.
            : Semantics(
                button: true,
                label: context.tr('Record a voice message'),
                // A screen reader cannot hold: a double tap records hands-free.
                onTap: () {
                  if (widget.hasText || _recording || _starting) return;
                  unawaited(_startRecording(locked: true));
                },
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (e) {
                    if (widget.hasText || _recording || _starting) return;
                    _holdArmTimer?.cancel();
                    _pointerActive = true;
                    _holdArmed = false;
                    _finishHoldWhenReady = false;
                    _cancelHoldWhenReady = false;
                    _pointerStart = e.position;
                    _slideDx = 0;
                    _willCancel = false;
                    _holdArmTimer = Timer(
                      const Duration(milliseconds: 140),
                      () {
                        if (!_pointerActive || _recording || _starting) {
                          return;
                        }
                        _holdArmed = true;
                        unawaited(_startRecording(locked: false));
                      },
                    );
                  },
                  onPointerMove: (e) {
                    if (_holdArmed || _holdMode) {
                      _updateHoldSlide(e.position);
                    }
                  },
                  onPointerUp: (_) {
                    _holdArmTimer?.cancel();
                    final wasArmed = _holdArmed;
                    _pointerActive = false;
                    if (!wasArmed && !_recording && !_starting) {
                      unawaited(_startRecording(locked: true));
                      return;
                    }
                    _requestHoldFinish(send: !_willCancel);
                  },
                  onPointerCancel: (_) {
                    _holdArmTimer?.cancel();
                    _pointerActive = false;
                    if (_holdArmed || _holdMode) {
                      _requestHoldFinish(send: !_willCancel);
                    }
                  },
                  child: _RoundFace(
                    size: _barHeight,
                    look: look,
                    filled: true,
                    icon: Icons.mic_rounded,
                  ),
                ),
              ),
      ],
    );

    return ListenableBuilder(
      listenable: widget.focusNode ?? const AlwaysStoppedAnimation<int>(0),
      builder: (context, row) {
        final focused = widget.focusNode?.hasFocus ?? false;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(_pillInset),
          decoration: BoxDecoration(
            color: focused && !isDarkMode ? look.surface : look.background,
            borderRadius: BorderRadius.circular(_pillHeight / 2),
            border: Border.all(
              width: _pillLine,
              color: focused ? look.accent.withValues(alpha: .55) : look.border,
            ),
            boxShadow: isDarkMode
                ? null
                : [
                    BoxShadow(
                      color: look.primary.withValues(
                        alpha: focused ? .12 : .06,
                      ),
                      blurRadius: focused ? 18 : 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: row,
        );
      },
      child: row,
    );
  }

  Widget _buildRecordingRow({required bool isDarkMode}) {
    final surface = isDarkMode
        ? Colors.white.withOpacity(0.08)
        : AppColors.primary.withOpacity(0.06);
    final cancelSurface = const Color(0xFFD23A4E).withOpacity(0.12);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      height: _pillHeight,
      padding: const EdgeInsets.symmetric(horizontal: _pillInset),
      decoration: BoxDecoration(
        color: _willCancel ? cancelSurface : surface,
        borderRadius: BorderRadius.circular(_pillHeight / 2),
        border: Border.all(
          color: _willCancel
              ? const Color(0xFFD23A4E).withOpacity(0.35)
              : (isDarkMode
                    ? Colors.white.withOpacity(0.08)
                    : AppColors.primary.withOpacity(0.12)),
        ),
      ),
      child: Row(
        children: [
          if (_lockedMode)
            _RecIconButton(
              onTap: _onCancelTap,
              color: const Color(0xFFD23A4E).withOpacity(0.14),
              icon: Icons.delete_rounded,
              iconColor: const Color(0xFFD23A4E),
            )
          else
            SizedBox(width: 6.w),
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = _pulse.value;
              return Container(
                width: 10.r,
                height: 10.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFD23A4E),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(
                        0xFFEF4444,
                      ).withOpacity(0.25 + t * 0.45),
                      blurRadius: 6 + t * 10,
                      spreadRadius: t * 2,
                    ),
                  ],
                ),
              );
            },
          ),
          SizedBox(width: 8.w),
          Text(
            _format(_elapsed),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: _willCancel
                  ? context.tokens.danger
                  : (isDarkMode ? Colors.white : AppColors.title),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) {
                return _LiveWaveform(
                  level: _amp,
                  pulse: _pulse.value,
                  cancel: _willCancel,
                  isDark: isDarkMode,
                );
              },
            ),
          ),
          // Hold: slide-to-cancel hint + visible sliding mic.
          if (_holdMode) ...[
            SizedBox(width: 8.w),
            Flexible(
              child: Transform.translate(
                offset: Offset(_slideDx * 0.2, 0),
                child: Opacity(
                  opacity: (1 - (_slideDx.abs() / 140)).clamp(0.3, 1.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (!_willCancel) _SlideChevrons(isDark: isDarkMode),
                      Flexible(
                        child: Text(
                          _willCancel
                              ? context.tr(AppStrings.releaseToCancel)
                              : context.tr(AppStrings.slideToCancel),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: _willCancel
                                ? context.tokens.danger
                                : (isDarkMode
                                      ? Colors.white60
                                      : AppColors.description),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 6.w),
            Transform.translate(
              offset: Offset(_slideDx, 0),
              child: _micOrb(
                cancel: _willCancel,
                icon: _willCancel ? Icons.delete_rounded : Icons.mic_rounded,
                ampBoost: true,
              ),
            ),
          ],
          if (_lockedMode) ...[
            SizedBox(width: 8.w),
            Semantics(
              button: true,
              label: context.tr('Send'),
              child: GestureDetector(
                onTapDown: (_) {
                  if (_finishing) return;
                  setState(() => _sendPressed = true);
                },
                onTapCancel: () {
                  if (mounted) setState(() => _sendPressed = false);
                },
                onTapUp: (_) {
                  if (_finishing) return;
                  setState(() => _sendPressed = false);
                  unawaited(_finishRecording(send: true));
                },
                child: AnimatedScale(
                  scale: _sendPressed ? 0.86 : 1.0,
                  duration: const Duration(milliseconds: 90),
                  curve: Curves.easeOutCubic,
                  child: AnimatedOpacity(
                    opacity: _finishing ? 0.65 : 1,
                    duration: const Duration(milliseconds: 120),
                    child: _micOrb(
                      cancel: false,
                      icon: Icons.send_rounded,
                      ampBoost: false,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _micOrb({
    required bool cancel,
    required IconData icon,
    required bool ampBoost,
  }) {
    final color = cancel ? const Color(0xFFD23A4E) : AppColors.brand(context);
    final scale = cancel
        ? 0.92
        : (ampBoost ? (1.0 + (_amp.clamp(0.0, 1.0) * 0.14)) : 1.0);
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final ring = cancel ? 0.0 : (0.35 + _pulse.value * 0.55);
        return Transform.scale(
          scale: scale,
          child: Container(
            width: _barHeight,
            height: _barHeight,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              gradient: cancel ? null : context.nl.primaryGradient,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.28 + ring * 0.22),
                  blurRadius: 12 + ring * 10,
                  spreadRadius: ring * 1.5,
                ),
              ],
            ),
            child: child,
          ),
        );
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        child: Icon(
          icon,
          key: ValueKey(icon.codePoint),
          color: Colors.white,
          size: 19,
        ),
      ),
    );
  }
}

class _RecIconButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color color;
  final IconData icon;
  final Color iconColor;

  const _RecIconButton({
    required this.onTap,
    required this.color,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 6.w),
      child: Material(
        color: color,
        shape: const CircleBorder(),
        child: Semantics(
          button: true,
          label: iconSemanticLabel(context, icon),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 38,
              height: 38,
              child: Icon(icon, color: iconColor, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideChevrons extends StatelessWidget {
  final bool isDark;

  const _SlideChevrons({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final color = isDark
        ? Colors.white38
        : AppColors.description.withOpacity(0.7);
    // Drawn over each other: side by side they are wider than their place.
    return SizedBox(
      width: 14.sp + 8,
      height: 14.sp,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            child: Icon(
              Icons.chevron_left_rounded,
              size: 14.sp,
              color: color.withOpacity(0.45),
            ),
          ),
          Positioned(
            left: 8,
            child: Icon(Icons.chevron_left_rounded, size: 14.sp, color: color),
          ),
        ],
      ),
    );
  }
}

class _LiveWaveform extends StatelessWidget {
  final double level;
  final double pulse;
  final bool cancel;
  final bool isDark;

  const _LiveWaveform({
    required this.level,
    required this.pulse,
    required this.cancel,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final base = cancel
        ? const Color(0xFFD23A4E)
        : (isDark ? Colors.white : AppColors.primary);
    return SizedBox(
      height: 28.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(18, (i) {
          final mid = (i - 8.5).abs() / 8.5;
          final wave =
              (0.35 + level * 0.65) * (1 - mid * 0.35) +
              (pulse * 0.2 * (i.isEven ? 1 : 0.55));
          final h = (6.h + 20.h * wave.clamp(0.15, 1.0));
          return Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 1.w),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 70),
                curve: Curves.easeOut,
                height: h,
                decoration: BoxDecoration(
                  color: base.withOpacity(0.35 + wave * 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  /// Said by a screen reader.
  final String label;
  final double size;
  final VoidCallback onPressed;
  final NewLookColors look;
  final IconData icon;
  final bool filled;

  const _CircleIconButton({
    super.key,
    required this.label,
    required this.size,
    required this.onPressed,
    required this.look,
    required this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: _RoundFace(
      size: size,
      look: look,
      icon: icon,
      filled: filled,
      onTap: onPressed,
    ),
  );
}

/// A round button of the composer: tinted, or [filled] with the wine of the
/// main buttons. Its icon grows in when it changes.
class _RoundFace extends StatelessWidget {
  const _RoundFace({
    required this.size,
    required this.look,
    required this.icon,
    this.filled = false,
    this.onTap,
  });

  final double size;
  final NewLookColors look;
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final face = Center(
      child: TweenAnimationBuilder<double>(
        key: ValueKey(icon.codePoint),
        tween: Tween(begin: .6, end: 1),
        duration: NewLookMetrics.reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Icon(
          icon,
          size: filled ? 19 : 22,
          color: filled ? look.onPrimary : look.accent,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled
            ? null
            : look.accent.withValues(alpha: look.isDark ? .18 : .09),
        gradient: filled ? look.primaryGradient : null,
        boxShadow: filled && !look.isDark
            ? [
                BoxShadow(
                  color: look.primary.withValues(alpha: .28),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: onTap == null
          ? face
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: face,
              ),
            ),
    );
  }
}

/// Shows its child less [cover] pixels of its height.
class _CoveredLine extends SingleChildRenderObjectWidget {
  const _CoveredLine({required this.cover, required super.child});

  final double cover;

  @override
  _RenderCoveredLine createRenderObject(BuildContext context) =>
      _RenderCoveredLine(cover);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCoveredLine renderObject,
  ) {
    renderObject.cover = cover;
  }
}

class _RenderCoveredLine extends RenderProxyBox {
  _RenderCoveredLine(this._cover);

  double _cover;
  set cover(double value) {
    if (value == _cover) return;
    _cover = value;
    markNeedsLayout();
    markNeedsSemanticsUpdate();
  }

  final _clip = LayerHandle<ClipRectLayer>();

  Size _sizeFor(BoxConstraints constraints, Size child) =>
      constraints.constrain(
        Size(child.width, (child.height - _cover).clamp(0.0, child.height)),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeFor(constraints, child!.getDryLayout(constraints.loosen()));

  @override
  void performLayout() {
    child!.layout(constraints.loosen(), parentUsesSize: true);
    size = _sizeFor(constraints, child!.size);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (size.height <= 0) {
      _clip.layer = null;
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (hasSize && size.height > 0) {
      super.visitChildrenForSemantics(visitor);
    }
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}
