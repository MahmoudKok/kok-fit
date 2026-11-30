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
import '../../../logging/presentation/logging_kind.dart';

class DailyCalorieHero extends StatelessWidget {
  const DailyCalorieHero({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    const consumed = 1100;
    const target = 2000;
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
                    number.format(consumed),
                    style: FontManager.style(
                      KokTypeRole.heroNumber,
                      isArabic: context.locale.languageCode == 'ar',
                    ).copyWith(color: KokBrand.warmIvory),
                  ),
                  Text(
                    context.tr(
                      LocaleKeys.today_calorie_target,
                      namedArgs: {'target': number.format(target), 'unit': kcal},
                    ),
                    style: caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              );
              const arc = CustomPaint(
                painter: _CalorieArc(consumed / target),
              );
              if (constraints.maxWidth < 224 ||
                  MediaQuery.textScalerOf(context).scale(48) > 64) {
                return Column(
                  children: [
                    const SizedBox(width: 160, height: KokSpace.s64, child: arc),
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
              Text(
                context.tr(
                  LocaleKeys.today_calories_remaining,
                  namedArgs: {'amount': number.format(target - consumed), 'unit': kcal},
                ),
                style: caption,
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
        ],
      ),
    );
  }
}

class _CalorieArc extends CustomPainter {
  const _CalorieArc(this.fraction);

  final double fraction;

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
    paint.color = KokBrand.softPistachio;
    canvas.drawArc(arc, math.pi, math.pi * fraction, false, paint);
  }

  @override
  bool shouldRepaint(_CalorieArc oldDelegate) => fraction != oldDelegate.fraction;
}

class TodaySummaryCards extends StatelessWidget {
  const TodaySummaryCards({super.key, required this.onSelected});

  final ValueChanged<LoggingKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final cards = [
      _SummaryCard(kind: LoggingKind.weight, onAdd: () => onSelected(LoggingKind.weight)),
      _SummaryCard(kind: LoggingKind.activity, onAdd: () => onSelected(LoggingKind.activity)),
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
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.kind, required this.onAdd});

  final LoggingKind kind;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weight = kind == LoggingKind.weight;
    final number = NumberFormat.decimalPatternDigits(
      locale: context.locale.toLanguageTag(),
      decimalDigits: weight ? 1 : 0,
    );
    final unit = context.tr(weight ? LocaleKeys.weight_ruler_kg : LocaleKeys.radial_minutes);
    final color = weight ? KokColors.of(context).weightTrend : KokColors.of(context).activity;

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
              Expanded(
                child: Text(
                  context.tr(weight ? LocaleKeys.today_latest_weight : LocaleKeys.today_activity),
                  style: theme.textTheme.labelMedium,
                ),
              ),
            ],
          ),
          Text.rich(
            TextSpan(
              text: number.format(weight ? 112 : 30),
              style: FontManager.style(
                KokTypeRole.metric,
                isArabic: context.locale.languageCode == 'ar',
              ).copyWith(color: theme.colorScheme.onSurface),
              children: [TextSpan(text: ' $unit', style: theme.textTheme.labelMedium)],
            ),
          ),
          SizedBox(
            height: KokSpace.s32,
            child: CustomPaint(painter: _PreviewSparkline(color, bars: !weight)),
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

class _PreviewSparkline extends CustomPainter {
  const _PreviewSparkline(this.color, {required this.bars});

  final Color color;
  final bool bars;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    if (bars) {
      const heights = [8, 16, 12, 24, 20, 28, 33];
      final step = size.width / heights.length;
      for (var index = 0; index < heights.length; index++) {
        final height = size.height * heights[index] / 35;
        paint.color = color.withValues(alpha: index == heights.length - 1 ? 1 : 0.36);
        final bar = Rect.fromLTWH(index * step, size.height - height, step * 0.62, height);
        canvas.drawRRect(RRect.fromRectAndRadius(bar, const Radius.circular(4)), paint);
      }
      return;
    }

    const points = [4, 15, 9, 24, 19, 29, 25];
    final path = Path()..moveTo(2, size.height * points.first / 35);
    for (var index = 1; index < points.length; index++) {
      final x = 2 + (size.width - 4) * index / (points.length - 1);
      path.lineTo(x, size.height * points[index] / 35);
    }
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = KokInteraction.focusBorderWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PreviewSparkline oldDelegate) =>
      color != oldDelegate.color || bars != oldDelegate.bars;
}
