import 'dart:ui' show FontFeature, FontVariation;

import 'package:flutter/material.dart';

enum KokTypeRole {
  heroNumber, metric, display, pageTitle, sectionHeading, body, label, button, caption,
}

abstract final class FontManager {
  static const arabicFamily = 'ReadexPro';
  static const latinFamily = 'Manrope';
  static const numericFamily = 'SpaceGrotesk';

  static TextStyle style(KokTypeRole role, {required bool isArabic}) =>
      switch (role) {
        KokTypeRole.heroNumber => _numeric(48, FontWeight.w600, isArabic),
        KokTypeRole.metric => _numeric(26, FontWeight.w600, isArabic),
        KokTypeRole.display => _ui(40, 1.16, FontWeight.w600, isArabic),
        KokTypeRole.pageTitle => _ui(30, 1.24, FontWeight.w700, isArabic),
        KokTypeRole.sectionHeading => _ui(22, 1.28, FontWeight.w700, isArabic),
        KokTypeRole.body => _ui(15, 1.55, FontWeight.w400, isArabic),
        KokTypeRole.label => _ui(14, 1.42, FontWeight.w600, isArabic),
        KokTypeRole.button => _ui(14, 1.42, FontWeight.w700, isArabic),
        KokTypeRole.caption => _ui(12, 1.45, FontWeight.w500, isArabic),
      };

  static TextTheme textTheme({required bool isArabic}) {
    TextStyle ui(double size, double height, FontWeight weight) =>
        _ui(size, height, weight, isArabic);
    TextStyle role(KokTypeRole role) => style(role, isArabic: isArabic);

    return TextTheme(
      displayLarge: ui(48, 1.12, FontWeight.w600),
      displayMedium: role(KokTypeRole.display),
      displaySmall: ui(34, 1.18, FontWeight.w600),
      headlineLarge: role(KokTypeRole.pageTitle),
      headlineMedium: ui(26, 1.24, FontWeight.w600),
      headlineSmall: role(KokTypeRole.sectionHeading),
      titleLarge: ui(20, 1.32, FontWeight.w600),
      titleMedium: ui(16, 1.40, FontWeight.w600),
      titleSmall: ui(14, 1.42, FontWeight.w600),
      bodyLarge: ui(17, 1.50, FontWeight.w400),
      bodyMedium: role(KokTypeRole.body),
      bodySmall: ui(13, 1.50, FontWeight.w400),
      labelLarge: role(KokTypeRole.button),
      labelMedium: role(KokTypeRole.caption),
      labelSmall: ui(11, 1.45, FontWeight.w600),
    );
  }

  static TextStyle _ui(double size, double height, FontWeight weight, bool arabic) =>
      TextStyle(
        fontFamily: arabic ? arabicFamily : latinFamily,
        fontFamilyFallback: [arabic ? latinFamily : arabicFamily],
        fontSize: size,
        height: arabic ? height + 0.18 : height,
        fontWeight: weight,
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
        letterSpacing: 0,
      );

  static TextStyle _numeric(double size, FontWeight weight, bool arabic) =>
      TextStyle(
        fontFamily: numericFamily,
        fontFamilyFallback: const [arabicFamily, latinFamily],
        fontSize: size,
        height: arabic ? 1.40 : 1.16,
        fontWeight: weight,
        fontVariations: [FontVariation.weight(weight.value.toDouble())],
        fontFeatures: const [FontFeature.tabularFigures()],
        letterSpacing: 0,
      );
}
