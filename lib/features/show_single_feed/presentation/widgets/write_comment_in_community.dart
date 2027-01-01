import 'dart:io';

import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/app/services/kept_form.dart';
import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/comment_recording_bar.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/post_limits.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/comment_media.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_fields.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_list.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_picker.dart';

import '../../../../exports.dart';
import 'comment_keyboard.dart';

class WriteCommentInCommunity extends StatefulWidget {
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final PostCommunityModel feed;
  final DoctorModel currentDoctorModel;
  final AiFilePicker picker;
  final AiRecorder Function() recorder;

  const WriteCommentInCommunity({
    super.key,
    required this.accountVerification,
    required this.isSyndicateCardRequired,
    required this.feed,
    required this.currentDoctorModel,
    this.picker = const PluginAiFilePicker(),
    this.recorder = PluginAiRecorder.new,
  });

  @override
  State<WriteCommentInCommunity> createState() =>
      _WriteCommentInCommunityState();
}

class _WriteCommentInCommunityState extends State<WriteCommentInCommunity> {
  late final HashtagTextEditingController _controller;
  MentionPicker? _picker;
  late final ShowSingleFeedCubit _cubit;
  late TextDirection _textDirection;
  late bool _hasText;

  /// Beside the words, not sent yet. They stay here until the server took
  /// them, so a comment that fails can be sent again.
  List<File> _pictures = const [];
  VoiceNoteDraft? _voice;
  VoiceNoteDraft? _preview;
  bool _picking = false;
  bool _recording = false;
  String? _micProblem;
  final _recordingBar = GlobalKey<CommentRecordingBarState>();

  bool get _hasFiles =>
      _pictures.isNotEmpty || _voice != null || _preview != null || _recording;

  bool get _hasSomething =>
      _hasText || _pictures.isNotEmpty || _voice != null || _preview != null;

  /// A case is discussed in words.
  bool get _takesFiles => !(widget.feed.casePost?.isCase ?? false);

  /// An unsent comment waits here, so leaving the post does not lose it.
  late final _kept = KeptForm('post-comment:${widget.feed.id}');

  TextDirection _appTextDirection() =>
      context.isRTL ? TextDirection.rtl : TextDirection.ltr;

  TextDirection _directionFor(String text) =>
      ChatTextDirection.resolve(text, fallback: _appTextDirection());

  TextStyle _hashtagStyle(Color primary) => TextStyle(
    color: primary,
    fontWeight: FontWeight.w700,
    fontFamily: 'IBMPlexSansArabic',
  );

  @override
  void initState() {
    super.initState();
    // A failed send is said above the box: its send button stays in reach.
    openMessageBoxes++;
    final cubit = context.read<ShowSingleFeedCubit>();
    // Empty: what was written here and not sent comes back by [_bringBack],
    // never the words of another post.
    _controller = HashtagTextEditingController(
      // Theme is not readable in initState; build() restyles it per mode.
      hashtagStyle: _hashtagStyle(AppColors.accent),
    );
    _picker = doctorsPicker(_controller);
    _cubit = cubit;
    cubit.writeName = _writeName;
    _hasText = _controller.text.trim().isNotEmpty;
    _textDirection = _hasText
        ? _directionFor(_controller.text)
        : _appTextDirection();
    _controller.addListener(() {
      cubit.commentContent.text = _controller.text;
      _keep();
      final nextHasText = _controller.text.trim().isNotEmpty;
      final nextDirection = _directionFor(_controller.text);
      if (!mounted) return;
      // Avoid rebuilding the whole composer on every keystroke.
      if (nextHasText != _hasText || nextDirection != _textDirection) {
        setState(() {
          _hasText = nextHasText;
          _textDirection = nextDirection;
        });
      }
    });
    unawaited(_bringBack());
  }

  void _keep() => _kept.write({
    if (_controller.text.trim().isNotEmpty) ...{
      'text': _controller.text,
      'mentions': Mention.listToJson(_controller.mentions),
    },
  });

  Future<void> _bringBack() async {
    final kept = await _kept.read();
    final text = kept?['text'];
    if (!mounted || text is! String || _controller.text.isNotEmpty) return;
    _controller.writeAgain(
      text,
      Mention.listFromJson(kept?['mentions']) ?? const [],
    );
  }

