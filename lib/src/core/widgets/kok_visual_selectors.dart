import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../generated/locale_keys.g.dart';
import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/kok_tokens.dart';
import 'kok_selection_tile.dart';

/// Presentation data for one category. IDs must be unique within a selector.
@immutable
class KokSelectionCategory {
  const KokSelectionCategory({
    required this.id,
    required String this._label,
    this.icon = fallbackIcon,
  }) : labelKey = null;

  const KokSelectionCategory.localized({
    required this.id,
    required String this.labelKey,
    required this.icon,
  }) : _label = null;

  static const fallbackIcon = KokIconRole.category;

  final String id;
  final String? _label;
  final String? labelKey;
  final KokIconRole icon;

  String labelOf(BuildContext context) => _label ?? context.tr(labelKey!);
}

class KokMealTypeSelector extends _KokCategorySelector {
  const KokMealTypeSelector({
    super.key,
    super.categories = defaults,
    required super.selectedId,
    required super.onChanged,
    super.onCreateCustomRequested,
    super.enabled,
    super.maxColumns,
    super.minTileWidth,
    super.horizontal,
  }) : super(groupKey: LocaleKeys.selectors_meal_type, customKey: LocaleKeys.selectors_custom_meal);

  static KokSelectionCategory? categoryFor(String id) =>
      defaults.where((category) => category.id == id).firstOrNull;

  static const defaults = [
    KokSelectionCategory.localized(
      id: 'breakfast',
      labelKey: LocaleKeys.selectors_breakfast,
      icon: KokIconRole.lightMode,
    ),
    KokSelectionCategory.localized(
      id: 'lunch',
      labelKey: LocaleKeys.selectors_lunch,
      icon: KokIconRole.nutrition,
    ),
    KokSelectionCategory.localized(
      id: 'dinner',
      labelKey: LocaleKeys.selectors_dinner,
      icon: KokIconRole.darkMode,
    ),
    KokSelectionCategory.localized(
      id: 'snack',
      labelKey: LocaleKeys.selectors_snack,
      icon: KokIconRole.snack,
    ),
    KokSelectionCategory.localized(
      id: 'drink',
      labelKey: LocaleKeys.selectors_drink,
      icon: KokIconRole.drink,
    ),
  ];
}

class KokActivityPicker extends _KokCategorySelector {
  const KokActivityPicker({
    super.key,
    super.categories = defaults,
    required super.selectedId,
    required super.onChanged,
    super.onCreateCustomRequested,
    super.enabled,
    super.maxColumns,
    super.minTileWidth,
    super.horizontal,
  }) : super(groupKey: LocaleKeys.selectors_activity_type, customKey: LocaleKeys.selectors_custom_activity);

  static KokSelectionCategory? categoryFor(String id) =>
      defaults.where((category) => category.id == id).firstOrNull;

  static const defaults = [
    KokSelectionCategory.localized(
      id: 'walking',
      labelKey: LocaleKeys.selectors_walking,
      icon: KokIconRole.walking,
    ),
    KokSelectionCategory.localized(
      id: 'running',
      labelKey: LocaleKeys.selectors_running,
      icon: KokIconRole.running,
    ),
    KokSelectionCategory.localized(
      id: 'cycling',
      labelKey: LocaleKeys.selectors_cycling,
      icon: KokIconRole.cycling,
    ),
    KokSelectionCategory.localized(
      id: 'strength',
      labelKey: LocaleKeys.selectors_strength,
      icon: KokIconRole.strength,
    ),
    KokSelectionCategory.localized(
      id: 'swimming',
      labelKey: LocaleKeys.selectors_swimming,
      icon: KokIconRole.swimming,
    ),
    KokSelectionCategory.localized(
      id: 'cardio',
      labelKey: LocaleKeys.selectors_cardio,
      icon: KokIconRole.cardio,
    ),
    KokSelectionCategory.localized(
      id: 'sports',
      labelKey: LocaleKeys.selectors_sports,
      icon: KokIconRole.sports,
    ),
  ];
}

abstract class _KokCategorySelector extends StatelessWidget {
  const _KokCategorySelector({
    super.key,
    required this.groupKey,
    required this.customKey,
    required this.categories,
    required this.selectedId,
    required this.onChanged,
    this.onCreateCustomRequested,
    this.enabled = true,
    this.maxColumns = 3,
    this.minTileWidth = 86,
    this.horizontal = false,
  }) : assert(maxColumns > 0),
       assert(minTileWidth >= KokLayout.minTarget && minTileWidth < double.infinity);

  final String groupKey;
  final String customKey;
  final List<KokSelectionCategory> categories;
  final String? selectedId;
  final ValueChanged<String> onChanged;
  final VoidCallback? onCreateCustomRequested;
  final bool enabled;
  final int maxColumns;
  final double minTileWidth;

  /// Lays the tiles out in one scrollable row instead of a wrapping grid.
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    assert(categories.map((category) => category.id).toSet().length == categories.length);
    final requestCustom = onCreateCustomRequested;

    return Semantics(
      label: context.tr(groupKey),
      child: RadioGroup<String>(
        groupValue: selectedId,
        onChanged: (id) {
          if (!enabled || id == null || id == selectedId) return;
          HapticFeedback.selectionClick();
          onChanged(id);
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            const gap = 10.0;
            final width = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;
            final scale = MediaQuery.textScalerOf(context).scale(KokSelectionTile.labelSize) /
                KokSelectionTile.labelSize;
            final minimum = minTileWidth * math.max(1.0, scale);
            final columns = horizontal
                ? 1
                : ((width + gap) / (minimum + gap)).floor().clamp(1, maxColumns);
            final tileWidth = horizontal
                ? minimum
                : (width - (columns - 1) * gap) / columns;

            final tiles = <Widget>[
              for (final category in categories)
                SizedBox(
                  key: ValueKey(category.id),
                  width: tileWidth,
                  child: KokSelectionTile(
                    value: category.id,
                    label: category.labelOf(context),
                    icon: category.icon,
                    enabled: enabled,
                  ),
                ),
              if (requestCustom != null)
                SizedBox(
                  width: tileWidth,
                  child: KokSelectionTile.action(
                    label: context.tr(LocaleKeys.selectors_custom),
                    semanticLabel: context.tr(customKey),
                    icon: KokIconRole.add,
                    onPressed: enabled ? requestCustom : null,
                  ),
                ),
            ];

            if (horizontal) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(spacing: gap, children: tiles),
              );
            }

            return Wrap(spacing: gap, runSpacing: gap, children: tiles);
          },
        ),
      ),
    );
  }
}
