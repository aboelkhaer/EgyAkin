import 'package:cached_network_image/cached_network_image.dart';
import 'package:egy_akin/app/network/no_photo.dart';
import 'package:flutter/material.dart';

/// Somebody's round photo over [letters], which show when there is no photo,
/// while it loads and when it fails to load.
class PhotoOrLetters extends StatelessWidget {
  const PhotoOrLetters({
    super.key,
    required this.image,
    required this.size,
    required this.letters,
  });

  final String? image;
  final double size;

  /// The circle with the letters, [size] wide.
  final Widget letters;

  @override
  Widget build(BuildContext context) {
    final url = image?.trim();
    if (url == null || !NoPhoto.hasPhoto(url)) return letters;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        // Twice the width, so that a wide photo stays sharp when its sides are cut.
        memCacheWidth: (size * 2 * MediaQuery.devicePixelRatioOf(context))
            .round(),
        fit: BoxFit.cover,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (_, _) => letters,
        errorWidget: (_, _, _) => letters,
        errorListener: (_) {},
      ),
    );
  }
}
