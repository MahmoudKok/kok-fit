import '../entities/app_theme_mode.dart';
import '../repositories/base_settings_repository.dart';

class ReadThemeModeUseCase {
  const ReadThemeModeUseCase(this._settings);

  final BaseSettingsRepository _settings;

  Future<AppThemeMode> call() => _settings.readThemeMode();
}
