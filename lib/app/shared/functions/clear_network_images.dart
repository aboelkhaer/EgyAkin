import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Forgets every downloaded picture, on disk and in memory, so the next
/// doctor on this device does not get the previous one's.
Future<void> clearNetworkImages() async {
  try {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    await DefaultCacheManager().emptyCache();
  } catch (e) {
    debugPrint('Error clearing cache: $e');
  }
}
