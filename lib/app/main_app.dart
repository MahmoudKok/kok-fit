import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../generated/locale_keys.g.dart';
import '../src/core/di/service_locator.dart';
import '../src/resources/theme/kok_tokens.dart';
import '../src/resources/theme/theme_manager.dart';
import 'app_router.dart';
import 'features/init_app/presentation/bloc/init_app_bloc.dart';
import 'features/logging/presentation/logging_kind.dart';
import 'features/navigation/presentation/main_shell.dart';
import 'features/reminders/domain/reminder.dart';
import 'features/reminders/domain/reminder_notifications.dart';
import 'features/reminders/presentation/reminders_bloc.dart';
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
      builder: (context, child) => _ReminderLifecycle(
        router: _router,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: KokTheme.systemBars(Theme.of(context).brightness),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _ReminderLifecycle extends StatefulWidget {
  const _ReminderLifecycle({required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  State<_ReminderLifecycle> createState() => _ReminderLifecycleState();
}

class _ReminderLifecycleState extends State<_ReminderLifecycle> {
  late final StreamSubscription<ReminderCategory> _taps;
  late final AppLifecycleListener _lifecycle;
  ReminderNotificationCopy? _notificationCopy;

  @override
  void initState() {
    super.initState();
    _taps = sl<ReminderNotifications>().taps.listen(_openReminder);
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<RemindersBloc>().add(const RemindersRefresh()),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final copy = (
      language: Localizations.localeOf(context).languageCode,
      title: context.tr(LocaleKeys.app_name),
      body: context.tr(LocaleKeys.reminders_notification),
      channelName: context.tr(LocaleKeys.reminders_title),
    );
    if (copy == _notificationCopy) return;
    _notificationCopy = copy;
    context.read<RemindersBloc>().add(RemindersRefresh(copy: copy));
  }

  void _openReminder(ReminderCategory category) {
    final logging = switch (category) {
      ReminderCategory.weight => LoggingKind.weight,
      ReminderCategory.meal => LoggingKind.meal,
      ReminderCategory.activity => LoggingKind.activity,
      _ => null,
    };
    final path = logging?.path ?? switch (category) {
      ReminderCategory.dailyReview => AppTab.journal.path,
      ReminderCategory.weeklyReview => AppTab.progress.path,
      _ => AppTab.today.path,
    };
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final router = widget.router;
      if (router.state.uri.path == path) return;
      if (logging == null) {
        router.go(path);
      } else {
        if (router.state.uri.path == '/') router.go(AppTab.today.path);
        unawaited(router.push<void>(path));
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_taps.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
