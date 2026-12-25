import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/mappers/chat_mappers.dart';
import 'package:egy_akin/features/chat/data/models/chat_composer_activity.dart';
import 'package:egy_akin/features/chat/data/models/chat_composer_activity_labels.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_attachment_image.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/inbox_kept_line.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/inbox_thread_tiles.dart';

/// One filter pill over the desktop conversation list.
class DesktopInboxFilter {
  const DesktopInboxFilter({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// Left pane of the desktop chats page: search, new chat, filter pills, the
/// conversations and the Archived link. It shows what the inbox already
/// loaded; every control calls back into the inbox screen.
class DesktopInboxList extends StatelessWidget {
  const DesktopInboxList({
    super.key,
    required this.threads,
    required this.filters,
    required this.onSearch,
    required this.onCompose,
    required this.onThreadTap,
    required this.onThreadMenu,
    this.selectedThreadId,
    this.unreadOnly = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.onLoadMore,
    this.errorMessage,
    this.onRetry,
    this.archivedCount,
    this.onOpenArchived,
  });

  final List<InboxThread> threads;
  final List<DesktopInboxFilter> filters;

  /// Opens the search page (chats and messages).
  final VoidCallback onSearch;

  /// Gets the + button's context to anchor the new chat / group menu.
  final ValueChanged<BuildContext> onCompose;
  final ValueChanged<InboxThread> onThreadTap;

  /// Row actions menu, at a global position (right click or the ⋯ button).
  final void Function(InboxThread thread, Offset position) onThreadMenu;
  final String? selectedThreadId;

  /// Only chats with unread messages are listed: an empty list says so.
  final bool unreadOnly;
  final bool isLoading;
  final bool isLoadingMore;
  final bool isRefreshing;
  final VoidCallback? onLoadMore;
  final String? errorMessage;
  final VoidCallback? onRetry;

  /// Null hides the Archived link (nothing archived).
  final int? archivedCount;
  final VoidCallback? onOpenArchived;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
          child: Row(
            children: [
              Expanded(child: _SearchField(onTap: onSearch)),
              const SizedBox(width: AppSpace.sm),
              Builder(
                builder: (buttonContext) => Tooltip(
                  message: context.tr(AppStrings.newMessage),
                  child: Material(
                    color: t.primary,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      onTap: () => onCompose(buttonContext),
                      child: SizedBox.square(
                        dimension: 40,
                        child: Icon(
                          Icons.add_rounded,
                          size: 20,
                          color: t.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final f in filters)
                AppFilterPill(
                  label: f.label,
                  selected: f.selected,
                  onTap: f.onTap,
                ),
            ],
          ),
        ),
        SizedBox(
          height: 2,
          child: isRefreshing
              ? LinearProgressIndicator(
                  minHeight: 2,
                  color: t.primary,
                  backgroundColor: t.primarySoft,
                )
              : null,
        ),
        Expanded(child: _list(context)),
        if (archivedCount != null)
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onOpenArchived,
              hoverColor: t.rowHover,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: t.divider)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.archive_outlined, size: 18, color: t.inkSoft),
                    const SizedBox(width: AppSpace.sm),
                    Text(
                      archivedCount! > 0
                          ? '${context.tr(AppStrings.archivedChats)} · $archivedCount'
                          : context.tr(AppStrings.archivedChats),
                      style: AppText.buttonSmall.copyWith(color: t.inkSoft),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _list(BuildContext context) {
    final t = context.tokens;
    if (isLoading && threads.isEmpty) return const _LoadingRows();
    if (errorMessage != null && threads.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              errorMessage!,
              textAlign: TextAlign.center,
              style: AppText.secondary.copyWith(color: t.muted),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpace.sm),
              AppLink(
                label: context.tr(AppStrings.tryAgain),
                icon: Icons.refresh_rounded,
                onTap: onRetry,
              ),
            ],
          ],
        ),
      );
    }
    if (threads.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Align(
          alignment: Alignment.topCenter,
          child: AppEmptyState(
            message: context.tr(
              unreadOnly ? 'No unread messages' : AppStrings.noMessages,
            ),
            action: unreadOnly
                ? null
                : Builder(
                    builder: (buttonContext) => AppButton(
                      key: const ValueKey('inbox-empty-compose'),
                      label: context.tr('Chat with a doctor'),
                      icon: Icons.edit_outlined,
                      onPressed: () => onCompose(buttonContext),
                    ),
                  ),
          ),
        ),
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (onLoadMore != null &&
            !isLoadingMore &&
            n.metrics.pixels >= n.metrics.maxScrollExtent - 240) {
          onLoadMore!();
        }
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: AppSpace.sm),
        itemCount: threads.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= threads.length) {
            return Padding(
              padding: const EdgeInsets.all(AppSpace.md),
              child: Center(
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: t.primary,
                  ),
                ),
              ),
            );
          }
          final thread = threads[index];
          return DesktopInboxRow(
            key: ValueKey('inbox-row-${thread.id}'),
            thread: thread,
            selected: thread.id == selectedThreadId,
            onTap: () => onThreadTap(thread),
            onMenu: (position) => onThreadMenu(thread, position),
          );
        },
      ),
    );
  }
}

/// A conversation row: avatar with the online dot, name and time, last
/// message and unread count. Right click or the ⋯ button (on hover) opens
/// its actions.
class DesktopInboxRow extends StatefulWidget {
  const DesktopInboxRow({
    super.key,
    required this.thread,
    required this.selected,
    required this.onTap,
    required this.onMenu,
    this.menuAlwaysShown = false,
  });

  /// The ⋯ button shows without the mouse over the row.
  final bool menuAlwaysShown;

  final InboxThread thread;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<Offset> onMenu;

