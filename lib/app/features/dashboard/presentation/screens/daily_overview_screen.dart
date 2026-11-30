import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_brand_logo.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/presentation/logging_kind.dart';
import '../../../logging/presentation/widgets/quick_log_actions.dart';
import '../widgets/today_summaries.dart';

class DailyOverviewScreen extends StatelessWidget {
  const DailyOverviewScreen.today({super.key, required VoidCallback onViewJournal})
    : _isJournal = false, onViewJournal = onViewJournal;

  const DailyOverviewScreen.journal({super.key})
    : _isJournal = true, onViewJournal = null;

  final bool _isJournal;
  final VoidCallback? onViewJournal;

  static final _previewDate = DateTime(2026, 11, 30);
  static const _records = [
    (LoggingKind.activity, LocaleKeys.selectors_walking, 30, LocaleKeys.radial_minutes),
    (LoggingKind.meal, LocaleKeys.preview_chicken_tabbouleh, 750, LocaleKeys.radial_kcal),
    (LoggingKind.meal, LocaleKeys.preview_egg_sandwich, 350, LocaleKeys.radial_kcal),
    (LoggingKind.weight, LocaleKeys.preview_weight_measurement, 112, LocaleKeys.weight_ruler_kg),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.toLanguageTag();
    final heading = context.tr(
      _isJournal ? LocaleKeys.journal_heading : LocaleKeys.today_heading,
    );
    final records = _isJournal ? _records : _records.take(2);
    void open(LoggingKind kind) => context.push(kind.path);

    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(KokLayout.screenPadding),
            children: [
              Row(
                spacing: KokSpace.s12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(
                            LocaleKeys.overview_date,
                            namedArgs: {
                              'app': context.tr(LocaleKeys.app_name),
                              'date': DateFormat.MMMd(locale).format(_previewDate),
                            },
                          ),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: KokColors.of(context).mutedText,
                          ),
                        ),
                        Semantics(
                          header: true,
                          child: Text(heading, style: theme.textTheme.headlineSmall),
                        ),
                      ],
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: KokBrand.deepForest,
                      borderRadius: BorderRadius.circular(KokRadius.r12),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(KokSpace.s4),
                      child: KokBrandLogo(
                        artwork: KokBrandArtwork.symbol,
                        surfaceBrightness: Brightness.dark,
                        width: KokSpace.s40,
                      ),
                    ),
                  ),
                ],
              ),
              if (!_isJournal) ...[
                const SizedBox(height: KokSpace.s16),
                DailyCalorieHero(onAdd: () => open(LoggingKind.meal)),
              ],
              const SizedBox(height: KokSpace.s16),
              KokSectionHeader(title: context.tr(LocaleKeys.log_quick_heading)),
              const SizedBox(height: KokSpace.s8),
              QuickLogActions(onSelected: open),
              if (!_isJournal) ...[
                const SizedBox(height: KokSpace.s16),
                TodaySummaryCards(onSelected: open),
              ],
              const SizedBox(height: KokSpace.s16),
              KokSectionHeader(
                title: context.tr(
                  _isJournal ? LocaleKeys.journal_today_records : LocaleKeys.today_recent_records,
                ),
                action: onViewJournal == null
                    ? null
                    : KokButton(
                        label: context.tr(LocaleKeys.today_view_all),
                        variant: KokButtonVariant.text,
                        onPressed: onViewJournal,
                      ),
              ),
              for (final (kind, titleKey, value, unitKey) in records) ...[
                const SizedBox(height: KokSpace.s8),
                KokRecordListItem(
                  title: context.tr(titleKey),
                  icon: kind.icon,
                  tone: kind.tone,
                  detail: context.tr(LocaleKeys.nav_today),
                  value: context.tr(
                    LocaleKeys.weight_ruler_measurement,
                    namedArgs: {
                      'value': NumberFormat.decimalPatternDigits(
                        locale: locale,
                        decimalDigits: kind == LoggingKind.weight ? 1 : 0,
                      ).format(value),
                      'unit': context.tr(unitKey),
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
