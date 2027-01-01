import 'package:egy_akin/features/chat/data/services/chat_outbox.dart';
import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/mappers/chat_mappers.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_state.dart';
import 'package:egy_akin/features/inbox/presentation/desktop_chat_pane.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/profile_parts.dart';
import 'package:get_it/get_it.dart';

/// Choose one or more chats or doctors, see their names, then press Send:
/// nothing leaves this chat by a single press.
///
/// A message of a patient's case goes to doctors only, after a warning.
class ChatForwardPickerScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final List<ChatMessageItem> messages;
  final int? sourceConversationId;
  final String? excludeChatType;
  final int? excludeContextId;

  const ChatForwardPickerScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    required this.messages,
    this.sourceConversationId,
    this.excludeChatType,
    this.excludeContextId,
  });

  @override
  State<ChatForwardPickerScreen> createState() =>
      _ChatForwardPickerScreenState();
}

/// One place a message can go to: a chat of the list, or a doctor found by
/// name with whom there may be no chat yet.
class _ForwardTarget {
  const _ForwardTarget({
    required this.chatType,
    required this.contextId,
    required this.title,
    this.subtitle,
    this.image,
    this.verified = false,
    this.thread,
  });

  factory _ForwardTarget.ofThread(InboxThread thread) => _ForwardTarget(
        chatType: thread.resolvedChatType!,
        contextId: thread.resolvedContextId!,
        title: thread.title,
        subtitle: thread.subtitle,
        image: thread.imageUrl,
        verified: thread.isVerified,
        thread: thread,
      );

  factory _ForwardTarget.ofDoctor(DoctorCard doctor, String language) =>
      _ForwardTarget(
        chatType: ChatApiType.private,
        contextId: doctor.id,
        title: doctor.fullName,
        subtitle: doctor.subtitleFor(language),
        image: doctor.image,
        verified: doctor.verified,
      );

  final String chatType;
  final int contextId;
  final String title;
  final String? subtitle;
  final String? image;
  final bool verified;
  final InboxThread? thread;

  String get key => '$chatType:$contextId';
  bool get isPrivate => chatType == ChatApiType.private;
}

class _ChatForwardPickerScreenState extends State<ChatForwardPickerScreen> {
  /// As many as the server takes in one go.
  static const int _most = 10;

  final Map<String, _ForwardTarget> _chosen = {};
  List<DoctorCard> _people = const [];
  Timer? _wait;
  String _query = '';
  bool _searching = false;
  bool _searchFailed = false;
  bool _sending = false;

  /// The same for every press in this sheet: what went although its answer was
  /// lost is not sent a second time.
  final String _forwardId = ChatOutbox.newId();

  bool get _fromCase => widget.excludeChatType == ChatApiType.caseGroup;

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _onQuery(String value) {
    final query = value.trim();
    _wait?.cancel();
    setState(() {
      _query = query;
      _searchFailed = false;
      _searching = query.length >= 2;
      if (query.length < 2) _people = const [];
    });
    if (query.length < 2) return;
    _wait = Timer(const Duration(milliseconds: 350), () => _findPeople(query));
  }

  Future<void> _findPeople(String query) async {
    try {
      final people = await GetIt.I<CommunityApi>().people(query);
      if (!mounted || query != _query) return;
      setState(() {
        _people = people;
        _searching = false;
      });
    } catch (_) {
      if (!mounted || query != _query) return;
      setState(() {
        _people = const [];
        _searching = false;
        _searchFailed = true;
      });
    }
  }

  List<_ForwardTarget> _chats(InboxState state) {
    final threads = state.maybeWhen(
      loaded: (threads, _, __, ___, ____, _____, ______, _______) => threads,
      orElse: () => const <InboxThread>[],
    );
    final q = _query.toLowerCase();
    return [
      for (final thread in threads)
        if (thread.opensAsChatRoom &&
            !_isThisChat(thread) &&
            !_isBlocked(thread.counterpartUserId))
          if (q.isEmpty || thread.title.toLowerCase().contains(q))
            _ForwardTarget.ofThread(thread),
    ].where(_allowed).toList();
  }

