/// The server names one picture for everybody without a photo. The app draws
/// the letters of the name instead, so that people can be told apart.
abstract final class NoPhoto {
  static const _placeholder = '/images/logo.jpg';

  static bool isPlaceholder(String? url) =>
      url != null && url.endsWith(_placeholder);

  /// Whether [url] is a photo that somebody chose.
  static bool hasPhoto(String? url) {
    final text = url?.trim() ?? '';
    return text.isNotEmpty && text != 'null' && !isPlaceholder(text);
  }

  /// Empties the placeholder everywhere in a decoded answer.
  static void clear(Object? body) {
    if (body is Map) {
      for (final key in body.keys) {
        final value = body[key];
        if (value is String) {
          if (isPlaceholder(value)) body[key] = null;
        } else {
          clear(value);
        }
      }
    } else if (body is List) {
      for (final item in body) {
        if (item is Map || item is List) clear(item);
      }
    }
  }
}
