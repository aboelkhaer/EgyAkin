import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/ai_form_upload/domain/usecases/upload_ai_form_files_usecase.dart';
import 'package:egy_akin/features/ai_form_upload/presentation/cubit/ai_form_upload_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Upload extends Fake implements UploadAiFormFilesUsecase {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/image_picker');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('refused photos end the spinner and say why', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) => throw PlatformException(code: 'photo_access_denied'),
    );
    final cubit = AiFormUploadCubit(_Upload());
    addTearDown(cubit.close);
    await cubit.pickImages();
    expect(cubit.state.isPickingImages, isFalse);
    expect(cubit.state.errorMessage, photosNotOpenedMessage);
  });

  test('a second pick is added to the first', () async {
    // Not an image, so it is kept as it is.
    var n = 0;
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => ['/nowhere/${++n}.jpg'],
    );
    final cubit = AiFormUploadCubit(_Upload());
    addTearDown(cubit.close);
    await cubit.pickImages();
    await cubit.pickImages();
    expect(cubit.state.errorMessage, '');
    expect(cubit.state.selectedImages.map((f) => f.path), [
      '/nowhere/1.jpg',
      '/nowhere/2.jpg',
    ]);
    cubit.clearImageAt(0);
    expect(cubit.state.selectedImages.single.path, '/nowhere/2.jpg');
  });

  test('a file picker that fails ends the spinner', () async {
    final cubit = AiFormUploadCubit(_Upload());
    addTearDown(cubit.close);
    await cubit.pickFiles();
    expect(cubit.state.isPickingFiles, isFalse);
    expect(cubit.state.errorMessage, filesNotOpenedMessage);
  });
}
