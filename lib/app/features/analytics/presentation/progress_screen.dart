import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_button.dart';
import '../../../../src/core/widgets/kok_overlays.dart';
import '../../../../src/core/widgets/kok_progress.dart';
import '../../../../src/core/widgets/kok_selection.dart';
import '../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../src/core/widgets/kok_visual_selectors.dart';
import '../../../../src/resources/icons/kok_icons.dart';
import '../../../../src/resources/theme/color_provider.dart';
import '../../../../src/resources/theme/font_manager.dart';
import '../../../../src/resources/theme/kok_tokens.dart';
import '../../goals/presentation/bloc/goals_bloc.dart';
import '../../logging/domain/record_time.dart';
import '../../profile/domain/entities/personal_profile.dart';
import '../../profile/presentation/widgets/profile_format.dart';
import '../../weight/domain/weight_trends.dart';
import '../domain/analytics_feed.dart';
import '../domain/analytics_period.dart';
import '../domain/health_analytics.dart';
import 'bloc/progress_bloc.dart';
import 'widgets/period_chart.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.feed});

  final AnalyticsFeed feed;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProgressBloc(feed, AnalyticsPeriod.containing(
      AnalyticsPeriodKind.week, DateTime.now(),
      firstWeekday: MaterialLocalizations.of(context).firstDayOfWeekIndex,
    )),
    child: const _ProgressContent(),
  );
}

class _ProgressContent extends StatefulWidget {
  const _ProgressContent();

  @override
  State<_ProgressContent> createState() => _ProgressContentState();
}