  /// Names the doctor whose reply is answered, before what is written.
  void _writeName(int doctorId, String name) {
    if (!mounted || _controller.mentions.any((m) => m.userId == doctorId)) {
      return;
    }
    _controller.selection = const TextSelection.collapsed(offset: 0);
    _controller.insertMention(userId: doctorId, name: name, start: 0);
  }

  Future<void> _addPictures() async {
    if (_picking) return;
    _picking = true;
    try {
      final picked = await widget.picker.photos();
      if (picked.isEmpty) return;
      final room = CommentLimits.pictures - _pictures.length;
      final added = picked.take(room).toList();
      final tooLarge = await PostLimits.tooLarge(added);
      final left = [...picked.skip(room), if (tooLarge != null) ...added];
      unawaited(deleteTempCopies(left));
      if (!mounted) return;
      if (tooLarge == null) {
        setState(() => _pictures = [..._pictures, ...added]);
      }
      if (tooLarge != null || picked.length > room) {
        customSnackBar(
          context: context,
          message: tooLarge ?? CommentLimits.tooManyPictures(context),
        );
      }
    } catch (error) {
      debugPrint('Comment pictures: $error');
      if (!mounted) return;
      customSnackBar(
        context: context,
        message: context.tr('The picture could not be opened. Try again.'),
      );
    } finally {
      _picking = false;
    }
  }

  void _removePicture(int index) {
    final gone = _pictures[index];
    setState(() => _pictures = [..._pictures]..removeAt(index));
    unawaited(deleteTempCopies([gone]));
  }

