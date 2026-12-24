import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../../exports.dart';
import '../../domain/usecases/upload_ai_form_files_usecase.dart';
import 'ai_form_upload_state.dart';

const photosNotOpenedMessage =
    'The photos could not be opened. Check that EGYAKIN may see your photos in the settings.';
const filesNotOpenedMessage = 'The file could not be opened. Try again.';

class AiFormUploadCubit extends SafeCubit<AiFormUploadState> {
  AiFormUploadCubit(this._uploadAiFormFilesUsecase)
    : super(const AiFormUploadState());

  final UploadAiFormFilesUsecase _uploadAiFormFilesUsecase;

  /// Picked and smaller copies, deleted when the screen is left. A failed
  /// send is retried from the screen, so not before.
  final Set<File> _copies = {};

  @override
  Future<void> close() {
    if (!state.isSubmitting) unawaited(deleteTempCopies({..._copies}));
    return super.close();
  }

  Future<void> pickImages() async {
    emit(state.copyWith(isPickingImages: true, errorMessage: ''));
    final List<File> resizedImages;
    try {
      final images = await ImagePicker().pickMultiImage(imageQuality: 85);
      _copies.addAll(images.map((e) => File(e.path)));
      if (isClosed) {
        unawaited(deleteTempCopies({..._copies}));
        return;
      }
      if (images.isEmpty) {
        emit(state.copyWith(isPickingImages: false));
        return;
      }
      resizedImages = await Future.wait(
        images.map((e) => _shrinkForReading(LocalFiles.fromXFile(e))),
      );
      _copies.addAll(resizedImages);
    } catch (e) {
      debugPrint('Picking photos failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          isPickingImages: false,
          errorMessage: photosNotOpenedMessage,
        ),
      );
      return;
    }
    if (isClosed) {
      unawaited(deleteTempCopies({..._copies}));
      return;
    }
    emit(
      state.copyWith(
        // Added to the ones already picked.
        selectedImages: [...state.selectedImages, ...resizedImages],
        isPickingImages: false,
        errorMessage: '',
      ),
    );
  }

  Future<void> pickFiles() async {
    emit(state.copyWith(isPickingFiles: true, errorMessage: ''));
    final List<PlatformFile> picked;
    try {
      picked = await FilePicker.pickFiles();
    } catch (e) {
      debugPrint('Picking files failed: $e');
      if (isClosed) return;
      emit(
        state.copyWith(
          isPickingFiles: false,
          errorMessage: filesNotOpenedMessage,
        ),
      );
      return;
    }
    if (isClosed) return;
    if (picked.isEmpty) {
      emit(state.copyWith(isPickingFiles: false));
      return;
    }
    final files = picked
        .map(LocalFiles.fromPlatformFile)
        .whereType<File>()
        .toList();
    _copies.addAll(files);
    emit(
      state.copyWith(
        selectedFiles: [
          ...state.selectedFiles,
          // The same file picked twice is one file.
          ...files.where(
            (f) => state.selectedFiles.every((old) => old.path != f.path),
          ),
        ],
        isPickingFiles: false,
        errorMessage: '',
      ),
    );
  }

  void clearImageAt(int index) {
    final updated = List<File>.from(state.selectedImages)..removeAt(index);
    emit(state.copyWith(selectedImages: updated, errorMessage: ''));
  }

  void clearFileAt(int index) {
    final updated = List<File>.from(state.selectedFiles)..removeAt(index);
    emit(state.copyWith(selectedFiles: updated, errorMessage: ''));
  }

  Future<void> submit(String sectionId, {String? patientId}) async {
    if (!state.hasSelection) {
      emit(
        state.copyWith(errorMessage: 'Please add at least one image or file.'),
      );
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        loadingStep: 'Uploading files...',
        errorMessage: '',
        clearAnswers: true,
      ),
    );

    await Future<void>.delayed(const Duration(milliseconds: 450));
    emit(state.copyWith(loadingStep: 'Analyzing data with AI...'));

    final result = await _uploadAiFormFilesUsecase.execute(
      UploadAiFormFilesUsecaseInput(
        sectionId: sectionId,
        imageFiles: state.selectedImages,
        attachmentFiles: state.selectedFiles,
        patientId: patientId,
      ),
    );

    if (isClosed) {
      unawaited(deleteTempCopies({..._copies}));
      return;
    }

    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isSubmitting: false,
            loadingStep: '',
            errorMessage: failure.message,
          ),
        );
      },
      (response) {
        emit(state.copyWith(loadingStep: 'Filling form with results...'));
        final answers = response.toAnswersMap();
        if (answers == null) {
          emit(
            state.copyWith(
              isSubmitting: false,
              loadingStep: '',
              errorMessage: 'The AI answer could not be read. Try again.',
            ),
          );
          return;
        }
        emit(
          state.copyWith(
            isSubmitting: false,
            loadingStep: '',
            answersMap: answers,
          ),
        );
      },
    );
  }

  Future<File> _shrinkForReading(File originalFile) async {
    // No isolates or temp directory in the browser.
    if (kIsWeb) return originalFile;
    try {
      final resizedPath = await compute<String, String?>(
        shrinkImageForAiReading,
        originalFile.path,
      );
      if (resizedPath == null || resizedPath.isEmpty) return originalFile;
      return File(resizedPath);
    } catch (_) {
      return originalFile;
    }
  }
}

/// The longest side a report photo is sent with. The reader works on up to
/// about 2000 px; a smaller photo makes handwritten digits unreadable.
const aiReadingMaxSide = 2048;

/// A copy of the photo at [sourcePath] for the AI to read: the WHOLE photo
/// (never cropped: a lab sheet's dates are in its top row and its last tests
/// in its bottom rows), upright, its longest side at most
/// [aiReadingMaxSide]. Returns the new file's path, or null to send the
/// original.
String? shrinkImageForAiReading(String sourcePath) {
  try {
    final bytes = File(sourcePath).readAsBytesSync();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    // The camera stores a turned photo with an orientation tag; the copy
    // has no tag, so the pixels are turned upright first.
    final upright = img.bakeOrientation(decoded);
    final longest = upright.width > upright.height
        ? upright.width
        : upright.height;
    final resized = longest <= aiReadingMaxSide
        ? upright
        : img.copyResize(
            upright,
            width: upright.width >= upright.height ? aiReadingMaxSide : null,
            height: upright.height > upright.width ? aiReadingMaxSide : null,
            interpolation: img.Interpolation.cubic,
          );
    final jpgBytes = img.encodeJpg(resized, quality: 90);
    final fileName = sourcePath.split(Platform.pathSeparator).last;
    final targetPath =
        '${Directory.systemTemp.path}/ai_read_${DateTime.now().microsecondsSinceEpoch}_$fileName.jpg';
    File(targetPath).writeAsBytesSync(jpgBytes, flush: true);
    return targetPath;
  } catch (_) {
    return null;
  }
}