  bool _isThisChat(InboxThread thread) =>
      thread.resolvedChatType == widget.excludeChatType &&
      thread.resolvedContextId == widget.excludeContextId;

  /// Nothing can be sent to someone I blocked.
  bool _isBlocked(int? userId) =>
      GetIt.I.isRegistered<ChatBlockService>() &&
      GetIt.I<ChatBlockService>().isBlocked(userId);

  /// Words about a patient go to a doctor, never to a group or a member.
  bool _allowed(_ForwardTarget target) =>
      !_fromCase || (target.isPrivate && target.verified);

  List<_ForwardTarget> _doctors(List<_ForwardTarget> chats) {
    final shown = {for (final chat in chats) chat.key};
    final language = profileLanguage(context);
    return [
      for (final person in _people)
        if (!person.isMe && !_isBlocked(person.id))
          _ForwardTarget.ofDoctor(person, language),
    ].where((t) {
      final here = t.chatType == widget.excludeChatType &&
          t.contextId == widget.excludeContextId;
      return !here && !shown.contains(t.key) && _allowed(t);
    }).toList();
  }

  void _toggle(_ForwardTarget target) {
    if (_sending) return;
    if (!_chosen.containsKey(target.key) && _chosen.length >= _most) {
      customSnackBar(
        context: context,
        message: context
            .tr('You can choose up to {count} at a time.')
            .replaceAll('{count}', '$_most'),
      );
      return;
    }
    setState(() {
      if (_chosen.remove(target.key) == null) _chosen[target.key] = target;
    });
  }

  String _previewFor(ChatMessageItem msg) {
    final text = msg.typedWords?.trim() ?? '';
    if (text.isNotEmpty) return text;
    if (msg.attachments.any((a) => a.isImage)) return '[Image]';
    if (msg.attachments.any((a) => a.isVoice)) return '[Voice]';
    if (msg.attachments.any((a) => a.isFile)) return '[File]';
    return msg.text.trim().isEmpty ? '[Message]' : msg.text.trim();
  }

  Future<int?> _conversationId(String chatType, int contextId) async {
    final result = await GetIt.I<ChatRoomRepository>().getConversation(
      contextId: contextId,
      chatType: chatType,
    );
    return result.fold((_) => null, (r) => r.data?.id);
  }

  Future<int?> _sourceConversation() async {
    final known = widget.sourceConversationId;
    if (known != null && known > 0) return known;
    if (widget.excludeChatType == null || widget.excludeContextId == null) {
      return null;
    }
    return _conversationId(widget.excludeChatType!, widget.excludeContextId!);
  }

  /// Sends every message to [target]. Tells how many went, and why it stopped
  /// when none did.
  Future<({int sent, String? failure})> _sendTo(
    _ForwardTarget target,
    int source,
    String cannotForward,
  ) async {
    final repo = GetIt.I<ChatRoomRepository>();
    var sent = 0;
    String? failure;
    for (final message in widget.messages) {
      final id = int.tryParse(message.id);
      if (id == null || message.isDeleted || message.isSystem) {
        failure = cannotForward;
        continue;
      }
      final result = await repo.forwardMessage(
        conversationId: source,
        messageId: id,
        chatType: target.chatType,
        contextId: target.contextId,
        clientId: '${_forwardId}_$id',
      );
      final failed = result.fold(
        (f) => f.message,
        (r) => r.value == false ? (r.message ?? cannotForward) : null,
      );
      failed == null ? sent++ : failure = failed;
    }
    // Some went: sending the whole lot again would repeat them.
    return (sent: sent, failure: sent > 0 ? null : failure ?? cannotForward);
  }

