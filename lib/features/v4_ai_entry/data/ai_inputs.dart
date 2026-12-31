import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../app/utilities/local_files.dart';

/// Records the doctor's voice for Add data and guided discharge. Behind an
/// interface so screens can be tested without the plugin.
abstract class AiRecorder {
  Future<bool> start();

  Future<void> pause();
  Future<void> resume();

  /// The recording, or null when nothing was recorded.
  Future<File?> stop();

  /// Loudness 0..1 while recording (level bars).
  Stream<double> get levels;

  /// True when the recording stands still, also when the phone stopped it by
  /// itself (a call, an alarm); false when it goes on.
  Stream<bool> get paused;

  Future<void> dispose();
}

class PluginAiRecorder implements AiRecorder {
  final AudioRecorder _recorder = AudioRecorder();

  /// A recording nobody was handed yet.
  String? _unfinished;

  @override
  Future<bool> start() async {
    if (!await _recorder.hasPermission()) return false;
    final path = kIsWeb
        ? ''
        : '${(await getTemporaryDirectory()).path}/ai_case_${DateTime.now().millisecondsSinceEpoch}.m4a';
    if (path.isNotEmpty) _unfinished = path;
    await _recorder.start(
      // Same as the section recorder: browsers get WAV at a speech rate.
      kIsWeb
          ? const RecordConfig(
              encoder: AudioEncoder.wav,
              sampleRate: 16000,
              numChannels: 1,
            )
          : const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
      path: path,
    );
    return true;
  }

  @override
  Future<void> pause() => _recorder.pause();

  @override
  Future<void> resume() => _recorder.resume();

  @override
  Future<File?> stop() async {
    final path = await _recorder.stop();
    _unfinished = null;
    if (path == null || path.isEmpty) return null;
    return kIsWeb
        ? LocalFiles.fromXFile(XFile(path, mimeType: 'audio/wav'))
        : File(path);
  }

  @override
  Stream<double> get levels => _recorder
      .onAmplitudeChanged(const Duration(milliseconds: 100))
      // dBFS -45..0 → 0..1.
      .map((a) => ((a.current + 45) / 45).clamp(0.0, 1.0).toDouble());

  @override
  Stream<bool> get paused => _recorder
      .onStateChanged()
      .where((state) => state != RecordState.stop)
      .map((state) => state == RecordState.pause);

  @override
  Future<void> dispose() async {
    await _recorder.dispose();
    final left = _unfinished;
    if (left != null) await deleteTempCopies([File(left)]);
  }
}

/// Photos and files for Add data.
abstract class AiFilePicker {
  /// From the camera (phones) or the gallery.
  Future<List<File>> photos({bool camera = false});

  /// PDFs and images from files.
  Future<List<File>> files();
}

class PluginAiFilePicker implements AiFilePicker {
  const PluginAiFilePicker();

  @override
  Future<List<File>> photos({bool camera = false}) async {
    final picker = ImagePicker();
    if (camera) {
      final shot = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      return shot == null ? const [] : [LocalFiles.fromXFile(shot)];
    }
    final picked = await picker.pickMultiImage(imageQuality: 85);
    return [for (final x in picked) LocalFiles.fromXFile(x)];
  }

  @override
  Future<List<File>> files() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      // What the server reads: a HEIC photo is refused there (422).
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
    );
    return [for (final f in picked) ?LocalFiles.fromPlatformFile(f)];
  }
}
