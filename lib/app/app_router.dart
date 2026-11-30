import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/design_system/presentation/screens/theme_preview_screen.dart';
import 'features/navigation/presentation/main_shell.dart';
import 'features/navigation/presentation/tab_placeholder_screen.dart';

/// [onAdd] opens the global logging flow from the current shell context.
GoRouter createAppRouter({void Function(BuildContext)? onAdd}) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppTab.today.path),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) => MainShell(
          navigationShell: navigationShell,
          onAdd: onAdd,
        ),
        branches: [
          for (final tab in AppTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: tab.path,
                  builder: (_, _) => TabPlaceholderScreen(tab: tab),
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
    ],
  );
}
