import 'package:flutter/material.dart';

import 'kok_tokens.dart';

/// Product colors that have no equivalent role in Flutter's ColorScheme.
@immutable
class KokColors extends ThemeExtension<KokColors> {
  const KokColors({
    required this.background,
    required this.elevatedSurface,
    required this.mutedText,
    required this.divider,
    required this.selected,
    required this.pressed,
    required this.hovered,
    required this.focused,
    required this.disabledSurface,
    required this.disabledText,
    required this.success,
    required this.warning,
    required this.error,
    required this.information,
    required this.nutrition,
    required this.activity,
    required this.weight,
    required this.weightActual,
    required this.weightTrend,
    required this.weightGoal,
    required this.goalOutline,
    required this.chartGrid,
    required this.inactiveIndicator,
  });

  final Color background;
  final Color elevatedSurface;
  final Color mutedText;
  final Color divider;
  final Color selected;
  final Color pressed;
  final Color hovered;
  final Color focused;
  final Color disabledSurface;
  final Color disabledText;
  final Color success;
  final Color warning;
  final Color error;
  final Color information;
  final Color nutrition;
  final Color activity;
  final Color weight;
  final Color weightActual;
  final Color weightTrend;
  final Color weightGoal;
  final Color goalOutline;
  final Color chartGrid;
  final Color inactiveIndicator;

  static KokColors of(BuildContext context) =>
      Theme.of(context).extension<KokColors>()!;

  static const light = KokColors(
    background: KokBrand.warmIvory,
    elevatedSurface: Color(0xFFFFFCF5),
    mutedText: Color(0xFF56675D),
    divider: Color(0xFFD0D7CA),
    selected: Color(0xFFDFE9D1),
    pressed: Color(0xFFD9E2D3),
    hovered: Color(0xFFE7ECE1),
    focused: Color(0xFF3E6756),
    disabledSurface: Color(0xFFE5E5DA),
    disabledText: Color(0xFF59655D),
    success: Color(0xFF356347),
    warning: Color(0xFF805715),
    error: Color(0xFF963D3C),
    information: Color(0xFF325B77),
    nutrition: Color(0xFF81573C),
    activity: Color(0xFF35665D),
    weight: Color(0xFF535D84),
    weightActual: Color(0xFF485C58),
    weightTrend: Color(0xFF365B43),
    weightGoal: KokBrand.champagneSand,
    goalOutline: Color(0xFF826035),
    chartGrid: Color(0xFFCDD6C8),
    inactiveIndicator: Color(0xFF718074),
  );

  static const dark = KokColors(
    background: KokBrand.midnightForest,
    elevatedSurface: Color(0xFF233C32),
    mutedText: Color(0xFFADBAAD),
    divider: Color(0xFF3A5045),
    selected: Color(0xFF354C39),
    pressed: Color(0xFF324A3E),
    hovered: Color(0xFF2A4237),
    focused: Color(0xFFB7D6A6),
    disabledSurface: Color(0xFF2A3B32),
    disabledText: Color(0xFFA7B4A8),
    success: Color(0xFFB1D8B9),
    warning: Color(0xFFF0C776),
    error: Color(0xFFFFB4AA),
    information: Color(0xFFB0D1E7),
    nutrition: Color(0xFFE2B69C),
    activity: Color(0xFF8FCBBB),
    weight: Color(0xFFB7C5ED),
    weightActual: Color(0xFFCFDED9),
    weightTrend: KokBrand.softPistachio,
    weightGoal: KokBrand.champagneSand,
    goalOutline: KokBrand.champagneSand,
    chartGrid: Color(0xFF41574D),
    inactiveIndicator: Color(0xFF8DA096),
  );

  @override
  KokColors copyWith({
    Color? background,
    Color? elevatedSurface,
    Color? mutedText,
    Color? divider,
    Color? selected,
    Color? pressed,
    Color? hovered,
    Color? focused,
    Color? disabledSurface,
    Color? disabledText,
    Color? success,
    Color? warning,
    Color? error,
    Color? information,
    Color? nutrition,
    Color? activity,
    Color? weight,
    Color? weightActual,
    Color? weightTrend,
    Color? weightGoal,
    Color? goalOutline,
    Color? chartGrid,
    Color? inactiveIndicator,
  }) =>
      KokColors(
        background: background ?? this.background,
        elevatedSurface: elevatedSurface ?? this.elevatedSurface,
        mutedText: mutedText ?? this.mutedText,
        divider: divider ?? this.divider,
        selected: selected ?? this.selected,
        pressed: pressed ?? this.pressed,
        hovered: hovered ?? this.hovered,
        focused: focused ?? this.focused,
        disabledSurface: disabledSurface ?? this.disabledSurface,
        disabledText: disabledText ?? this.disabledText,
        success: success ?? this.success,
        warning: warning ?? this.warning,
        error: error ?? this.error,
        information: information ?? this.information,
        nutrition: nutrition ?? this.nutrition,
        activity: activity ?? this.activity,
        weight: weight ?? this.weight,
        weightActual: weightActual ?? this.weightActual,
        weightTrend: weightTrend ?? this.weightTrend,
        weightGoal: weightGoal ?? this.weightGoal,
        goalOutline: goalOutline ?? this.goalOutline,
        chartGrid: chartGrid ?? this.chartGrid,
        inactiveIndicator: inactiveIndicator ?? this.inactiveIndicator,
      );

  @override
  KokColors lerp(covariant KokColors? other, double t) {
    if (other == null) return this;
    return KokColors(
      background: Color.lerp(background, other.background, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      selected: Color.lerp(selected, other.selected, t)!,
      pressed: Color.lerp(pressed, other.pressed, t)!,
      hovered: Color.lerp(hovered, other.hovered, t)!,
      focused: Color.lerp(focused, other.focused, t)!,
      disabledSurface: Color.lerp(disabledSurface, other.disabledSurface, t)!,
      disabledText: Color.lerp(disabledText, other.disabledText, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      information: Color.lerp(information, other.information, t)!,
      nutrition: Color.lerp(nutrition, other.nutrition, t)!,
      activity: Color.lerp(activity, other.activity, t)!,
      weight: Color.lerp(weight, other.weight, t)!,
      weightActual: Color.lerp(weightActual, other.weightActual, t)!,
      weightTrend: Color.lerp(weightTrend, other.weightTrend, t)!,
      weightGoal: Color.lerp(weightGoal, other.weightGoal, t)!,
      goalOutline: Color.lerp(goalOutline, other.goalOutline, t)!,
      chartGrid: Color.lerp(chartGrid, other.chartGrid, t)!,
      inactiveIndicator: Color.lerp(inactiveIndicator, other.inactiveIndicator, t)!,
    );
  }
}
