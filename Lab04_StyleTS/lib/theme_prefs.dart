import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemePrefs {
  static const _storage = FlutterSecureStorage();
  static Future<bool> loadThemeMode() async =>
      await _storage.read(key: 'app_theme_mode') == 'light';
  static Future<void> saveThemeMode(bool light) =>
      _storage.write(key: 'app_theme_mode', value: light ? 'light' : 'dark');
}
