import '../entities/app_theme_mode.dart';

abstract interface class BaseSettingsRepository {
  Future<AppThemeMode> readThemeMode();
  Future<void> saveThemeMode(AppThemeMode mode);
}
