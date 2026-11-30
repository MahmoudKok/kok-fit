import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../src/core/di/service_locator.dart';
import 'features/activity/domain/repositories/activity_repository.dart';
import 'features/activity/presentation/screens/activity_editor.dart';
import 'features/dashboard/domain/health_feed.dart';
import 'features/dashboard/presentation/bloc/health_feed_bloc.dart';
import 'features/dashboard/presentation/screens/daily_overview_screen.dart';
import 'features/dashboard/presentation/screens/journal_screen.dart';
import 'features/design_system/presentation/screens/theme_preview_screen.dart';
import 'features/logging/presentation/logging_kind.dart';
import 'features/logging/presentation/logging_request.dart';
import 'features/logging/presentation/screens/logging_screen.dart';
import 'features/navigation/presentation/main_shell.dart';
import 'features/navigation/presentation/tab_placeholder_screen.dart';
import 'features/nutrition/domain/repositories/meal_repository.dart';
import 'features/nutrition/presentation/screens/meal_editor.dart';
import 'features/weight/domain/repositories/weight_repository.dart';
import 'features/weight/presentation/screens/weight_editor.dart';
import 'features/weight/presentation/screens/weight_history_screen.dart';

GoRouter createAppRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppTab.today.path),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) => BlocProvider(
          create: (_) => HealthFeedBloc(sl<HealthFeed>(), isToday: false),
          child: MainShell(navigationShell: navigationShell),
        ),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tab.path,
                  builder: (context, _) => switch (tab) {
                    AppTab.today => BlocProvider(
                      create: (_) => HealthFeedBloc(sl<HealthFeed>(), isToday: true),
                      child: DailyOverviewScreen(
                        onViewJournal: () => StatefulNavigationShell.of(context)
                            .goBranch(AppTab.journal.index),
                      ),
                    ),
                    AppTab.journal => const JournalScreen(),
                    AppTab.progress || AppTab.profile => TabPlaceholderScreen(tab: tab),
                  },
                  routes: [
                    if (kDebugMode && tab == AppTab.profile)
                      GoRoute(
                        path: designGalleryRoute,
                        name: designGalleryRoute,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (_, _) => const ThemePreviewScreen(),
                      ),
                  ],
                ),
              ],
            ),
        ],
      ),
      for (final kind in LoggingKind.values)
        GoRoute(
          path: kind.path,
          builder: (_, state) => LoggingScreen(
            kind: kind,
            request: state.extra is LoggingRequest
                ? state.extra! as LoggingRequest : const LoggingRequest(),
            buildEditor: (kind, request, onComplete, onSaving) => switch (kind) {
              LoggingKind.meal => MealEditor(
                repository: sl<MealRepository>(),
                request: request,
                onComplete: onComplete,
                onSaving: onSaving,
              ),
              LoggingKind.weight => WeightEditor(
                repository: sl<WeightRepository>(),
                request: request,
                onComplete: onComplete,
                onSaving: onSaving,
              ),
              LoggingKind.activity => ActivityEditor(
                repository: sl<ActivityRepository>(),
                request: request,
                onComplete: onComplete,
                onSaving: onSaving,
              ),
            },
          ),
        ),
      GoRoute(
        path: weightHistoryPath,
        builder: (_, _) => WeightHistoryScreen(repository: sl<WeightRepository>()),
      ),
    ],
  );
}
