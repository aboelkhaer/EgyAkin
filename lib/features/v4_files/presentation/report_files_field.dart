import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../app/shared/functions/permission_refused.dart';
import '../../../exports.dart';
import '../../v4_patient_file/domain/patient_summary.dart';
import 'file_error_text.dart';
import 'file_thumb.dart';
import 'pick_from_sheet.dart';
import 'report_files_controller.dart';

/// A "files" question of the form (Medical Reports): its files, and "Add
/// file or photo". Each file is saved at once, without the section's Save
/// and without AI.
class ReportFilesField extends StatefulWidget {
  const ReportFilesField({
    super.key,
    required this.controller,
    required this.questionId,
    required this.episodeId,
    required this.references,
    this.canEdit = true,
  });

  final ReportFilesController controller;
  final String questionId;
  final String episodeId;

  /// The stored references of the saved answer.
  final List<String> references;
  final bool canEdit;

  @override
  State<ReportFilesField> createState() => _ReportFilesFieldState();
}

class _ReportFilesFieldState extends State<ReportFilesField> {
  /// The file the doctor is asked about before it is removed.
  String? _asking;
  String? _removeError;

  ReportFilesController get _files => widget.controller;

  Future<void> _add() async {
    final from = await askPickFrom(context, title: 'Add file or photo');
    if (from == null || !mounted) return;
    List<File> files;
    try {
      files = await switch (from) {
        PickFrom.camera => _files.picker.photos(camera: true),
        PickFrom.photos => _files.picker.photos(),
        PickFrom.files => _files.picker.files(),
      };
    } catch (_) {
      if (!mounted) return;
      showPermissionRefused(
        context,
        from == PickFrom.camera
            ? "Couldn't open the camera."
            : "Couldn't open your files. Try again.",
      );
      return;
    }
    if (files.isEmpty) return;
    await _files.add(
      files,
      questionId: widget.questionId,
      episodeId: widget.episodeId,
    );
  }

  Future<void> _remove(String reference) async {
    setState(() => _removeError = null);
    try {
      await _files.remove(
        reference,
        questionId: widget.questionId,
        episodeId: widget.episodeId,
      );
      if (mounted) setState(() => _asking = null);
    } catch (e) {
      if (mounted) setState(() => _removeError = fileErrorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return ListenableBuilder(
      listenable: _files,
      builder: (context, _) {
        final stored = _files.referencesOf(
          widget.questionId,
          widget.references,
        );
        final uploads = _files.uploadsOf(widget.questionId);
        return Column(
          key: ValueKey('report-files-${widget.questionId}'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (stored.isEmpty && uploads.isEmpty)
              Text(
                context.tr('No files yet'),
                style: type.small.copyWith(color: c.muted),
              ),
            for (final r in stored) _stored(context, r),
            for (final u in uploads) _upload(context, u),
            if (widget.canEdit)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton.icon(
                    key: ValueKey('report-files-add-${widget.questionId}'),
                    onPressed: _add,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      foregroundColor: c.accent,
                      side: BorderSide(color: c.accent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          NewLookMetrics.radius,
                        ),
                      ),
                    ),
                    icon: const Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 20,
                    ),
                    label: Text(
                      context.tr('Add file or photo'),
                      style: type.label.copyWith(color: c.accent),
                    ),
                  ),
                ),
              ),
            if (widget.canEdit)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  context.tr('A photo or a PDF, up to 20 MB each.'),
                  style: type.small.copyWith(fontSize: 13, color: c.muted),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _stored(BuildContext context, String reference) {
    final c = context.nl;
    final type = context.nlType;
    final item = _files.itemOf(reference);
    final name = item?.name ?? PatientFileItem.nameOf(reference);
    final canOpen = _files.onOpen != null && (item?.url.isNotEmpty ?? false);
    final removing = _files.isRemoving(reference);
    final asking = _asking == reference && widget.canEdit;
    return Column(
      key: ValueKey('report-file-$reference'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                key: ValueKey('report-file-open-$reference'),
                onTap: canOpen ? () => _files.onOpen!(item!) : null,
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Icon(reportFileIcon(name), color: c.accent, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: NLOwnText(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.body.copyWith(color: c.text),
                        ),
                      ),
                      if (canOpen) ...[
                        const SizedBox(width: 8),
                        Icon(
                          Icons.open_in_new_rounded,
                          size: 18,
                          color: c.muted,
                          semanticLabel: context.tr('Open'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            if (widget.canEdit && _files.canRemove)
              IconButton(
                key: ValueKey('report-file-remove-$reference'),
                tooltip: context.tr('Remove'),
                onPressed: removing
                    ? null
                    : () => setState(() {
                        _asking = asking ? null : reference;
                        _removeError = null;
                      }),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: c.danger,
                ),
              ),
          ],
        ),
        if (asking)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr(
                    "Remove this file from the case? It is deleted and can't be brought back.",
                  ),
                  style: type.small.copyWith(color: c.text),
                ),
                if (_removeError case final error?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      error,
                      style: type.small.copyWith(color: c.danger),
                    ),
                  ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      key: const ValueKey('report-file-remove-confirm'),
                      onPressed: removing ? null : () => _remove(reference),
                      icon: removing
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: c.danger,
                              ),
                            )
                          : Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: c.danger,
                            ),
                      label: Text(
                        context.tr('Remove the file'),
                        style: type.body.copyWith(color: c.danger),
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('report-file-remove-cancel'),
                      onPressed: removing
                          ? null
                          : () => setState(() => _asking = null),
                      icon: Icon(Icons.close_rounded, size: 18, color: c.muted),
                      label: Text(
                        context.tr('Keep it'),
                        style: type.body.copyWith(color: c.muted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _upload(BuildContext context, ReportUpload u) {
    final c = context.nl;
    final type = context.nlType;
    final problem = u.problem;
    final error = u.error;
    final sent = u.progress >= 1;
    return Padding(
      key: ValueKey('report-upload-${u.name}'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          FileThumb(u.file),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NLOwnText(
                  u.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.body.copyWith(color: c.text),
                ),
                if (u.isWaiting) ...[
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    // The server is still storing it.
                    value: sent ? null : u.progress,
                    color: c.accent,
                    backgroundColor: c.segmentTrack,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('Uploading…'),
                    style: type.small.copyWith(fontSize: 13, color: c.muted),
                  ),
                ] else
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      problem != null
                          ? context.tr(problem.message)
                          : fileErrorText(
                              context,
                              error!,
                              fallback: 'The file was not added. Try again.',
                            ),
                      style: type.small.copyWith(color: c.danger),
                    ),
                  ),
              ],
            ),
          ),
          if (error != null)
            IconButton(
              key: ValueKey('report-upload-retry-${u.name}'),
              tooltip: context.tr('Try again'),
              onPressed: () => _files.retry(u),
              icon: Icon(Icons.refresh_rounded, size: 20, color: c.accent),
            ),
          if (!u.isWaiting)
            IconButton(
              key: ValueKey('report-upload-dismiss-${u.name}'),
              tooltip: context.tr('Close'),
              onPressed: () => _files.dismiss(u),
              icon: Icon(Icons.close_rounded, size: 20, color: c.muted),
            ),
        ],
      ),
    );
  }
}
