import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/font_manager.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../profile/domain/entities/personal_profile.dart';
import '../../../profile/presentation/widgets/profile_format.dart';
import 'subtle_action.dart';

typedef _WeightParts = ({String value, String unit});

/// The primary anchor of the overview: current and target weight side by side,
/// with an honest journey indicator derived only from stored values.
class WeightJourneyHero extends StatelessWidget {
  const WeightJourneyHero({
    super.key,
    required this.goals,
    required this.onLogWeight,
    required this.onViewProgress,
    required this.onConfigureGoal,
  });

  final GoalsState goals;
  final VoidCallback onLogWeight;
  final VoidCallback onViewProgress;
  final VoidCallback onConfigureGoal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unit = goals.profile?.preferredWeightUnit ?? ProfileWeightUnit.kilograms;
    final revision = goals.revision;
    final target = revision?.targetWeightGrams;
    final baseline = revision?.baselineWeightGrams;
    final current = goals.latest;
    final loading = !goals.ready && !goals.loadFailed;
    final currentParts = current == null ? null : _parts(context, current, unit);
    final targetParts = target == null ? null : _parts(context, target, unit);
    final remaining = target == null || current == null ? null : (target - current).abs();
    final fraction = _fraction(baseline: baseline, target: target, current: current);
    final tight = MediaQuery.textScalerOf(context).scale(42) > 56;
    final sage = KokBrand.softPistachio.withValues(alpha: 0.92);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(color: sage);
    final unitStyle = theme.textTheme.labelMedium?.copyWith(color: sage);
    final currentStyle = _numberStyle(
      context,
      _heroSize(currentParts?.value, tight: tight),
    );
    final targetStyle = _numberStyle(
      context,
      _heroSize(targetParts?.value, tight: tight) * 0.78,
    ).copyWith(color: KokBrand.softPistachio);

    return KokSurfaceCard(
      variant: KokSurfaceVariant.elevated,
      backgroundColor: KokBrand.deepForest,
      padding: const EdgeInsets.fromLTRB(
        KokSpace.s16,
        0,
        KokSpace.s16,
        KokSpace.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: KokSpace.s8,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    context.tr(LocaleKeys.today_weight_journey),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: KokBrand.softPistachio,
                    ),
                  ),
                ),
              ),
              SubtleAction(
                label: context.tr(LocaleKeys.nav_progress),
                icon: KokIconRole.forward,
                color: KokBrand.softPistachio,
                onPressed: onViewProgress,
              ),
            ],
          ),
          MergeSemantics(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _WeightColumn(
                      label: context.tr(LocaleKeys.today_latest_weight),
                      parts: currentParts,
                      labelStyle: labelStyle,
                      unitStyle: unitStyle,
                      numberStyle: currentStyle,
                      numberColor: KokBrand.warmIvory,
                    ),
                  ),
                  Container(
                    width: 1,
                    color: KokBrand.warmIvory.withValues(alpha: 0.14),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: KokSpace.s16,
                      ),
                      child: _WeightColumn(
                        label: context.tr(LocaleKeys.goal_target_weight),
                        parts: targetParts,
                        labelStyle: labelStyle,
                        unitStyle: unitStyle,
                        numberStyle: targetStyle,
                        numberColor: KokBrand.softPistachio,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: KokSpace.s16,
              bottom: KokSpace.s12,
            ),
            child: Row(
              spacing: KokSpace.s8,
              children: [
                Text(
                  context.tr(LocaleKeys.today_journey_start),
                  style: labelStyle,
                ),
                Expanded(child: _JourneyTrack(fraction: fraction)),
                Text(
                  context.tr(LocaleKeys.today_journey_target),
                  style: labelStyle,
                ),
              ],
            ),
          ),
          Row(
            spacing: KokSpace.s8,
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _status(
                    context,
                    target: target,
                    current: current,
                    remaining: remaining,
                    loading: loading,
                    style: labelStyle,
                  ),
                ),
              ),
              OutlinedButtonTheme(
                data: OutlinedButtonThemeData(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: KokBrand.warmIvory,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: KokSpace.s12,
                      vertical: KokSpace.s8,
                    ),
                    textStyle: theme.textTheme.labelMedium,
                    side: const BorderSide(color: KokBrand.botanicalSage),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(KokRadius.r12),
                    ),
                    overlayColor: KokBrand.warmIvory.withValues(
                      alpha: KokInteraction.pressed,
                    ),
                  ),
                ),
                child: KokButton(
                  label: context.tr(LocaleKeys.log_weight_action),
                  icon: KokIconRole.add,
                  variant: KokButtonVariant.outlined,
                  onPressed: onLogWeight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _status(
    BuildContext context, {
    required int? target,
    required int? current,
    required int? remaining,
    required bool loading,
    required TextStyle? style,
  }) {
    Widget text(String value) => Text(value, style: style, maxLines: 2);
    if (goals.loadFailed) return text(context.tr(LocaleKeys.today_unavailable));
    if (loading) return text(context.tr(LocaleKeys.kok_loading));
    if (target == null) {
      return SubtleAction(
        label: context.tr(LocaleKeys.today_weight_goal_unconfigured),
        color: KokBrand.softPistachio,
        onPressed: onConfigureGoal,
      );
    }
    if (current == null) {
      return text(context.tr(LocaleKeys.today_weight_no_measurement));
    }
    if (remaining == 0) return text(context.tr(LocaleKeys.progress_goal_reached));
    return text(
      context.tr(
        LocaleKeys.today_weight_to_goal,
        namedArgs: {
          'amount': profileWeight(
            context,
            remaining,
            goals.profile?.preferredWeightUnit ?? ProfileWeightUnit.kilograms,
          ),
        },
      ),
    );
  }
}

