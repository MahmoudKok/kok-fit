import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/font_manager.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../domain/health_records.dart';
import 'health_record_tile.dart' show withUnit;
import 'subtle_action.dart';

/// The compact daily energy summary: gauge on the leading side, target and
/// logging status on the trailing side.
class DailyEnergyCard extends StatelessWidget {
  const DailyEnergyCard({
    super.key,
    required this.goals,
    required this.day,
    required this.failed,
    required this.onAdd,
  });

  final GoalsState goals;
  final HealthRecords? day;
  final bool failed;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    final intake = day?.intake;
    final consumed = intake?.value;
    final target = goals.revision?.dailyCalorieTarget;
    final balance = target != null && consumed != null ? target - consumed : null;
    final number = NumberFormat.decimalPattern(context.locale.toLanguageTag());
    final muted = theme.textTheme.labelSmall?.copyWith(color: colors.mutedText);
    final tight = MediaQuery.textScalerOf(context).scale(27) > 36;

    return KokSurfaceCard(
      variant: KokSurfaceVariant.standard,
      padding: const EdgeInsets.fromLTRB(
        KokSpace.s16,
        KokSpace.s4,
        KokSpace.s16,
        KokSpace.s12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: KokSpace.s8,
            children: [
              KokIcon(
                KokIconRole.energy,
                size: KokIconSize.compact,
                color: theme.colorScheme.secondary,
              ),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    context.tr(LocaleKeys.today_daily_energy),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ),
              SubtleAction(
                label: context.tr(LocaleKeys.log_meal_action),
                icon: KokIconRole.add,
                onPressed: onAdd,
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final gauge = _Gauge(
                fraction: target == null || consumed == null
                    ? null
                    : consumed / target,
                consumed: consumed == null ? '—' : number.format(consumed),
                numberSize: tight ? 22 : 27,
                trackColor: colors.selected,
                fillColor: theme.colorScheme.secondary,
              );
              final details = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KokSpace.s4,
                children: [
                  Text(context.tr(LocaleKeys.today_daily_target), style: muted),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: target == null ? '—' : number.format(target),
                          style: _numberStyle(context, tight ? 22 : 26),
                        ),
                        if (target != null)
                          TextSpan(
                            text: ' ${context.tr(LocaleKeys.radial_kcal)}',
                            style: muted,
                          ),
                      ],
                    ),
                    maxLines: 1,
                    softWrap: false,
                  ),
                  Text(
                    context.tr(_intakeKey(intake, failed)),
                    style: muted,
                    maxLines: 2,
                  ),
                  if (balance != null)
                    Text(
                      context.tr(
                        balance < 0
                            ? LocaleKeys.goal_exceeded
                            : LocaleKeys.goal_remaining,
                        namedArgs: {
                          'amount': withUnit(
                            context,
                            balance.abs(),
                            LocaleKeys.radial_kcal,
                          ),
                        },
                      ),
                      style: muted,
                      maxLines: 2,
                    ),
                ],
              );
              if (constraints.maxWidth < 260 ||
                  MediaQuery.textScalerOf(context).scale(14) > 22) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KokSpace.s8,
                  children: [
                    Center(child: gauge),
                    details,
                  ],
                );
              }
              return Row(
                spacing: KokSpace.s16,
                children: [
                  gauge,
                  Expanded(child: details),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Gauge extends StatelessWidget {
  const _Gauge({
    required this.fraction,
    required this.consumed,
    required this.numberSize,
    required this.trackColor,
    required this.fillColor,
  });

  final double? fraction;
  final String consumed;
  final double numberSize;
  final Color trackColor;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    return SizedBox(
      width: 124,
      height: 83,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _CalorieGauge(
                fraction: fraction?.clamp(0, 1).toDouble(),
                trackColor: trackColor,
                fillColor: fillColor,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: KokSpace.s32,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  consumed,
                  style: _numberStyle(context, numberSize),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                ),
                Text(
                  context.tr(LocaleKeys.today_logged_calories),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.mutedText,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  softWrap: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalorieGauge extends CustomPainter {
  const _CalorieGauge({
    required this.fraction,
    required this.trackColor,
    required this.fillColor,
  });

  final double? fraction;
  final Color trackColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final radius = math
        .min(size.width / 2 - stroke, size.height - stroke * 2)
        .clamp(0.0, 126.0)
        .toDouble();
    final arc = Rect.fromCircle(
      center: Offset(size.width / 2, size.height - stroke * 2),
      radius: radius,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke
      ..color = trackColor;
    canvas.drawArc(arc, math.pi, math.pi, false, paint);
    if (fraction case final value? when value > 0) {
      paint.color = fillColor;
      canvas.drawArc(arc, math.pi, math.pi * value, false, paint);
    }
  }

  @override
  bool shouldRepaint(_CalorieGauge oldDelegate) =>
      fraction != oldDelegate.fraction ||
      trackColor != oldDelegate.trackColor ||
      fillColor != oldDelegate.fillColor;
}

String _intakeKey(RecordedCalories? calories, bool failed) =>
    switch (calories?.coverage) {
      null => failed ? LocaleKeys.today_unavailable : LocaleKeys.kok_loading,
      CalorieCoverage.noRecords => LocaleKeys.today_no_meals,
      CalorieCoverage.unknown => LocaleKeys.today_intake_unknown,
      CalorieCoverage.partial => LocaleKeys.today_intake_partial,
      CalorieCoverage.complete => LocaleKeys.today_intake_complete,
    };

TextStyle _numberStyle(BuildContext context, double size) => FontManager.style(
  KokTypeRole.metric,
  isArabic: context.locale.languageCode == 'ar',
).copyWith(fontSize: size, height: 1.12, letterSpacing: -0.5);
