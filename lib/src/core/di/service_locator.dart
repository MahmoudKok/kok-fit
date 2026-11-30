import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/features/settings/data/datasources/shared_preferences_settings_local_data_source.dart';
import '../../../app/features/settings/data/repositories/settings_repository_impl.dart';
import '../../../app/features/settings/domain/repositories/base_settings_repository.dart';
import '../../../app/features/settings/domain/usecases/read_theme_mode_usecase.dart';
import '../../../app/features/settings/domain/usecases/update_theme_mode_usecase.dart';
import '../database/kok_database.dart';

final sl = GetIt.instance;

void configurationDependencies() {
  sl.registerLazySingleton<KokDatabase>(
    KokDatabase.native,
    dispose: (database) => database.close(),
  );
  sl.registerLazySingleton<SharedPreferencesAsync>(SharedPreferencesAsync.new);
  sl.registerLazySingleton<BaseSettingsRepository>(
    () => SettingsRepositoryImpl(
      SharedPreferencesSettingsLocalDataSource(sl<SharedPreferencesAsync>()),
    ),
  );
  sl.registerLazySingleton<ReadThemeModeUseCase>(
    () => ReadThemeModeUseCase(sl<BaseSettingsRepository>()),
  );
  sl.registerLazySingleton<UpdateThemeModeUseCase>(
    () => UpdateThemeModeUseCase(sl<BaseSettingsRepository>()),
  );
}
