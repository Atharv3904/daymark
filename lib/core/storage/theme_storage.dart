import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Abstract contract for persisting the non-sensitive theme preference locally.
abstract class ThemeStorage {
  Future<void> saveThemePreference(String preference);
  Future<String?> getThemePreference();
  Future<void> clearThemePreference();
}

/// Concrete [ThemeStorage] backed by [FlutterSecureStorage].
class SecureThemeStorageImpl implements ThemeStorage {
  final FlutterSecureStorage _storage;

  static const String _themePreferenceKey = 'daymark_theme_preference';

  SecureThemeStorageImpl([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(encryptedSharedPreferences: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  @override
  Future<void> saveThemePreference(String preference) async {
    await _storage.write(key: _themePreferenceKey, value: preference);
  }

  @override
  Future<String?> getThemePreference() =>
      _storage.read(key: _themePreferenceKey);

  @override
  Future<void> clearThemePreference() =>
      _storage.delete(key: _themePreferenceKey);
}
