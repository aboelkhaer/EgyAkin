import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/count_line.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat/data/services/chat_outbox.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_letter_count.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'dart:io';

import 'package:egy_akin/app/routes/desktop_route_overlay.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart' hide ImageSource;
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_fields.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_picker.dart';
import 'package:egy_akin/features/chat/data/mappers/chat_mappers.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/models/chat_composer_activity.dart';
import 'package:egy_akin/features/chat/data/models/chat_composer_activity_labels.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat_room/presentation/cubit/chat_room_cubit.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_chat_readers.dart';
import 'package:egy_akin/features/chat_room/presentation/cubit/chat_room_state.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_attachment_panel.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_emoji_panel.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_input_bar.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_message_list.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_room_background.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_room_loading_shimmer.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_message_overlay.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_room_header.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_selection_header.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_delete_messages_sheet.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_reactions_bottom_sheet.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_reply_banner.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_pending_files_banner.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_seen_by_sheet.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_typing_indicator.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';

class ChatRoomScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final String? peerDisplayName;
  final String? peerInitials;
  final bool? peerVerified;
  final bool? peerIsOnline;
  final String? chatType;
  final int? contextId;
  final int? conversationId;
  final String? peerImageUrl;
  /// When set, scrolls to and flashes this message after the room loads.
  final String? focusMessageId;
  /// Set when the room is a pane beside the inbox list (wide windows) rather
  /// than a pushed route; closing calls this instead of popping.
  final VoidCallback? onClose;

  const ChatRoomScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.peerDisplayName,
    this.peerInitials,
    this.peerVerified,
    this.peerIsOnline,
    this.chatType,
    this.contextId,
    this.conversationId,
    this.peerImageUrl,
    this.focusMessageId,
    this.onClose,
  });

  bool get usesApi => chatType != null && contextId != null;

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin, RouteAware {
  static final ValueNotifier<int> _noBlockRevision = ValueNotifier<int>(0);
  static const Duration _chromeAnimDuration = Duration(milliseconds: 280);
  static const Duration _composerSwapDuration = Duration(milliseconds: 420);

  ChatRoomCubit? _chatCubit;
  bool _routeObserved = false;
  bool _isUnblocking = false;

  final HashtagTextEditingController _messageController =
      HashtagTextEditingController(
    hashtagStyle: const TextStyle(
      color: AppColors.accent,
      fontWeight: FontWeight.w700,
      fontFamily: 'IBMPlexSansArabic',
      height: 1.2,
    ),
  );
  final FocusNode _messageFocusNode = FocusNode();

  /// What was in the box when the doctor began to edit an older message.
  ChatDraft? _beforeEdit;
  MentionPicker? _mentionPicker;
  late List<ChatMessageItem> _messages = [];
  int? _overlayMessageIndex;

  /// In [_overlayHostKey] coordinates.
  Rect? _overlayAnchorRect;

  /// Stack the message overlay paints in. It starts at the window origin only
  /// on phones; the inbox pane and tablet page frame offset it.
  final GlobalKey _overlayHostKey = GlobalKey();
  bool _attachmentPanelOpen = false;
  bool _emojiPanelOpen = false;

  /// Panel still painted while its close animation finishes.
  bool _closingAttachmentPanel = false;
  bool _closingEmojiPanel = false;

  /// Last known system keyboard height — emoji/attach panels match this.
  double _keyboardHeight = 0;

  /// Keep composer elevated while the system keyboard is animating in
  /// (emoji/attach → keyboard), so the field never drops to the bottom.
  bool _holdingKeyboardInset = false;
  Timer? _holdKeyboardInsetTimer;
  late final AnimationController _chromeController;
  Animation<double>? _chromeAnimation;
  double _chromeHeight = 0;
  bool _chromeAnimating = false;
  bool _restoreKeyboardAfterOverlay = false;
  bool _overlayLockPosition = true;
  bool _overlayAnchorFromBottom = false;
  double _keyboardInsetAtOverlayOpen = 0;
  double _headerOverlayHeight = 0;
  final ImagePicker _imagePicker = ImagePicker();
  final Map<int, GlobalKey> _messageTileKeys = {};
  final GlobalKey<ChatMessageListState> _messageListKey =
      GlobalKey<ChatMessageListState>();
  String? _flashMessageId;
  bool _isSeekingMessage = false;
  bool _didHandleFocusMessage = false;
  String? _headerDisplayName;
  String? _headerImageUrl;
  bool _selectionMode = false;
  ChatSelectionIntent? _selectionIntent;
  final Set<String> _selectedMessageIds = {};
  /// Pictures and documents that wait over the message box for Send.
  final List<File> _pendingFiles = [];

  /// How many messages came since this chat was last open, and the first one.
  int _newCount = 0;
  String? _firstNewMessageId;

  /// Where the small windows of the box open on a wide window.
  final GlobalKey _attachButtonKey = GlobalKey();
  final GlobalKey _emojiButtonKey = GlobalKey();
  bool _askedForRules = false;

  String get _peerDisplayName =>
      _headerDisplayName ??
      widget.peerDisplayName ??
      context.tr('Chat');

  String? get _peerImageUrl => _headerImageUrl ?? widget.peerImageUrl;

  String? _resolvedPeerImageUrl(BuildContext context) {
    final local = _peerImageUrl?.trim();
    if (local != null && local.isNotEmpty) return local;
    if (!widget.usesApi) return null;
    try {
      final fromCubit = context.read<ChatRoomCubit>().peerImageUrl?.trim();
      if (fromCubit != null && fromCubit.isNotEmpty) return fromCubit;
    } catch (_) {}
    return null;
  }

  String get _peerInitials {
    if (widget.peerInitials != null && widget.peerInitials!.isNotEmpty) {
      return widget.peerInitials!;
    }
    return ChatMappers.inboxAvatarInitials(
      chatType: widget.chatType,
      displayTitle: _peerDisplayName,
    );
  }

  bool get _peerVerified {
    // Verification badge is for private doctor chats only — not groups.
    if (_isGroupChat) return false;
    return widget.peerVerified ??
        (widget.homeDataModel.isSyndicateCardRequired == 'Verified' ||
            (widget.homeDataModel.verified ?? false));
  }

  /// Never default to online — that caused Online→Offline flicker while loading.
  bool get _peerIsOnline => widget.peerIsOnline ?? false;

  @override
  void initState() {
    super.initState();
    // Right-click opens the message menu; the browser's menu would cover it.
    BrowserContextMenuLock.acquire();
    openMessageBoxes++;
    WidgetsBinding.instance.addObserver(this);
    _messageFocusNode.addListener(_onComposerFocusChanged);
    _chromeController = AnimationController(
      vsync: this,
      duration: _chromeAnimDuration,
    );
    _chromeController.addListener(_onChromeAnimationTick);
    _chromeController.addStatusListener(_onChromeAnimationStatus);
    if (widget.usesApi && _isGroupChat) {
      final cubit = context.read<ChatRoomCubit>();
      _mentionPicker = membersPicker(
        _messageController,
        members: () => cubit.participants,
        myId: widget.currentDoctorModel.id,
        onInserted: cubit.onComposerChanged,
      );
    }
    if (widget.usesApi && GetIt.I.isRegistered<InboxCubit>()) {
      _newCount = GetIt.I<InboxCubit>().newMessagesOnOpening(
        chatType: widget.chatType!,
        contextId: widget.contextId!,
      );
    }
    if (widget.usesApi) {
      _messageController.addListener(_keepDraft);
      unawaited(_restoreDraft());
      // Cubit.init already kicks off loadMessages; keep a safety call for
      // routes that mount without going through init.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final cubit = context.read<ChatRoomCubit>();
        cubit.state.maybeWhen(
          initial: () => cubit.loadMessages(),
          orElse: () {},
        );
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _chromeHeight = _idleChromeHeight(context);
    });
  }

  /// The unfinished message of this chat goes back in the box.
  Future<void> _restoreDraft() async {
    await ChatDrafts.instance.ensureLoaded();
    if (!mounted || _isEditing || _messageController.text.isNotEmpty) return;
    final draft = ChatDrafts.instance.of(widget.chatType!, widget.contextId!);
    if (draft != null) _writeInBox(draft);
  }

  void _keepDraft() {
    // The text of an older message is not a draft.
    if (_isEditing) return;
    ChatDrafts.instance.keep(widget.chatType!, widget.contextId!, _inBox);
  }

  bool get _isEditing => _chatCubit?.editingMessage != null;

  ChatDraft get _inBox =>
      ChatDraft(_messageController.text, _messageController.mentions);

  void _writeInBox(ChatDraft draft) {
    _messageController.writeAgain(draft.text, draft.mentions);
    _messageController.selection = TextSelection.collapsed(
      offset: draft.text.length,
    );
  }

  void _startEditing(ChatMessageItem message, {ChatDraft? text}) {
    if (!_isEditing) _beforeEdit = _inBox;
    _chatCubit!.setEditing(message);
    _writeInBox(text ?? ChatDraft(message.text, message.mentions ?? const []));
  }

  /// The edit is over, saved or not: the message begun before it comes back.
  void _endEditing() {
    if (_isEditing) _chatCubit!.clearEditing();
    final before = _beforeEdit;
    _beforeEdit = null;
    if (before != null) _writeInBox(before);
  }

  void _startReply(ChatMessageItem message) {
    if (_isEditing) _endEditing();
    _chatCubit!.setReplyTo(message);
  }

  /// "Resend" under a message that was not sent. One that would be refused
  /// again gives its words back to the box instead.
  Future<void> _onNotSentTap(ChatMessageItem message) async {
    final tempId = message.clientTempId;
    if (tempId == null) return;
    final cubit = context.read<ChatRoomCubit>();
    if (message.canResend) {
      unawaited(cubit.resendMessage(tempId));
      return;
    }
    // Its words come back to the box; what is attached does not.
    if (message.attachments.any((a) => a.isLocal) && !message.filesLost) {
      final hasWords = message.text.trim().isNotEmpty;
      final sure = await askToDelete(
        context,
        title: context.tr(AppStrings.chatRemoveUnsentTitle),
        message: context.tr(
          hasWords
              ? AppStrings.chatRemoveUnsentWords
              : AppStrings.chatRemoveUnsentFiles,
        ),
      );
      if (!sure || !mounted) return;
    }
    if (_isEditing) _endEditing();
    final words = cubit.takeBackUnsent(tempId);
    if (words == null) return;
    final now = _inBox;
    _writeInBox(now.isEmpty ? ChatDraft(words) : ChatDraft('$words\n${now.text}'));
    _messageFocusNode.requestFocus();
  }

  void _scheduleFocusMessageJump() {
    final target = widget.focusMessageId?.trim();
    if (target == null || target.isEmpty || _didHandleFocusMessage) return;
    _didHandleFocusMessage = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Let the list finish its first layout after load.
      await Future<void>.delayed(const Duration(milliseconds: 180));
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      await _jumpToMessageId(target);
    });
  }

  /// Finds where the new messages start and opens the chat there. More than
  /// one page back is not looked for: the line then stands at the oldest one
  /// that is loaded after a few tries.
  Future<void> _openAtFirstNew() async {
    if (_newCount == 0 || _firstNewMessageId != null) return;
    final wanted = _newCount;
    final cubit = context.read<ChatRoomCubit>();
    List<ChatMessageItem> received() => [
          for (final m in _messagesFromState(cubit.state))
            if (!m.isOutgoing && !m.isSystem) m,
        ];
    var messages = received();
    _firstNewMessageId = '';
    for (var tries = 0; messages.length < wanted && tries < 5; tries++) {
      final before = messages.length;
      await cubit.loadOlderMessages();
      if (!mounted) return;
      messages = received();
      if (messages.length == before) break;
    }
    if (messages.isEmpty) return;
    final from = messages.length < wanted ? 0 : messages.length - wanted;
    final first = messages[from].id;
    setState(() => _firstNewMessageId = first);
    // One or two are on the screen anyway, and a message that was asked for
    // comes first.
    if (wanted < 3 || (widget.focusMessageId?.trim().isNotEmpty ?? false)) {
      return;
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await _messageListKey.currentState?.scrollToMessageId(first);
  }

  void _onChromeAnimationTick() {
    if (!mounted || _chromeAnimation == null) return;
    setState(() => _chromeHeight = _chromeAnimation!.value);
  }

  void _onChromeAnimationStatus(AnimationStatus status) {
    // Ignore dismissed — forward(from: 0) emits it when restarting.
    if (status != AnimationStatus.completed) return;
    if (!mounted) return;
    setState(() {
      _chromeAnimating = false;
      _closingAttachmentPanel = false;
      _closingEmojiPanel = false;
    });
  }

  void _onComposerFocusChanged() {
    // The rules come before anything is written, not after.
    if (_messageFocusNode.hasFocus && widget.usesApi && !_askedForRules) {
      _askedForRules = true;
      unawaited(Agreements.ensure(context, Agreement.communityRules));
    }
    if (_messageFocusNode.hasFocus &&
        (_isBottomPanelOpen || _closingAttachmentPanel || _closingEmojiPanel)) {
      _chromeController.stop();
      _chromeAnimating = false;
      _closingAttachmentPanel = false;
      _closingEmojiPanel = false;
      setState(() {
        _emojiPanelOpen = false;
        _attachmentPanelOpen = false;
        _holdingKeyboardInset = true;
      });
      _armKeyboardInsetHold();
    }
  }

  /// The tallest the emoji and attachment panels may be on this screen.
  double _maxPanelHeight(BuildContext context) =>
      MediaQuery.sizeOf(context).height * 0.5;

  /// The system can report an inset far taller than any keyboard for a
  /// moment; such a value is not kept.
  bool _isKeyboardHeight(double inset, double screenH) =>
      inset >= 180 && inset <= screenH * 0.5;

  void _rememberKeyboardHeight(BuildContext context) {
    final inset = _liveKeyboardInset(context);
    // Only grow — while the keyboard dismisses, insets shrink through
    // intermediate values; storing those made the attach/emoji panel shorter
    // than the real keyboard next time.
    if (_isKeyboardHeight(inset, MediaQuery.sizeOf(context).height) &&
        inset > _keyboardHeight) {
      _keyboardHeight = inset;
    }
  }

  /// Prefer the larger of MediaQuery + platform viewInsets (most reliable).
  double _liveKeyboardInset(BuildContext context) {
    final mqInset = MediaQuery.viewInsetsOf(context).bottom;
    double platformInset = 0;
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isNotEmpty) {
      final view = views.first;
      platformInset = view.viewInsets.bottom / view.devicePixelRatio;
    }
    return mqInset > platformInset ? mqInset : platformInset;
  }

  bool get _isBottomPanelOpen => _attachmentPanelOpen || _emojiPanelOpen;

  bool get _isRenderingAttachmentPanel =>
      _attachmentPanelOpen || _closingAttachmentPanel;

  bool get _isRenderingEmojiPanel => _emojiPanelOpen || _closingEmojiPanel;

  /// Shared height for emoji + attachment panels (= last full keyboard height).
  double _composerPanelHeight(BuildContext context) {
    final screenH = MediaQuery.sizeOf(context).height;
    if (_isKeyboardHeight(_keyboardHeight, screenH)) return _keyboardHeight;
    final fallback = (screenH * 0.42).clamp(280.0, 360.0);
    final maxH = _maxPanelHeight(context);
    return fallback > maxH ? maxH : fallback;
  }

  double _idleChromeHeight(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final safe = MediaQuery.viewPaddingOf(context).bottom;
    return inset > safe ? inset : safe;
  }

  /// WhatsApp: reserve bottom space for keyboard OR our panel — never collapse
  /// the composer to the screen bottom while switching.
  double _bottomInset(BuildContext context) {
    if (_chromeAnimating) {
      final maxH = _maxPanelHeight(context);
      return _chromeHeight > maxH ? maxH : _chromeHeight;
    }

    if (_isBottomPanelOpen || _holdingKeyboardInset) {
      return _composerPanelHeight(context);
    }

    return _idleChromeHeight(context);
  }

  /// How far the keyboard, or a panel in its place, stands above the
  /// composer's resting place.
  double _composerRise(BuildContext context) {
    final safe = MediaQuery.viewPaddingOf(context).bottom;
    final rise = _bottomInset(context) - safe;
    return rise > 0 ? rise : 0;
  }

  void _animateChromeHeight({
    required double from,
    required double to,
  }) {
    if ((from - to).abs() < 1) {
      _chromeController.stop();
      _chromeAnimating = false;
      _chromeHeight = to;
      if (mounted) setState(() {});
      return;
    }
    // Match keyboard feel: longer travel ≈ ~280ms.
    final distance = (to - from).abs();
    final ms = (180 + (distance / 360) * 120).clamp(180, 300).round();
    _chromeController.duration = Duration(milliseconds: ms);
    _chromeAnimating = true;
    _chromeHeight = from;
    _chromeAnimation = Tween<double>(begin: from, end: to).animate(
      CurvedAnimation(
        parent: _chromeController,
        curve: Curves.easeOutCubic,
      ),
    );
    _chromeController.forward(from: 0);
    if (mounted) setState(() {});
  }

  void _armKeyboardInsetHold() {
    _holdKeyboardInsetTimer?.cancel();
    // Safety: if the keyboard never opens, don't leave empty space forever.
    _holdKeyboardInsetTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted || !_holdingKeyboardInset) return;
      setState(() => _holdingKeyboardInset = false);
    });
  }

  void _releaseKeyboardInsetHoldIfReady(double inset) {
    if (!_holdingKeyboardInset || !mounted) return;
    final held = _composerPanelHeight(context);
    // Wait until the keyboard is essentially at full height.
    if (inset < held - 2) return;
    _holdKeyboardInsetTimer?.cancel();
    _holdKeyboardInsetTimer = null;
    setState(() => _holdingKeyboardInset = false);
  }

  void _showSystemKeyboardFromPanel() {
    _chromeController.stop();
    _chromeAnimating = false;
    _closingAttachmentPanel = false;
    _closingEmojiPanel = false;
    setState(() {
      _attachmentPanelOpen = false;
      _emojiPanelOpen = false;
      _holdingKeyboardInset = true;
    });
    _armKeyboardInsetHold();
    // Focus after this frame so the held inset is committed first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _messageFocusNode.requestFocus();
    });
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return;
    final view = views.first;
    final inset = view.viewInsets.bottom / view.devicePixelRatio;
    // Only record the peak keyboard height (ignore dismiss animation).
    final screenH = view.physicalSize.height / view.devicePixelRatio;
    if (_isKeyboardHeight(inset, screenH) && inset > _keyboardHeight) {
      _keyboardHeight = inset;
    }
    if (!_holdingKeyboardInset || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_holdingKeyboardInset) return;
      _releaseKeyboardInsetHoldIfReady(inset);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state != AppLifecycleState.resumed) ChatDrafts.instance.flush();
    // While we were backgrounded, peer push-ack → delivered may have fired
    // on Ably without us. Soft-refresh to pick up ✓✓ / seen.
    if (state == AppLifecycleState.resumed && widget.usesApi && mounted) {
      unawaited(context.read<ChatRoomCubit>().loadMessages(refresh: false));
    }
  }

  List<ChatMessageItem> _messagesFromState(ChatRoomState state) {
    return state.maybeWhen(
      loaded: (messages, _, __, ___, ____, _____, ______, ________, _________,
              __________, ___________, ____________) =>
          messages,
      orElse: () => const [],
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.usesApi) _chatCubit ??= context.read<ChatRoomCubit>();
    if (!_routeObserved) {
      final route = ModalRoute.of(context);
      if (route != null) {
        appRouteObserver.subscribe(this, route);
        _routeObserved = true;
      }
    }
  }

  /// A chat pushed on top of this one (push tap / forward) just closed.
  @override
  void didPopNext() {
    _chatCubit?.onVisibleAgain();
  }

  void _clearActiveChat() {
    try {
      if (GetIt.I.isRegistered<ChatRealtimeService>()) {
        GetIt.I<ChatRealtimeService>().clearActiveChat(
          conversationId: _chatCubit?.conversationId ?? widget.conversationId,
        );
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Picked and never sent.
    unawaited(deleteTempCopies(List.of(_pendingFiles)));
    if (_routeObserved) appRouteObserver.unsubscribe(this);
    // Clear active chat immediately so inbox treats new messages as unread
    // (don't wait for async Cubit.close / getMessages).
    _clearActiveChat();
    _messageFocusNode.removeListener(_onComposerFocusChanged);
    _holdKeyboardInsetTimer?.cancel();
    _chromeController
      ..removeListener(_onChromeAnimationTick)
      ..removeStatusListener(_onChromeAnimationStatus)
      ..dispose();
    _messageFocusNode.dispose();
    _mentionPicker?.dispose();
    ChatDrafts.instance.flush();
    _messageController.dispose();
    BrowserContextMenuLock.release();
    openMessageBoxes--;
    super.dispose();
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
    _holdKeyboardInsetTimer?.cancel();
    _holdKeyboardInsetTimer = null;
    if (_attachmentPanelOpen || _emojiPanelOpen) {
      _closePanelsAnimated();
      return;
    }
    if (_holdingKeyboardInset) {
      setState(() => _holdingKeyboardInset = false);
    }
  }

  void _closePanelsAnimated() {
    if (!_isBottomPanelOpen && !_chromeAnimating) return;
    final from = _bottomInset(context);
    final to = MediaQuery.viewPaddingOf(context).bottom;
    final closingAttach = _attachmentPanelOpen || _closingAttachmentPanel;
    final closingEmoji = _emojiPanelOpen || _closingEmojiPanel;
    setState(() {
      _attachmentPanelOpen = false;
      _emojiPanelOpen = false;
      _holdingKeyboardInset = false;
      _closingAttachmentPanel = closingAttach;
      _closingEmojiPanel = closingEmoji;
    });
    _animateChromeHeight(from: from, to: to);
  }

  void _openAttachmentPanel() {
    // Capture full keyboard height BEFORE unfocus (dismiss shrinks insets).
    _rememberKeyboardHeight(context);
    final live = _liveKeyboardInset(context);
    final comingFromKeyboard =
        _isKeyboardHeight(live, MediaQuery.sizeOf(context).height);
    if (comingFromKeyboard) _keyboardHeight = live;
    _holdKeyboardInsetTimer?.cancel();
    _holdKeyboardInsetTimer = null;

    final from = _bottomInset(context);
    final to = _composerPanelHeight(context);
    final alreadyAtPanelHeight = (from - to).abs() < 1;

    setState(() {
      _emojiPanelOpen = false;
      _closingEmojiPanel = false;
      _closingAttachmentPanel = false;
      _attachmentPanelOpen = true;
      _holdingKeyboardInset = false;
    });
    FocusManager.instance.primaryFocus?.unfocus();

    // Keyboard → panel (or panel ↔ panel): height already matches.
    // Idle → panel: slide up like the keyboard.
    if (!comingFromKeyboard && !alreadyAtPanelHeight) {
      _animateChromeHeight(from: from, to: to);
    } else {
      _chromeController.stop();
      _chromeAnimating = false;
      _chromeHeight = to;
    }
  }

  void _openKeyboardFromAttachment() {
    if (!_attachmentPanelOpen && !_emojiPanelOpen) return;
    _showSystemKeyboardFromPanel();
  }

  void _onAttachButtonPressed() {
    if (context.isDesktopLayout) {
      unawaited(_openAttachMenu());
      return;
    }
    if (_attachmentPanelOpen) {
      _openKeyboardFromAttachment();
      return;
    }
    _openAttachmentPanel();
  }

  void _closeAttachmentPanel() {
    if (!_attachmentPanelOpen && !_closingAttachmentPanel) return;
    _closePanelsAnimated();
  }

  /// Wide window: a small menu over the button. Esc closes it.
  Future<void> _openAttachMenu() async {
    final button =
        _attachButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (button == null) return;
    final pick = await showAppMenu<VoidCallback>(
      context: context,
      // Three rows of 40 and the edges.
      position: button.localToGlobal(const Offset(0, -148)),
      items: [
        AppMenuItem(
          value: _pickPhotosFromGallery,
          label: context.tr(AppStrings.gallery),
          icon: Icons.photo_library_outlined,
        ),
        AppMenuItem(
          value: _pickPhotoFromCamera,
          label: context.tr(AppStrings.camera),
          icon: Icons.photo_camera_outlined,
        ),
        AppMenuItem(
          value: _pickDocument,
          label: context.tr(AppStrings.document),
          icon: Icons.insert_drive_file_outlined,
        ),
      ],
    );
    pick?.call();
  }

  /// Wide window: a small window over the button. Several can be chosen; Esc
  /// or a press beside it closes it.
  Future<void> _openEmojiWindow() async {
    final button =
        _emojiButtonKey.currentContext?.findRenderObject() as RenderBox?;
    if (button == null) return;
    const width = 360.0;
    const height = 300.0;
    final corner = button.localToGlobal(button.size.topRight(Offset.zero));
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (windowContext, _, __) {
        final right = MediaQuery.sizeOf(windowContext).width - corner.dx;
        final bottom = MediaQuery.sizeOf(windowContext).height - corner.dy + 8;
        return Stack(
          children: [
            Positioned(
              right: right < 8 ? 8 : right,
              bottom: bottom,
              width: width,
              child: Material(
                key: const ValueKey('chat-emoji-window'),
                elevation: 8,
                clipBehavior: Clip.antiAlias,
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: ChatEmojiPanel(
                  height: height,
                  onEmojiSelected: _insertEmoji,
                  onBackspace: _emojiBackspace,
                ),
              ),
            ),
          ],
        );
      },
    );
    if (mounted) _messageFocusNode.requestFocus();
  }

  void _toggleEmojiPanel() {
    if (context.isDesktopLayout) {
      unawaited(_openEmojiWindow());
      return;
    }
    if (_emojiPanelOpen) {
      _showSystemKeyboardFromPanel();
      return;
    }
    _rememberKeyboardHeight(context);
    final live = _liveKeyboardInset(context);
    final comingFromKeyboard =
        _isKeyboardHeight(live, MediaQuery.sizeOf(context).height);
    if (comingFromKeyboard) _keyboardHeight = live;
    _holdKeyboardInsetTimer?.cancel();
    _holdKeyboardInsetTimer = null;

    final from = _bottomInset(context);
    final to = _composerPanelHeight(context);
    final alreadyAtPanelHeight = (from - to).abs() < 1;

    setState(() {
      _attachmentPanelOpen = false;
      _closingAttachmentPanel = false;
      _closingEmojiPanel = false;
      _emojiPanelOpen = true;
      _holdingKeyboardInset = false;
    });
    FocusManager.instance.primaryFocus?.unfocus();

    if (!comingFromKeyboard && !alreadyAtPanelHeight) {
      _animateChromeHeight(from: from, to: to);
    } else {
      _chromeController.stop();
      _chromeAnimating = false;
      _chromeHeight = to;
    }
  }

  void _insertEmoji(String emoji) {
    // WhatsApp-style tick when picking an emoji into the composer.
    HapticFeedback.lightImpact();
    final value = _messageController.value;
    final text = value.text;
    final selection = value.selection;
    final start = selection.isValid ? selection.start : text.length;
    final end = selection.isValid ? selection.end : text.length;
    final safeStart = start.clamp(0, text.length);
    final safeEnd = end.clamp(0, text.length);
    final next = text.replaceRange(safeStart, safeEnd, emoji);
    final cursor = safeStart + emoji.length;
    _messageController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: cursor),
    );
    if (widget.usesApi) {
      context.read<ChatRoomCubit>().onComposerChanged(next);
    }
  }

  void _emojiBackspace() {
    final value = _messageController.value;
    final text = value.text;
    if (text.isEmpty) return;
    final selection = value.selection;
    if (selection.isValid && selection.start != selection.end) {
      final start = selection.start.clamp(0, text.length);
      final end = selection.end.clamp(0, text.length);
      final next = text.replaceRange(start, end, '');
      _messageController.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: start),
      );
    } else {
      final cursor = selection.isValid ? selection.start : text.length;
      if (cursor <= 0) return;
      final chars = text.characters;
      final before = chars.take(cursor).toList();
      if (before.isEmpty) return;
      before.removeLast();
      final after = chars.skip(cursor).toString();
      final next = before.join() + after;
      _messageController.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: before.join().length),
      );
    }
    if (widget.usesApi) {
      context.read<ChatRoomCubit>().onComposerChanged(_messageController.text);
    }
  }

  Future<void> _pickPhotosFromGallery() async {
    _closeAttachmentPanel();
    try {
      final images = await _imagePicker.pickMultiImage(
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (!mounted || images.isEmpty) return;
      setState(() {
        for (final x in images) {
          final path = x.path;
          if (_pendingFiles.any((f) => f.path == path)) continue;
          _pendingFiles.add(LocalFiles.fromXFile(x));
        }
      });
      _messageFocusNode.requestFocus();
    } catch (_) {
      if (!mounted) return;
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.somethingWentWrong),
      );
    }
  }

  Future<void> _pickPhotoFromCamera() async {
    _closeAttachmentPanel();
    try {
      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (!mounted || image == null) return;
      setState(() => _pendingFiles.add(LocalFiles.fromXFile(image)));
      _messageFocusNode.requestFocus();
    } catch (_) {
      if (!mounted) return;
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.somethingWentWrong),
      );
    }
  }

  void _clearPendingFiles() {
    if (_pendingFiles.isEmpty) return;
    unawaited(deleteTempCopies(List.of(_pendingFiles)));
    setState(() => _pendingFiles.clear());
  }

  /// What the server accepts per field (`images[]`, `voices[]`, `files[]`).
  /// Anything else fails the whole message with 422.
  static const _imageExtensions = {'jpg', 'jpeg', 'png', 'gif', 'webp'};
  static const _voiceExtensions = {'mp3', 'wav', 'ogg', 'm4a', 'aac'};
  static const _documentExtensions = [
    'pdf',
    'doc',
    'docx',
    'xls',
    'xlsx',
    'txt',
    'csv',
  ];
  static const _maxImageMb = 10;
  static const _maxVoiceOrFileMb = 20;

  Future<void> _pickDocument() async {
    _closeAttachmentPanel();
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: _documentExtensions,
      );
      if (!mounted || files.isEmpty) return;
      final picked = files
          .map(LocalFiles.fromPlatformFile)
          .whereType<File>()
          .where((f) => f.path.isNotEmpty)
          .toList(growable: false);
      if (picked.isEmpty) return;
      // It waits for Send, as photos do: the name can be checked first.
      setState(() {
        for (final file in picked) {
          if (_pendingFiles.any((f) => f.path == file.path)) continue;
          _pendingFiles.add(file);
        }
      });
      _messageFocusNode.requestFocus();
    } catch (_) {
      if (!mounted) return;
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.somethingWentWrong),
      );
    }
  }

  Future<void> _sendAttachments(
    List<File> picked, {
    WrittenText? captionOverride,
  }) async {
    if (!widget.usesApi || picked.isEmpty) return;

    final images = <File>[];
    final voices = <File>[];
    final files = <File>[];
    final tooLargeTemplate = context.tr(AppStrings.chatFileTooLarge);
    final notAllowedTemplate = context.tr(AppStrings.chatFileTypeNotAllowed);
    final unreadableTemplate =
        context.tr("{name} can't be read. Choose it again.");
    String? rejection;

    // One unsupported or oversized file would fail the whole message
    // (photos included) — drop it here and say why.
    for (final file in picked) {
      final name = LocalFiles.name(file);
      final dot = name.lastIndexOf('.');
      final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
      final List<File> bucket;
      final int maxMb;
      if (_imageExtensions.contains(ext)) {
        bucket = images;
        maxMb = _maxImageMb;
      } else if (_voiceExtensions.contains(ext)) {
        bucket = voices;
        maxMb = _maxVoiceOrFileMb;
      } else if (_documentExtensions.contains(ext)) {
        bucket = files;
        maxMb = _maxVoiceOrFileMb;
      } else {
        rejection ??= notAllowedTemplate.replaceAll('{name}', name);
        continue;
      }
      int bytes;
      try {
        bytes = await LocalFiles.length(file);
      } catch (_) {
        rejection ??= unreadableTemplate.replaceAll('{name}', name);
        continue;
      }
      if (bytes > maxMb * 1024 * 1024) {
        rejection ??= tooLargeTemplate
            .replaceAll('{name}', name)
            .replaceAll('{size}', '$maxMb');
        continue;
      }
      bucket.add(file);
    }
    if (!mounted) return;
    if (rejection != null) {
      customSnackBar(context: context, message: rejection);
    }
    if (images.isEmpty && voices.isEmpty && files.isEmpty) return;
    if (!await _agreedToRules()) return;

    // While an older message is edited the box holds that one's text.
    final caption = _isEditing
        ? const WrittenText('')
        : captionOverride ?? _messageController.written;
    final error = await context.read<ChatRoomCubit>().sendMessage(
          text: caption.isEmpty ? null : caption.shown,
          sentText: caption.sent,
          images: images,
          voices: voices,
          files: files,
        );
    if (!mounted) return;
    if (error != null) {
      customSnackBar(context: context, message: context.tr(error));
      return;
    }
    if (!_isEditing) _messageController.clear();
  }

  void _showMessageOverlay(
    int index,
    ChatMessageItem message,
    Rect anchorRect,
  ) {
    if (_selectionMode) {
      _toggleMessageSelection(message);
      return;
    }

    final messages = widget.usesApi
        ? _messagesFromState(context.read<ChatRoomCubit>().state)
        : _messages;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    _restoreKeyboardAfterOverlay =
        keyboardInset > 0 || _messageFocusNode.hasFocus;
    _keyboardInsetAtOverlayOpen = keyboardInset;
    _overlayLockPosition = messages.length > 1 && index < messages.length - 2;
    _overlayAnchorFromBottom = index == messages.length - 1;
    final host =
        _overlayHostKey.currentContext?.findRenderObject() as RenderBox?;
    final hostOrigin = host != null && host.hasSize
        ? host.localToGlobal(Offset.zero)
        : Offset.zero;

    setState(() {
      _overlayMessageIndex = index;
      _overlayAnchorRect = anchorRect.shift(-hostOrigin);
    });

    _dismissKeyboard();
  }

  bool _canSelectMessage(ChatMessageItem message) =>
      !message.isDeleted && !message.isSystem && !message.isDeleting;

  void _enterSelectionMode(
    ChatMessageItem message, {
    required ChatSelectionIntent intent,
  }) {
    if (!_canSelectMessage(message)) return;
    _dismissKeyboard();
    if (widget.usesApi) {
      final cubit = context.read<ChatRoomCubit>();
      cubit.clearReply();
      if (_isEditing) _endEditing();
    }
    setState(() {
      _selectionMode = true;
      _selectionIntent = intent;
      _selectedMessageIds
        ..clear()
        ..add(message.id);
    });
    HapticFeedback.selectionClick();
  }

  void _exitSelectionMode() {
    if (!_selectionMode && _selectedMessageIds.isEmpty) return;
    setState(() {
      _selectionMode = false;
      _selectionIntent = null;
      _selectedMessageIds.clear();
    });
  }

  void _toggleMessageSelection(ChatMessageItem message) {
    if (!_canSelectMessage(message)) return;
    setState(() {
      if (_selectedMessageIds.contains(message.id)) {
        _selectedMessageIds.remove(message.id);
        if (_selectedMessageIds.isEmpty) {
          _selectionMode = false;
          _selectionIntent = null;
        }
      } else {
        _selectionMode = true;
        _selectedMessageIds.add(message.id);
      }
    });
    HapticFeedback.selectionClick();
  }

  List<ChatMessageItem> _selectedMessagesFrom(List<ChatMessageItem> all) {
    return [
      for (final m in all)
        if (_selectedMessageIds.contains(m.id)) m,
    ];
  }

  Future<void> _forwardSelectedMessages(List<ChatMessageItem> all) async {
    final selected = _selectedMessagesFrom(all);
    if (selected.isEmpty || !await _agreedToRules()) return;
    final cubit = widget.usesApi ? context.read<ChatRoomCubit>() : null;
    final result = await pushNamedOrOverlay<Object?>(
      context,
      AppRoutes.chatForward,
      overlay: DesktopRouteOverlay.dialog,
      width: 460,
      arguments: {
        'currentDoctorModel': widget.currentDoctorModel,
        'homeDataModel': widget.homeDataModel,
        'messages': selected,
        'sourceConversationId':
            widget.conversationId ?? cubit?.conversationId,
        'excludeChatType': widget.chatType,
        'excludeContextId': widget.contextId,
      },
    );
    if (!mounted) return;
    if (result == true) {
      _exitSelectionMode();
    }
  }

  Future<void> _confirmDeleteSelected(List<ChatMessageItem> all) async {
    final selected = _selectedMessagesFrom(all);
    if (selected.isEmpty) return;
    final choice = await showChatDeleteMessagesSheet(
      context: context,
      messages: selected,
    );
    if (!mounted || choice == null) return;
    unawaited(
      _deleteSelectedMessages(
        selected,
        forMeOnly: choice == ChatDeleteChoice.forMe,
      ),
    );
  }

  Future<void> _deleteSelectedMessages(
    List<ChatMessageItem> selected, {
    required bool forMeOnly,
  }) async {
    final ids = selected.map((m) => m.id).toList();
    final outgoingIds = {
      for (final m in selected)
        if (m.isOutgoing && !forMeOnly) m.id,
    };
    _exitSelectionMode();
    // Let selection chrome animate out before bubbles morph.
    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (!mounted) return;

    if (widget.usesApi) {
      final cubit = context.read<ChatRoomCubit>();
      // Local-only failed/cancelled uploads have no server id — discard them.
      for (final m in selected) {
        final tempId = m.clientTempId;
        if (tempId != null && int.tryParse(m.id) == null) {
          cubit.discardOptimisticSend(tempId);
        }
      }
      final messageIds = <int>[
        for (final idStr in ids)
          if (int.tryParse(idStr) != null) int.parse(idStr),
      ];
      if (messageIds.isEmpty) return;
      final ok = await cubit.deleteMessages(
        messageIds,
        forMeOnly: forMeOnly,
      );
      if (!mounted || ok) return;
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.deleteMessageFailed),
      );
      return;
    }

    setState(() {
      _messages = [
        for (final m in _messages)
          if (ids.contains(m.id)) m.copyWith(isDeleting: true) else m,
      ];
    });
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() {
      _messages = [
        for (final m in _messages)
          if (!ids.contains(m.id))
            m
          else if (outgoingIds.contains(m.id))
            // Own messages → WhatsApp soft-delete placeholder.
            m.copyWith(
              isDeleting: false,
              isDeleted: true,
              attachments: const [],
              clearReaction: true,
              clearReplyTo: true,
            )
          // Others' messages → hide (delete for me).
      ];
    });
  }

  void _scheduleKeyboardRestore() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _messageFocusNode.requestFocus();
    });
  }

  void _dismissMessageOverlay({bool restoreKeyboard = true}) {
    if (_overlayMessageIndex == null) return;
    final shouldRestore = restoreKeyboard && _restoreKeyboardAfterOverlay;
    setState(() {
      _overlayMessageIndex = null;
      _overlayAnchorRect = null;
      _restoreKeyboardAfterOverlay = false;
      _keyboardInsetAtOverlayOpen = 0;
    });
    if (shouldRestore) {
      _scheduleKeyboardRestore();
    }
  }

  String? _myReactionEmojiFor(ChatMessageItem message) {
    if (!widget.usesApi) return null;
    final userId = context.read<ChatRoomCubit>().currentUserId;
    if (userId == null) return null;
    for (final group in message.reactions) {
      if (group.users.any((u) => u.id == userId)) return group.emoji;
    }
    return null;
  }

  void _applyEmojiReaction(String emoji) {
    // Same light tick WhatsApp uses when reacting from the emoji bar.
    HapticFeedback.lightImpact();
    final index = _overlayMessageIndex;
    if (index == null) return;

    if (widget.usesApi) {
      final cubit = context.read<ChatRoomCubit>();
      final messageId = cubit.messageIdAt(index);
      // Apply optimistically *before* revealing the list bubble so the badge
      // does not flash empty/old → new when the overlay closes.
      if (messageId != null) {
        cubit.toggleReaction(messageId: messageId, emoji: emoji);
      }
      _dismissMessageOverlay(restoreKeyboard: _restoreKeyboardAfterOverlay);
      return;
    }

    if (index >= _messages.length) return;
    final shouldRestoreKeyboard = _restoreKeyboardAfterOverlay;

    setState(() {
      _overlayMessageIndex = null;
      _overlayAnchorRect = null;
      _restoreKeyboardAfterOverlay = false;
      _keyboardInsetAtOverlayOpen = 0;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
    setState(() {
      _messages = [
        for (var i = 0; i < _messages.length; i++)
          if (i == index)
            _messages[i].copyWith(reactionEmoji: emoji)
          else
            _messages[i],
      ];
      });
      if (shouldRestoreKeyboard) {
        _scheduleKeyboardRestore();
      }
    });
  }

  GlobalKey _tileKeyFor(int index) =>
      _messageTileKeys.putIfAbsent(index, GlobalKey.new);

  Future<void> _onReplyQuoteTap(ChatReplyItem reply) async {
    await _jumpToMessageId('${reply.id}');
  }

  Future<void> _jumpToMessageId(String targetId) async {
    if (_isSeekingMessage) return;
    setState(() => _isSeekingMessage = true);

    try {
      final cubit = widget.usesApi ? context.read<ChatRoomCubit>() : null;

      var messages =
          widget.usesApi ? _messagesFromState(cubit!.state) : _messages;

      String? resolvedId = _resolveMessageIdInList(messages, targetId);
      if (resolvedId == null && cubit != null) {
        final loaded = await cubit.ensureMessageLoaded(targetId);
        if (!mounted) return;
        if (!loaded) {
          customSnackBar(
            context: context,
            message: context.tr(AppStrings.originalMessageNotAvailable),
          );
          return;
        }
        // Wait for BlocBuilder → ListView to receive expanded history.
        await WidgetsBinding.instance.endOfFrame;
        await Future<void>.delayed(const Duration(milliseconds: 80));
        await WidgetsBinding.instance.endOfFrame;
        if (!mounted) return;
        messages = _messagesFromState(cubit.state);
        resolvedId = cubit.resolveMessageId(targetId) ??
            _resolveMessageIdInList(messages, targetId);
      }

      if (resolvedId == null) {
        if (!mounted) return;
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.originalMessageNotAvailable),
        );
        return;
      }

      if (_messageListKey.currentState == null) {
        await Future<void>.delayed(const Duration(milliseconds: 120));
        await WidgetsBinding.instance.endOfFrame;
      }
      if (!mounted) return;

      final ok =
          await _messageListKey.currentState?.scrollToMessageId(resolvedId) ??
              false;
      if (!mounted) return;
      if (!ok) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.originalMessageNotAvailable),
        );
        return;
      }

      setState(() => _flashMessageId = resolvedId);
    } catch (_) {
      if (!mounted) return;
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.originalMessageNotAvailable),
      );
    } finally {
      if (mounted) {
        setState(() => _isSeekingMessage = false);
      }
    }
  }

  String? _resolveMessageIdInList(
    List<ChatMessageItem> messages,
    String targetId,
  ) {
    final t = targetId.trim();
    if (t.isEmpty || t == '0') return null;
    for (final m in messages) {
      if (m.id == t || m.clientTempId == t) return m.id;
      for (final a in m.attachments) {
        if (a.id != null && '${a.id}' == t) return m.id;
      }
    }
    return null;
  }

  void _onFlashFinished(String messageId) {
    if (!mounted) return;
    if (_flashMessageId != messageId) return;
    setState(() => _flashMessageId = null);
  }

  void _handleMessageAction(ChatMessageAction action) {
    final index = _overlayMessageIndex;
    if (index == null) return;

    final messages = widget.usesApi
        ? _messagesFromState(context.read<ChatRoomCubit>().state)
        : _messages;
    if (index >= messages.length) return;
    final message = messages[index];

    switch (action) {
      case ChatMessageAction.copy:
        final copyText = message.typedWords;
        if (copyText == null) break;
        Clipboard.setData(ClipboardData(text: copyText));
        if (mounted) {
          customSnackBar(
            context: context,
            message: context.tr(AppStrings.messageCopied),
          );
        }
        break;
      case ChatMessageAction.forward:
        _dismissMessageOverlay(restoreKeyboard: false);
        _enterSelectionMode(
          message,
          intent: ChatSelectionIntent.forward,
        );
        return;
      case ChatMessageAction.delete:
        HapticFeedback.lightImpact();
        _dismissMessageOverlay(restoreKeyboard: false);
        _enterSelectionMode(
          message,
          intent: ChatSelectionIntent.delete,
        );
        return;
      case ChatMessageAction.reply:
        if (widget.usesApi) {
          _startReply(message);
        }
        _restoreKeyboardAfterOverlay = false;
        _dismissMessageOverlay(restoreKeyboard: false);
        _scheduleKeyboardRestore();
        return;
      case ChatMessageAction.edit:
        if (!widget.usesApi || !message.canEdit) break;
        _startEditing(message);
        _restoreKeyboardAfterOverlay = false;
        _dismissMessageOverlay(restoreKeyboard: false);
        _scheduleKeyboardRestore();
        return;
      case ChatMessageAction.report:
        _dismissMessageOverlay(restoreKeyboard: false);
        unawaited(
          onModerationSelected(
            context,
            kReportMenuValue,
            ModerationTarget.ofMessage(message),
          ),
        );
        return;
      case ChatMessageAction.info:
        _dismissMessageOverlay(restoreKeyboard: false);
        final cubit =
            widget.usesApi ? context.read<ChatRoomCubit>() : null;
        unawaited(
          ChatSeenBySheet.show(
            context,
            message: message,
            currentUserId: widget.currentDoctorModel.id,
            memberCount: cubit?.memberCount ?? 0,
          ),
        );
        return;
    }
    _dismissMessageOverlay();
  }

  /// Private messages follow the community rules too.
  Future<bool> _agreedToRules() async =>
      await Agreements.ensure(context, Agreement.communityRules) && mounted;

  Future<void> _sendVoice(File file, Duration duration) async {
    if (!await _agreedToRules() || !mounted) return;
    await context.read<ChatRoomCubit>().sendMessage(
      voices: [file],
      voiceDurationMs: duration.inMilliseconds,
    );
  }

  Future<void> _sendMessage() async {
    final written = _messageController.written;
    final text = written.shown;
    final hasPendingFiles = _pendingFiles.isNotEmpty;
    if (!hasPendingFiles && text.isEmpty) return;
    // [ChatLetterCount] says so over the box; the text stays in it.
    if (ChatOutbox.lettersOf(written.sent) > ChatOutbox.maxLetters) return;
    if (widget.usesApi && !await _agreedToRules()) return;
    if (!mounted) return;

    // Pictures picked before an edit wait for it to end.
    if (hasPendingFiles && !_isEditing) {
      if (!widget.usesApi) {
        setState(() => _pendingFiles.clear());
        return;
      }
      final cubit = context.read<ChatRoomCubit>();
      if (!cubit.isReady) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.chatNotReady),
        );
        return;
      }
      if (_pendingFiles.length > ChatOutbox.maxFiles) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.chatTooManyFiles),
        );
        return;
      }
      final files = List<File>.from(_pendingFiles);
      setState(() => _pendingFiles.clear());
      await _sendAttachments(files, captionOverride: written);
      return;
    }

    if (text.isEmpty) return;

    if (widget.usesApi) {
      final cubit = context.read<ChatRoomCubit>();
      if (!cubit.isReady) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.chatNotReady),
        );
        return;
      }

      // WhatsApp: checkmark while editing saves in place.
      if (cubit.editingMessage case final edited?) {
        final edit = _inBox;
        final saving = cubit.editMessage(text, sentText: written.sent);
        _endEditing();
        final after = _messageController.text;
        final error = await saving;
        if (!mounted || error == null) return;
        customSnackBar(context: context, message: context.tr(error));
        // Not saved: the new words are not lost, unless the box is in use.
        if (!_isEditing && _messageController.text == after) {
          _startEditing(edited, text: edit);
        }
        return;
      }

      // Clear immediately for a smooth WhatsApp-like feel.
      _messageController.clear();
      final error = await cubit.sendMessage(
        text: text,
        sentText: written.sent,
      );
      if (!mounted) return;
      // Bubble shows pending/failed + Resend; only surface "not ready" errors.
      if (error != null) {
        customSnackBar(context: context, message: context.tr(error));
      }
      return;
    }

    setState(() {
      _messages = [
        ..._messages,
        ChatMessageItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: text,
          timeLabel: _formatTime(DateTime.now()),
          isOutgoing: true,
          status: ChatMessageStatus.sent,
        ),
      ];
      _messageController.clear();
    });
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  bool get _isGroupChat => ChatMappers.isAnyGroupChat(widget.chatType);

  /// WhatsApp-style subtitle: roster names, else names from messages, else empty.
  String _groupMembersSubtitle(List<ChatMessageItem> messages) {
    final you = context.tr(AppStrings.you);
    if (widget.usesApi) {
      try {
        final cubit = context.read<ChatRoomCubit>();
        final fromApi = cubit.membersSubtitlePreview(youLabel: you).trim();
        // Once we have a roster (even a single "You"), prefer it over
        // message-derived names so removed members disappear immediately.
        if (fromApi.isNotEmpty || cubit.memberCount > 0) {
          if (fromApi.isNotEmpty) return fromApi;
          return membersCountLine(context, cubit.memberCount);
        }
      } catch (_) {}
    }
    final names = <String>[];
    final seen = <String>{};
    for (final m in messages) {
      if (m.isOutgoing) {
        if (seen.add(you.toLowerCase())) names.add(you);
        continue;
      }
      final first = ChatComposerActivityLabels.firstNameOf(m.senderName);
      if (first.isEmpty) continue;
      final key = first.toLowerCase();
      if (seen.add(key)) names.add(first);
      if (names.length >= 8) break;
    }
    if (names.isEmpty) return '';
    return names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final Widget chat;
    if (!widget.usesApi) {
      chat = Scaffold(
        body: LoadErrorView(
          key: const ValueKey('chat-not-found'),
          message: 'This chat could not be opened. Open it from your chats.',
          onRetry: widget.onClose ?? () => Navigator.of(context).maybePop(),
          retryLabel: AppStrings.back,
        ),
      );
    } else {
      // Rebuild header when app/conversation presence flips during loading
      // (loaded state is the only Bloc field that carries peerIsOnline).
      chat = ValueListenableBuilder<bool>(
        valueListenable: context.read<ChatRoomCubit>().peerIsOnlineLive,
        builder: (context, liveOnline, _) {
          return _buildChatScaffold(context, livePeerIsOnline: liveOnline);
        },
      );
    }
    // In the Chats panes [onClose] is set; opened on its own (a profile,
    // group, patient or push), desktop frames it as a page.
    if (widget.onClose == null && context.isDesktopLayout) {
      return _buildDesktopPage(chat);
    }
    return chat;
  }

  /// Desktop page for a chat opened outside Chats: breadcrumb and title,
  /// then the same chat as the Chats pane, in one card.
  Widget _buildDesktopPage(Widget chat) {
    return AppPageBody(
      title: _peerDisplayName,
      breadcrumbs: [
        AppBreadcrumb(
          context.tr(AppStrings.back),
          onTap: () => Navigator.of(context).maybePop(),
        ),
        AppBreadcrumb(_peerDisplayName),
      ],
      maxWidth: ContentWidth.wide,
      scrolls: false,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.xl),
        child: AppCard(
          key: const ValueKey('chat-room-desktop-card'),
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: LayoutWidthMediaQuery(child: chat),
          ),
        ),
      ),
    );
  }

  /// Desktop header: opens search in chat or the media page with the same
  /// arguments chat info uses, and jumps to the message the page returns.
  Future<void> _openDesktopShortcut(
    String route,
    List<ChatMessageItem> messages,
    String? peerImageUrl,
  ) async {
    final cubit = widget.usesApi ? context.read<ChatRoomCubit>() : null;
    final isSearch = route == AppRoutes.chatSearch;
    final result = await pushNamedOrOverlay<Object?>(
      context,
      route,
      overlay: isSearch
          ? DesktopRouteOverlay.sidePanel
          : DesktopRouteOverlay.dialog,
      width: isSearch ? 400 : 720,
      arguments: {
        'currentDoctorModel': widget.currentDoctorModel,
        'homeDataModel': widget.homeDataModel,
        'displayName': _peerDisplayName,
        'peerDisplayName': _peerDisplayName,
        'peerImageUrl': peerImageUrl,
        'messages': messages,
        'chatType': widget.chatType,
        'contextId': widget.contextId,
        'conversationId': widget.conversationId ?? cubit?.conversationId,
      },
    );
    if (!mounted) return;
    if (result is String && result.isNotEmpty) {
      unawaited(_jumpToMessageId(result));
    }
  }

  Widget _buildChatScaffold(
    BuildContext context, {
    required bool livePeerIsOnline,
  }) {
    return BlocBuilder<ChatRoomCubit, ChatRoomState>(
      builder: (context, chatState) {
        _rememberKeyboardHeight(context);
        final messages =
            widget.usesApi ? _messagesFromState(chatState) : _messages;
        if (widget.usesApi &&
            !_didHandleFocusMessage &&
            (widget.focusMessageId?.trim().isNotEmpty ?? false) &&
            messages.isNotEmpty) {
          _scheduleFocusMessageJump();
        }
        if (_newCount > 0 && _firstNewMessageId == null && messages.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) unawaited(_openAtFirstNew());
          });
        }
        final isLoading = widget.usesApi &&
            chatState.maybeWhen(
              loading: () => true,
              initial: () => true,
              orElse: () => false,
            );
        final hasMore = widget.usesApi &&
            chatState.maybeWhen(
              loaded: (_, __, hasMore, ___, ____, _____, ______, ________,
                      _________, __________, ___________, ____________) =>
                  hasMore,
              orElse: () => false,
            );
        final isLoadingMore = widget.usesApi &&
            chatState.maybeWhen(
              loaded: (_, __, ___, ____, isLoadingMore, _____, ______, ________,
                      _________, __________, ___________, ____________) =>
                  isLoadingMore,
              orElse: () => false,
            );
        final peerActivity = widget.usesApi
            ? chatState.maybeWhen(
                loaded: (_,
                        __,
                        ___,
                        ____,
                        _____,
                        ______,
                        peerActivity,
                        ________,
                        _________,
                        __________,
                        ___________,
                        ____________) =>
                    peerActivity,
                orElse: () => ChatComposerActivity.none,
              )
            : ChatComposerActivity.none;
        final peerIsTyping = peerActivity.isActive;
        final peerTypingName = chatState.maybeWhen(
          loaded: (_, __, ___, ____, _____, ______, _______, peerTypingName,
                  _________, __________, ___________, ____________) =>
              peerTypingName,
          orElse: () => null,
        );
        final replyToMessage = widget.usesApi
            ? chatState.maybeWhen(
                loaded: (_, __, ___, ____, _____, ______, _______, ________,
                        _________, replyToMessage, __________, ___________) =>
                    replyToMessage,
                orElse: () => null,
              )
            : null;
        final editingMessage = widget.usesApi
            ? chatState.maybeWhen(
                loaded: (_, __, ___, ____, _____, ______, _______, ________,
                        _________, __________, editingMessage, ___________) =>
                    editingMessage,
                orElse: () => null,
              )
            : null;
        // Prefer live notifier (app + conversation presence) over route args /
        // loaded snapshot so Online is not stale during shimmer or after resume.
        final peerIsOnline = widget.usesApi
            ? livePeerIsOnline
            : _peerIsOnline;
        final chatError = chatState.maybeWhen(
          error: (message) => message,
          orElse: () => null,
        );

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
            final isDarkMode =
                themeState is ThemeLoaded && themeState.isDarkMode;
            final resolvedPeerImage = _resolvedPeerImageUrl(context);

            final roomHeader = ChatRoomHeader(
          displayName: _peerDisplayName,
          initials: _peerInitials,
              imageUrl: resolvedPeerImage,
          isVerified: _peerVerified,
              isOnline: peerIsOnline,
              isGroup: _isGroupChat,
              membersSubtitle:
                  _isGroupChat ? _groupMembersSubtitle(messages) : null,
              peerActivity: peerActivity,
              typingName: peerTypingName,
              onClose: widget.onClose,
              flatBottom: widget.chatType == ChatApiType.caseGroup,
              onSearch: () => _openDesktopShortcut(
                AppRoutes.chatSearch,
                messages,
                resolvedPeerImage,
              ),
              onMedia: () => _openDesktopShortcut(
                AppRoutes.chatMediaGallery,
                messages,
                resolvedPeerImage,
              ),
              onInfo: () {
                final msgs = messages;
                final isGroup = _isGroupChat;
                final cubit =
                    widget.usesApi ? context.read<ChatRoomCubit>() : null;
                final headerImage = resolvedPeerImage;
                unawaited(() async {
                  final result = await pushNamedOrOverlay<Object?>(
                    context,
                    AppRoutes.chatInfo,
                    overlay: DesktopRouteOverlay.sidePanel,
                    width: 400,
                    arguments: {
                      'currentDoctorModel': widget.currentDoctorModel,
                      'homeDataModel': widget.homeDataModel,
                      'displayName': _peerDisplayName,
                      'imageUrl': headerImage,
                      'initials': _peerInitials,
                      'isVerified': _peerVerified,
                      'chatType': widget.chatType,
                      'contextId': widget.contextId,
                      'conversationId': widget.conversationId ??
                          (widget.usesApi ? cubit?.conversationId : null),
                      'isGroup': isGroup,
                      'messages': msgs,
                    },
                  );
                  if (!mounted) return;
                  if (result == 'left_group') {
                    if (widget.onClose != null) {
                      widget.onClose!();
                    } else {
                      navigatorKey.currentState?.pop();
                    }
                    return;
                  }
                  if (result is Map) {
                    final map = Map<String, dynamic>.from(result);
                    if (map['profileUpdated'] == true) {
                      setState(() {
                        final name = map['displayName'];
                        if (name is String && name.trim().isNotEmpty) {
                          _headerDisplayName = name.trim();
                        }
                        if (map.containsKey('imageUrl')) {
                          final img = map['imageUrl'];
                          _headerImageUrl =
                              img is String && img.isNotEmpty ? img : null;
                        }
                      });
                      final renamedTo = map['renamedTo'];
                      if (mounted &&
                          cubit != null &&
                          renamedTo is String &&
                          renamedTo.trim().isNotEmpty) {
                        final hint = context
                            .tr(AppStrings.youChangedGroupNameTo)
                            .replaceAll('{name}', renamedTo.trim());
                        cubit.insertLocalSystemMessage(hint);
                      }
                    }
                    if (isGroup &&
                        cubit != null &&
                        map['rosterUpdated'] == true) {
                      final raw = map['participants'];
                      if (raw is List) {
                        cubit.setParticipants(
                          raw.whereType<ChatUserModel>().toList(),
                        );
                      }
                      final removed = map['removedNames'];
                      if (removed is List) {
                        for (final n in removed) {
                          if (n is! String || n.trim().isEmpty) continue;
                          final hint = context
                              .tr(AppStrings.youRemovedFromGroup)
                              .replaceAll('{name}', n.trim());
                          cubit.insertLocalSystemMessage(hint);
                        }
                      }
                      final added = map['addedNames'];
                      if (added is List) {
                        for (final n in added) {
                          if (n is! String || n.trim().isEmpty) continue;
                          final hint = context
                              .tr(AppStrings.youAddedToGroup)
                              .replaceAll('{name}', n.trim());
                          cubit.insertLocalSystemMessage(hint);
                        }
                      }
                      // Defer refresh so the API roster has committed.
                      Future<void>.delayed(
                        const Duration(milliseconds: 450),
                        () {
                          if (!mounted) return;
                          unawaited(cubit.refreshConversationDetails());
                        },
                      );
                    } else if (isGroup && cubit != null) {
                      unawaited(cubit.refreshConversationDetails());
                    }
                  } else if (isGroup && cubit != null) {
                    unawaited(cubit.refreshConversationDetails());
                  }
                  if (result is String &&
                      result.isNotEmpty &&
                      result != 'left_group') {
                    unawaited(_jumpToMessageId(result));
                  }
                }());
              },
            );

            final selectionHeader = _selectionIntent == null
                ? null
                : ChatSelectionHeader(
                    selectedCount: _selectedMessageIds.length,
                    intent: _selectionIntent!,
                    onClose: _exitSelectionMode,
                    onForward: _selectionIntent == ChatSelectionIntent.forward
                        ? () => _forwardSelectedMessages(messages)
                        : null,
                    onDelete: _selectionIntent == ChatSelectionIntent.delete
                        ? () => _confirmDeleteSelected(messages)
                        : null,
                  );

            final header = AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0, -0.12),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: slide,
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey(
                  _selectionMode ? 'selection_header' : 'room_header',
                ),
                child: _selectionMode && selectionHeader != null
                    ? selectionHeader
                    : widget.chatType == ChatApiType.caseGroup
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [roomHeader, const CaseChatReaders()],
                          )
                        : roomHeader,
              ),
            );

            final selectedId = _overlayMessageIndex != null &&
                    _overlayMessageIndex! < messages.length
                ? messages[_overlayMessageIndex!].id
            : null;

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                // Light icons on the wine phone header and on dark desktop.
                statusBarIconBrightness: isDarkMode || !context.isDesktopLayout
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness: isDarkMode || !context.isDesktopLayout
                    ? Brightness.dark
                    : Brightness.light,
                systemStatusBarContrastEnforced: false,
                systemNavigationBarColor:
                    ChatRoomGlassSurface.solidBarColor(isDarkMode),
                systemNavigationBarIconBrightness:
                    isDarkMode ? Brightness.light : Brightness.dark,
                systemNavigationBarContrastEnforced: false,
              ),
              child: PopScope(
                canPop: !_selectionMode,
                onPopInvokedWithResult: (didPop, _) {
                  if (!didPop) {
                    if (_selectionMode) {
                      _exitSelectionMode();
                    }
                    return;
                  }
                  // Leaving chat room — inbox must treat following messages as unread.
                  _clearActiveChat();
                },
                child: ChatHashtagScope(
                  currentDoctorModel: widget.currentDoctorModel,
                  homeDataModel: widget.homeDataModel,
                  child: Scaffold(
                    resizeToAvoidBottomInset: false,
                    backgroundColor: isDarkMode
                        ? const Color(0xFF211B1E)
                        : const Color(0xFFE9EBF0),
                    body: ChatRoomBackground(
                      isDark: isDarkMode,
                      child: Stack(
                        key: _overlayHostKey,
            children: [
                          Column(
                  children: [
                    Expanded(
                                child: Stack(
                                  clipBehavior: Clip.hardEdge,
                                  children: [
                                    Positioned.fill(
                                      child: isLoading && messages.isEmpty
                                          ? Padding(
                                              padding: EdgeInsets.only(
                                                top: _headerOverlayHeight > 0
                                                    ? _headerOverlayHeight
                                                    : MediaQuery.paddingOf(
                                                                context)
                                                            .top +
                                                        56.h,
                                              ),
                                              child: ChatRoomLoadingShimmer(
                                                isDark: isDarkMode,
                                              ),
                                            )
                                          : chatError != null &&
                                                  messages.isEmpty
                                              ? Center(
                                                  child: Padding(
                                                    padding:
                                                        EdgeInsets.all(24.w),
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .cloud_off_rounded,
                                                          size: 36.sp,
                                                          color: isDarkMode
                                                              ? AppColors
                                                                  .darkDescription
                                                              : Colors.grey
                                                                  .shade500,
                                                        ),
                                                        SizedBox(height: 12.h),
                                                        Text(
                                                          context.tr(chatError),
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: isDarkMode
                                                                ? AppColors
                                                                    .darkTitle
                                                                : AppColors
                                                                    .title,
                                                          ),
                                                        ),
                                                        SizedBox(height: 16.h),
                                                        TextButton.icon(
                                                          onPressed: () {
                                                            context
                                                                .read<
                                                                    ChatRoomCubit>()
                                                                .loadMessages();
                                                          },
                                                          icon: Icon(
                                                            Icons
                                                                .refresh_rounded,
                                                            size: 18.sp,
                                                          ),
                                                          label: Text(
                                                            context.tr(
                                                              AppStrings
                                                                  .tryAgain,
                                                            ),
                                                          ),
                                                          style: TextButton
                                                              .styleFrom(
                                                            foregroundColor:
                                                                AppColors
                                                                    .primary,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                )
                                              : messages.isEmpty
                                                  ? GestureDetector(
                                                      behavior:
                                                          HitTestBehavior.opaque,
                                                      onTap: _dismissKeyboard,
                                                      child:
                                                          _ChatEmptyMessagesState(
                                                        isDark: isDarkMode,
                                                        isGroup: _isGroupChat,
                                                        topInset:
                                                            _headerOverlayHeight >
                                                                    0
                                                                ? _headerOverlayHeight
                                                                : MediaQuery
                                                                        .paddingOf(
                                                                            context)
                                                                    .top +
                                                                    56.h,
                                                      ),
                                                    )
                                                  : ChatMessageList(
                                                  key: _messageListKey,
                                                  firstNewMessageId:
                                                      _firstNewMessageId,
                                                  newCount: _newCount,
                                                  messages: messages,
                        peerInitials: _peerInitials,
                                                  peerImageUrl: resolvedPeerImage,
                                                  isGroup: _isGroupChat,
                        selectedMessageId: selectedId,
                                                  selectionMode: _selectionMode,
                                                  selectedMessageIds:
                                                      _selectedMessageIds,
                                                  flashMessageId:
                                                      _flashMessageId,
                                                  topOverlayInset:
                                                      _headerOverlayHeight > 0
                                                          ? _headerOverlayHeight
                                                          : MediaQuery.paddingOf(
                                                                      context)
                                                                  .top +
                                                              56.h,
                                                  hasMore: hasMore,
                                                  isLoadingMore: isLoadingMore,
                                                  onLoadOlder: widget.usesApi
                                                      ? () => context
                                                          .read<ChatRoomCubit>()
                                                          .loadOlderMessages()
                                                      : null,
                                                  onResend: widget.usesApi
                                                      ? _onNotSentTap
                                                      : null,
                                                  onCancelUpload: widget.usesApi
                                                      ? (message) {
                                                          final tempId = message
                                                              .clientTempId;
                                                          if (tempId == null) {
                                                            return;
                                                          }
                                                          context
                                                              .read<
                                                                  ChatRoomCubit>()
                                                              .cancelSend(
                                                                  tempId);
                                                        }
                                                      : null,
                                                  onReactionTap: (message) {
                                                    if (_selectionMode) return;
                                                    if (message
                                                        .reactions.isEmpty) {
                                                      return;
                                                    }
                                                    ChatReactionsBottomSheet
                                                        .show(
                                                      context,
                                                      reactions:
                                                          message.reactions,
                                                      initialEmoji:
                                                          message.reactionEmoji,
                                                      currentUserId: context
                                                          .read<ChatRoomCubit>()
                                                          .currentUserId,
                                                    );
                                                  },
                                                  messageTileKeys: {
                                                    for (var i = 0;
                                                        i < messages.length;
                                                        i++)
                                                      i: _tileKeyFor(i),
                                                  },
                                                  onMessageLongPress:
                                                      _showMessageOverlay,
                                                  onMessageTap: _selectionMode
                                                      ? _toggleMessageSelection
                                                      : null,
                                                  onBackgroundTap:
                                                      _dismissKeyboard,
                                                  onReplyQuoteTap:
                                                      _onReplyQuoteTap,
                                                  onFlashFinished:
                                                      _onFlashFinished,
                                                  onSwipeToReply: widget.usesApi
                                                      ? (message) {
                                                          _startReply(message);
                                                          _messageFocusNode
                                                              .requestFocus();
                                                        }
                                                      : null,
                                                ),
                                    ),
                                    Positioned(
                                      top: 0,
                                      left: 0,
                                      right: 0,
                                      child: _HeaderSizeReporter(
                                        onHeight: (height) {
                                          if ((height - _headerOverlayHeight)
                                                  .abs() <
                                              0.5) {
                                            return;
                                          }
                                          setState(() =>
                                              _headerOverlayHeight = height);
                                        },
                                        child: header,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ValueListenableBuilder<int>(
                                valueListenable:
                                    GetIt.I.isRegistered<ChatBlockService>()
                                        ? GetIt.I<ChatBlockService>().revision
                                        : _noBlockRevision,
                                builder: (context, _, __) {
                                  final roomCubit = widget.usesApi
                                      ? context.read<ChatRoomCubit>()
                                      : null;
                                  final peerId = widget.chatType ==
                                              ChatApiType.private ||
                                          (ChatApiType.fromApi(
                                                  widget.chatType) ==
                                              ChatApiType.private)
                                      ? widget.contextId
                                      : null;
                                  final iBlocked = roomCubit?.iBlockedPeer ==
                                          true ||
                                      (GetIt.I.isRegistered<
                                              ChatBlockService>() &&
                                          GetIt.I<ChatBlockService>()
                                              .isBlocked(peerId));
                                  final messagingLocked = roomCubit != null &&
                                      (roomCubit.recipientUnavailable ||
                                          iBlocked ||
                                          _isUnblocking);

                                  if (messagingLocked &&
                                      (_messageFocusNode.hasFocus ||
                                          _attachmentPanelOpen ||
                                          _emojiPanelOpen)) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                      if (!mounted) return;
                                      _messageFocusNode.unfocus();
                                      if (_attachmentPanelOpen) {
                                        _closeAttachmentPanel();
                                      }
                                      if (_emojiPanelOpen) {
                                        setState(() {
                                          _emojiPanelOpen = false;
                                        });
                                      }
                                    });
                                  }

                                  Widget footerChild;
                                  if (_selectionMode) {
                                    footerChild = ColoredBox(
                                      key: const ValueKey('sel_pad'),
                                      color: ChatRoomGlassSurface
                                          .solidBarColor(isDarkMode),
                                      child: SizedBox(
                                        height: MediaQuery.viewPaddingOf(
                                                context)
                                            .bottom,
                                      ),
                                    );
                                  } else if (messagingLocked) {
                                    footerChild = _BlockedMemberFooter(
                                      key: const ValueKey('composer_locked'),
                                      iBlockedPeer: iBlocked || _isUnblocking,
                                      isDark: isDarkMode,
                                      isUnblocking: _isUnblocking,
                                      onUnblock: (iBlocked || _isUnblocking)
                                          ? () async {
                                              if (_isUnblocking) return;
                                              setState(
                                                  () => _isUnblocking = true);
                                              final cubit = context
                                                  .read<ChatRoomCubit>();
                                              final ok =
                                                  await cubit.unblockPeer();
                                              if (!mounted) return;
                                              setState(
                                                  () => _isUnblocking = false);
                                              if (!ok) {
                          customSnackBar(
                            context: context,
                                                  message: context.tr(
                                                    AppStrings.unblockFailed,
                                                  ),
                                                );
                                              }
                                            }
                                          : null,
                                    );
                                  } else {
                                    footerChild = Column(
                                      key: const ValueKey('composer'),
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                            ChatTypingIndicator(
                                              name: peerTypingName ??
                                                  _peerDisplayName,
                                              isDark: isDarkMode,
                                              visible: peerIsTyping,
                                              activity: peerActivity,
                                            ),
                                            ChatReplyBanner(
                                              message: editingMessage ??
                                                  replyToMessage,
                                              isEditing:
                                                  editingMessage != null,
                                              myDisplayName: doctorName(
                                                firstName: widget
                                                    .currentDoctorModel
                                                    .firstName,
                                                lastName: widget
                                                    .currentDoctorModel
                                                    .lastName,
                                                role: widget.homeDataModel
                                                        .isSyndicateCardRequired ??
                                                    '',
                                              ),
                                              peerDisplayName:
                                                  _peerDisplayName,
                                              onClose: () {
                                                final cubit = context
                                                    .read<ChatRoomCubit>();
                                                if (cubit.editingMessage !=
                                                    null) {
                                                  _endEditing();
                                                } else {
                                                  cubit.clearReply();
                        }
                      },
                    ),
                                            if (_pendingFiles.isNotEmpty &&
                                                editingMessage == null)
                                              ChatPendingFilesBanner(
                                                files: _pendingFiles,
                                                onRemoveAt: (i) {
                                                  if (i < 0 ||
                                                      i >=
                                                          _pendingFiles
                                                              .length) {
                                                    return;
                                                  }
                                                  final gone = _pendingFiles[i];
                                                  setState(() =>
                                                      _pendingFiles
                                                          .removeAt(i));
                                                  unawaited(
                                                      deleteTempCopies([gone]));
                                                },
                                                onClose: _clearPendingFiles,
                                              ),
                                            ChatLetterCount(
                                              controller: _messageController,
                                            ),
                                            ValueListenableBuilder<
                                                TextEditingValue>(
                                              valueListenable:
                                                  _messageController,
                                              builder: (context, value, _) {
                                                final hasComposerContent =
                                                    value.text
                                                            .trim()
                                                            .isNotEmpty ||
                                                        _pendingFiles
                                                            .isNotEmpty;
                                                return ChatInputBar(
                                                  controller:
                                                      _messageController,
                                                  mentions: _mentionPicker,
                                                  attachButtonKey:
                                                      _attachButtonKey,
                                                  emojiButtonKey:
                                                      _emojiButtonKey,
                                                  focusNode:
                                                      _messageFocusNode,
                                                  hasText:
                                                      hasComposerContent,
                                                  isEditing:
                                                      editingMessage != null,
                                                  attachmentPanelOpen:
                                                      _attachmentPanelOpen,
                                                  emojiPanelOpen:
                                                      _emojiPanelOpen,
                                                  reserveBottomSafeArea:
                                                      false,
                                                  emergencyLineCover:
                                                      _composerRise(context),
                                                  onAttach:
                                                      _onAttachButtonPressed,
                                                  onOpenKeyboard:
                                                      _openKeyboardFromAttachment,
                                                  onEmoji: _toggleEmojiPanel,
                                                  onChanged: widget.usesApi
                                                      ? context
                                                          .read<
                                                              ChatRoomCubit>()
                                                          .onComposerChanged
                                                      : null,
                                                  onSendText: _sendMessage,
                                                  onRecordingStarted: widget
                                                          .usesApi
                                                      ? () => context
                                                          .read<
                                                              ChatRoomCubit>()
                                                          .onRecordingChanged(
                                                              true)
                                                      : null,
                                                  onRecordingStopped: widget
                                                          .usesApi
                                                      ? () => context
                                                          .read<
                                                              ChatRoomCubit>()
                                                          .onRecordingChanged(
                                                              false)
                                                      : null,
                                                  onVoiceRecorded: widget
                                                          .usesApi
                                                      ? (file, duration) {
                                                          _closeAttachmentPanel();
                                                          unawaited(_sendVoice(
                                                              file, duration));
                                                        }
                                                      : null,
                                                );
                                              },
                                            ),
                                            Builder(
                                              builder: (context) {
                                                final chromeH =
                                                    _bottomInset(context);
                                                final showAttach =
                                                    _isRenderingAttachmentPanel;
                                                final showEmoji =
                                                    _isRenderingEmojiPanel;
                                                return ColoredBox(
                                                  color: ChatRoomGlassSurface
                                                      .solidBarColor(
                                                          isDarkMode),
                                                  child: SizedBox(
                                                    height: chromeH,
                                                    width: double.infinity,
                                                    child: showAttach
                                                        ? ChatAttachmentPanel(
                                                            height: chromeH,
                                                            onPhoto:
                                                                _pickPhotosFromGallery,
                                                            onCamera:
                                                                _pickPhotoFromCamera,
                                                            onDocument:
                                                                _pickDocument,
                                                          )
                                                        : showEmoji
                                                            ? ChatEmojiPanel(
                                                                height:
                                                                    chromeH,
                                                                onEmojiSelected:
                                                                    _insertEmoji,
                                                                onBackspace:
                                                                    _emojiBackspace,
                                                              )
                                                            : const SizedBox
                                                                .expand(),
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                    );
                                  }

                                  return AnimatedSize(
                                    duration: _composerSwapDuration,
                                    curve: Curves.easeInOutCubic,
                                    alignment: Alignment.bottomCenter,
                                    child: AnimatedSwitcher(
                                      duration: _composerSwapDuration,
                                      reverseDuration: const Duration(
                                          milliseconds: 320),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      layoutBuilder: (currentChild,
                                          previousChildren) {
                                        return Stack(
                                          alignment: Alignment.bottomCenter,
                                          clipBehavior: Clip.none,
                                          children: [
                                            ...previousChildren,
                                            if (currentChild != null)
                                              currentChild,
                                          ],
                                        );
                                      },
                                      transitionBuilder:
                                          (child, animation) {
                                        final curved = CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutCubic,
                                          reverseCurve: Curves.easeInCubic,
                                        );
                                        return FadeTransition(
                                          opacity: curved,
                                          child: SlideTransition(
                                            position: Tween<Offset>(
                                              begin: const Offset(0, 0.08),
                                              end: Offset.zero,
                                            ).animate(curved),
                                            child: child,
                                          ),
                                        );
                                      },
                                      child: footerChild,
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          if (_isSeekingMessage)
                            Positioned.fill(
                              child: AbsorbPointer(
                                child: ColoredBox(
                                  color: Colors.black.withOpacity(0.18),
                                  child: Center(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 18.w,
                                        vertical: 14.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDarkMode
                                            ? const Color(0xFF342E31)
                                            : Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(12.r),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.18),
                                            blurRadius: 16,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 18.r,
                                            height: 18.r,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2.2,
                                              color: isDarkMode
                                                  ? AppColors.darkPrimary
                                                  : AppColors.primary,
                                            ),
                                          ),
                                          SizedBox(width: 12.w),
                                          Text(
                                            context.tr(
                                              AppStrings.searchingMessages,
                                            ),
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontWeight: FontWeight.w600,
                                              color: isDarkMode
                                                  ? AppColors.darkTitle
                                                  : AppColors.title,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (!_selectionMode &&
                              _overlayMessageIndex != null &&
                              _overlayAnchorRect != null &&
                              _overlayMessageIndex! < messages.length)
                ChatMessageOverlay(
                              key: ValueKey(messages[_overlayMessageIndex!].id),
                              message: messages[_overlayMessageIndex!],
                  anchorRect: _overlayAnchorRect!,
                              lockMessagePosition: _overlayLockPosition,
                              anchorMenuFromBottom: _overlayAnchorFromBottom,
                              keyboardInsetAtOpen: _keyboardInsetAtOverlayOpen,
                              bottomReservedHeight: 52,
                  peerInitials: _peerInitials,
                              peerImageUrl: resolvedPeerImage,
                              isGroup: _isGroupChat,
                              onDismiss: () => _dismissMessageOverlay(),
                  onEmojiSelected: _applyEmojiReaction,
                              selectedEmoji: _myReactionEmojiFor(
                                  messages[_overlayMessageIndex!]),
                  onAction: _handleMessageAction,
                ),
            ],
                      ),
                    ),
                  ),
                ),
          ),
            );
          },
        );
      },
    );
  }
}

class _ChatEmptyMessagesState extends StatelessWidget {
  final bool isDark;
  final bool isGroup;
  final double topInset;

  const _ChatEmptyMessagesState({
    required this.isDark,
    required this.isGroup,
    required this.topInset,
  });

  @override
  Widget build(BuildContext context) {
    final titleColor =
        isDark ? AppColors.darkTitle : AppColors.title;
    final subColor =
        isDark ? AppColors.darkDescription : Colors.grey.shade600;
    final card = isDark
        ? const Color(0xFF342E31)
        : Colors.white.withOpacity(0.92);
    final border = isDark
        ? Colors.white.withOpacity(0.08)
        : AppColors.primary.withOpacity(0.12);

    return SizedBox.expand(
      child: Padding(
        padding: EdgeInsets.only(top: topInset),
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 36.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76.r,
                  height: 76.r,
                  decoration: BoxDecoration(
                    color: card,
                    shape: BoxShape.circle,
                    border: Border.all(color: border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.brand(context).withOpacity(0.14),
                        blurRadius: 28,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    isGroup
                        ? Icons.forum_rounded
                        : Icons.chat_bubble_outline_rounded,
                    color: AppColors.brand(context),
                    size: 32.sp,
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  context.tr(AppStrings.noMessagesYet),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  context.tr(
                    isGroup
                        ? AppStrings.sendFirstMessageInGroup
                        : AppStrings.sendFirstMessage,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: subColor,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BlockedMemberFooter extends StatelessWidget {
  final bool iBlockedPeer;
  final bool isDark;
  final bool isUnblocking;
  final VoidCallback? onUnblock;

  const _BlockedMemberFooter({
    super.key,
    required this.iBlockedPeer,
    required this.isDark,
    this.isUnblocking = false,
    this.onUnblock,
  });

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final blockedBg =
        isDark ? const Color(0xFF2A1A1A) : const Color(0xFFFFF1F2);
    final title = isDark ? const Color(0xFFFECACA) : const Color(0xFF9F1239);
    final sub = isDark ? const Color(0xFFFCA5A5) : const Color(0xFFBE123C);

    return Material(
      color: blockedBg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 12.h),
            decoration: BoxDecoration(
              color: blockedBg,
              border: Border(
                top: BorderSide(
                  color: const Color(0xFFD23A4E).withOpacity(0.28),
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.block_rounded,
                  size: 22.sp,
                  color: const Color(0xFFD23A4E),
                ),
                SizedBox(height: 8.h),
                Text(
                  context.tr(
                    iBlockedPeer
                        ? AppStrings.memberHasBeenBlocked
                        : AppStrings.cantMessageThisUser,
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    color: title,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  context.tr(AppStrings.blockUserDescription),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w500,
                    height: 1.35,
                    color: sub,
                  ),
                ),
                if (iBlockedPeer && onUnblock != null) ...[
                  SizedBox(height: 10.h),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: isUnblocking
                        ? SizedBox(
                            key: const ValueKey('unblock_loading'),
                            width: 22.w,
                            height: 22.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Color(0xFFD23A4E),
                            ),
                          )
                        : TextButton(
                            key: const ValueKey('unblock_btn'),
                            onPressed: onUnblock,
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFFD23A4E),
                              backgroundColor:
                                  const Color(0xFFD23A4E).withOpacity(0.12),
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 8.h,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                            child: NLIconLabel(icon: Icons.lock_open_rounded, child: Text(
                              context.tr(AppStrings.unblock),
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w800,
                              ),
                            )),
                          ),
                  ),
                ],
              ],
            ),
          ),
          ColoredBox(
            color: blockedBg,
            child: SizedBox(height: safeBottom, width: double.infinity),
          ),
        ],
      ),
    );
  }
}

/// Reports header height so the reverse message list can pad under it.
class _HeaderSizeReporter extends StatefulWidget {
  final Widget child;
  final ValueChanged<double> onHeight;

  const _HeaderSizeReporter({
    required this.child,
    required this.onHeight,
  });

  @override
  State<_HeaderSizeReporter> createState() => _HeaderSizeReporterState();
}

class _HeaderSizeReporterState extends State<_HeaderSizeReporter> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _report());
  }

  @override
  void didUpdateWidget(covariant _HeaderSizeReporter oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _report());
  }

  void _report() {
    if (!mounted) return;
    final height = context.size?.height;
    if (height == null || height <= 0) return;
    widget.onHeight(height);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
