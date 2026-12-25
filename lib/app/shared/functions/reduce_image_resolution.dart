import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

import '../../../exports.dart';

Future<File> optimizeImage(File imageFile) async {
  // Browsers have no isolates or temp directory: decoding here would freeze
  // the page, so web uploads the picked image as-is.
  if (kIsWeb) return imageFile;
  final tempDir = await getTemporaryDirectory();
  // Unique path so Image.file / providers don't keep showing a previous pick
  // that wrote to the same fixed filename.
  final optimizedImagePath =
      '${tempDir.path}/optimized_image_${DateTime.now().microsecondsSinceEpoch}.jpg';

  // Use compute to process the image in a background thread
  final optimizedImageFile = await compute(_processImage, {
    'imageFile': imageFile,
    'optimizedImagePath': optimizedImagePath,
  });

  return optimizedImageFile;
}

// Background processing function
File _processImage(Map<String, dynamic> params) {
  final imageFile = params['imageFile'] as File;
  final optimizedImagePath = params['optimizedImagePath'] as String;

  final image = img.decodeImage(imageFile.readAsBytesSync())!;
  // At most 1024 on the longer side, in the picture's own shape.
  final resizedImage = image.width <= 1024 && image.height <= 1024
      ? image
      : image.width >= image.height
      ? img.copyResize(image, width: 1024)
      : img.copyResize(image, height: 1024);

  // Save the compressed image to the specified path
  final optimizedImageFile = File(optimizedImagePath)
    ..writeAsBytesSync(img.encodeJpg(resizedImage, quality: 70));

  return optimizedImageFile;
}
