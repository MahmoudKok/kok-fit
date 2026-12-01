import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/font_manager.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../logging/presentation/logging_kind.dart';
import '../../../profile/domain/entities/personal_profile.dart';
import '../../../profile/presentation/widgets/profile_format.dart';
import '../../domain/health_records.dart';
import 'health_record_tile.dart';

class DailyCalorieHero extends StatelessWidget {
  const DailyCalorieHero({
    super.key, required this.onAdd, required this.day, required this.failed,
    required this.goals, required this.onGoals,
  });

  final VoidCallback onAdd;
  final VoidCallback onGoals;
  final GoalsState goals;
  final HealthRecords? day;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final intake = day?.intake;
    final consumed = intake?.value;
    final target = goals.revision?.dailyCalorieTarget;
    final balance = target != null && consumed != null ? target - consumed : null;
    final theme = Theme.of(context);
    final number = NumberFormat.decimalPattern(context.locale.toLanguageTag());
    final caption = theme.textTheme.labelMedium?.copyWith(color: KokBrand.softPistachio);
    final kcal = context.tr(LocaleKeys.radial_kcal);

    return KokSurfaceCard(
      variant: KokSurfaceVariant.elevated,
      backgroundColor: KokBrand.deepForest,
      padding: const EdgeInsets.all(KokSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s8,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: KokSpace.s8,
            children: [
              Semantics(
                header: true,
                child: Text(context.tr(LocaleKeys.today_daily_energy), style: caption),
              ),
              Text(kcal, style: caption),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final labels = Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr(LocaleKeys.today_logged_calories), style: caption),
                  Text(
                    consumed == null ? '—' : number.format(consumed),
                    style: FontManager.style(
                      KokTypeRole.heroNumber,
                      isArabic: context.locale.languageCode == 'ar',
                    ).copyWith(color: KokBrand.warmIvory),
                  ),
                  Text(
                    target == null
                        ? context.tr(goals.loadFailed ? LocaleKeys.today_unavailable
                            : !goals.ready ? LocaleKeys.kok_loading : LocaleKeys.today_target_unconfigured)
                        : context.tr(LocaleKeys.goal_calorie_target_value,
                            namedArgs: {'amount': withUnit(context, target, LocaleKeys.radial_kcal)}),
                    style: caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              );
              final arc = CustomPaint(painter: _CalorieArc(
                target == null || consumed == null ? null : consumed / target,
              ));
              if (constraints.maxWidth < 224 ||
                  MediaQuery.textScalerOf(context).scale(48) > 64) {
                return Column(
                  children: [
                    SizedBox(width: 160, height: KokSpace.s64, child: arc),
                    labels,
                  ],
                );
              }

              return SizedBox(
                height: 148,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    arc,
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: KokSpace.s4),
                        child: labels,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: KokSpace.s8,
            runSpacing: KokSpace.s4,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr(_intakeKey(intake, failed)),
                    style: caption,
                  ),
                  if (balance != null)
                    Text(context.tr(balance < 0 ? LocaleKeys.goal_exceeded : LocaleKeys.goal_remaining,
                      namedArgs: {'amount': withUnit(context, balance.abs(), LocaleKeys.radial_kcal)}),
                      style: caption),
                  if (day case final records?)
                    Text(
                      context.tr(LocaleKeys.today_meal_count,
                        namedArgs: {'count': number.format(records.meals.length)}),
                      style: caption,
                    ),
                ],
              ),
              OutlinedButtonTheme(
                data: OutlinedButtonThemeData(
                  style: theme.outlinedButtonTheme.style?.copyWith(
                    foregroundColor: const WidgetStatePropertyAll(KokBrand.warmIvory),
                    overlayColor: WidgetStatePropertyAll(
                      KokBrand.warmIvory.withValues(alpha: KokInteraction.pressed),
                    ),
                    side: const WidgetStatePropertyAll(BorderSide(color: KokBrand.botanicalSage)),
                  ),
                ),
                child: KokButton(
                  label: context.tr(LoggingKind.meal.actionKey),
                  icon: KokIconRole.add,
                  variant: KokButtonVariant.outlined,
                  onPressed: onAdd,
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: onGoals,
            style: TextButton.styleFrom(foregroundColor: KokBrand.warmIvory),
            icon: const KokIcon(KokIconRole.goals, size: KokIconSize.compact),
            label: Text(context.tr(LocaleKeys.goal_journey)),
          ),
        ],
      ),
    );
  }
}

