import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguages {
  system,
  english,
  arabic;

  static const fallbackLocale = Locale('en');
  static const supportedLocales = [fallbackLocale, Locale('ar')];
  static const _storageKey = 'kok_fit.language_override';

  static Future<AppLanguages> load(SharedPreferencesAsync preferences) async {
    return switch (await preferences.getString(_storageKey)) {
      'en' => english,
      'ar' => arabic,
      _ => system,
    };
  }

  Locale resolve(List<Locale> deviceLocales) {
    return switch (this) {
      english => fallbackLocale,
      arabic => const Locale('ar'),
      system => basicLocaleListResolution(deviceLocales, supportedLocales),
    };
  }

  /// Applies a choice and persists only explicit language overrides.
  Future<void> select(BuildContext context) async {
    final locale = resolve(WidgetsBinding.instance.platformDispatcher.locales);
    await context.setLocale(locale);

    final preferences = SharedPreferencesAsync();
    if (this == system) {
      await preferences.remove(_storageKey);
    } else {
      await preferences.setString(_storageKey, locale.languageCode);
    }
  }
}
