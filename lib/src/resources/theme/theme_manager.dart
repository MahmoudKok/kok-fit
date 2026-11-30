import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'color_provider.dart';
import 'font_manager.dart';
import 'kok_tokens.dart';

abstract final class KokTheme {
  static final _latinLight = _build(_lightScheme, KokColors.light, false);
  static final _latinDark = _build(_darkScheme, KokColors.dark, false);
  static final _arabicLight = _build(_lightScheme, KokColors.light, true);
  static final _arabicDark = _build(_darkScheme, KokColors.dark, true);

  static ThemeData light({required bool isArabic}) =>
      isArabic ? _arabicLight : _latinLight;

  static ThemeData dark({required bool isArabic}) =>
      isArabic ? _arabicDark : _latinDark;

  static final _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: KokBrand.deepForest,
    onPrimary: KokBrand.warmIvory,
    primaryContainer: Color(0xFFDDE7D5),
    onPrimaryContainer: KokBrand.deepForest,
    secondary: Color(0xFF3D6553),
    onSecondary: Color(0xFFFFFCF5),
    secondaryContainer: Color(0xFFE2EADD),
    onSecondaryContainer: Color(0xFF254638),
    tertiary: Color(0xFF535D84),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFE1E5F4),
    onTertiaryContainer: Color(0xFF323E63),
    error: KokColors.light.error,
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF8DEDA),
    onErrorContainer: Color(0xFF6E2929),
    surface: Color(0xFFFAF8F2),
    onSurface: KokBrand.deepForest,
    onSurfaceVariant: Color(0xFF40544A),
    surfaceDim: Color(0xFFE3E2D6),
    surfaceBright: Color(0xFFFFFCF5),
    surfaceContainerLowest: Color(0xFFFFFCF5),
    surfaceContainerLow: Color(0xFFF7F4EB),
    surfaceContainer: Color(0xFFEEEDE3),
    surfaceContainerHigh: Color(0xFFE7EADF),
    surfaceContainerHighest: Color(0xFFDEE4D8),
    outline: Color(0xFF758278),
    outlineVariant: Color(0xFFC3CCBF),
    inverseSurface: KokBrand.deepForest,
    onInverseSurface: KokBrand.warmIvory,
    inversePrimary: KokBrand.softPistachio,
    shadow: Color(0xFF233B31),
    scrim: KokBrand.midnightForest,
    surfaceTint: Colors.transparent,
  );

  static final _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: KokBrand.softPistachio,
    onPrimary: KokBrand.midnightForest,
    primaryContainer: Color(0xFF334D3D),
    onPrimaryContainer: Color(0xFFE1EED6),
    secondary: Color(0xFFA7C9B4),
    onSecondary: Color(0xFF142D23),
    secondaryContainer: Color(0xFF30463A),
    onSecondaryContainer: Color(0xFFCEE5D6),
    tertiary: Color(0xFFB7C5ED),
    onTertiary: Color(0xFF1D2848),
    tertiaryContainer: Color(0xFF39466C),
    onTertiaryContainer: Color(0xFFDFE6FF),
    error: KokColors.dark.error,
    onError: Color(0xFF561D20),
    errorContainer: Color(0xFF59282A),
    onErrorContainer: Color(0xFFFFDAD5),
    surface: KokBrand.deepForest,
    onSurface: KokBrand.warmIvory,
    onSurfaceVariant: Color(0xFFC5D1C4),
    surfaceDim: KokBrand.midnightForest,
    surfaceBright: Color(0xFF2A4538),
    surfaceContainerLowest: Color(0xFF0D1915),
    surfaceContainerLow: Color(0xFF14241E),
    surfaceContainer: Color(0xFF1C3128),
    surfaceContainerHigh: Color(0xFF233C32),
    surfaceContainerHighest: Color(0xFF2B453A),
    outline: Color(0xFF87998D),
    outlineVariant: Color(0xFF4C6154),
    inverseSurface: Color(0xFFE5ECE0),
    onInverseSurface: KokBrand.deepForest,
    inversePrimary: Color(0xFF3D6553),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    surfaceTint: Colors.transparent,
  );

  static SystemUiOverlayStyle systemBars(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: brightness,
      statusBarIconBrightness: iconBrightness,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: iconBrightness,
      systemNavigationBarContrastEnforced: true,
    );
  }

  static ThemeData _build(ColorScheme scheme, KokColors colors, bool isArabic) {
    final text = FontManager.textTheme(isArabic: isArabic).apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final shadow = scheme.shadow.withValues(
      alpha: scheme.brightness == Brightness.dark ? 0.32 : 0.14,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: _radius(KokRadius.r16),
    );
    final overlayShape = RoundedRectangleBorder(
      borderRadius: _radius(KokRadius.r24),
    );
    final buttonPadding = const EdgeInsets.symmetric(
      horizontal: KokSpace.s20,
      vertical: KokSpace.s12,
    );

    OutlineInputBorder inputBorder(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: _radius(KokRadius.r16),
          borderSide: BorderSide(color: color, width: width),
        );

    Color selectionForeground(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) return colors.disabledText;
      if (states.contains(WidgetState.selected)) return scheme.primary;
      return scheme.onSurface;
    }

    Color selectionFill(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) return colors.disabledSurface;
      if (states.contains(WidgetState.selected)) return colors.selected;
      return scheme.surface;
    }

    Color controlColor(Set<WidgetState> states) {
      if (states.contains(WidgetState.disabled)) return colors.disabledText;
      if (states.contains(WidgetState.error)) return colors.error;
      return states.contains(WidgetState.selected) ? scheme.primary : scheme.outline;
    }

    final selectionOverlay = WidgetStateProperty.resolveWith(
      (states) => _overlay(states, scheme.primary),
    );
    final controlSide = WidgetStateBorderSide.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return BorderSide(color: colors.divider);
      }
      if (states.contains(WidgetState.error)) {
        return BorderSide(color: colors.error, width: KokInteraction.focusBorderWidth);
      }
      if (states.contains(WidgetState.focused)) {
        return BorderSide(
          color: colors.focused,
          width: KokInteraction.focusBorderWidth,
        );
      }
      return BorderSide(color: scheme.outline);
    });

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: [colors],
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      disabledColor: colors.disabledText,
      shadowColor: shadow,
      dividerColor: colors.divider,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      fontFamily: isArabic ? FontManager.arabicFamily : FontManager.latinFamily,
      textTheme: text,
      iconTheme: IconThemeData(color: scheme.onSurface),
      focusColor: colors.focused.withValues(alpha: KokInteraction.focused),
      hoverColor: colors.hovered,
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.background,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: KokElevation.flat,
        scrolledUnderElevation: KokElevation.flat,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        systemOverlayStyle: systemBars(scheme.brightness),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _buttonStyle(
          foreground: scheme.onPrimary,
          background: scheme.primary,
          colors: colors,
          shape: buttonShape,
          padding: buttonPadding,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: _buttonStyle(
          foreground: scheme.onSurface,
          background: colors.elevatedSurface,
          colors: colors,
          shape: buttonShape,
          padding: buttonPadding,
          elevation: KokElevation.low,
          shadowColor: shadow,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _buttonStyle(
          foreground: scheme.primary,
          colors: colors,
          shape: buttonShape,
          padding: buttonPadding,
          side: controlSide,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _buttonStyle(
          foreground: scheme.primary,
          colors: colors,
          shape: buttonShape,
          padding: buttonPadding,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size.square(KokLayout.minTarget),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(selectionForeground),
          overlayColor: selectionOverlay,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        constraints: const BoxConstraints(minHeight: KokLayout.inputHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: KokSpace.s16,
          vertical: KokSpace.s16,
        ),
        filled: true,
        fillColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.disabledSurface;
          return scheme.surface;
        }),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        hintStyle: text.bodyMedium?.copyWith(color: colors.mutedText),
        errorStyle: text.bodySmall?.copyWith(color: colors.error),
        border: inputBorder(scheme.outline),
        enabledBorder: inputBorder(scheme.outline),
        disabledBorder: inputBorder(colors.divider),
        focusedBorder: inputBorder(
          colors.focused,
          width: KokInteraction.focusBorderWidth,
        ),
        errorBorder: inputBorder(colors.error),
        focusedErrorBorder: inputBorder(
          colors.error,
          width: KokInteraction.focusBorderWidth,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: colors.focused,
        selectionColor: colors.selected,
        selectionHandleColor: colors.focused,
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: shadow,
        elevation: KokElevation.low,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: _radius(KokRadius.r24)),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: shadow,
        elevation: KokElevation.overlay,
        shape: overlayShape,
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.elevatedSurface,
        modalBackgroundColor: colors.elevatedSurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: shadow,
        elevation: KokElevation.raised,
        modalElevation: KokElevation.overlay,
        showDragHandle: true,
        dragHandleColor: colors.inactiveIndicator,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(KokRadius.r32)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
        disabledActionTextColor: scheme.onInverseSurface.withValues(alpha: 0.55),
        behavior: SnackBarBehavior.floating,
        shape: buttonShape,
        elevation: KokElevation.raised,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(controlColor),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
        overlayColor: selectionOverlay,
        side: controlSide,
        shape: RoundedRectangleBorder(borderRadius: _radius(KokRadius.r8)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(controlColor),
        overlayColor: selectionOverlay,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.disabledText;
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return scheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.disabledSurface;
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.surfaceContainerHigh;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.divider;
          if (states.contains(WidgetState.focused)) return colors.focused;
          if (states.contains(WidgetState.selected)) return Colors.transparent;
          return scheme.outline;
        }),
        overlayColor: selectionOverlay,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(0, KokLayout.minTarget)),
          shape: WidgetStatePropertyAll(buttonShape),
          side: controlSide,
          foregroundColor: WidgetStateProperty.resolveWith(selectionForeground),
          backgroundColor: WidgetStateProperty.resolveWith(selectionFill),
          overlayColor: selectionOverlay,
        ),
      ),
      chipTheme: ChipThemeData(
        color: WidgetStateProperty.resolveWith(selectionFill),
        side: BorderSide(color: scheme.outlineVariant),
        shape: const StadiumBorder(),
        checkmarkColor: scheme.primary,
        labelStyle: text.labelLarge,
        padding: const EdgeInsets.symmetric(horizontal: KokSpace.s8),
      ),
    );
  }

  static BorderRadius _radius(double radius) => BorderRadius.circular(radius);

  static Color? _overlay(Set<WidgetState> states, Color color) {
    if (states.contains(WidgetState.disabled)) return null;
    if (states.contains(WidgetState.pressed)) {
      return color.withValues(alpha: KokInteraction.pressed);
    }
    if (states.contains(WidgetState.focused)) {
      return color.withValues(alpha: KokInteraction.focused);
    }
    if (states.contains(WidgetState.hovered)) {
      return color.withValues(alpha: KokInteraction.hovered);
    }
    return null;
  }

  static ButtonStyle _buttonStyle({
    required Color foreground,
    required KokColors colors,
    required OutlinedBorder shape,
    required EdgeInsetsGeometry padding,
    Color? background,
    WidgetStateProperty<BorderSide?>? side,
    double elevation = KokElevation.flat,
    Color? shadowColor,
  }) =>
      ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size(KokLayout.minTarget, KokLayout.buttonHeight),
        ),
        padding: WidgetStatePropertyAll(padding),
        shape: WidgetStatePropertyAll(shape),
        foregroundColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.disabled) ? colors.disabledText : foreground),
        backgroundColor: background == null
            ? null
            : WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.disabled) ? colors.disabledSurface : background),
        overlayColor: WidgetStateProperty.resolveWith(
          (states) => _overlay(states, foreground),
        ),
        side: side ?? WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled) ||
              !states.contains(WidgetState.focused)) {
            return null;
          }
          return BorderSide(
            color: foreground,
            width: KokInteraction.focusBorderWidth,
          );
        }),
        elevation: WidgetStatePropertyAll(elevation),
        shadowColor: WidgetStatePropertyAll(shadowColor),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        animationDuration: KokMotion.fast,
      );
}