class _CalorieArc extends CustomPainter {
  const _CalorieArc(this.fraction);

  final double? fraction;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = KokSpace.s12;
    final radius = math.min(size.width / 2 - stroke, size.height - stroke * 2)
        .clamp(0.0, 126.0).toDouble();
    final arc = Rect.fromCircle(
      center: Offset(size.width / 2, size.height - stroke),
      radius: radius,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = Color.alphaBlend(
        KokBrand.softPistachio.withValues(alpha: KokInteraction.selected),
        KokBrand.deepForest,
      );
    canvas.drawArc(arc, math.pi, math.pi, false, paint);
    if (fraction case final value? when value > 0) {
      paint.color = KokBrand.champagneSand;
      canvas.drawArc(arc, math.pi, math.pi * value.clamp(0, 1).toDouble(), false, paint);
    }
  }

  @override
  bool shouldRepaint(_CalorieArc oldDelegate) => fraction != oldDelegate.fraction;
}

String _intakeKey(RecordedCalories? calories, bool failed) => switch (calories?.coverage) {
  null => failed ? LocaleKeys.today_unavailable : LocaleKeys.kok_loading,
  CalorieCoverage.noRecords => LocaleKeys.today_no_meals,
  CalorieCoverage.unknown => LocaleKeys.today_intake_unknown,
  CalorieCoverage.partial => LocaleKeys.today_intake_partial,
  CalorieCoverage.complete => LocaleKeys.today_intake_complete,
};

class TodaySummaryCards extends StatelessWidget {
  const TodaySummaryCards({
    super.key,
    required this.onSelected,
    required this.day,
    required this.recent,
    required this.dayFailed,
    required this.recentFailed,
    required this.goals,
  });

  final ValueChanged<LoggingKind> onSelected;
  final HealthRecords? day;
  final HealthRecords? recent;
  final bool dayFailed;
  final bool recentFailed;
  final GoalsState goals;

