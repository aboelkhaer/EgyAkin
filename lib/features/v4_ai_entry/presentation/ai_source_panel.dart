import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_files/presentation/file_thumb.dart' show reportFileIcon;
import '../domain/ai_draft.dart';

/// What the values were read from: the note or the transcript with the line
/// of the value in hand marked, and the photos and files.
class AiSourcePanel extends StatelessWidget {
  const AiSourcePanel({super.key, required this.draft, this.highlight});

  final AiDraft draft;
  final String? highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final text = draft.sourceText;
    final style = type.body.copyWith(color: c.text, height: 1.5);
    Widget? textView;
    if (text != null) {
      final h = highlight;
      final at = h == null ? -1 : text.indexOf(h);
      textView = at < 0
          ? Text(text, style: style)
          : Text.rich(
              TextSpan(
                style: style,
                children: [
                  TextSpan(text: text.substring(0, at)),
                  TextSpan(
                    text: h,
                    style: TextStyle(
                      backgroundColor: c.warningFill,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  TextSpan(text: text.substring(at + h!.length)),
                ],
              ),
            );
    }
    return NLCard(
      key: const ValueKey('ai-source'),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Source'),
              style: type.label.copyWith(color: c.text),
            ),
            const SizedBox(height: 8),
            ?textView,
            for (final f in draft.files)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: f.isPhoto && f.url != null
                    ? _Photo(file: f)
                    : _FileRow(file: f),
              ),
          ],
        ),
      ),
    );
  }
}

/// A photo of the report beside what was read from it; a press opens it
/// large enough to read a number.
class _Photo extends StatelessWidget {
  const _Photo({required this.file});

  final AiDraftFile file;

  void _open(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => NewLookTheme(child: _LargePhoto(file: file)),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: context.tr('Open the photo large'),
          child: InkWell(
            key: ValueKey('ai-source-photo-${file.id}'),
            onTap: () => _open(context),
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 360),
                child: _picture(context, file, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: NLOwnText(
                file.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.small.copyWith(color: c.muted),
              ),
            ),
            TextButton.icon(
              key: ValueKey('ai-source-large-${file.id}'),
              onPressed: () => _open(context),
              icon: const Icon(Icons.zoom_in_rounded, size: 18),
              label: Text(
                context.tr('Open large'),
                style: type.small.copyWith(color: c.accent),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

Widget _picture(
  BuildContext context,
  AiDraftFile file, {
  required BoxFit fit,
}) => Image.network(
  file.url!,
  fit: fit,
  semanticLabel: file.name,
  // Shown by the browser itself where it won't hand the picture over.
  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
  loadingBuilder: (_, child, progress) => progress == null
      ? child
      : const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
  errorBuilder: (context, _, _) => Container(
    padding: const EdgeInsets.all(16),
    color: context.nl.field,
    child: Row(
      children: [
        Icon(Icons.broken_image_outlined, color: context.nl.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            context.tr("Couldn't open this photo."),
            style: context.nlType.small.copyWith(color: context.nl.muted),
          ),
        ),
      ],
    ),
  ),
);

class _LargePhoto extends StatelessWidget {
  const _LargePhoto({required this.file});

  final AiDraftFile file;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      key: const ValueKey('ai-source-large'),
      backgroundColor: c.surface,
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: Column(
          children: [
            NLWinePanel(
              borderRadius: BorderRadius.zero,
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
              child: Row(
                children: [
                  Icon(Icons.image_outlined, size: 20, color: c.panelMuted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NLOwnText(
                      file.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.nlType.label.copyWith(color: c.panelText),
                    ),
                  ),
                  const SizedBox(width: 8),
                  NLWineButton(
                    key: const ValueKey('ai-source-large-close'),
                    icon: Icons.close_rounded,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                maxScale: 6,
                child: Center(
                  child: _picture(context, file, fit: BoxFit.contain),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A PDF, or a file with no link yet: its name, which opens it.
class _FileRow extends StatelessWidget {
  const _FileRow({required this.file});

  final AiDraftFile file;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final uri = file.url == null ? null : Uri.tryParse(file.url!);
    final row = Row(
      children: [
        Icon(reportFileIcon(file.name), size: 20, color: c.muted),
        const SizedBox(width: 8),
        Expanded(
          child: NLOwnText(
            file.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.nlType.small.copyWith(
              color: uri == null ? c.muted : c.accent,
            ),
          ),
        ),
        if (uri != null)
          Icon(Icons.open_in_new_rounded, size: 18, color: c.accent),
      ],
    );
    if (uri == null) return row;
    return InkWell(
      key: ValueKey('ai-source-file-${file.id}'),
      onTap: () =>
          unawaited(launchUrl(uri, mode: LaunchMode.externalApplication)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: row,
      ),
    );
  }
}
