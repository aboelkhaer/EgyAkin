import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_button.dart';
import 'package:egy_akin/app/shared/widgets/sheet_guard.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_sheet.dart';
import 'package:flutter/material.dart';

/// Desktop overlays from the Components sheet: a centred dialog, a side
/// panel that slides in from the end edge and a small menu. On desktop they
/// replace the phone bottom sheets.

const Duration _overlayDuration = Duration(milliseconds: 200);

Color _barrier(BuildContext context) =>
    const Color(0xFF16131A).withValues(alpha: 0.45);

/// Shows [builder] in a centred card [width] px wide (at most the window
/// minus a margin). The child sizes its own height.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double width = 480,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: _barrier(context),
    transitionDuration: _overlayDuration,
    pageBuilder: (dialogContext, _, __) {
      final t = dialogContext.tokens;
      final size = MediaQuery.sizeOf(dialogContext);
      return SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width.clamp(0, size.width - 48),
              maxHeight: size.height - 48,
            ),
            child: Material(
              color: t.surface,
              elevation: 12,
              shadowColor: Colors.black.withValues(alpha: 0.25),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
                side: BorderSide(color: t.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: SheetGuard(child: Builder(builder: builder)),
            ),
          ),
        ),
      );
    },
    transitionBuilder: _dialogTransition,
  );
}

Widget _dialogTransition(
  BuildContext context,
  Animation<double> animation,
  Animation<double> secondaryAnimation,
  Widget child,
) {
  final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
  return FadeTransition(
    opacity: curved,
    child: ScaleTransition(
      scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
      child: child,
    ),
  );
}

/// A bottom sheet on phones: the arguments go straight to
/// [showGuardedBottomSheet], over the home's floating bottom bar unless
/// [useRootNavigator] is false. On desktop the same content opens centred, at
/// most [desktopWidth] px wide, with rounded corners. The content keeps its
/// own surface; hide its drag handle with `context.isDesktopLayout`.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double desktopWidth = 520,
  bool isScrollControlled = false,
  bool useRootNavigator = true,
  bool useSafeArea = false,
  bool isDismissible = true,
  bool enableDrag = true,
  Color? backgroundColor,
  Color? barrierColor,
}) {
  if (!context.isDesktopLayout) {
    return showGuardedBottomSheet<T>(
      context: context,
      builder: builder,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      useSafeArea: useSafeArea,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: backgroundColor,
      barrierColor: barrierColor,
    );
  }
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: isDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: _barrier(context),
    transitionDuration: _overlayDuration,
    pageBuilder: (dialogContext, _, __) {
      final size = MediaQuery.sizeOf(dialogContext);
      return SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: desktopWidth.clamp(0, size.width - 48),
              maxHeight: size.height - 48,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Material(
                type: MaterialType.transparency,
                child: SheetGuard(child: Builder(builder: builder)),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: _dialogTransition,
  );
}

/// Dialog body: title row with a close button, content, and actions on the
/// end side of a footer.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.closeTooltip,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  /// Close button label; defaults to the Material "Close".
  final String? closeTooltip;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppOverlayHeader(title: title, closeTooltip: closeTooltip),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: DefaultTextStyle.merge(
              style: AppText.table.copyWith(color: t.inkSoft),
              child: child,
            ),
          ),
        ),
        if (actions.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.divider)),
            ),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 10,
              runSpacing: 8,
              children: actions,
            ),
          ),
      ],
    );
  }
}

/// Title row of a dialog or side panel: title and a close (✕) button, with a
/// divider under it.
class AppOverlayHeader extends StatelessWidget {
  const AppOverlayHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.closeTooltip,
    this.onClose,
  });

  final String title;

  /// Small muted line under the title (counts).
  final String? subtitle;
  final String? closeTooltip;

  /// Defaults to popping the overlay.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 10, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.cardTitle.copyWith(color: t.ink),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(color: t.muted),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip:
                closeTooltip ??
                MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: onClose ?? () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.close_rounded, size: 20, color: t.muted),
          ),
        ],
      ),
    );
  }
}

