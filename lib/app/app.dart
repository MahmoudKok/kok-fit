import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../src/core/di/service_locator.dart';
import '../src/localization/app_languages.dart';
import 'features/init_app/presentation/bloc/init_app_bloc.dart';
import 'features/settings/domain/entities/app_theme_mode.dart';
import 'features/settings/domain/usecases/update_theme_mode_usecase.dart';
import 'main_app.dart';

class KokFitApp extends StatelessWidget {
  const KokFitApp({
    super.key,
    required this.startLocale,
    required this.themeMode,
  });

  final Locale startLocale;
  final AppThemeMode themeMode;

  @override
  Widget build(BuildContext context) => EasyLocalization(
    supportedLocales: AppLanguages.supportedLocales,
    fallbackLocale: AppLanguages.fallbackLocale,
    startLocale: startLocale,
    path: 'assets/i18n',
    useOnlyLangCode: true,
    saveLocale: false,
    ignorePluralRules: false,
    child: BlocProvider(
      create: (_) => InitAppBloc(sl<UpdateThemeModeUseCase>(), themeMode),
      child: const MainApp(),
    ),
  );
}
