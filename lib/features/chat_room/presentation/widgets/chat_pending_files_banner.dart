import 'dart:io';

import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/exports.dart';

/// Pictures and documents that wait for Send, over the message box. Each one
/// can be looked at or read by name, and taken out.
class ChatPendingFilesBanner extends StatelessWidget {
  final List<File> files;
  final VoidCallback onClose;
  final ValueChanged<int>? onRemoveAt;

  const ChatPendingFilesBanner({
    super.key,
    required this.files,
    required this.onClose,
    this.onRemoveAt,
  });

  static bool _isPicture(File file) => const {
        'jpg',
        'jpeg',
        'png',
        'gif',
        'webp',
        'heic',
      }.contains(LocalFiles.extension(file).toLowerCase());

  @override
  Widget build(BuildContext context) {
    if (files.isEmpty) return const SizedBox.shrink();

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final bgColor =
            isDark ? const Color(0xFF211B1E) : const Color(0xFFEFE9DE);
        final accentColor = AppColors.primary;
        return Material(
          color: bgColor,
          child: SizedBox(
            key: const ValueKey('chat-waiting-files'),
            child: Container(
              padding: EdgeInsets.fromLTRB(6.w, 6.h, 2.w, 6.h),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? Colors.white.withOpacity(0.06)
                        : const Color(0xFFE4DCCD),
                  ),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 3.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('Press Send when you are ready'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                            color: accentColor,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        SizedBox(
                          height: 40,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: files.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, i) {
                              final remove = onRemoveAt == null
                                  ? null
                                  : () => onRemoveAt!(i);
                              return _isPicture(files[i])
                                  ? _Thumb(file: files[i], onRemove: remove)
                                  : _DocumentChip(
                                      name: LocalFiles.name(files[i]),
                                      onRemove: remove,
                                    );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: context.tr('Remove all'),
                    child: GestureDetector(
                    onTap: onClose,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: EdgeInsets.all(6.r),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16.sp,
                        color: isDark
                            ? Colors.white.withOpacity(0.5)
                            : const Color(0xFF948A7B),
                      ),
                    ),
                  ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DocumentChip extends StatelessWidget {
  const _DocumentChip({required this.name, this.onRemove});

  final String name;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsetsDirectional.only(start: 10),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: t.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.insert_drive_file_outlined, size: 18, color: t.inkSoft),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.table.copyWith(color: t.ink),
            ),
          ),
          IconButton(
            tooltip: context.tr('Remove'),
            onPressed: onRemove,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.close_rounded, size: 16, color: t.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final File file;
  final VoidCallback? onRemove;

  const _Thumb({required this.file, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36.w,
      height: 36.w,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6.r),
            child: LocalFiles.image(
              file,
              width: 36.w,
              height: 36.w,
              fit: BoxFit.cover,
            ),
          ),
          if (onRemove != null)
            Positioned(
              right: -4,
              top: -4,
              child: Semantics(
                button: true,
                label: context.tr('Remove'),
                child: GestureDetector(
                onTap: onRemove,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: 16.r,
                  height: 16.r,
                  decoration: const BoxDecoration(
                    color: Colors.black87,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, size: 10.sp, color: Colors.white),
                ),
              ),
              ),
            ),
        ],
      ),
    );
  }
}
