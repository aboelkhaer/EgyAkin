import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:image_picker/image_picker.dart' as picker;

import '../../../exports.dart';
import '../../v4_ai_entry/data/ai_inputs.dart' show PluginAiFilePicker;
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show centersErrorText;
import '../../v4_files/domain/report_file_check.dart';
import '../../v4_files/presentation/file_thumb.dart';
import '../../v4_files/presentation/pick_from_sheet.dart';
import '../../v4_patient_api/patient_api_exception.dart';

typedef ConsentPhotoSaver =
    Future<void> Function(Map<String, dynamic> fields, String filePath);

/// The largest signed form the server takes, in megabytes.
const int kConsentFileMaxMb = 10;

/// The signed form, taken now, already among the photos or a PDF (a file
/// chooser in a browser); null when cancelled.
Future<String?> pickConsentPhoto(BuildContext context) async {
  final from = await askPickFrom(
    context,
    title: 'Signed consent photo',
  );
  if (from == null) return null;
  if (from == PickFrom.files) {
    final files = await const PluginAiFilePicker().files();
    return files.firstOrNull?.path;
  }
  final file = await picker.ImagePicker().pickImage(
    source: from == PickFrom.camera
        ? picker.ImageSource.camera
        : picker.ImageSource.gallery,
    imageQuality: 80,
  );
  // Keeps the name and type of a photo picked in a browser.
  return file == null ? null : LocalFiles.fromXFile(file).path;
}

/// The signed form as the doctor sees it before saving: a button to add it,
/// then its picture with "Change" and "Remove". A file the server does not
/// take is refused here, not after Save.
class ConsentPhotoField extends StatefulWidget {
  const ConsentPhotoField({
    super.key,
    required this.path,
    required this.onChanged,
    this.pick,
    this.enabled = true,
    this.optional = false,
  });

  final String? path;

  /// Null when the photo is removed.
  final ValueChanged<String?> onChanged;

  /// Tests pass a fake; [pickConsentPhoto] otherwise.
  final Future<String?> Function()? pick;
  final bool enabled;

  /// Says that the case can be saved without it.
  final bool optional;

  @override
  State<ConsentPhotoField> createState() => _ConsentPhotoFieldState();
}

class _ConsentPhotoFieldState extends State<ConsentPhotoField> {
  String? _error;

  Future<void> _pick() async {
    String? path;
    String? error;
    try {
      final pick = widget.pick;
      path = await (pick == null ? pickConsentPhoto(context) : pick());
      if (path != null) error = await _refusal(File(path));
    } catch (_) {
      // The camera or the photos were refused, or there is no camera.
      error = "Couldn't open your files. Try again.";
    }
    if (!mounted) return;
    setState(() => _error = error);
    if (path != null && error == null) widget.onChanged(path);
  }