/// Yes/no question in a dialog. Resolves to true only when [confirmLabel]
/// is pressed.
Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
  IconData confirmIcon = Icons.check_rounded,
}) async {
  final result = await showAppDialog<bool>(
    context: context,
    width: 440,
    builder: (dialogContext) => AppDialog(
      title: title,
      actions: [
        AppButton.secondary(
          label: cancelLabel,
          icon: Icons.close_rounded,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        AppButton(
          label: confirmLabel,
          icon: confirmIcon,
          variant: destructive
              ? AppButtonVariant.danger
              : AppButtonVariant.primary,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
      child: Text(message),
    ),
  );
  return result == true;
}

/// Full-height panel that slides in from the end edge (filters, members).
/// [builder] fills the panel; use [AppOverlayHeader] for its title row.
Future<T?> showAppSidePanel<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double width = 420,
  bool useRootNavigator = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: _barrier(context),
    transitionDuration: _overlayDuration,
    pageBuilder: (panelContext, _, __) {
      final t = panelContext.tokens;
      final size = MediaQuery.sizeOf(panelContext);
      return Align(
        alignment: AlignmentDirectional.centerEnd,
        child: SizedBox(
          width: width.clamp(0, size.width),
          height: size.height,
          child: Material(
            color: t.surface,
            elevation: 16,
            shadowColor: Colors.black.withValues(alpha: 0.25),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadiusDirectional.horizontal(
                start: Radius.circular(AppRadius.card),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: EscapeCloses(
              child: SheetGuard(child: Builder(builder: builder)),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (panelContext, animation, __, child) {
      final rtl = Directionality.of(panelContext) == TextDirection.rtl;
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return SlideTransition(
        position: Tween<Offset>(
          begin: Offset(rtl ? -1 : 1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      );
    },
  );
}

/// One entry of [showAppMenu].
class AppMenuItem<T> {
  const AppMenuItem({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
    this.checked = false,
    this.dividerBefore = false,
    this.enabled = true,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// Red text, for delete and block.
  final bool destructive;

  /// Shows a check mark at the end (current sort, current filter).
  final bool checked;

  /// Draws a divider above this item.
  final bool dividerBefore;
  final bool enabled;
}

/// Opens a small menu (220px and up) under [anchor] — the context of the
/// button that opened it — or at [position] in global coordinates. Resolves
/// to the chosen value, or null when dismissed.
Future<T?> showAppMenu<T>({
  required BuildContext context,
  required List<AppMenuItem<T>> items,
  BuildContext? anchor,
  Offset? position,
}) {
  final overlay =
      Navigator.of(
            context,
            rootNavigator: true,
          ).overlay!.context.findRenderObject()!
          as RenderBox;
  RelativeRect rect;
  // The button that was named, else the place of the press, else the box of
  // [context] (often the button itself).
  final anchorBox = anchor == null && position != null
      ? null
      : (anchor ?? context).findRenderObject() as RenderBox?;
  if (anchorBox != null && anchorBox.hasSize) {
    final topLeft = anchorBox.localToGlobal(
      Offset(0, anchorBox.size.height + 4),
      ancestor: overlay,
    );
    final bottomRight = anchorBox.localToGlobal(
      anchorBox.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );
    rect = RelativeRect.fromRect(
      Rect.fromPoints(topLeft, bottomRight),
      Offset.zero & overlay.size,
    );
  } else if (position != null) {
    final at = overlay.globalToLocal(position);
    rect = RelativeRect.fromRect(at & Size.zero, Offset.zero & overlay.size);
  } else {
    rect = RelativeRect.fromRect(
      Offset.zero & Size.zero,
      Offset.zero & overlay.size,
    );
  }

  final t = context.tokens;
  return showMenu<T>(
    context: context,
    position: rect,
    useRootNavigator: true,
    color: t.surface,
    surfaceTintColor: Colors.transparent,
    elevation: 8,
    menuPadding: const EdgeInsets.all(6),
    constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: t.border),
    ),
    items: [
      for (final item in items) ...[
        if (item.dividerBefore) const PopupMenuDivider(height: 9),
        PopupMenuItem<T>(
          value: item.value,
          enabled: item.enabled,
          height: 38,
          padding: EdgeInsets.zero,
          child: _AppMenuRow(item: item),
        ),
      ],
    ],
  );
}

class _AppMenuRow extends StatelessWidget {
  const _AppMenuRow({required this.item});

  final AppMenuItem<Object?> item;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = !item.enabled
        ? t.muted
        : (item.destructive ? t.danger : t.ink);
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          if (item.icon != null) ...[
            Icon(
              item.icon,
              size: 18,
              color: item.destructive ? color : t.muted,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.table.copyWith(color: color),
            ),
          ),
          if (item.checked) ...[
            const SizedBox(width: 8),
            Icon(Icons.check_rounded, size: 18, color: t.primaryText),
          ],
        ],
      ),
    );
  }
}
