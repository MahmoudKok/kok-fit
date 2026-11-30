import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/features/settings/domain/entities/app_theme_mode.dart';
import '../../../app/features/settings/domain/usecases/read_theme_mode_usecase.dart';
import '../../localization/app_languages.dart';
import 'service_locator.dart';

typedef AppBootstrapData = ({Locale startLocale, AppThemeMode themeMode});

abstract final class AppInitializer {
  static Future<AppBootstrapData> init() async {
    WidgetsFlutterBinding.ensureInitialized();
    await EasyLocalization.ensureInitialized();
    configurationDependencies();

    final language = await AppLanguages.load(sl<SharedPreferencesAsync>());
    final themeMode = await sl<ReadThemeModeUseCase>()();

    return (
      startLocale: language.resolve(
        WidgetsBinding.instance.platformDispatcher.locales,
      ),
      themeMode: themeMode,
    );
  }
}
