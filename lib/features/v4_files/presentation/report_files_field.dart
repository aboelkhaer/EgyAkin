import 'dart:io';

import 'package:egy_akin/app/shared/widgets/ask_first.dart';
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
  /// The file whose removal failed, and why.
  String? _failed;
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

  Future<void> _remove(
    BuildContext context,
    String reference,
    String name,
  ) async {
    final sure = await askToDelete(
      context,
      title: context.tr('Remove this file from the case?'),
      message: context
          .tr("“{name}” is deleted and can't be brought back.")
          .replaceAll('{name}', name),
    );
    if (!sure || !mounted) return;
    setState(() => _failed = _removeError = null);
    try {
      await _files.remove(
        reference,
        questionId: widget.questionId,
        episodeId: widget.episodeId,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _failed = reference;
        _removeError = fileErrorText(this.context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.nlType;
    return ListenableBuilder(
      listenable: _files,
      builder: (context, _) {
        final stored = _files.referencesOf(
          widget.questionId,
          widget.references,
        );
        final uploads = _files.uploadsOf(widget.questionId);
        final empty = stored.isEmpty && uploads.isEmpty;
        return Column(
          key: ValueKey('report-files-${widget.questionId}'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (empty)
              Text(
                context.tr('No files yet'),
                style: type.small.copyWith(color: context.nl.muted),
              ),
            for (final r in stored) _stored(context, r),
            for (final u in uploads) _upload(context, u),
            if (widget.canEdit) ...[
              const SizedBox(height: 8),
              _AddReport(
                key: ValueKey('report-files-add-${widget.questionId}'),
                tall: empty,
                onTap: _add,
              ),
            ],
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
    return Column(
      key: ValueKey('report-file-$reference'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsetsDirectional.only(start: 10),
          decoration: BoxDecoration(
            color: c.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: c.hairline),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  key: ValueKey('report-file-open-$reference'),
                  onTap: canOpen ? () => _files.onOpen!(item!) : null,
                  borderRadius: BorderRadius.circular(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            reportFileIcon(name),
                            color: c.accent,
                            size: 20,
                          ),
                        ),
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
                      : () => _remove(context, reference, name),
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
                          size: 20,
                          color: c.danger,
                        ),
                ),
            ],
          ),
        ),
        if (_failed == reference)
          if (_removeError case final error?)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(error, style: type.small.copyWith(color: c.danger)),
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

/// Empty questions get a drop area; a question that already has files gets
/// a quieter row under them.
class _AddReport extends StatelessWidget {
  const _AddReport({super.key, required this.tall, required this.onTap});

  final bool tall;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Material(
      color: c.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: c.hairline),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: tall ? 18 : 12,
          ),
          child: tall
              ? Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.add_photo_alternate_outlined,
                        color: c.onPrimary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('Add file or photo'),
                      style: type.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('A photo or a PDF, up to 20 MB each.'),
                      textAlign: TextAlign.center,
                      style: type.small.copyWith(fontSize: 13, color: c.muted),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Icon(
                      Icons.add_photo_alternate_outlined,
                      size: 20,
                      color: c.accent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        context.tr('Add file or photo'),
                        style: type.label.copyWith(color: c.accent),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
