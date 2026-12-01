import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/core/widgets/kok_visual_selectors.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../activity/presentation/screens/activity_editor.dart' show intensityKey;
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../logging/domain/record_category.dart';
import '../../../logging/presentation/logging_kind.dart';
import '../../../logging/presentation/logging_request.dart';
import '../../../nutrition/presentation/bloc/meal_templates_bloc.dart';
import '../../../nutrition/presentation/widgets/meal_quantity_unit_field.dart';
import '../../../profile/domain/entities/personal_profile.dart';
import '../../../weight/presentation/screens/weight_history_screen.dart' show formatWeight;
import '../../domain/health_records.dart';
import '../bloc/health_feed_bloc.dart';
import '../bloc/health_feed_event.dart';

LoggingKind loggingKind(HealthRecordType type) => switch (type) {
  HealthRecordType.meal => LoggingKind.meal,
  HealthRecordType.activity => LoggingKind.activity,
  HealthRecordType.weight => LoggingKind.weight,
};

String withUnit(BuildContext context, num value, String unitKey) => context.tr(
  LocaleKeys.weight_ruler_measurement,
  namedArgs: {
    'value': NumberFormat('#,##0.###', context.locale.toLanguageTag()).format(value),
    'unit': context.tr(unitKey),
  },
);

class HealthRecordTile extends StatelessWidget {
  const HealthRecordTile({super.key, required this.entry, this.showDate = false, this.repeatDate});

  final HealthEntry entry;
  final bool showDate;
  final DateTime? repeatDate;

  @override
  Widget build(BuildContext context) {
    final kind = loggingKind(entry.type);
    final unit = entry is WeightEntry
        ? context.select((GoalsBloc bloc) => bloc.state.profile?.preferredWeightUnit)
            ?? ProfileWeightUnit.kilograms
        : ProfileWeightUnit.kilograms;
    final wall = entry.time.wallTime;
    final locale = context.locale.toLanguageTag();
    final when = showDate ? DateFormat.MMMd(locale).add_jm().format(wall)
        : TimeOfDay.fromDateTime(wall).format(context);
    final category = _category(context);
    return KokRecordListItem(
      title: _title(context),
      detail: category == null ? when : context.tr(
        LocaleKeys.record_category_time,
        namedArgs: {'category': category, 'time': when},
      ),
      icon: switch (entry) {
        MealEntry(:final meal) => KokMealTypeSelector.categoryFor(meal.draft.category.id)?.icon
            ?? KokSelectionCategory.fallbackIcon,
        ActivityEntry(:final activity) => KokActivityPicker.categoryFor(activity.draft.category.id)?.icon
            ?? KokSelectionCategory.fallbackIcon,
        WeightEntry() => kind.icon,
      },
      tone: kind.tone,
      value: switch (entry) {
        MealEntry(:final meal) => meal.draft.calories == null
            ? context.tr(LocaleKeys.radial_unknown)
            : withUnit(context, meal.draft.calories!, LocaleKeys.radial_kcal),
        ActivityEntry(:final activity) =>
          withUnit(context, activity.draft.durationMinutes, LocaleKeys.radial_minutes),
        WeightEntry(:final weight) => formatWeight(context, weight.draft.grams, unit),
      },
      onTap: () => _showDetails(context, kind, unit),
    );
  }

  String _title(BuildContext context) => switch (entry) {
    MealEntry(:final meal) => meal.draft.name,
    ActivityEntry(:final activity) => activity.draft.name,
    WeightEntry() => context.tr(LocaleKeys.log_weight),
  };

  String? _category(BuildContext context) {
    final (RecordCategory? category, List<KokSelectionCategory> defaults) = switch (entry) {
      MealEntry(:final meal) => (meal.draft.category, KokMealTypeSelector.defaults),
      ActivityEntry(:final activity) => (activity.draft.category, KokActivityPicker.defaults),
      WeightEntry() => (null, const <KokSelectionCategory>[]),
    };
    return defaults.where((item) => item.id == category?.id).firstOrNull?.labelOf(context)
        ?? category?.label;
  }