  @override
  Widget build(BuildContext context) {
    final weights = recent?.weights.reversed.map((weight) => weight.draft.grams).toList() ?? <int>[];
    final activities = day?.activities.take(7).toList().reversed
        .map((entry) => entry.draft.durationMinutes).toList() ?? <int>[];
    final minutes = day?.activityMinutes;
    final target = goals.revision?.targetWeightGrams;
    final current = goals.latest ?? (weights.isEmpty ? null : weights.last);
    final unit = goals.profile?.preferredWeightUnit ?? ProfileWeightUnit.kilograms;
    final cards = [
      _SummaryCard(
        kind: LoggingKind.weight,
        label: context.tr(LocaleKeys.today_latest_weight),
        value: current == null
            ? _empty(context, failed: recentFailed, loading: recent == null)
            : profileWeight(context, current, unit),
        caption: target == null
            ? context.tr(goals.loadFailed ? LocaleKeys.today_unavailable
                : !goals.ready ? LocaleKeys.kok_loading : LocaleKeys.today_weight_goal_unconfigured)
            : context.tr(LocaleKeys.goal_weight_target_value,
                namedArgs: {'amount': profileWeight(context, target, unit)}),
        chart: weights,
        onAdd: () => onSelected(LoggingKind.weight),
      ),
      _SummaryCard(
        kind: LoggingKind.activity,
        label: context.tr(LocaleKeys.today_activity),
        value: minutes == null
            ? _empty(context, failed: dayFailed, loading: day == null)
            : withUnit(context, minutes, LocaleKeys.radial_minutes),
        caption: _activityEnergy(context, day?.expenditure),
        chart: activities,
        onAdd: () => onSelected(LoggingKind.activity),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 260 ||
            MediaQuery.textScalerOf(context).scale(14) > 22) {
          return Column(spacing: KokSpace.s8, children: cards);
        }
        return IntrinsicHeight(
          child: Row(
            spacing: KokSpace.s8,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final card in cards) Expanded(child: card)],
          ),
        );
      },
    );
  }

  String _empty(BuildContext context, {required bool failed, required bool loading}) =>
      context.tr(failed ? LocaleKeys.today_unavailable
          : loading ? LocaleKeys.kok_loading : LocaleKeys.today_no_measurement);

  String? _activityEnergy(BuildContext context, RecordedCalories? energy) {
    if (energy == null || energy.coverage == CalorieCoverage.noRecords) return null;
    final value = energy.value;
    if (value == null) return context.tr(LocaleKeys.today_burned_unknown);
    return context.tr(
      energy.coverage == CalorieCoverage.partial ? LocaleKeys.today_burned_partial
          : LocaleKeys.today_burned_known,
      namedArgs: {'amount': withUnit(context, value, LocaleKeys.radial_kcal)},
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.kind,
    required this.label,
    required this.value,
    required this.chart,
    required this.onAdd,
    this.caption,
  });

  final LoggingKind kind;
  final String label;
  final String value;
  final String? caption;
  final List<int> chart;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weight = kind == LoggingKind.weight;
    final color = weight ? KokColors.of(context).weightActual : KokColors.of(context).activity;
    final chartKey = weight ? LocaleKeys.today_weight_preview : LocaleKeys.today_duration_preview;
    return KokSurfaceCard(
      variant: KokSurfaceVariant.elevated,
      padding: const EdgeInsets.all(KokSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: KokSpace.s8,
        children: [
          Row(
            spacing: KokSpace.s4,
            children: [
              KokIcon(kind.icon, size: KokIconSize.compact, color: color),
              Expanded(child: Text(label, style: theme.textTheme.labelMedium)),
            ],
          ),
          Text(
            value,
            style: chart.isEmpty ? theme.textTheme.bodyMedium : FontManager.style(
              KokTypeRole.metric,
              isArabic: context.locale.languageCode == 'ar',
            ).copyWith(color: theme.colorScheme.onSurface),
          ),
          if (caption != null) Text(caption!, style: theme.textTheme.labelMedium),
          if (chart.isNotEmpty)
            Semantics(
              label: context.tr(chartKey),
              value: chart.map((sample) => weight
                  ? withUnit(context, sample / 1000, LocaleKeys.weight_ruler_kg)
                  : withUnit(context, sample, LocaleKeys.radial_minutes)).join(' · '),
              child: SizedBox(
                height: KokSpace.s32,
                child: CustomPaint(painter: _RecordSparkline(color, chart, bars: !weight)),
              ),
            ),
          KokButton(
            label: context.tr(kind.actionKey),
            variant: KokButtonVariant.outlined,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

class _RecordSparkline extends CustomPainter {
  const _RecordSparkline(this.color, this.values, {required this.bars});

  final Color color;
  final List<int> values;
  final bool bars;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 8) return;
    final paint = Paint()..color = color;
    final max = values.reduce(math.max);
    if (bars) {
      final step = size.width / values.length;
      for (var index = 0; index < values.length; index++) {
        final height = size.height * values[index] / max;
        paint.color = color.withValues(alpha: index == values.length - 1 ? 1 : 0.45);
        final bar = Rect.fromLTWH(index * step, size.height - height, step * 0.62, height);
        canvas.drawRRect(RRect.fromRectAndRadius(bar, const Radius.circular(4)), paint);
      }
      return;
    }

    const inset = 4.0;
    final min = values.reduce(math.min);
    final points = [
      for (var index = 0; index < values.length; index++)
        Offset(
          values.length == 1 ? size.width / 2
              : inset + (size.width - inset * 2) * index / (values.length - 1),
          max == min ? size.height / 2
              : size.height - inset - (size.height - inset * 2) * (values[index] - min) / (max - min),
        ),
    ];
    final path = Path()..addPolygon(points, false);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = KokInteraction.focusBorderWidth
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
    paint.style = PaintingStyle.fill;
    for (final point in points) {
      canvas.drawCircle(point, 2.5, paint);
    }
  }

  @override
  bool shouldRepaint(_RecordSparkline oldDelegate) =>
      color != oldDelegate.color || bars != oldDelegate.bars || values != oldDelegate.values;
}
