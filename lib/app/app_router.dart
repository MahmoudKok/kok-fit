import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../generated/locale_keys.g.dart';
import '../src/core/di/service_locator.dart';
import '../src/core/widgets/kok_button.dart';
import '../src/localization/app_languages.dart';
import '../src/resources/icons/kok_icons.dart';
import 'features/activity/domain/repositories/activity_repository.dart';
import 'features/activity/presentation/screens/activity_editor.dart';
import 'features/analytics/domain/analytics_feed.dart';
import 'features/analytics/presentation/progress_screen.dart';
import 'features/dashboard/domain/health_feed.dart';
import 'features/dashboard/presentation/bloc/health_feed_bloc.dart';
import 'features/dashboard/presentation/screens/daily_overview_screen.dart';
import 'features/dashboard/presentation/screens/journal_screen.dart';
import 'features/design_system/presentation/screens/theme_preview_screen.dart';
import 'features/goals/domain/energy_estimator.dart';
import 'features/goals/domain/repositories/goal_repository.dart';
import 'features/goals/presentation/bloc/goals_bloc.dart';
import 'features/goals/presentation/goals_screen.dart';
import 'features/logging/presentation/logging_kind.dart';
import 'features/logging/presentation/logging_request.dart';
import 'features/logging/presentation/screens/logging_screen.dart';
import 'features/navigation/presentation/main_shell.dart';
import 'features/navigation/presentation/tab_placeholder_screen.dart' show designGalleryRoute;
import 'features/nutrition/domain/repositories/meal_repository.dart';
import 'features/nutrition/domain/repositories/meal_template_repository.dart';
import 'features/nutrition/presentation/bloc/meal_templates_bloc.dart';
import 'features/nutrition/presentation/screens/meal_editor.dart';
import 'features/nutrition/presentation/screens/saved_meals_screen.dart';
import 'features/profile/domain/entities/personal_profile.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/presentation/bloc/profile_form.dart';
import 'features/profile/presentation/screens/profile_flow_screen.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/reminders/presentation/reminders_screen.dart';
import 'features/weight/domain/repositories/weight_repository.dart';
import 'features/weight/presentation/screens/weight_editor.dart';
import 'features/weight/presentation/screens/weight_history_screen.dart';

GoRouter createAppRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>();

  ProfileBloc profileBloc(ProfileMode mode, {ProfileSection? section, PersonalProfile? profile}) =>
      ProfileBloc(sl<ProfileRepository>(), sl<SharedPreferencesAsync>(),
        mode: mode, section: section, original: profile);

  Widget onboarding(BuildContext context, ProfileMode mode) => BlocProvider(
    create: (_) => profileBloc(mode),
    child: ProfileFlowScreen(onFinished: () {
      if (mode == ProfileMode.onboarding && context.canPop()) {
        context.pop();
      } else {
        context.go(mode == ProfileMode.startup ? AppTab.today.path : AppTab.profile.path);
      }
    }),
  );

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    routes: [
      GoRoute(path: '/', builder: (context, _) => onboarding(context, ProfileMode.startup)),
      GoRoute(path: '/onboarding', builder: (context, _) => onboarding(context, ProfileMode.onboarding)),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => HealthFeedBloc(sl<HealthFeed>(), isToday: false)),
            BlocProvider(create: (_) => MealTemplatesBloc(sl<MealTemplateRepository>(), observe: false)),
          ],
          child: MealTemplateFeedback(child: MainShell(navigationShell: navigationShell)),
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
                        onViewProgress: () => StatefulNavigationShell.of(context)
                            .goBranch(AppTab.progress.index),
                      ),
                    ),
                    AppTab.journal => const JournalScreen(),
                    AppTab.progress => ProgressScreen(feed: sl<AnalyticsFeed>()),
                    AppTab.profile => BlocProvider(
                      create: (_) => profileBloc(ProfileMode.dashboard),
                      child: ProfileScreen(
                        onSetup: () => context.push('/onboarding'),
                        onGoals: () => context.push(goalsPath),
                        onReminders: () => context.push(remindersPath),
                        onEdit: (section, profile) {
                          Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
                            builder: (routeContext) => BlocProvider(
                              create: (_) => profileBloc(ProfileMode.editor, section: section, profile: profile),
                              child: ProfileFlowScreen(onFinished: () => Navigator.pop(routeContext)),
                            ),
                          ));
                        },
                        readLanguage: () => AppLanguages.load(sl<SharedPreferencesAsync>()),
                        onGallery: () => context.pushNamed(designGalleryRoute),
                      ),
                    ),
                  },
                  routes: [
                    if (tab == AppTab.profile)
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
      GoRoute(path: remindersPath, builder: (_, _) => const RemindersScreen()),
      GoRoute(
        path: goalsPath,
        builder: (_, _) => BlocProvider(
          create: (_) => GoalsBloc(sl<GoalRepository>(), sl<ProfileRepository>(), includeHistory: true),
          child: GoalsScreen(estimator: sl<EnergyEstimator>()),
        ),
      ),
      GoRoute(
        path: savedMealsPath,
        builder: (_, state) => SavedMealsScreen(repository: sl<MealTemplateRepository>(),
          selecting: state.extra == true),
      ),
      GoRoute(
        path: editTemplatePath,
        builder: (_, state) => MealTemplateEditor(
          meals: sl<MealRepository>(), templates: sl<MealTemplateRepository>(),
          id: state.extra is int ? state.extra! as int : null,
        ),
      ),
      for (final kind in LoggingKind.values)
        GoRoute(
          path: kind.path,
          builder: (_, state) {
            final request = state.extra is LoggingRequest
                ? state.extra! as LoggingRequest : const LoggingRequest();
            return LoggingScreen(
              kind: kind,
              request: request,
              actions: (context, activeKind, activeRequest, saving) => [
                if (activeKind == LoggingKind.weight && activeRequest.id == null)
                  KokIconButton(
                    icon: KokIconRole.analytics,
                    label: context.tr(LocaleKeys.log_weight_history),
                    onPressed: saving ? null : () => context.push(weightHistoryPath),
                  ),
              ],
              buildEditor: (kind, request, onComplete, onSaving) => switch (kind) {
                LoggingKind.meal => MealEditor(
                  repository: sl<MealRepository>(),
                  templates: sl<MealTemplateRepository>(),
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
            );
          },
        ),
      GoRoute(
        path: weightHistoryPath,
        builder: (_, _) => WeightHistoryScreen(repository: sl<WeightRepository>()),
      ),
    ],
  );
}
