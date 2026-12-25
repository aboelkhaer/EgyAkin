import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:image_picker/image_picker.dart' as picker;

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart'
    show centersErrorText;
import '../../v4_files/presentation/pick_from_sheet.dart';
import '../../v4_patient_api/patient_api_exception.dart';

typedef ConsentPhotoSaver =
    Future<void> Function(Map<String, dynamic> fields, String filePath);

/// The signed form, taken now or already among the photos (a file chooser in
/// a browser); null when cancelled.
Future<String?> pickConsentPhoto(BuildContext context) async {
  final from = await askPickFrom(
    context,
    title: 'Signed consent photo',
    withFiles: false,
  );
  if (from == null) return null;
  final file = await picker.ImagePicker().pickImage(
    source: from == PickFrom.camera
        ? picker.ImageSource.camera
        : picker.ImageSource.gallery,
    imageQuality: 80,
  );
  // Keeps the name and type of a photo picked in a browser.
  return file == null ? null : LocalFiles.fromXFile(file).path;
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

  Future<void> _pick() async {
    String? path;
    try {
      final pick = widget.pick;
      path = await (pick == null ? pickConsentPhoto(context) : pick());
    } catch (_) {
      // The camera or the photos were refused, or there is no camera.
      if (mounted) {
        setState(
          () => _error = context.tr("Couldn't open your files. Try again."),
        );
      }
      return;
    }
    if (path != null && mounted) {
      setState(() {
        _photo = path;
        _error = null;
      });
    }
  }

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
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('consent-photo-pick'),
              onPressed: _saving ? null : _pick,
              icon: Icon(
                _photo == null
                    ? (context.isDesktopLayout
                          ? Icons.upload_rounded
                          : Icons.add_a_photo_outlined)
                    : Icons.check_circle_outline_rounded,
                size: 18,
                color: c.primary,
              ),
              label: Text(
                context.tr(
                  _photo != null
                      ? 'Change photo'
                      : context.isDesktopLayout
                      ? 'Upload photo'
                      : 'Add a photo',
                ),
                style: type.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ),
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
