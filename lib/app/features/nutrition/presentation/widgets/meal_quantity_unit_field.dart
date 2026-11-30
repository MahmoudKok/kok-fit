import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/presentation/widgets/record_wheel_sheet.dart';

const _unitLabels = {
  'g': LocaleKeys.log_unit_gram,
  'kg': LocaleKeys.log_unit_kilogram,
  'mL': LocaleKeys.log_unit_milliliter,
  'L': LocaleKeys.log_unit_liter,
  'piece': LocaleKeys.log_unit_piece,
  'serving': LocaleKeys.log_unit_serving,
  'cup': LocaleKeys.log_unit_cup,
  'tbsp': LocaleKeys.log_unit_tablespoon,
  'tsp': LocaleKeys.log_unit_teaspoon,
};

String mealQuantityUnitLabel(BuildContext context, String unit) {
  final labelKey = _unitLabels[unit];
  return labelKey == null ? unit : context.tr(labelKey);
}

class MealQuantityUnitField extends StatelessWidget {
  const MealQuantityUnitField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.enabled,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final current = value;
    final units = <String?>[
      null,
      ..._unitLabels.keys,
      if (current != null && !_unitLabels.containsKey(current)) current,
    ];
    final initialIndex = units.indexOf(current);
    final selected = await showRecordWheel<int>(
      context,
      title: context.tr(LocaleKeys.log_quantity_unit),
      initialValue: initialIndex,
      picker: (context, itemExtent, onChanged) => _MealUnitWheel(
        initialIndex: initialIndex,
        itemExtent: itemExtent,
        onChanged: onChanged,
        labels: [
          for (final unit in units)
            unit == null ? context.tr(LocaleKeys.selectors_none)
                : mealQuantityUnitLabel(context, unit),
          context.tr(LocaleKeys.log_custom_unit),
        ],
      ),
    );
    if (selected == null || !context.mounted) return;
    if (selected < units.length) {
      onChanged(units[selected]);
      return;
    }
    final custom = await _enterCustomUnit(context);
    if (custom != null && context.mounted) onChanged(custom);
  }

  Future<String?> _enterCustomUnit(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    var unit = '';
    return KokDialog.show<String>(
      context,
      title: context.tr(LocaleKeys.log_custom_unit),
      body: (context) => Form(
        key: formKey,
        child: KokInput(
          label: context.tr(LocaleKeys.log_quantity_unit),
          autofocus: true,
          onChanged: (value) => unit = value.trim(),
          validator: (value) => value == null || value.trim().isEmpty
              ? context.tr(LocaleKeys.log_unit_required)
              : null,
        ),
      ),
      actions: (context) => [
        KokButton(
          label: context.tr(LocaleKeys.selectors_cancel),
          variant: KokButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KokButton(
          label: context.tr(LocaleKeys.log_picker_done),
          onPressed: () {
            if (formKey.currentState!.validate()) Navigator.of(context).pop(unit);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = context.tr(LocaleKeys.log_quantity_unit);
    final unit = value;
    return Semantics(
      label: unit == null ? null : title,
      child: OutlinedButton(
        onPressed: enabled ? () => _pick(context) : null,
        style: OutlinedButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          minimumSize: const Size(0, KokLayout.inputHeight),
          padding: const EdgeInsetsDirectional.fromSTEB(KokSpace.s16, 0, KokSpace.s12, 0),
          animationDuration: KokMotion.durationOf(context, KokMotion.fast),
        ),
        child: Row(
          spacing: KokSpace.s8,
          children: [
            Expanded(child: Text(unit == null ? title : mealQuantityUnitLabel(context, unit))),
            const KokIcon(KokIconRole.expand, size: KokIconSize.compact),
          ],
        ),
      ),
    );
  }
}

class _MealUnitWheel extends StatefulWidget {
  const _MealUnitWheel({
    required this.initialIndex,
    required this.itemExtent,
    required this.onChanged,
    required this.labels,
  });

  final int initialIndex;
  final double itemExtent;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  @override
  State<_MealUnitWheel> createState() => _MealUnitWheelState();
}

class _MealUnitWheelState extends State<_MealUnitWheel> {
  late final _controller = FixedExtentScrollController(initialItem: widget.initialIndex);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CupertinoPicker(
    scrollController: _controller,
    itemExtent: widget.itemExtent,
    onSelectedItemChanged: widget.onChanged,
    children: [
      for (final label in widget.labels)
        Center(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
    ],
  );
}