  Future<void> _addVoice() async {
    if (_picking || _recording || _voice != null || _preview != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _recording = true;
      _micProblem = null;
    });
  }

  void _setVoice(VoiceNoteDraft? voice) {
    final old = _voice;
    setState(() => _voice = voice);
    unawaited(old?.discard());
  }

  static void _discard(List<File> pictures, VoiceNoteDraft? voice) {
    unawaited(deleteTempCopies(pictures));
    unawaited(voice?.discard());
  }

  @override
  void dispose() {
    openMessageBoxes--;
    // While they are sent, [_submit] clears them.
    if (!_sending) {
      _discard(_pictures, _voice);
      unawaited(_preview?.discard());
    }
    if (_cubit.writeName == _writeName) _cubit.writeName = null;
    _picker?.dispose();
    unawaited(_kept.flush());
    _controller.dispose();
    super.dispose();
  }

  bool _sending = false;

  /// A comment or reply that was not sent (a word the community does not
  /// allow, a case's patient named, no connection): the words come back to be
  /// corrected, with the reason.
  void _giveBackRefused(
    ShowSingleFeedCubit cubit,
    String text,
    List<Mention> mentions,
  ) {
    if (!mounted) return;
    final reason = cubit.state.maybeWhen(
      orElse: () => '',
      loaded:
          (
            _,
            __,
            ___,
            ____,
            _____,
            message,
            ______,
            _______,
            ________,
            _________,
            __________,
            ___________,
          ) => message,
    );
    if (reason.isEmpty) return;
    if (_controller.text.isEmpty && text.isNotEmpty) {
      _controller.writeAgain(text, mentions);
    }
    customSnackBar(context: context, message: context.tr(reason));
    // The box is off while it sends: it takes the cursor back after that.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !cubit.isClosed) cubit.commentFocusNode.requestFocus();
    });
  }

  Future<void> _submit(ShowSingleFeedCubit cubit, dynamic commentsData) async {
    if (_sending) return;
    if (_recording) {
      final draft = await _recordingBar.currentState?.finish();
      if (!mounted) return;
      if (draft != null) _preview = draft;
      setState(() => _recording = false);
    }
    final written = _controller.written;
    final mentions = _controller.mentions;
    final text = written.shown;
    final voice = _voice ?? _preview;
    if (text.isEmpty && voice == null && _pictures.isEmpty) return;
    if (!await Agreements.ensure(context, Agreement.communityRules) ||
        !mounted) {
      return;
    }

    if (_sending) return;
    _sending = true;
    final pictures = _pictures;
    FocusManager.instance.primaryFocus?.unfocus();

    var sent = false;
    try {
      if (cubit.commentToReply != null) {
        sent = await cubit.createReplyOnComment(
          widget.feed.id.toString(),
          cubit.commentToReply!.id.toString(),
          cubit.commentToReply!,
          widget.currentDoctorModel,
          commentText: text,
          sentText: written.sent,
          pictures: pictures,
          voice: voice,
        );
      } else {
        sent = await cubit.createCommentOnPostInCommunity(
          widget.feed.id.toString(),
          text,
          widget.feed,
          commentsData ?? [],
          widget.currentDoctorModel,
          sentText: written.sent,
          pictures: pictures,
          voice: voice,
        );
      }
    } finally {
      _sending = false;
      if (!mounted) {
        _discard(pictures, voice);
      }
    }
    if (sent && mounted) {
      _controller.clear();
      cubit.commentContent.clear();
      _discard(pictures, voice);
      setState(() {
        _hasText = false;
        _textDirection = _appTextDirection();
        _pictures = const [];
        _voice = null;
        _preview = null;
      });
      unawaited(_kept.flush());
    } else if (!sent && mounted) {
      // The words, pictures and recording stay, so the comment can go again.
      setState(() {
        _voice = voice;
        _preview = null;
      });
    }
    _giveBackRefused(cubit, text, mentions);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = ShowSingleFeedCubit.get(context);

    return PermissionGuard(
      permission: AppPermissions.createFeedComment,
      child: LeaveGuard(
        unsaved: _hasFiles,
        message: context.tr('The files you added to the comment are not sent.'),
        child: CommentKeyboard(
          focusNode: cubit.commentFocusNode,
          // Hidden only while another field owns the keyboard (e.g. a poll
          // option). Always mounted, so the bar does not flash.
          builder: (context, _, elsewhere, child) => IgnorePointer(
            ignoring: elsewhere,
            child: Opacity(opacity: elsewhere ? 0 : 1, child: child),
          ),
          child: ListenableBuilder(
            listenable: cubit.commentFocusNode,
            builder: (context, _) {
              return BlocBuilder<ThemeBloc, ThemeState>(
                builder: (context, themeState) {
                  final isDark =
                      themeState is ThemeLoaded && themeState.isDarkMode;
                  final primary = HomeDashboardColors.primary(isDark);
                  // Hashtags in the brand red so they stand out from the text.
                  _controller.updateHashtagStyle(
                    _hashtagStyle(
                      isDark ? AppColors.darkAccent : AppColors.accent,
                    ),
                  );

                  return BlocBuilder<ShowSingleFeedCubit, ShowSingleFeedState>(
                    buildWhen: (previous, current) {
                      bool sendingOf(ShowSingleFeedState s) => s.maybeWhen(
                        loaded:
                            (
                              _,
                              __,
                              ___,
                              isSendCommentLoading,
                              ____,
                              _____,
                              ______,
                              _______,
                              ________,
                              isSendReplyLoading,
                              _________,
                              __________,
                            ) => isSendCommentLoading || isSendReplyLoading,
                        orElse: () => false,
                      );
                      List? commentsOf(ShowSingleFeedState s) => s.maybeWhen(
                        loaded:
                            (
                              commentsResponse,
                              _,
                              __,
                              ___,
                              ____,
                              _____,
                              ______,
                              _______,
                              ________,
                              _________,
                              __________,
                              ___________,
                            ) => commentsResponse.data?.data,
                        orElse: () => null,
                      );
                      return sendingOf(previous) != sendingOf(current) ||
                          !identical(commentsOf(previous), commentsOf(current));
                    },
                    builder: (context, state) {
                      final isSending = state.maybeWhen(
                        loaded:
                            (
                              _,
                              __,
                              ___,
                              isSendCommentLoading,
                              ____,
                              _____,
                              ______,
                              _______,
                              ________,
                              isSendReplyLoading,
                              _________,
                              __________,
                            ) => isSendCommentLoading || isSendReplyLoading,
                        orElse: () => false,
                      );

                      final commentsData = state.maybeWhen(
                        loaded:
                            (
                              commentsResponse,
                              _,
                              __,
                              ___,
                              ____,
                              _____,
                              ______,
                              _______,
                              ________,
                              _________,
                              __________,
                              ___________,
                            ) => commentsResponse.data?.data,
                        orElse: () => null,
                      );

                      final canSend =
                          !isSending && (_hasSomething || _recording);

                      return _ComposerShell(
                        isDark: isDark,
                        primary: primary,
                        replyingTo: cubit.replyToAnswer ?? cubit.commentToReply,
                        hasText: _hasText,
                        canSend: canSend,
                        isSending: isSending,
                        controller: _controller,
                        picker: _picker,
                        textDirection: _textDirection,
                        focusNode: cubit.commentFocusNode,
                        onClearReply: () {
                          cubit.clearReplyTarget();
                          setState(() {});
                        },
                        onSend: () => _submit(cubit, commentsData),
                        uploadProgress: cubit.uploadProgress,
                        files: _pictures.isNotEmpty || _voice != null
                            ? CommentDraftFiles(
                                pictures: _pictures,
                                voice: _voice,
                                onRemovePicture: isSending
                                    ? null
                                    : _removePicture,
                                onRemoveVoice: isSending
                                    ? null
                                    : () => _setVoice(null),
                              )
                            : null,
                        pictureCount: _pictures.length,
                        hasVoiceDraft: _voice != null,
                        takesFiles: _takesFiles,
                        showMic:
                            _takesFiles &&
                            _voice == null &&
                            _preview == null &&
                            !_recording,
                        trailingMic:
                            _takesFiles &&
                            !_hasSomething &&
                            !_recording &&
                            _preview == null,
                        recording: _recording,
                        preview: _preview,
                        recordingBar: _recordingBar,
                        recorder: widget.recorder,
                        micProblem: _micProblem,
                        onAddPicture:
                            isSending ||
                                _recording ||
                                _pictures.length >= CommentLimits.pictures
                            ? null
                            : _addPictures,
                        onAddVoice: isSending ? null : _addVoice,
                        onRecordReady: (draft) => setState(() {
                          _recording = false;
                          _preview = draft;
                        }),
                        onRecordCancel: () =>
                            setState(() => _recording = false),
                        onRecordProblem: (problem) => setState(() {
                          _recording = false;
                          _micProblem = problem;
                        }),
                        onPreviewDiscard: () {
                          final draft = _preview;
                          setState(() => _preview = null);
                          unawaited(draft?.discard());
                        },
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ComposerShell extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final dynamic replyingTo;
  final bool hasText;
  final bool canSend;
  final bool isSending;
  final TextEditingController controller;
  final MentionPicker? picker;
  final TextDirection textDirection;
  final FocusNode focusNode;
  final VoidCallback onClearReply;
  final VoidCallback onSend;
  final ValueListenable<double?> uploadProgress;

  /// What goes with the words, null when there is nothing.
  final Widget? files;
  final int pictureCount;
  final bool hasVoiceDraft;
  final bool takesFiles;
  final bool showMic;
  final bool trailingMic;
  final bool recording;
  final VoiceNoteDraft? preview;
  final GlobalKey<CommentRecordingBarState> recordingBar;
  final AiRecorder Function() recorder;
  final String? micProblem;
  final VoidCallback? onAddPicture;
  final VoidCallback? onAddVoice;
  final ValueChanged<VoiceNoteDraft> onRecordReady;
  final VoidCallback onRecordCancel;
  final ValueChanged<String> onRecordProblem;
  final VoidCallback onPreviewDiscard;

  const _ComposerShell({
    required this.isDark,
    required this.primary,
    required this.replyingTo,
    required this.hasText,
    required this.canSend,
    required this.isSending,
    required this.controller,
    required this.picker,
    required this.textDirection,
    required this.focusNode,
    required this.onClearReply,
    required this.onSend,
    required this.uploadProgress,
    required this.files,
    required this.pictureCount,
    required this.hasVoiceDraft,
    required this.takesFiles,
    required this.showMic,
    required this.trailingMic,
    required this.recording,
    required this.preview,
    required this.recordingBar,
    required this.recorder,
    required this.micProblem,
    required this.onAddPicture,
    required this.onAddVoice,
    required this.onRecordReady,
    required this.onRecordCancel,
    required this.onRecordProblem,
    required this.onPreviewDiscard,
  });

  @override
  Widget build(BuildContext context) {
    final replyName = replyingTo == null
        ? null
        : doctorDisplayName(replyingTo.doctor);

    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF211B1E) : Colors.white,
          border: Border(
            top: BorderSide(
              color: HomeDashboardColors.border(isDark).withValues(alpha: 0.85),
            ),
          ),
        ),
        child: CommentKeyboard(
          focusNode: focusNode,
          builder: (context, inset, _, child) => Padding(
            padding: EdgeInsets.fromLTRB(12, 10, 12, 10 + inset),
            child: child,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (picker case final picker?)
                MentionList(
                  picker: picker,
                  margin: const EdgeInsets.only(bottom: 8),
                ),
              if (replyName != null) ...[
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: isDark ? 0.16 : 0.08),
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: primary.withValues(alpha: 0.22)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.reply_rounded, size: 14.sp, color: primary),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          '${context.tr(AppStrings.replyTo)} @$replyName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w700,
                            color: HomeDashboardColors.title(isDark),
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: context.tr('Close'),
                        child: GestureDetector(
                          onTap: onClearReply,
                          child: Icon(
                            Icons.close_rounded,
                            size: 16.sp,
                            color: HomeDashboardColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (micProblem case final problem?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    context.tr(problem),
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 1.35,
                      color: HomeDashboardColors.subtitle(isDark),
                    ),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: _inputBar(context)),
                  const SizedBox(width: 8),
                  if (trailingMic)
                    _TrailingMic(onPressed: isSending ? null : onAddVoice)
                  else
                    _SendCommentButton(
                      isDark: isDark,
                      primary: primary,
                      canSend: canSend,
                      isSending: isSending,
                      onSend: onSend,
                      progress: uploadProgress,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputBar(BuildContext context) {
    final fieldColor = isDark ? AppColors.darkSurface : const Color(0xFFEFE9DE);
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      decoration: BoxDecoration(
        color: fieldColor,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(vertical: 4),
      // A new line has to move one picture above the words, and the parent
      // does not rebuild on every keystroke.
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => LayoutBuilder(
          builder: (context, constraints) {
            final beside = _pictureBesideText(context, constraints.maxWidth);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (files case final files? when !beside)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 12, 4),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight:
                            (MediaQuery.sizeOf(context).height -
                                MediaQuery.viewInsetsOf(context).bottom) *
                            .3,
                      ),
                      child: SingleChildScrollView(child: files),
                    ),
                  ),
                if (recording)
                  CommentRecordingBar(
                    key: recordingBar,
                    recorder: recorder,
                    isDark: isDark,
                    onReady: onRecordReady,
                    onCancel: onRecordCancel,
                    onProblem: onRecordProblem,
                  )
                else if (preview case final draft?)
                  CommentVoicePreview(
                    draft: draft,
                    onDiscard: onPreviewDiscard,
                  )
                else
                  Row(
                    crossAxisAlignment: beside
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.end,
                    children: [
                      if (beside)
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            12,
                            4,
                            8,
                            4,
                          ),
                          child: files,
                        ),
                      Expanded(
                        child: _textField(context, startInset: beside ? 4 : 20),
                      ),
                      if (showMic && !trailingMic)
                        _AddFileButton(
                          key: const ValueKey('comment-add-voice'),
                          icon: Icons.mic_none_rounded,
                          label: context.tr('Record a voice note'),
                          color: primary,
                          onPressed: onAddVoice,
                        ),
                      if (takesFiles)
                        _AddFileButton(
                          key: const ValueKey('comment-add-picture'),
                          icon: Icons.image_outlined,
                          label: context.tr('Add pictures'),
                          color: primary,
                          onPressed: onAddPicture,
                        ),
                      if (takesFiles) const SizedBox(width: 4),
                    ],
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// One picture shares the row with a single line, the way the pill is drawn.
  /// More pictures, a voice note, or a second line put the files above the words.
  bool _pictureBesideText(BuildContext context, double pillWidth) {
    if (files == null ||
        hasVoiceDraft ||
        pictureCount != 1 ||
        recording ||
        preview != null) {
      return false;
    }
    final text = controller.text;
    if (text.contains('\n')) return false;
    final icons =
        (showMic && !trailingMic ? 40.0 : 0) + (takesFiles ? 44.0 : 0);
    final textWidth = pillWidth - 12 - 64 - 8 - icons - 8;
    if (textWidth < 48) return false;
    if (text.trim().isEmpty) return true;
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 14.sp,
          height: 1.2,
          fontWeight: FontWeight.w400,
          fontFamily: 'IBMPlexSansArabic',
        ),
      ),
      textDirection: textDirection,
      maxLines: 1,
    )..layout(maxWidth: textWidth);
    return !painter.didExceedMaxLines;
  }

  Widget _textField(BuildContext context, {required double startInset}) {
    const maxLines = 5;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: 40,
        maxHeight: 40.0 * maxLines,
      ),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          MentionKeys(
            picker: picker,
            child: SendWithKeys(
              onSend: canSend ? onSend : null,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: !isSending,
                cursorColor: primary,
                minLines: 1,
                maxLines: maxLines,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textDirection: textDirection,
                textAlign: TextAlign.start,
                textAlignVertical: TextAlignVertical.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  height: 1.2,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'IBMPlexSansArabic',
                  color: HomeDashboardColors.title(isDark),
                ),
                // The app theme draws a filled box on every field. This pill
                // is the only box, in every state of the field.
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  contentPadding: EdgeInsetsDirectional.fromSTEB(
                    startInset,
                    10,
                    8,
                    10,
                  ),
                ),
              ),
            ),
          ),
          if (!hasText)
            IgnorePointer(
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: startInset, end: 8),
                child: Text(
                  context.isDesktopLayout
                      ? '${context.tr(AppStrings.writeComment)} (${context.tr('Ctrl+Enter sends')})'
                      : context.tr(AppStrings.writeComment),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  textDirection: textDirection,
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 1.2,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'IBMPlexSansArabic',
                    color: HomeDashboardColors.subtitle(isDark),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TrailingMic extends StatelessWidget {
  const _TrailingMic({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = HomeDashboardColors.primary(isDark);
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(shape: BoxShape.circle, color: primary),
      child: IconButton(
        key: const ValueKey('comment-add-voice'),
        tooltip: context.tr('Record a voice note'),
        onPressed: onPressed,
        icon: const Icon(Icons.mic_none_rounded, color: Colors.white),
      ),
    );
  }
}

class _AddFileButton extends StatelessWidget {
  const _AddFileButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    icon: Icon(icon, size: 22),
    color: color,
    padding: EdgeInsets.zero,
    visualDensity: VisualDensity.standard,
    style: IconButton.styleFrom(
      minimumSize: const Size(40, 40),
      maximumSize: const Size(40, 40),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
  );
}

class _SendCommentButton extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final bool canSend;
  final bool isSending;
  final VoidCallback onSend;
  final ValueListenable<double?> progress;

  const _SendCommentButton({
    required this.isDark,
    required this.primary,
    required this.canSend,
    required this.isSending,
    required this.onSend,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final active = canSend || isSending;
    final idleColor = isDark ? AppColors.darkSurface : const Color(0xFFEFE9DE);
    final iconIdle = HomeDashboardColors.subtitle(isDark);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: active ? 1 : 0),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) {
        final bg = Color.lerp(idleColor, primary, t)!;
        final iconColor = Color.lerp(iconIdle, Colors.white, t)!;
        final shadowOpacity = 0.28 * t;

        return Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            boxShadow: [
              BoxShadow(
                color: primary.withValues(alpha: shadowOpacity),
                blurRadius: 8 * t,
                offset: Offset(0, 3 * t),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              button: true,
              label: context.tr('Send'),
              child: InkWell(
                onTap: canSend ? onSend : null,
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: isSending
                        ? SizedBox(
                            key: const ValueKey('sending'),
                            width: 16,
                            height: 16,
                            child: ValueListenableBuilder<double?>(
                              valueListenable: progress,
                              builder: (context, sent, _) =>
                                  CircularProgressIndicator(
                                    strokeWidth: 2,
                                    // Turns when the server is at work on it.
                                    value:
                                        sent == null || sent <= 0 || sent >= 1
                                        ? null
                                        : sent,
                                    color: Colors.white,
                                  ),
                            ),
                          )
                        : Icon(
                            Icons.send_rounded,
                            key: const ValueKey('idle'),
                            size: 18.sp,
                            color: iconColor,
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