  Future<void> _send() async {
    if (_sending || _chosen.isEmpty) return;
    final cannotForward = context.tr(AppStrings.cannotForwardMedia);
    final targets = _chosen.values.toList();
    setState(() => _sending = true);

    final source = await _sourceConversation();
    if (!mounted) return;
    if (source == null || source <= 0) {
      setState(() => _sending = false);
      customSnackBar(context: context, message: cannotForward);
      return;
    }

    final sent = <_ForwardTarget>[];
    final inPart = <String>[];
    String? failure;
    for (final target in targets) {
      final (sent: count, failure: failed) =
          await _sendTo(target, source, cannotForward);
      if (failed == null) {
        sent.add(target);
        if (count < widget.messages.length && mounted) {
          inPart.add(
            context
                .tr('Messages sent to {name}: {sent} of {count}.')
                .replaceAll('{sent}', '$count')
                .replaceAll('{count}', '${widget.messages.length}')
                .replaceAll('{name}', target.title),
          );
        }
        _showInList(target);
      } else {
        failure = failed;
      }
    }

    // One chat: its room opens. More: we stay in this one.
    final only = targets.length == 1 && sent.length == 1 ? sent.single : null;
    final openId = only == null
        ? null
        : only.thread?.conversationId ??
            await _conversationId(only.chatType, only.contextId);
    if (sent.any((t) => t.thread == null)) {
      unawaited(GetIt.I<InboxCubit>().refresh());
    }
    if (!mounted) return;

    if (failure != null) {
      setState(() {
        _sending = false;
        for (final target in sent) {
          _chosen.remove(target.key);
        }
      });
      final left = [for (final t in _chosen.values) t.title].join(', ');
      customSnackBar(
        context: context,
        message: [
          ...inPart,
          if (targets.length > 1)
            context.tr('Not sent to {names}.').replaceAll('{names}', left),
          failure,
        ].join(' '),
      );
      return;
    }

    final arguments = only == null ? null : _roomArguments(only, openId);
    if (inPart.isNotEmpty || arguments == null) {
      customSnackBar(
        context: context,
        message: inPart.isNotEmpty
            ? inPart.join(' ')
            : context.trCount('Sent to {count} chats.', sent.length),
      );
    }
    final navigator = navigatorKey.currentState ?? Navigator.of(context);
    navigator.pop(true);
    if (arguments == null || DesktopChatPane.open(arguments)) return;
    unawaited(navigator.pushNamed(AppRoutes.chatRoom, arguments: arguments));
  }

  void _showInList(_ForwardTarget target) {
    final conversationId = target.thread?.conversationId;
    if (conversationId == null || !GetIt.I.isRegistered<InboxCubit>()) return;
    final last = widget.messages.last;
    final images = last.attachments.where((a) => a.isImage).length;
    GetIt.I<InboxCubit>()
      ..applyOutgoingPreview(
        chatType: target.chatType,
        contextId: target.contextId,
        conversationId: conversationId,
        preview: _previewFor(last),
        previewCount: images < 1 ? 1 : images,
      )
      ..markConversationRead(conversationId);
  }

