import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../domain/health_records.dart';
import 'health_record_tile.dart' show withUnit;

/// One compact line of recorded movement for the current day.
class DailyActivitySummary extends StatelessWidget {
  const DailyActivitySummary({
    super.key,
    required this.day,
    required this.failed,
  });

  final HealthRecords? day;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    final minutes = day?.activityMinutes;
    final muted = theme.textTheme.labelSmall?.copyWith(color: colors.mutedText);
    return KokSurfaceCard(
      variant: KokSurfaceVariant.standard,
      radius: KokRadius.r16,
      padding: const EdgeInsets.symmetric(
        horizontal: KokSpace.s16,
        vertical: KokSpace.s12,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Row(
          spacing: KokSpace.s8,
          children: [
            KokIcon(
              KokIconRole.activity,
              size: KokIconSize.compact,
              color: colors.activity,
            ),
            Text(
              context.tr(LocaleKeys.today_activity),
              style: theme.textTheme.titleSmall,
            ),
            Expanded(
              child: Text(
                _summary(context, minutes),
                style: muted,
                textAlign: TextAlign.end,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _summary(BuildContext context, int? minutes) {
    if (minutes == null) {
      return context.tr(
        failed
            ? LocaleKeys.today_unavailable
            : day == null
            ? LocaleKeys.kok_loading
            : LocaleKeys.today_activity_empty,
      );
    }
    final burn = _burned(context, day?.expenditure);
    final duration = withUnit(context, minutes, LocaleKeys.radial_minutes);
    return burn == null ? duration : '$duration · $burn';
  }

  String? _burned(BuildContext context, RecordedCalories? energy) {
    if (energy == null || energy.coverage == CalorieCoverage.noRecords) {
      return null;
    }
    final value = energy.value;
    if (value == null) return context.tr(LocaleKeys.today_burned_unknown);
    if (energy.coverage == CalorieCoverage.partial) {
      return context.tr(
        LocaleKeys.today_burned_partial,
        namedArgs: {'amount': withUnit(context, value, LocaleKeys.radial_kcal)},
      );
    }
    return withUnit(context, value, LocaleKeys.radial_kcal);
  }
}