  Future<String?> _refusal(File file) async {
    final problem = await checkReportFile(file);
    if (problem != null && problem != ReportFileProblem.tooLarge) {
      return problem.message;
    }
    final size = await reportFileSize(file) ?? 0;
    return size > kConsentFileMaxMb * 1024 * 1024
        ? 'The file is larger than 10 MB. Choose a smaller one.'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final path = widget.path;
    final onComputer = kIsWeb || context.isDesktopLayout;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (path == null) ...[
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: IntrinsicWidth(
              child: NLSecondaryButton(
                key: const ValueKey('consent-photo-pick'),
                icon: onComputer
                    ? Icons.upload_rounded
                    : Icons.add_a_photo_outlined,
                label: context.tr(
                  onComputer
                      ? 'Upload a photo of the signed form'
                      : 'Add a photo of the signed form',
                ),
                height: NewLookMetrics.denseButtonHeight,
                fontSize: 14,
                onPressed: widget.enabled ? _pick : null,
              ),
            ),
          ),
          if (widget.optional)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                context.tr('Optional. You can add it later from the file.'),
                key: const ValueKey('consent-photo-optional'),
                style: type.small.copyWith(color: c.muted),
              ),
            ),
        ] else
          _preview(context, File(path)),
        if (_error case final error?)
          NLFieldMessage(
            key: const ValueKey('consent-photo-refused'),
            text: context.tr(error),
          ),
      ],
    );
  }

  Widget _preview(BuildContext context, File file) {
    final c = context.nl;
    final type = context.nlType;
    final isPhoto = const {
      'jpg',
      'jpeg',
      'png',
      'webp',
    }.contains(LocalFiles.extension(file));
    return Container(
      key: const ValueKey('consent-photo-preview'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isPhoto)
            Container(
              height: 200,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: c.field,
                borderRadius: BorderRadius.circular(8),
              ),
              child: LocalFiles.image(
                file,
                fit: BoxFit.contain,
                height: 200,
                cacheWidth: 900,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) =>
                    Icon(Icons.image_outlined, color: c.muted, size: 32),
              ),
            )
          else
            Row(
              children: [
                FileThumb(file),
                const SizedBox(width: 10),
                Expanded(
                  child: NLOwnText(
                    LocalFiles.name(file),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.body.copyWith(color: c.text),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                key: const ValueKey('consent-photo-change'),
                onPressed: widget.enabled ? _pick : null,
                icon: const Icon(Icons.sync_rounded, size: 18),
                label: Text(context.tr('Change')),
              ),
              TextButton.icon(
                key: const ValueKey('consent-photo-remove'),
                onPressed: widget.enabled
                    ? () {
                        setState(() => _error = null);
                        widget.onChanged(null);
                      }
                    : null,
                style: TextButton.styleFrom(foregroundColor: c.danger),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(context.tr('Remove')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Adds the signed consent photo to a patient file that has none, e.g. when
/// its upload failed after the file was created. Pops with true when saved;
/// a failed save stays open with the photo, to try again.
class ConsentPhotoSheet extends StatefulWidget {
  const ConsentPhotoSheet({
    super.key,
    required this.save,
    this.isMinor = false,
    this.pick,
  });

  final ConsentPhotoSaver save;

  /// Under 18: a parent or guardian gives consent.
  final bool isMinor;

  /// Tests pass a fake; [pickConsentPhoto] otherwise.
  final Future<String?> Function()? pick;

  @override
  State<ConsentPhotoSheet> createState() => _ConsentPhotoSheetState();
}

class _ConsentPhotoSheetState extends State<ConsentPhotoSheet> {
  late bool _guardian = widget.isMinor;
  String _name = '';
  String _relation = '';
  String? _photo;
  bool _saving = false;
  String? _error;

  bool get _canSave =>
      !_saving &&
      _photo != null &&
      (!_guardian || (_name.trim().isNotEmpty && _relation.trim().isNotEmpty));

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.save({
        'kind': 'registry',
        'method': 'written',
        'given_by': _guardian ? 'guardian' : 'patient',
        if (_guardian) 'guardian_name': _name.trim(),
        if (_guardian) 'guardian_relation': _relation.trim(),
      }, _photo!);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        // The age is known to the server only: it asks for the guardian.
        if (e is PatientApiException &&
            (e.errors.containsKey('guardian_name') ||
                e.errors.containsKey('given_by'))) {
          _guardian = true;
        }
        _error = e is PatientApiException && e.message != null
            ? e.message
            : centersErrorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SingleChildScrollView(
      key: const ValueKey('consent-photo-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Signed consent photo'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 12),
          if (_guardian) ...[
            NLNotice(
              key: const ValueKey('consent-minor'),
              text: context.tr(
                'The patient is under 18. A parent or guardian gives consent.',
              ),
              kind: NLNoticeKind.info,
              icon: Icons.family_restroom_rounded,
            ),
            const SizedBox(height: 12),
            NLTextField(
              key: const ValueKey('guardian-name'),
              label: context.tr('Guardian name'),
              required: true,
              onChanged: (v) => setState(() => _name = v),
            ),
            const SizedBox(height: 12),
            NLTextField(
              key: const ValueKey('guardian-relation'),
              label: context.tr('Relation to the patient'),
              required: true,
              hint: context.tr('e.g. father'),
              onChanged: (v) => setState(() => _relation = v),
            ),
            const SizedBox(height: 12),
          ],
          ConsentPhotoField(
            path: _photo,
            pick: widget.pick,
            enabled: !_saving,
            onChanged: (path) => setState(() {
              _photo = path;
              _error = null;
            }),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            NLNotice(
              key: const ValueKey('consent-photo-error'),
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
          ],
          const SizedBox(height: 12),
          NLPrimaryButton(
            key: const ValueKey('consent-photo-save'),
            icon: Icons.check_rounded,
            label: context.tr('Save'),
            loading: _saving,
            missing: [
              if (_guardian && _name.trim().isEmpty)
                context.tr('Guardian name'),
              if (_guardian && _relation.trim().isEmpty)
                context.tr('Relation to the patient'),
              if (_photo == null) context.tr('Photo'),
            ],
            onPressed: _canSave ? _save : null,
          ),
        ],
      ),
    );
  }
}
