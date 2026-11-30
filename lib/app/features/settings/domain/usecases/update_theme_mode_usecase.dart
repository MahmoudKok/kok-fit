import '../entities/app_theme_mode.dart';
import '../repositories/base_settings_repository.dart';

class UpdateThemeModeUseCase {
  const UpdateThemeModeUseCase(this._settings);

  final BaseSettingsRepository _settings;

  Future<void> call(AppThemeMode mode) => _settings.saveThemeMode(mode);
}