class _ProgressContentState extends State<_ProgressContent> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final bloc = context.read<ProgressBloc>();
    final period = bloc.state.period;
    if (period.firstWeekday == firstWeekday) return;

    final now = DateTime.now();
    final anchor = period.kind == AnalyticsPeriodKind.week && period.contains(calendarDate(now))
        ? now : period.start;
    final updated = period.kind == AnalyticsPeriodKind.custom
        ? AnalyticsPeriod.custom(period.start, period.end, firstWeekday: firstWeekday)
        : AnalyticsPeriod.containing(period.kind, anchor, firstWeekday: firstWeekday);
    bloc.add(ProgressPeriodChanged(updated));
  }

  Future<void> _pick(
    BuildContext context, AnalyticsPeriod period, AnalyticsPeriodKind kind,
  ) async {
    final bloc = context.read<ProgressBloc>();
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex;
    final start = DateTime(period.start.year, period.start.month, period.start.day);
    final end = DateTime(period.end.year, period.end.month, period.end.day);
    if (kind == AnalyticsPeriodKind.custom) {
      final range = await KokDialog.showDateRange(
        context, initialRange: DateTimeRange(start: start, end: end),
      );
      if (range != null && context.mounted) {
        bloc.add(ProgressPeriodChanged(AnalyticsPeriod.custom(
          range.start, range.end, firstWeekday: firstWeekday,
        )));
      }
    } else {
      final date = await showDatePicker(
        context: context, firstDate: DateTime(1), lastDate: DateTime(9999, 12, 31),
        initialDate: start,
      );
      if (date != null && context.mounted) {
        bloc.add(ProgressPeriodChanged(AnalyticsPeriod.containing(kind, date,
          firstWeekday: firstWeekday)));
      }
    }
  }

  AnalyticsPeriod? _move(AnalyticsPeriod period, int direction) {
    try {
      return period.move(direction);
    } on RecordFailure {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<ProgressBloc, ProgressState>(
    builder: (context, state) {
      final bloc = context.read<ProgressBloc>();
      final period = state.period;
      final data = state.data;
      final section = state.section;
      final previous = _move(period, -1);
      final next = _move(period, 1);
      final unit = context.select(
        (GoalsBloc bloc) => bloc.state.profile?.preferredWeightUnit,
      ) ?? ProfileWeightUnit.kilograms;
      final locale = context.locale.toLanguageTag();
      final date = DateFormat.yMMMd(locale);
      final dateLabel = period.days == 1 ? date.format(period.start)
          : context.tr(LocaleKeys.progress_date_range, namedArgs: {
              'start': date.format(period.start), 'end': date.format(period.end),
            });
      final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex;
      return SafeArea(
        bottom: false,
        child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(KokLayout.screenPadding),
            children: [
              KokSectionHeader(title: context.tr(LocaleKeys.nav_progress)),
              const SizedBox(height: KokSpace.s12),
              Wrap(spacing: KokSpace.s8, runSpacing: KokSpace.s4, children: [
                for (final (kind, key) in _periods)
                  KokSelectionChip(
                    label: context.tr(key), selected: period.kind == kind,
                    allowDeselect: false,
                    onSelected: (_) {
                      if (kind == AnalyticsPeriodKind.custom) {
                        _pick(context, period, kind);
                      } else {
                        final now = DateTime.now();
                        final anchor = period.contains(calendarDate(now)) ? now : period.start;
                        bloc.add(ProgressPeriodChanged(AnalyticsPeriod.containing(
                          kind, anchor, firstWeekday: firstWeekday,
                        )));
                      }
                    },
                  ),
              ]),
              Row(children: [
                IconButton(icon: const KokIcon(KokIconRole.back),
                  tooltip: context.tr(LocaleKeys.progress_previous_period),
                  onPressed: previous == null ? null : () => bloc.add(ProgressPeriodChanged(previous))),
                Expanded(child: KokButton(label: dateLabel, icon: KokIconRole.calendar,
                  variant: KokButtonVariant.text, onPressed: () => _pick(context, period, period.kind))),
                IconButton(icon: const KokIcon(KokIconRole.forward),
                  tooltip: context.tr(LocaleKeys.progress_next_period),
                  onPressed: next == null ? null : () => bloc.add(ProgressPeriodChanged(next))),
              ]),
              const SizedBox(height: KokSpace.s12),
              if (state.failed) ...[
                Text(context.tr(LocaleKeys.progress_failed)),
                KokButton(label: context.tr(LocaleKeys.log_retry),
                  onPressed: () => bloc.add(ProgressPeriodChanged(period))),
              ] else if (data == null)
                Center(child: KokProgress.circular(label: context.tr(LocaleKeys.kok_loading)))
              else ...[
                _Overview(data: data, unit: unit),
                const SizedBox(height: KokSpace.s16),
                Wrap(spacing: KokSpace.s8, runSpacing: KokSpace.s4, children: [
                  for (final (value, key, icon) in _sections)
                    KokSelectionChip(label: context.tr(key), icon: icon, selected: section == value,
                      allowDeselect: false,
                      onSelected: (_) => bloc.add(ProgressSectionChanged(value))),
                ]),
                const SizedBox(height: KokSpace.s12),
                switch (section) {
                  ProgressSection.weight => _WeightSection(data: data, unit: unit),
                  ProgressSection.nutrition => _NutritionSection(data: data),
                  ProgressSection.activity => _ActivitySection(data: data),
                  ProgressSection.expenses => _ExpenseSection(data: data),
                },
              ],
            ],
          ),
        )),
      );
    },
  );
}

const _periods = [
  (AnalyticsPeriodKind.day, LocaleKeys.progress_day),
  (AnalyticsPeriodKind.week, LocaleKeys.progress_week),
  (AnalyticsPeriodKind.month, LocaleKeys.progress_month),
  (AnalyticsPeriodKind.custom, LocaleKeys.progress_custom),
];

const _sections = [
  (ProgressSection.weight, LocaleKeys.log_weight, KokIconRole.weight),
  (ProgressSection.nutrition, LocaleKeys.progress_nutrition, KokIconRole.nutrition),
  (ProgressSection.activity, LocaleKeys.today_activity, KokIconRole.activity),
  (ProgressSection.expenses, LocaleKeys.progress_expenses, KokIconRole.category),
];

String _amount(BuildContext context, num? value, String unit, {int decimals = 0}) =>
    value == null ? context.tr(LocaleKeys.radial_unknown)
        : context.tr(LocaleKeys.weight_ruler_measurement, namedArgs: {
            'value': profileNumber(context, value, decimals: decimals), 'unit': unit,
          });

String _weight(BuildContext context, num grams, ProfileWeightUnit unit) =>
    _amount(context, grams / (unit == ProfileWeightUnit.pounds ? 453.59237 : 1000),
      context.tr(unit == ProfileWeightUnit.pounds ? LocaleKeys.weight_ruler_lb : LocaleKeys.weight_ruler_kg),
      decimals: 2);

