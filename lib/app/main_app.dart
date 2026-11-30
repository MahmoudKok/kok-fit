import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../generated/locale_keys.g.dart';
import '../src/resources/theme/kok_tokens.dart';
import '../src/resources/theme/theme_manager.dart';
import 'app_router.dart';
import 'features/init_app/presentation/bloc/init_app_bloc.dart';
import 'features/settings/domain/entities/app_theme_mode.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preference = context.select<InitAppBloc, AppThemeMode>(
      (bloc) => bloc.state.themeMode,
    );

    final isArabic = context.locale.languageCode == 'ar';

    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.tr(LocaleKeys.app_name),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      theme: KokTheme.light(isArabic: isArabic),
      darkTheme: KokTheme.dark(isArabic: isArabic),
      themeMode: switch (preference) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      themeAnimationStyle: KokMotion.styleOf(context),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: KokTheme.systemBars(Theme.of(context).brightness),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
