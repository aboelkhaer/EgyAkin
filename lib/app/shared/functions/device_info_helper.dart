import 'package:device_info_plus/device_info_plus.dart';
import 'package:egy_akin/app/utilities/app_platform.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class DeviceIdService {
  static Future<String> getPersistentDeviceId() async {
    try {
      // For Android
      if (AppPlatform.isAndroid) {
        return await installId();
      }
      // For iOS
      else if (AppPlatform.isIOS) {
        final iosInfo = await DeviceInfoPlugin().iosInfo;
        // Use identifierForVendor (persistent for vendor apps)
        return iosInfo.identifierForVendor ?? await _generateFallbackId();
      }
      // For web, macOS, Linux, Windows
      else {
        return await _generateFallbackId();
      }
    } catch (e) {
      return await _generateFallbackId();
    }
  }

  /// Android: an id of this installation. `androidInfo.id`, used before, is
  /// the system build's number and the same on every phone of one model, so
  /// two doctors' phones looked like one to the server.
  static Future<String> installId() async {
    final settings = await SharedPreferences.getInstance();
    final stored = settings.getString(_installIdKey);
    if (stored != null && stored.isNotEmpty) return stored;
    final id = const Uuid().v4();
    await settings.setString(_installIdKey, id);
    return id;
  }

  static const _installIdKey = 'install_id';

  static Future<String> _generateFallbackId() async {
    // Final fallback - store in secure storage
    const storageKey = 'persistent_device_id';
    const storage = FlutterSecureStorage();
    String? storedId = await storage.read(key: storageKey);

    if (storedId == null) {
      storedId = const Uuid().v4();
      await storage.write(key: storageKey, value: storedId);
    }

    return storedId;
  }
}