String _kcal(BuildContext context, num? value) =>
    _amount(context, value, context.tr(LocaleKeys.radial_kcal), decimals: 1);

String _minutes(BuildContext context, num? value) =>
    _amount(context, value, context.tr(LocaleKeys.radial_minutes));

String _coverage(BuildContext context, KnownTotal total) => context.tr(
  LocaleKeys.progress_record_coverage, namedArgs: {
    'known': profileNumber(context, total.knownRecords),
    'total': profileNumber(context, total.records),
  },
);

int _offset(AnalyticsPeriod period, String date) =>
    parseCalendarDate(date)!.difference(period.start).inDays;

class _Overview extends StatelessWidget {
  const _Overview({required this.data, required this.unit});
  final AnalyticsSnapshot data;
  final ProfileWeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final health = data.health;
    final change = data.weight.change;
    return KokSurfaceCard(
      variant: KokSurfaceVariant.tonal,
      child: _Metrics([
        (context.tr(LocaleKeys.today_logged_calories),
          _kcal(context, health.nutrition.calories.value), _coverage(context, health.nutrition.calories)),
        (context.tr(LocaleKeys.progress_weight_change),
          change == null ? '—' : _weight(context, change, unit), null),
        (context.tr(LocaleKeys.today_activity),
          _minutes(context, health.activity.total.count == 0 ? null : health.activity.total.minutes), null),
        (context.tr(LocaleKeys.progress_expenses),
          health.expenses.isEmpty ? '—' : health.expenses.map((value) =>
            _amount(context, value.totalMillis / 1000, value.currency, decimals: 3)).join(' · '), null),
      ]),
    );
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics(this.values);

  final List<(String, String, String?)> values;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final twoColumns = constraints.maxWidth >= 280 && MediaQuery.textScalerOf(context).scale(14) <= 23;
    final width = twoColumns ? (constraints.maxWidth - KokSpace.s12) / 2 : constraints.maxWidth;
    final theme = Theme.of(context);
    return Wrap(spacing: KokSpace.s12, runSpacing: KokSpace.s12, children: [
      for (final (label, value, caption) in values)
        SizedBox(width: width, child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, spacing: KokSpace.s4,
          children: [
            Text(label, style: theme.textTheme.labelMedium),
            Text(value, style: FontManager.style(KokTypeRole.metric,
              isArabic: context.locale.languageCode == 'ar').copyWith(
                fontSize: 20, color: theme.colorScheme.onSurface,
              )),
            if (caption != null) Text(caption, style: theme.textTheme.bodySmall),
          ],
        )),
    ]);
  });
}

class _WeightSection extends StatelessWidget {
  const _WeightSection({required this.data, required this.unit});
  final AnalyticsSnapshot data;
  final ProfileWeightUnit unit;

