import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kok_fit/app/app_router.dart';
import 'package:kok_fit/app/features/activity/domain/entities/activity.dart';
import 'package:kok_fit/app/features/activity/domain/repositories/activity_repository.dart';
import 'package:kok_fit/app/features/activity/presentation/screens/activity_editor.dart';
import 'package:kok_fit/app/features/analytics/presentation/bloc/progress_bloc.dart';
import 'package:kok_fit/app/features/dashboard/presentation/screens/daily_overview_screen.dart';
import 'package:kok_fit/app/features/dashboard/presentation/screens/journal_screen.dart';
import 'package:kok_fit/app/features/goals/domain/entities/goal_revision.dart';
import 'package:kok_fit/app/features/goals/domain/repositories/goal_repository.dart';
import 'package:kok_fit/app/features/goals/presentation/bloc/goals_bloc.dart';
import 'package:kok_fit/app/features/goals/presentation/goals_screen.dart';
import 'package:kok_fit/app/features/init_app/presentation/bloc/init_app_bloc.dart';
import 'package:kok_fit/app/features/logging/domain/record_category.dart';
import 'package:kok_fit/app/features/logging/domain/record_time.dart';
import 'package:kok_fit/app/features/logging/presentation/logging_kind.dart';
import 'package:kok_fit/app/features/navigation/presentation/main_shell.dart';
import 'package:kok_fit/app/features/nutrition/domain/entities/meal.dart';
import 'package:kok_fit/app/features/nutrition/domain/repositories/meal_repository.dart';
import 'package:kok_fit/app/features/nutrition/domain/repositories/meal_template_repository.dart';
import 'package:kok_fit/app/features/nutrition/presentation/screens/meal_editor.dart';
import 'package:kok_fit/app/features/nutrition/presentation/screens/saved_meals_screen.dart';
import 'package:kok_fit/app/features/profile/domain/entities/personal_profile.dart';
import 'package:kok_fit/app/features/profile/domain/repositories/profile_repository.dart';
import 'package:kok_fit/app/features/settings/domain/entities/app_theme_mode.dart';
import 'package:kok_fit/app/features/settings/domain/usecases/update_theme_mode_usecase.dart';
import 'package:kok_fit/generated/locale_keys.g.dart';
import 'package:kok_fit/src/core/database/kok_database.dart' show KokDatabase;
import 'package:kok_fit/src/core/di/service_locator.dart';
import 'package:kok_fit/src/core/widgets/kok_visual_selectors.dart';
import 'package:kok_fit/src/core/widgets/kok_weight_ruler.dart';
import 'package:kok_fit/src/localization/app_languages.dart';
import 'package:kok_fit/src/resources/theme/theme_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _LocalAssets extends AssetLoader {
  const _LocalAssets();

  Map<String, dynamic> read(String path, Locale locale) =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync())
          as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async => read(path, locale);
}

