import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/dashboard/presentation/screens/daily_overview_screen.dart';
import 'features/design_system/presentation/screens/theme_preview_screen.dart';
import 'features/logging/presentation/logging_kind.dart';
import 'features/logging/presentation/screens/logging_placeholder_screen.dart';
import 'features/navigation/presentation/main_shell.dart';
import 'features/navigation/presentation/tab_placeholder_screen.dart';

GoRouter createAppRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppTab.today.path),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tab.path,
                  builder: (context, _) => switch (tab) {
                    AppTab.today => DailyOverviewScreen.today(
                      onViewJournal: () => StatefulNavigationShell.of(context)
                          .goBranch(AppTab.journal.index),
                    ),
                    AppTab.journal => const DailyOverviewScreen.journal(),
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
          builder: (_, _) => LoggingPlaceholderScreen(kind: kind),
        ),
    ],
  );
}