  Map<String, dynamic> _roomArguments(
    _ForwardTarget target,
    int? conversationId,
  ) =>
      AppRoutesArgs.chatRoomRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        peerDisplayName: target.title,
        peerInitials: ChatMappers.inboxAvatarInitials(
          chatType: target.chatType,
          displayTitle: target.title,
        ),
        peerVerified: target.verified,
        peerIsOnline: target.thread?.isOnline ?? false,
        chatType: target.chatType,
        contextId: target.contextId,
        conversationId: conversationId,
        peerImageUrl: target.image,
      );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final phone = !context.isDesktopLayout;
    return Scaffold(
      backgroundColor: c.background,
      appBar: phone ? null : AppBar(
        backgroundColor: c.background,
        elevation: 0,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: Icon(Icons.close_rounded, color: c.text),
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
        ),
        title: Text(
          context.tr(AppStrings.forwardTo),
          style: type.heading2.copyWith(color: c.text),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phone) _phoneHeader(),
          Expanded(
            child: SafeArea(
              top: false,
              child: BlocBuilder<InboxCubit, InboxState>(
                builder: (context, state) {
                  final chats = _chats(state);
                  final doctors = _doctors(chats);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (phone) const SizedBox(height: 10),
                      if (_fromCase)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                          child: _caseWarning(),
                        ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: TextField(
                          key: const Key('forward-search'),
                          onChanged: _onQuery,
                          enabled: !_sending,
                          style: type.body.copyWith(color: c.text),
                          decoration: InputDecoration(
                            hintText: context.tr('Search chats and doctors'),
                            hintStyle: type.body.copyWith(color: c.muted),
                            prefixIcon: Icon(Icons.search_rounded, color: c.muted),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(NewLookMetrics.radius),
                            ),
                            isDense: true,
                          ),
                        ),
                      ),
                      Expanded(child: _list(chats, doctors)),
                      _sendBar(),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _phoneHeader() {
    final c = context.nl;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: NLWinePanel(
        padding: EdgeInsetsDirectional.fromSTEB(
          12,
          MediaQuery.paddingOf(context).top + 6,
          14,
          14,
        ),
        child: Row(
          children: [
            NLWineButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: Icons.close_rounded,
              onPressed: _sending ? null : () => Navigator.of(context).pop(),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  context.tr(AppStrings.forwardTo),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.nlType.label.copyWith(
                    fontSize: 18,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: c.panelText,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _caseWarning() {
    final c = context.nl;
    return DecoratedBox(
      key: const Key('forward-case-warning'),
      decoration: BoxDecoration(
        color: c.warningFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.warning_amber_rounded, size: 20, color: c.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                context.tr(
                  'This message is about a patient. Send it only to a doctor who takes part in the care.',
                ),
                style: context.nlType.body.copyWith(color: c.text),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<_ForwardTarget> chats, List<_ForwardTarget> doctors) {
    final c = context.nl;
    final type = context.nlType;
    if (chats.isEmpty && doctors.isEmpty && !_searching) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.tr(
              _searchFailed
                  ? AppStrings.somethingWentWrong
                  : _query.isEmpty
                      ? 'Search for a doctor by name.'
                      : AppStrings.noResultsFound,
            ),
            textAlign: TextAlign.center,
            style: type.body.copyWith(color: c.muted),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 12),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (chats.isNotEmpty) _heading('Chats'),
        for (final chat in chats) _row(chat),
        if (doctors.isNotEmpty) _heading('Doctors'),
        for (final doctor in doctors) _row(doctor),
        if (_searching)
          const NLSkeleton(kind: NLSkeletonKind.people, count: 3),
      ],
    );
  }

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          context.tr(text),
          style: context.nlType.small.copyWith(
            color: context.nl.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  Widget _row(_ForwardTarget target) {
    final c = context.nl;
    final type = context.nlType;
    final subtitle = target.subtitle?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: NLOptionRow(
        key: ValueKey('forward-${target.key}'),
        multiple: true,
        selected: _chosen.containsKey(target.key),
        onTap: _sending ? null : () => _toggle(target),
        child: Row(
          children: [
            ProfileAvatar(name: target.title, image: target.image),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          target.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.label.copyWith(color: c.text),
                        ),
                      ),
                      if (target.verified) ...[
                        const SizedBox(width: 4),
                        const VerificationIcon(duration: 0, isSmaller: true),
                      ],
                    ],
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(color: c.muted),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sendBar() {
    if (_chosen.isEmpty) return const SizedBox.shrink();
    final c = context.nl;
    final names = [for (final t in _chosen.values) t.title].join(', ');
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Send to {names}').replaceAll('{names}', names),
              key: const Key('forward-names'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.nlType.body.copyWith(color: c.text),
            ),
            const SizedBox(height: 8),
            NLPrimaryButton(
              key: const Key('forward-send'),
              label: context.tr(AppStrings.send),
              icon: Icons.send_rounded,
              arrow: false,
              loading: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
