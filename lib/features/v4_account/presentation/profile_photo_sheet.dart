import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:egy_akin/app/network/no_photo.dart';
import 'package:egy_akin/app/utilities/local_files.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

/// Changes my photo: choose one and set what shows in the round, or remove
/// the one that is there.
Future<void> changeMyPhoto(BuildContext context, ProfileCubit cubit) async {
  if (cubit.isCameraBusy) return;
  if (NoPhoto.hasPhoto(cubit.currentDoctor.image)) {
    final choice = await showCentersSheet<_PhotoChoice>(
      context,
      builder: (_) => const _PhotoChoices(),
    );
    if (choice == null || !context.mounted) return;
    if (choice == _PhotoChoice.remove) {
      await cubit.removeProfileImage();
      return;
    }
  }
  final picked = await cubit.pickProfileImage();
  if (picked == null || !context.mounted) return;
  final cut = await showDialog<File>(
    context: context,
    barrierDismissible: false,
    builder: (_) => NewLookTheme(child: ProfilePhotoCutter(photo: picked)),
  );
  if (cut == null) {
    cubit.discardPickedProfileImage();
  } else {
    await cubit.uploadPickedProfileImage(cut);
  }
}

enum _PhotoChoice { choose, remove }

class _PhotoChoices extends StatelessWidget {
  const _PhotoChoices();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget row(_PhotoChoice choice, IconData icon, String label, Color color) =>
        ListTile(
          key: ValueKey('photo-${choice.name}'),
          leading: Icon(icon, color: color),
          title: Text(
            context.tr(label),
            style: context.nlType.body.copyWith(color: color),
          ),
          onTap: () => Navigator.of(context).pop(choice),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row(
            _PhotoChoice.choose,
            Icons.photo_library_outlined,
            'Choose a photo',
            c.text,
          ),
          row(
            _PhotoChoice.remove,
            Icons.delete_outline_rounded,
            'Remove photo',
            c.danger,
          ),
        ],
      ),
    );
  }
}

/// Move and zoom a photo under the round window; answers the square that was
/// chosen as a new file.
class ProfilePhotoCutter extends StatefulWidget {
  const ProfilePhotoCutter({super.key, required this.photo});

  final File photo;

  @override
  State<ProfilePhotoCutter> createState() => _ProfilePhotoCutterState();
}

class _ProfilePhotoCutterState extends State<ProfilePhotoCutter> {
  static const _maxZoom = 5.0;
  static const _savedSide = 800;