  List<(String, String)> _details(BuildContext context, ProfileWeightUnit unit) {
    final value = entry;
    final locale = context.locale.toLanguageTag();
    final category = _category(context);
    final details = <(String, String)>[
      (LocaleKeys.record_occurred, DateFormat.yMMMd(locale).add_jm().format(value.time.wallTime)),
      if (category != null) (LocaleKeys.log_category_name, category),
    ];
    switch (value) {
      case MealEntry(:final meal):
        final d = meal.draft;
        details.addAll([
          (LocaleKeys.radial_calories, d.calories == null
              ? context.tr(LocaleKeys.radial_unknown) : withUnit(context, d.calories!, LocaleKeys.radial_kcal)),
          if (d.proteinMilligrams case final mg?)
            (LocaleKeys.log_protein, _number(context, mg / 1000)),
          if (d.carbohydrateMilligrams case final mg?)
            (LocaleKeys.log_carbohydrate, _number(context, mg / 1000)),
          if (d.fatMilligrams case final mg?) (LocaleKeys.log_fat, _number(context, mg / 1000)),
          if (d.quantityMillis case final quantity?)
            (LocaleKeys.log_quantity, context.tr(
              LocaleKeys.weight_ruler_measurement,
              namedArgs: {
                'value': _number(context, quantity / 1000),
                'unit': mealQuantityUnitLabel(context, d.quantityUnit!),
              },
            )),
          if (d.priceMillis case final price?)
            (LocaleKeys.log_price, '${_number(context, price / 1000)} ${d.currency}'),
          if (d.note case final note?) (LocaleKeys.record_note, note),
        ]);
      case ActivityEntry(:final activity):
        final d = activity.draft;
        details.addAll([
          (LocaleKeys.radial_duration, withUnit(context, d.durationMinutes, LocaleKeys.radial_minutes)),
          (LocaleKeys.log_burned, d.caloriesBurned == null ? context.tr(LocaleKeys.radial_unknown)
              : withUnit(context, d.caloriesBurned!, LocaleKeys.radial_kcal)),
          if (d.distanceMetres case final metres?) (LocaleKeys.log_distance, _number(context, metres / 1000)),
          if (d.intensity case final intensity?) (LocaleKeys.log_intensity, context.tr(intensityKey(intensity))),
          if (d.note case final note?) (LocaleKeys.record_note, note),
        ]);
      case WeightEntry(:final weight):
        details.addAll([
          (LocaleKeys.log_weight, formatWeight(context, weight.draft.grams, unit)),
          if (weight.draft.note case final note?) (LocaleKeys.record_note, note),
        ]);
    }
    return details;
  }

  String _number(BuildContext context, num value) =>
      NumberFormat('#,##0.###', context.locale.toLanguageTag()).format(value);

  Future<void> _showDetails(BuildContext context, LoggingKind kind, ProfileWeightUnit unit) async {
    final bloc = context.read<HealthFeedBloc>();
    final action = await KokDialog.show<_RecordAction>(
      context,
      title: _title(context),
      body: (dialog) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: KokSpace.s12,
        children: [
          for (final (label, value) in _details(dialog, unit))
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dialog.tr(label), style: Theme.of(dialog).textTheme.labelMedium),
                Text(value),
              ],
            ),
        ],
      ),
      actions: (dialog) => [
        KokButton(
          label: dialog.tr(LocaleKeys.kok_close), variant: KokButtonVariant.text,
          onPressed: () => Navigator.of(dialog).pop(),
        ),
        KokButton(
          label: dialog.tr(LocaleKeys.log_delete), variant: KokButtonVariant.text,
          onPressed: bloc.state.deleting ? null
              : () => Navigator.of(dialog).pop(_RecordAction.delete),
        ),
        if (repeatDate != null && entry is! WeightEntry)
          KokButton(
            label: dialog.tr(LocaleKeys.journal_repeat), variant: KokButtonVariant.outlined,
            onPressed: () => Navigator.of(dialog).pop(_RecordAction.repeat),
          ),
        if (entry is MealEntry)
          KokButton(
            label: dialog.tr(LocaleKeys.template_save_favorite), variant: KokButtonVariant.text,
            onPressed: () => Navigator.of(dialog).pop(_RecordAction.favorite),
          ),
        KokButton(
          label: dialog.tr(LocaleKeys.log_edit),
          onPressed: () => Navigator.of(dialog).pop(_RecordAction.edit),
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    if (action == _RecordAction.repeat) {
      final request = switch (entry) {
        MealEntry(:final meal) => LoggingRequest(date: repeatDate, mealSeed: meal.draft),
        ActivityEntry(:final activity) => LoggingRequest(date: repeatDate, activitySeed: activity.draft),
        WeightEntry() => null,
      };
      if (request != null) context.push(kind.path, extra: request);
      return;
    }
    if (action == _RecordAction.favorite) {
      if (entry case MealEntry(:final meal)) {
        context.read<MealTemplatesBloc>().add(MealTemplateSavedFromMeal(meal));
      }
      return;
    }
    if (action == _RecordAction.edit) {
      context.push(kind.path, extra: LoggingRequest(id: entry.id));
      return;
    }
    final confirmed = await KokDialog.show<bool>(
      context,
      title: context.tr(LocaleKeys.log_delete),
      body: (dialog) => Text(dialog.tr(LocaleKeys.log_delete_question)),
      actions: (dialog) => [
        KokButton(
          label: dialog.tr(LocaleKeys.kok_close), variant: KokButtonVariant.text,
          onPressed: () => Navigator.of(dialog).pop(false),
        ),
        KokButton(
          label: dialog.tr(LocaleKeys.log_delete),
          onPressed: () => Navigator.of(dialog).pop(true),
        ),
      ],
    );
    if (confirmed == true && context.mounted) bloc.add(FeedRecordDeleted(entry));
  }
}

enum _RecordAction { edit, delete, favorite, repeat }
