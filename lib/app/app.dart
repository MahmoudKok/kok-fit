import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../src/core/di/service_locator.dart';
import '../src/localization/app_languages.dart';
import 'features/goals/domain/repositories/goal_repository.dart';
import 'features/goals/presentation/bloc/goals_bloc.dart';
import 'features/init_app/presentation/bloc/init_app_bloc.dart';
import 'features/reminders/domain/reminder_notifications.dart';
import 'features/reminders/domain/reminder_repository.dart';
import 'features/reminders/presentation/reminders_bloc.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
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
    child: MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => InitAppBloc(sl<UpdateThemeModeUseCase>(), themeMode)),
        BlocProvider(create: (_) => GoalsBloc(sl<GoalRepository>(), sl<ProfileRepository>())),
        BlocProvider(create: (_) => RemindersBloc(sl<ReminderRepository>(), sl<ReminderNotifications>())),
      ],
      child: const MainApp(),
    ),
  );
}
