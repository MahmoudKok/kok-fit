import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesSettingsLocalDataSource {
  const SharedPreferencesSettingsLocalDataSource(this._preferences);

  static const _themeModeKey = 'kok_fit.theme_mode';
  final SharedPreferencesAsync _preferences;

  Future<String?> readThemeMode() => _preferences.getString(_themeModeKey);

  Future<void> saveThemeMode(String value) =>
      _preferences.setString(_themeModeKey, value);
}