class _MemoryPreferences implements SharedPreferencesAsync {
  @override
  Future<bool?> getBool(String key) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const assets = _LocalAssets();
  const path = 'assets/i18n';

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  for (final (language, brightness) in [('en', Brightness.light), ('ar', Brightness.dark)]) {
    testWidgets('S6.2 routes fit on a narrow phone in $language ${brightness.name} mode',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 690);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetViewInsets);
      configurationDependencies();
      await sl.unregister<KokDatabase>();
      final connection = DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true);
      sl.registerSingleton(KokDatabase(connection), dispose: (db) => db.close());
      await sl.unregister<SharedPreferencesAsync>();
      sl.registerSingleton<SharedPreferencesAsync>(_MemoryPreferences());
      final router = createAppRouter()..go(AppTab.today.path);
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        router.dispose();
        await tester.runAsync(sl.reset);
      });

      final locale = Locale(language);
      final themeMode = brightness == Brightness.dark ? AppThemeMode.dark : AppThemeMode.light;
      final strings = assets.read(path, locale);
      String label(String key) => strings[key] as String;
      final now = RecordTime.local(DateTime.now());
      final soup = MealDraft(name: 'Local QA soup', category: RecordCategory('lunch', 'Lunch'),
        time: now, calories: 0, note: 'fixture only', priceMillis: 1000, currency: 'EUR');
      await tester.runAsync(() async {
        await sl<MealRepository>().create(soup);
        await sl<ActivityRepository>().create(ActivityDraft(
          name: 'Local QA walk', category: RecordCategory('walking', 'Walking'),
          time: now, durationMinutes: 20,
        ));
        await sl<MealTemplateRepository>().create(
          MealDetails(name: 'Local QA template', category: soup.category), favorite: true,
        );
        await sl<GoalRepository>().save(GoalDraft(dailyCalorieTarget: 2000));
      });

      await tester.pumpWidget(EasyLocalization(
        supportedLocales: AppLanguages.supportedLocales,
        fallbackLocale: AppLanguages.fallbackLocale,
        startLocale: locale, saveLocale: false, path: path, assetLoader: assets,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => InitAppBloc(sl<UpdateThemeModeUseCase>(), themeMode)),
            BlocProvider(create: (_) => GoalsBloc(sl<GoalRepository>(), sl<ProfileRepository>())),
          ],
          child: Builder(
            builder: (context) => MaterialApp.router(
              routerConfig: router,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              theme: KokTheme.light(isArabic: context.locale.languageCode == 'ar'),
              darkTheme: KokTheme.dark(isArabic: context.locale.languageCode == 'ar'),
              themeMode: brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.7),
                  disableAnimations: true,
                ),
                child: child!,
              ),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final shell = tester.element(find.byType(MainShell));
      expect(Directionality.of(shell), language == 'ar' ? TextDirection.rtl : TextDirection.ltr);
      expect(Theme.of(shell).brightness, brightness);

      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.pumpAndSettle();
        expect(finder.hitTestable(), findsOneWidget);
        await tester.tap(finder);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }

      Finder scrollableIn(Type screen) => find.descendant(
        of: find.byType(screen), matching: find.byType(Scrollable),
      ).first;
      final journalLink = find.text(label(LocaleKeys.today_view_all));
      await tester.scrollUntilVisible(journalLink, 240, scrollable: scrollableIn(DailyOverviewScreen));
      await tap(journalLink);
      expect(find.byType(JournalScreen), findsOneWidget);
      final range = find.text(label(LocaleKeys.journal_search_range));
      await tester.scrollUntilVisible(range, 180, scrollable: scrollableIn(JournalScreen));
      await tap(range);
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(DateRangePickerDialog), findsNothing);
      final search = find.widgetWithText(TextField, label(LocaleKeys.journal_search));
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      await tester.ensureVisible(search);
      await tester.enterText(search, 'walk');
      await tester.pumpAndSettle();
      expect(search.hitTestable(), findsOneWidget);
      await tester.testTextInput.receiveAction(TextInputAction.search);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Local QA walk'), 160, scrollable: scrollableIn(JournalScreen));
      expect(find.text('Local QA walk'), findsOneWidget);
      expect(find.text('Local QA soup'), findsNothing);
      await tap(find.text('Local QA walk'));
      await tap(find.text(label(LocaleKeys.journal_repeat)));
      expect(find.text(label(LocaleKeys.log_activity_action)), findsWidgets);
      final name = find.widgetWithText(TextField, label(LocaleKeys.log_activity_name));
      final activityScroll = scrollableIn(ActivityEditor);
      await tester.scrollUntilVisible(name, 180, scrollable: activityScroll);
      expect(tester.widget<TextField>(name).controller?.text, 'Local QA walk');
      await tester.enterText(name, 'Local QA walk repeat');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      final save = find.text(label(LocaleKeys.log_save));
      await tester.scrollUntilVisible(save, 180, scrollable: activityScroll);
      await tap(save);
      expect(find.byType(JournalScreen), findsOneWidget);
      final copies = await tester.runAsync(() => sl<ActivityRepository>().watchRange(
        RecordDateRange.day(now.wallTime),
      ).first);
      expect(copies?.map((row) => row.draft.name), unorderedEquals([
        'Local QA walk', 'Local QA walk repeat',
      ]));

      for (final (route, title) in [
        (LoggingKind.meal.path, LocaleKeys.log_meal_action),
        (LoggingKind.weight.path, LocaleKeys.log_weight_action),
        (AppTab.progress.path, LocaleKeys.nav_progress),
        (AppTab.profile.path, LocaleKeys.nav_profile),
        (goalsPath, LocaleKeys.goal_journey),
        (savedMealsPath, LocaleKeys.template_saved_meals),
        (editTemplatePath, LocaleKeys.template_create),
        ('/onboarding', LocaleKeys.profile_begin),
      ]) {
        router.go(route);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: route);
        expect(find.text(label(title)), findsWidgets, reason: route);
        if (route == goalsPath) {
          final history = find.text(label(LocaleKeys.goal_history));
          await tester.scrollUntilVisible(history, 180, scrollable: scrollableIn(GoalsScreen));
          await tap(history);
        }
        if (route == AppTab.progress.path) {
          final progress = find.byType(BlocBuilder<ProgressBloc, ProgressState>);
          final context = tester.element(progress);
          final bloc = context.read<ProgressBloc>();
          final firstWeekday = bloc.state.period.firstWeekday;
          await context.setLocale(Locale(language == 'en' ? 'ar' : 'en'));
          await tester.pumpAndSettle();
          final updated = MaterialLocalizations.of(tester.element(progress)).firstDayOfWeekIndex;
          expect(updated, isNot(firstWeekday));
          expect(bloc.state.period.firstWeekday, updated);
          await tester.element(progress).setLocale(locale);
          await tester.pumpAndSettle();
        }
      }

      await tester.runAsync(() => sl<ProfileRepository>().create(PersonalProfile(
        name: 'Local QA profile', preferredWeightUnit: ProfileWeightUnit.pounds,
        preferredHeightUnit: ProfileHeightUnit.centimetres, preferredCurrency: 'USD',
      )));
      router.go(AppTab.today.path);
      await tester.pumpAndSettle();
      router.push<void>(LoggingKind.weight.path);
      await tester.pumpAndSettle();
      expect(tester.widget<KokWeightRuler>(find.byType(KokWeightRuler)).unit, KokWeightUnit.pounds);
      router.pop();
      await tester.pumpAndSettle();

      router.push<void>(LoggingKind.meal.path);
      await tester.pumpAndSettle();
      final mealScroll = scrollableIn(MealEditor);
      final category = find.descendant(of: find.byType(KokMealTypeSelector),
        matching: find.byKey(const ValueKey('lunch')));
      await tester.scrollUntilVisible(category, 180, scrollable: mealScroll);
      await tap(category);
      final mealName = find.widgetWithText(TextField, label(LocaleKeys.log_meal_name));
      await tester.scrollUntilVisible(mealName, 180, scrollable: mealScroll);
      await tester.enterText(mealName, 'Local QA paid meal');
      final price = find.widgetWithText(TextField, label(LocaleKeys.log_price));
      await tester.scrollUntilVisible(price, 180, scrollable: mealScroll);
      await tester.enterText(price, '12.5');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      final currency = find.widgetWithText(TextField, label(LocaleKeys.log_currency));
      expect(tester.widget<TextField>(currency).decoration?.hintText, 'USD');
      await tester.scrollUntilVisible(save, 180, scrollable: mealScroll);
      await tap(save);
      final meals = await tester.runAsync(() => sl<MealRepository>().watchRange(
        RecordDateRange.day(now.wallTime),
      ).first);
      expect({for (final meal in meals!) meal.draft.name: meal.draft.currency}, {
        'Local QA soup': 'EUR', 'Local QA paid meal': 'USD',
      });
    });
  }
}