  @override
  State<DesktopInboxRow> createState() => _DesktopInboxRowState();
}

class _DesktopInboxRowState extends State<DesktopInboxRow> {
  bool _hover = false;

  String _time(InboxThread thread) {
    final iso = thread.lastActivityAt;
    if (iso != null && iso.isNotEmpty) return ChatMappers.formatInboxTime(iso);
    return thread.timeLabel;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final thread = widget.thread;
    final unread = thread.unreadCount > 0;
    final showDot = !thread.isGroupLike && thread.isOnline;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onSecondaryTapDown: (d) => widget.onMenu(d.globalPosition),
        child: Material(
          color: widget.selected ? t.primarySoft.withValues(alpha: 0.5) : null,
          child: InkWell(
            onTap: widget.onTap,
            hoverColor: t.rowHover,
            child: Container(
              padding: const EdgeInsetsDirectional.fromSTEB(11, 10, 8, 10),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    width: 3,
                    color: widget.selected ? t.primary : Colors.transparent,
                  ),
                ),
              ),
              child: Row(
                children: [
                  _Avatar(thread: thread, size: 44, online: showDot),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                thread.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.table.copyWith(
                                  color: t.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            if (thread.isMuted)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 4,
                                ),
                                child: Icon(
                                  Icons.volume_off_rounded,
                                  size: 14,
                                  color: t.muted,
                                ),
                              ),
                            const SizedBox(width: AppSpace.sm),
                            Text(
                              _time(thread),
                              style: AppText.caption.copyWith(
                                color: unread ? t.primaryText : t.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Expanded(
                              child: InboxKeptLine(
                                thread: thread,
                                style: AppText.secondary.copyWith(
                                  color: t.muted,
                                ),
                                child: _preview(context, thread),
                              ),
                            ),
                            if (thread.isPinned)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 6,
                                ),
                                child: Icon(
                                  Icons.push_pin_rounded,
                                  size: 14,
                                  color: t.muted,
                                ),
                              ),
                            if (unread)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  start: 6,
                                ),
                                child: thread.isMuted
                                    ? MutedUnreadDot(color: t.muted)
                                    : _UnreadBadge(count: thread.unreadCount),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 28,
                    child: _hover || widget.selected || widget.menuAlwaysShown
                        ? Builder(
                            builder: (buttonContext) => IconButton(
                              padding: EdgeInsets.zero,
                              iconSize: 18,
                              tooltip: context.tr(AppStrings.more),
                              onPressed: () {
                                final box =
                                    buttonContext.findRenderObject()
                                        as RenderBox?;
                                widget.onMenu(
                                  box == null
                                      ? Offset.zero
                                      : box.localToGlobal(
                                          box.size.bottomLeft(Offset.zero),
                                        ),
                                );
                              },
                              icon: Icon(
                                Icons.more_horiz_rounded,
                                color: t.muted,
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _preview(BuildContext context, InboxThread thread) {
    final t = context.tokens;
    final unread = thread.unreadCount > 0;
    if (thread.hasPeerActivity) {
      final activity = thread.peerActivity.isActive
          ? thread.peerActivity
          : ChatComposerActivity.typing;
      return Text(
        ChatComposerActivityLabels.short(context, activity),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.secondary.copyWith(
          color: t.primaryText,
          fontWeight: FontWeight.w600,
        ),
      );
    }
    final raw = thread.preview.trim();
    final text = ChatMappers.isDeletedTombstone(raw)
        ? context.tr(AppStrings.thisMessageWasDeleted)
        : ChatMappers.normalizeMediaPlaceholder(raw);
    final icon = switch (thread.previewKind) {
      InboxPreviewKind.photo => Icons.image_outlined,
      InboxPreviewKind.voice => Icons.mic_none_rounded,
      InboxPreviewKind.video => Icons.videocam_outlined,
      InboxPreviewKind.file => Icons.insert_drive_file_outlined,
      InboxPreviewKind.text => null,
    };
    final style = AppText.secondary.copyWith(
      color: unread ? t.ink : t.muted,
      fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
    );
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: style.color),
          const SizedBox(width: 4),
        ],
        Expanded(
          child: Text(
            thread.lastMessageStatus == null ||
                    ChatMappers.isReactionPreview(raw)
                ? ChatTextDirection.isolate(text)
                : '${context.tr('You:')} ${ChatTextDirection.isolate(text)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.thread,
    required this.size,
    required this.online,
  });

  final InboxThread thread;
  final double size;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final url = thread.imageUrl?.trim() ?? '';
    final group = thread.isGroupLike;
    final initials = Text(
      thread.initials,
      style: AppText.secondary.copyWith(
        color: group ? t.onPrimary : t.primaryText,
        fontWeight: FontWeight.w600,
      ),
    );
    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: group ? t.primary : t.primarySoft,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: url.isNotEmpty
          ? ChatAuthCachedImage(
              imageUrl: url,
              width: size,
              height: size,
              errorWidget: Center(child: initials),
            )
          : initials,
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          circle,
          if (online)
            PositionedDirectional(
              end: 0,
              bottom: 1,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: t.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: t.surface, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.primary,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppText.caption.copyWith(
          color: t.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: t.inputBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: SizedBox(
          height: 40,
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.search_rounded, size: 18, color: t.muted),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  context.tr(AppStrings.searchChatsAndMessages),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.table.copyWith(color: t.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingRows extends StatelessWidget {
  const _LoadingRows();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget bar(double width, Color color) => Container(
      width: width,
      height: 10,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(14),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (var i = 0; i < 7; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: t.surfaceMuted,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(110, t.surfaceMuted),
                    const SizedBox(height: 8),
                    bar(170, t.surfaceMuted.withValues(alpha: 0.6)),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}