class _WeightColumn extends StatelessWidget {
  const _WeightColumn({
    required this.label,
    required this.parts,
    required this.labelStyle,
    required this.unitStyle,
    required this.numberStyle,
    required this.numberColor,
  });

  final String label;
  final _WeightParts? parts;
  final TextStyle? labelStyle;
  final TextStyle? unitStyle;
  final TextStyle numberStyle;
  final Color numberColor;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: labelStyle, maxLines: 1),
      const SizedBox(height: KokSpace.s4),
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: parts?.value ?? '—',
                style: numberStyle.copyWith(color: numberColor),
              ),
              if (parts case final value?)
                TextSpan(text: ' ${value.unit}', style: unitStyle),
            ],
          ),
          maxLines: 1,
          softWrap: false,
        ),
      ),
    ],
  );
}

class _JourneyTrack extends StatelessWidget {
  const _JourneyTrack({required this.fraction});

  final double? fraction;

  @override
  Widget build(BuildContext context) {
    final value = fraction;
    return Semantics(
      label: context.tr(LocaleKeys.today_weight_journey),
      value: value == null
          ? null
          : NumberFormat.percentPattern(
              context.locale.toLanguageTag(),
            ).format(value),
      child: SizedBox(
        height: KokSpace.s12,
        width: double.infinity,
        child: CustomPaint(
          painter: _JourneyTrackPainter(value, Directionality.of(context)),
        ),
      ),
    );
  }
}

class _JourneyTrackPainter extends CustomPainter {
  const _JourneyTrackPainter(this.fraction, this.direction);

  final double? fraction;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= KokSpace.s8) return;
    final middle = size.height / 2;
    const thickness = 5.0;
    const inset = KokSpace.s4;
    final rtl = direction == TextDirection.rtl;
    final start = rtl ? size.width - inset : inset;
    final end = rtl ? inset : size.width - inset;
    final trackPaint = Paint()
      ..color = KokBrand.warmIvory.withValues(alpha: 0.12);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(inset, middle - thickness / 2, size.width - inset, middle + thickness / 2),
        const Radius.circular(thickness),
      ),
      trackPaint,
    );

    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = KokBrand.softPistachio;
    final forest = Paint()..color = KokBrand.deepForest;
    canvas.drawCircle(Offset(start, middle), 3, forest);
    canvas.drawCircle(Offset(start, middle), 3, outline);
    canvas.drawCircle(Offset(end, middle), 3.5, forest);
    canvas.drawCircle(Offset(end, middle), 3.5, outline);

    if (fraction case final value?) {
      final marker = start + (end - start) * value;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            math.min(start, marker),
            middle - thickness / 2,
            math.max(start, marker),
            middle + thickness / 2,
          ),
          const Radius.circular(thickness),
        ),
        Paint()..color = KokBrand.softPistachio.withValues(alpha: 0.55),
      );
      canvas.drawCircle(
        Offset(marker, middle),
        5,
        Paint()..color = KokBrand.softPistachio,
      );
      canvas.drawCircle(
        Offset(marker, middle),
        5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = KokBrand.deepForest,
      );
    }
  }

  @override
  bool shouldRepaint(_JourneyTrackPainter oldDelegate) =>
      fraction != oldDelegate.fraction || direction != oldDelegate.direction;
}

TextStyle _numberStyle(BuildContext context, double size) => FontManager.style(
  KokTypeRole.metric,
  isArabic: context.locale.languageCode == 'ar',
).copyWith(fontSize: size, height: 1.12, letterSpacing: -0.5);

/// Keeps a five-character weight such as `112.5` inside a narrow column
/// without clipping, while preserving the reference size for typical values.
double _heroSize(String? value, {required bool tight}) {
  final base = switch (value?.length ?? 0) {
    <= 3 => 42.0,
    4 => 38.0,
    _ => 34.0,
  };
  return tight ? base * 0.85 : base;
}

_WeightParts _parts(BuildContext context, int grams, ProfileWeightUnit unit) {
  final pounds = unit == ProfileWeightUnit.pounds;
  return (
    value: profileNumber(
      context,
      grams / (pounds ? 453.59237 : 1000),
      decimals: 2,
    ),
    unit: context.tr(
      pounds ? LocaleKeys.weight_ruler_lb : LocaleKeys.weight_ruler_kg,
    ),
  );
}

/// Progress comes only from a stored baseline, target, and measurement.
///
/// A goal with no baseline, a target equal to the baseline, or a missing
/// measurement has no honest position to draw, so it returns null instead of
/// inventing a percentage. The formula is direction agnostic, which supports
/// weight-loss and weight-gain goals alike.
double? _fraction({required int? baseline, required int? target, required int? current}) {
  if (baseline == null || target == null || current == null) return null;
  if (baseline == target) return null;
  return ((current - baseline) / (target - baseline)).clamp(0, 1).toDouble();
}