  @override
  Widget build(BuildContext context) {
    final weight = data.weight;
    final period = data.period;
    final colors = KokColors.of(context);
    final goal = weight.goal;
    final status = switch (goal.status) {
      WeightGoalStatus.reached => LocaleKeys.progress_goal_reached,
      WeightGoalStatus.exceeded => LocaleKeys.progress_goal_exceeded,
      _ => null,
    };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s12, children: [
      KokSectionHeader(title: context.tr(LocaleKeys.today_latest_weight)),
      Text(profileWeight(context, weight.latest, unit), style: Theme.of(context).textTheme.displaySmall),
      KokSurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PeriodChart(
          period: period, color: colors.weightActual, bars: false,
          axisLabel: (value) => _weight(context, value, unit),
          references: [
            if (goal.target case final target?) (start: 0, end: period.days - 1, value: target.toDouble()),
          ],
          samples: [
            for (final point in weight.days)
              (day: _offset(period, point.date), value: point.grams.toDouble(), trend: point.averageGrams,
                description: context.tr(LocaleKeys.progress_weight_sample, namedArgs: {
                  'date': profileDate(context, point.date), 'actual': _weight(context, point.grams, unit),
                  'average': _weight(context, point.averageGrams, unit),
                  'days': profileNumber(context, point.contributingDays),
                })),
          ],
        ),
        Text(context.tr(LocaleKeys.progress_weight_series)),
        if (goal.target != null) Text(context.tr(LocaleKeys.goal_weight_target_value,
          namedArgs: {'amount': profileWeight(context, goal.target, unit)})),
      ])),
      _Metrics([
        (context.tr(LocaleKeys.progress_period_start), profileWeight(context, weight.starting, unit), null),
        (context.tr(LocaleKeys.goal_target_weight), profileWeight(context, goal.target, unit),
          status == null ? null : context.tr(status)),
        (context.tr(LocaleKeys.progress_weight_change), profileWeight(context, weight.change, unit),
          weight.percentChange == null ? null
              : NumberFormat.percentPattern(context.locale.toLanguageTag())
                  .format(weight.percentChange! / 100)),
        (context.tr(LocaleKeys.progress_weekly_rate),
          weight.gramsPerWeek == null ? '—' : _weight(context, weight.gramsPerWeek!, unit), null),
        (context.tr(LocaleKeys.progress_lowest), profileWeight(context, weight.lowest, unit), null),
        (context.tr(LocaleKeys.progress_highest), profileWeight(context, weight.highest, unit), null),
        if (goal.target != null) ...[
          (context.tr(LocaleKeys.goal_baseline), profileWeight(context, goal.baseline, unit), null),
          (context.tr(LocaleKeys.goal_distance), profileWeight(context, goal.remaining, unit),
            goal.fraction == null ? null
                : NumberFormat.percentPattern(context.locale.toLanguageTag()).format(goal.fraction!)),
        ],
      ]),
      if (weight.days.isEmpty && goal.target != null)
        Text(context.tr(LocaleKeys.progress_no_samples)),
      if (weight.days.length == 1) Text(context.tr(LocaleKeys.progress_more_weights)),
    ]);
  }
}

class _NutritionSection extends StatelessWidget {
  const _NutritionSection({required this.data});
  final AnalyticsSnapshot data;

  List<ChartReference> _targetSegments() {
    final period = data.period;
    final dates = {
      period.range.start,
      for (final revision in data.goals)
        if (period.contains(revision.effectiveDate)) revision.effectiveDate,
    }.toList()..sort();
    return [
      for (var index = 0; index < dates.length; index++)
        if (effectiveGoal(data.goals, dates[index])?.dailyCalorieTarget case final target?)
          (start: _offset(period, dates[index]),
            end: index + 1 == dates.length ? period.days - 1 : _offset(period, dates[index + 1]) - 1,
            value: target.toDouble()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final nutrition = data.health.nutrition;
    final targets = _targetSegments();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s12, children: [
      KokSectionHeader(title: context.tr(LocaleKeys.today_logged_calories)),
      KokSurfaceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PeriodChart(
          period: data.period, color: KokColors.of(context).nutrition, bars: true, references: targets,
          axisLabel: (value) => _kcal(context, value),
          samples: [
            for (final day in nutrition.days)
              (day: _offset(data.period, day.date), value: day.calories.value?.toDouble(), trend: null,
                description: [
                  profileDate(context, day.date), _kcal(context, day.calories.value),
                  if (day.target case final target?)
                    context.tr(LocaleKeys.goal_calorie_target_value, namedArgs: {'amount': _kcal(context, target)}),
                  _coverage(context, day.calories),
                ].join(' · ')),
          ],
        ),
        if (targets.isNotEmpty) Text(context.tr(LocaleKeys.progress_historical_target)),
      ])),
      _Metrics([
        (context.tr(LocaleKeys.progress_average_intake), _kcal(context, nutrition.averageKnownDailyIntake),
          context.tr(LocaleKeys.progress_day_coverage, namedArgs: {
            'known': profileNumber(context, nutrition.calorieDays),
            'recorded': profileNumber(context, nutrition.recordedDays),
            'total': profileNumber(context, data.period.days),
          })),
        (context.tr(LocaleKeys.progress_meals), profileNumber(context, nutrition.mealCount), null),
        for (final (key, total) in [
          (LocaleKeys.log_protein, nutrition.protein), (LocaleKeys.log_carbohydrate, nutrition.carbohydrates),
          (LocaleKeys.log_fat, nutrition.fat),
        ])
          (context.tr(key), _amount(context, total.value == null ? null : total.value! / 1000,
            context.tr(LocaleKeys.progress_gram), decimals: 3), _coverage(context, total)),
      ]),
      _CategoryBreakdown(values: nutrition.mealTypes, amount: (value) => profileNumber(context, value)),
    ]);
  }
}

