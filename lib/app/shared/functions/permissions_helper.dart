import 'dart:convert';

import '../../../exports.dart';

/// Helper class for permission checking and function wrapping
class PermissionHelper {
  // New enum-based permissions cache
  static final Map<AppPermissions, bool> _permissionCache = {};
  static bool _isInitialized = false;

  // New methods for enum-based permissions
  /// Initialize permissions from local storage
  static Future<void> _initializePermissions() async {
    if (_isInitialized) return;

    try {
      final permissionsJson =
          await sl<AppPreferences>().getString(AppLocalStrings.permissions);

      if (permissionsJson == null || permissionsJson.isEmpty) {
        // Nothing is granted any more: the old answers must not stay.
        _permissionCache.clear();
        _isInitialized = true;
        return;
      }

      // Decode JSON to List<String>
      final List<dynamic> permissionsList = jsonDecode(permissionsJson);
      final List<String> permissions =
          permissionsList.map((e) => e.toString()).toList();

      // Convert string permissions to AppPermissions enum
      final Set<AppPermissions> appPermissions = permissions
          .map((p) => p.toPermission())
          .whereType<AppPermissions>()
          .toSet();

      // Cache all permissions
      for (final permission in AppPermissions.values) {
        _permissionCache[permission] = appPermissions.contains(permission);
      }

      _isInitialized = true;
    } catch (e) {
      debugPrint('Error initializing permissions: $e');
      _permissionCache.clear();
      _isInitialized = true;
    }
  }

  /// Check if user has a specific permission (enum-based)
  static Future<bool> hasPermission(AppPermissions permission) async {
    await _initializePermissions();
    return _permissionCache[permission] ?? false;
  }

  /// Whether permissions have been loaded into the sync cache at least once.
  static bool get isReady => _isInitialized;

  /// Synchronously check permission (uses cache, may return false if not initialized)
  static bool canPermission(AppPermissions permission) {
    return _permissionCache[permission] ?? false;
  }

  /// Test only: replace the sync permission cache with exactly [granted].
  @visibleForTesting
  static void setGrantedForTest(Set<AppPermissions> granted) {
    _permissionCache
      ..clear()
      ..addEntries(
        AppPermissions.values.map((p) => MapEntry(p, granted.contains(p))),
      );
    _isInitialized = true;
  }

  /// Clear the permission cache (useful after logout or permission update)
  static void clearCache() {
    _permissionCache.clear();
    _isInitialized = false;
  }

  /// Refresh permissions from local storage
  static Future<void> refreshPermissions() async {
    _isInitialized = false;
    await _initializePermissions();
  }
}

/// Helper class for wrapping functions based on permissions
class PermissionFunction {
  /// Synchronously wrap a VoidCallback (uses cache)
  /// Returns the function if permission is granted, null otherwise
  static VoidCallback? wrapVoidCallbackSync(
    AppPermissions permission,
    VoidCallback callback,
  ) {
    final hasPermission = PermissionHelper.canPermission(permission);
    return hasPermission ? callback : null;
  }

  /// Synchronously wrap a VoidCallback with fallback (uses cache)
  static VoidCallback wrapVoidCallbackSyncWithFallback(
    AppPermissions permission,
    VoidCallback callback, {
    VoidCallback? fallback,
  }) {
    final hasPermission = PermissionHelper.canPermission(permission);
    if (hasPermission) return callback;
    return fallback ?? () {};
  }
}