  final _view = TransformationController();
  ui.Image? _image;
  bool _failed = false;
  bool _saving = false;
  double _side = 0;

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _view.dispose();
    _image?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    try {
      final bytes = await LocalFiles.readBytes(widget.photo);
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (!mounted) {
        frame.image.dispose();
        return;
      }
      setState(() => _image = frame.image);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  /// The photo as it is drawn at zoom 1: its short side fills the window.
  Size _drawn(ui.Image image) {
    final scale = _side / math.min(image.width, image.height);
    return Size(image.width * scale, image.height * scale);
  }

  /// Starts in the middle, and again when the window changes size.
  void _centre(ui.Image image, double side) {
    if (side == _side) return;
    _side = side;
    final size = _drawn(image);
    _view.value = Matrix4.translationValues(
      (side - size.width) / 2,
      (side - size.height) / 2,
      0,
    );
  }

  void _zoomTo(ui.Image image, double zoom) {
    final middle = _view.toScene(Offset(_side / 2, _side / 2));
    final size = _drawn(image);
    double place(double centre, double length) =>
        (_side / 2 - centre * zoom).clamp(_side - length * zoom, 0.0);
    _view.value = Matrix4.identity()
      ..translateByDouble(
        place(middle.dx, size.width),
        place(middle.dy, size.height),
        0,
        1,
      )
      ..scaleByDouble(zoom, zoom, zoom, 1);
  }

  Future<void> _use(ui.Image image) async {
    setState(() => _saving = true);
    try {
      final file = await _cut(image);
      if (mounted) Navigator.of(context).pop(file);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
    }
  }

  Future<File> _cut(ui.Image image) async {
    final perPixel = _side / math.min(image.width, image.height);
    final corner = _view.toScene(Offset.zero) / perPixel;
    final side = _side / _view.value.getMaxScaleOnAxis() / perPixel;
    final target = Rect.fromLTWH(
      0,
      0,
      _savedSide.toDouble(),
      _savedSide.toDouble(),
    );
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawRect(target, Paint()..color = Colors.white)
      ..drawImageRect(
        image,
        Rect.fromLTWH(corner.dx, corner.dy, side, side),
        target,
        Paint()..filterQuality = FilterQuality.medium,
      );
    final picture = recorder.endRecording();
    final cut = await picture.toImage(_savedSide, _savedSide);
    picture.dispose();
    final pixels = await cut.toByteData();
    cut.dispose();
    final bytes = await compute(_encode, pixels!.buffer.asUint8List());
    if (kIsWeb) {
      return LocalFiles.fromBytes(
        bytes,
        name: 'photo.jpg',
        mimeType: 'image/jpeg',
      );
    }
    final folder = await getTemporaryDirectory();
    final name = 'photo_${DateTime.now().microsecondsSinceEpoch}.jpg';
    return File('${folder.path}/$name').writeAsBytes(bytes, flush: true);
  }

  static Uint8List _encode(Uint8List rgba) => img.encodeJpg(
    img.Image.fromBytes(
      width: _savedSide,
      height: _savedSide,
      bytes: rgba.buffer,
      numChannels: 4,
    ),
    quality: 85,
  );

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final image = _image;
    return Dialog(
      backgroundColor: c.surface,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('Move and zoom your photo'),
                textAlign: TextAlign.center,
                style: type.heading2.copyWith(color: c.text),
              ),
              const SizedBox(height: 16),
              Center(
                child: SizedBox.square(
                  dimension: 260,
                  child: _failed
                      ? Center(
                          child: Text(
                            context.tr(photoNotOpenedMessage),
                            textAlign: TextAlign.center,
                            style: type.body.copyWith(color: c.danger),
                          ),
                        )
                      : image == null
                      ? const Center(child: CircularProgressIndicator())
                      : _window(image),
                ),
              ),
              if (image != null && !_failed)
                ValueListenableBuilder(
                  valueListenable: _view,
                  builder: (context, matrix, _) => Row(
                    children: [
                      Icon(Icons.photo_size_select_small, color: c.muted),
                      Expanded(
                        child: Slider(
                          key: const ValueKey('photo-zoom'),
                          min: 1,
                          max: _maxZoom,
                          activeColor: c.primary,
                          inactiveColor: c.fieldBorder,
                          value: matrix.getMaxScaleOnAxis().clamp(1, _maxZoom),
                          semanticFormatterCallback: (v) =>
                              '${(v * 100).round()}%',
                          onChanged: (v) => _zoomTo(image, v),
                        ),
                      ),
                      Icon(Icons.photo_size_select_large, color: c.muted),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              NLPrimaryButton(
                key: const ValueKey('photo-use'),
                label: context.tr('Use this photo'),
                icon: Icons.check_rounded,
                arrow: false,
                loading: _saving,
                onPressed: image == null || _failed ? null : () => _use(image),
              ),
              const SizedBox(height: 8),
              NLSecondaryButton(
                label: context.tr('Cancel'),
                leading: Icon(Icons.close_rounded, size: 18, color: c.text),
                onPressed: _saving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _window(ui.Image image) => LayoutBuilder(
    builder: (context, constraints) {
      _centre(image, constraints.biggest.shortestSide);
      final size = _drawn(image);
      return ClipOval(
        // The photo has no left or right of its own in Arabic.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: InteractiveViewer(
            key: const ValueKey('photo-window'),
            transformationController: _view,
            constrained: false,
            maxScale: _maxZoom,
            minScale: 1,
            child: RawImage(
              image: image,
              width: size.width,
              height: size.height,
              fit: BoxFit.fill,
            ),
          ),
        ),
      );
    },
  );
}