class _ActivitySection extends StatelessWidget {
  const _ActivitySection({required this.data});
  final AnalyticsSnapshot data;

  @override
  Widget build(BuildContext context) {
    final activity = data.health.activity;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s12, children: [
      KokSectionHeader(title: context.tr(LocaleKeys.today_activity)),
      _Metrics([
        (context.tr(LocaleKeys.radial_duration),
          _minutes(context, activity.total.count == 0 ? null : activity.total.minutes), null),
        (context.tr(LocaleKeys.log_burned), _kcal(context, activity.total.expenditure.value),
          _coverage(context, activity.total.expenditure)),
        (context.tr(LocaleKeys.progress_activity_count), profileNumber(context, activity.total.count), null),
        (context.tr(LocaleKeys.progress_active_days), profileNumber(context, activity.activeDays), null),
      ]),
      KokSurfaceCard(child: PeriodChart(
        period: data.period, color: KokColors.of(context).activity, bars: true,
        axisLabel: (value) => _minutes(context, value),
        samples: [
          for (final day in activity.days)
            (day: _offset(data.period, day.date), value: day.minutes.toDouble(), trend: null,
              description: '${profileDate(context, day.date)} · ${_minutes(context, day.minutes)}'),
        ],
      )),
      _CategoryBreakdown(values: activity.types, activities: true,
        amount: (value) => profileNumber(context, value)),
    ]);
  }
}

class _ExpenseSection extends StatelessWidget {
  const _ExpenseSection({required this.data});
  final AnalyticsSnapshot data;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s12,
    children: [
      KokSectionHeader(title: context.tr(LocaleKeys.progress_expenses)),
      if (data.health.expenses.isEmpty) Text(context.tr(LocaleKeys.progress_no_expenses)),
      for (final currency in data.health.expenses)
        KokSurfaceCard(child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s12, children: [
            _Metrics([
              (context.tr(LocaleKeys.progress_total_cost),
                _amount(context, currency.totalMillis / 1000, currency.currency, decimals: 3), null),
              (context.tr(LocaleKeys.progress_daily_cost),
                _amount(context, currency.averageRecordedDailyMillis / 1000, currency.currency, decimals: 3),
                context.tr(LocaleKeys.progress_paid_days,
                  namedArgs: {'days': profileNumber(context, currency.dailyMillis.length)})),
            ]),
            PeriodChart(
              key: ValueKey(currency.currency), period: data.period, bars: true,
              color: KokColors.of(context).nutrition,
              axisLabel: (value) => _amount(context, value / 1000, currency.currency, decimals: 3),
              samples: [
                for (final day in currency.dailyMillis.entries)
                  (day: _offset(data.period, day.key), value: day.value.toDouble(), trend: null,
                    description: '${profileDate(context, day.key)} · '
                        '${_amount(context, day.value / 1000, currency.currency, decimals: 3)}'),
              ],
            ),
            _CategoryBreakdown(values: currency.categories,
              amount: (value) => _amount(context, value / 1000, currency.currency, decimals: 3)),
          ],
        )),
    ],
  );
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.values, required this.amount, this.activities = false});
  final List<CategoryTotal> values;
  final String Function(int) amount;
  final bool activities;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      KokSectionHeader(title: context.tr(LocaleKeys.progress_categories)),
      for (final row in values)
        ListTile(
          dense: true, contentPadding: EdgeInsets.zero,
          leading: KokIcon(
            (activities ? KokActivityPicker.categoryFor(row.category.id)
                : KokMealTypeSelector.categoryFor(row.category.id))?.icon
              ?? KokSelectionCategory.fallbackIcon,
          ),
          title: Text((activities ? KokActivityPicker.categoryFor(row.category.id)
                : KokMealTypeSelector.categoryFor(row.category.id))?.labelOf(context)
              ?? row.category.label),
          subtitle: Text(amount(row.value)),
        ),
    ]);
  }
}
