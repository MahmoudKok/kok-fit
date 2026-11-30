import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/base_settings_repository.dart';
import '../datasources/shared_preferences_settings_local_data_source.dart';

class SettingsRepositoryImpl implements BaseSettingsRepository {
  const SettingsRepositoryImpl(this._dataSource);

  final SharedPreferencesSettingsLocalDataSource _dataSource;

  @override
  Future<AppThemeMode> readThemeMode() async =>
      switch (await _dataSource.readThemeMode()) {
        'light' => AppThemeMode.light,
        'dark' => AppThemeMode.dark,
        _ => AppThemeMode.system,
      };

  @override
  Future<void> saveThemeMode(AppThemeMode mode) =>
      _dataSource.saveThemeMode(mode.name);
}
