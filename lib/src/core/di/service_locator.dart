import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/features/activity/data/repositories/drift_activity_repository.dart';
import '../../../app/features/activity/domain/repositories/activity_repository.dart';
import '../../../app/features/analytics/domain/analytics_feed.dart';
import '../../../app/features/analytics/domain/health_analytics.dart';
import '../../../app/features/dashboard/domain/health_feed.dart';
import '../../../app/features/goals/data/repositories/drift_goal_repository.dart';
import '../../../app/features/goals/domain/energy_estimator.dart';
import '../../../app/features/goals/domain/repositories/goal_repository.dart';
import '../../../app/features/nutrition/data/repositories/drift_meal_repository.dart';
import '../../../app/features/nutrition/data/repositories/drift_meal_template_repository.dart';
import '../../../app/features/nutrition/domain/repositories/meal_repository.dart';
import '../../../app/features/nutrition/domain/repositories/meal_template_repository.dart';
import '../../../app/features/profile/data/repositories/drift_profile_repository.dart';
import '../../../app/features/profile/domain/repositories/profile_repository.dart';
import '../../../app/features/reminders/data/drift_reminder_repository.dart';
import '../../../app/features/reminders/data/local_reminder_notifications.dart';
import '../../../app/features/reminders/domain/reminder_notifications.dart';
import '../../../app/features/reminders/domain/reminder_repository.dart';
import '../../../app/features/settings/data/datasources/shared_preferences_settings_local_data_source.dart';
import '../../../app/features/settings/data/repositories/settings_repository_impl.dart';
import '../../../app/features/settings/domain/repositories/base_settings_repository.dart';
import '../../../app/features/settings/domain/usecases/read_theme_mode_usecase.dart';
import '../../../app/features/settings/domain/usecases/update_theme_mode_usecase.dart';
import '../../../app/features/weight/data/repositories/drift_weight_repository.dart';
import '../../../app/features/weight/domain/repositories/weight_repository.dart';
import '../../../app/features/weight/domain/weight_trends.dart';
import '../database/kok_database.dart';

final sl = GetIt.instance;

void configurationDependencies() {
  sl.registerLazySingleton<KokDatabase>(
    KokDatabase.native,
    dispose: (database) => database.close(),
  );
  sl.registerLazySingleton<ReminderRepository>(
    () => DriftReminderRepository(sl<KokDatabase>()),
  );
  sl.registerLazySingleton<ReminderNotifications>(
    LocalReminderNotifications.new,
    dispose: (notifications) => (notifications as LocalReminderNotifications).dispose(),
  );
  sl.registerLazySingleton<WeightRepository>(
    () => DriftWeightRepository(sl<KokDatabase>()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => DriftProfileRepository(sl<KokDatabase>(), sl<WeightRepository>()),
  );
  sl.registerLazySingleton<GoalRepository>(
    () => DriftGoalRepository(sl<KokDatabase>(), sl<WeightRepository>()),
  );
  sl.registerLazySingleton<EnergyEstimator>(EnergyEstimator.new);
  sl.registerLazySingleton<MealRepository>(
    () => DriftMealRepository(sl<KokDatabase>()),
  );
  sl.registerLazySingleton<MealTemplateRepository>(
    () => DriftMealTemplateRepository(sl<KokDatabase>()),
  );
  sl.registerLazySingleton<ActivityRepository>(
    () => DriftActivityRepository(sl<KokDatabase>()),
  );
  sl.registerLazySingleton<HealthFeed>(
    () => HealthFeed(sl<MealRepository>(), sl<ActivityRepository>(), sl<WeightRepository>()),
  );
  sl.registerLazySingleton<AnalyticsCalculator>(AnalyticsCalculator.new);
  sl.registerLazySingleton<WeightTrendCalculator>(WeightTrendCalculator.new);
  sl.registerLazySingleton<AnalyticsFeed>(
    () => AnalyticsFeed(sl<HealthFeed>(), sl<GoalRepository>(), sl<AnalyticsCalculator>(), sl<WeightTrendCalculator>()),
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
