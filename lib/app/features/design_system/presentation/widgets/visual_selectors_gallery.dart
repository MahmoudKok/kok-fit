import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/core/widgets/kok_visual_selectors.dart';
import '../../../../../src/localization/app_languages.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';

class VisualSelectorsGallery extends StatelessWidget {
  const VisualSelectorsGallery({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      final scale = MediaQuery.textScalerOf(context).scale(13) / 13;
      const gap = KokSpace.s20;
      final wide = width >= 700 * math.max(1.0, scale);
      final panelWidth = wide ? (width - gap) / 2 : math.min(width, 480.0);
      final padding = width < 400 ? KokSpace.s16 : KokSpace.s20;

      return Wrap(
        alignment: WrapAlignment.center,
        spacing: gap,
        runSpacing: gap,
        children: [
          SizedBox(width: panelWidth, child: _SelectorSample(meal: true, padding: padding)),
          SizedBox(width: panelWidth, child: _SelectorSample(meal: false, padding: padding)),
        ],
      );
    },
  );
}

class _SelectorSample extends StatefulWidget {
  const _SelectorSample({required this.meal, required this.padding});

  final bool meal;
  final double padding;

  @override
  State<_SelectorSample> createState() => _SelectorSampleState();
}

class _SelectorSampleState extends State<_SelectorSample> {
  late final _categories = [
    ...(widget.meal ? KokMealTypeSelector.defaults : KokActivityPicker.defaults),
  ];
  late String? _selectedId = widget.meal ? 'lunch' : 'walking';
  bool _enabled = true;
  bool _creating = false;
  int _nextCustomId = 1;

  void _setSelected(String? id) => setState(() => _selectedId = id);

  void _addCategory(String name) {
    setState(() {
      final category = KokSelectionCategory(id: 'custom-${_nextCustomId++}', label: name);
      _categories.add(category);
      _selectedId = category.id;
    });
  }

  void _showLongLabel() {
    final name = context.tr(
      widget.meal ? LocaleKeys.selectors_long_meal : LocaleKeys.selectors_long_activity,
    );
    for (final category in _categories) {
      if (category.labelOf(context).toLowerCase() == name.toLowerCase()) {
        _setSelected(category.id);
        return;
      }
    }
    _addCategory(name);
  }

  Future<void> _createCustom() async {
    if (_creating) return;
    _creating = true;
    try {
      const loader = RootBundleAssetLoader();
      final translations = await Future.wait(
        AppLanguages.supportedLocales.map((locale) => loader.load('assets/i18n', locale)),
      );
      if (!mounted) return;

      final existingNames = <String>{};
      for (final category in _categories) {
        final key = category.labelKey;
        if (key == null) {
          existingNames.add(category.labelOf(context).toLowerCase());
          continue;
        }
        for (final bundle in translations) {
          final label = bundle?[key];
          if (label is String) existingNames.add(label.toLowerCase());
        }
      }

      final form = GlobalKey<FormState>();
      var draft = '';
      var confirmed = false;
      void submit(BuildContext dialogContext) {
        if (confirmed || form.currentState?.validate() != true) return;
        confirmed = true;
        Navigator.of(dialogContext).pop(draft.trim());
      }

      final name = await KokDialog.show<String>(
        context,
        title: context.tr(
          widget.meal ? LocaleKeys.selectors_custom_meal : LocaleKeys.selectors_custom_activity,
        ),
        body: (dialogContext) => Form(
          key: form,
          child: KokInput(
            label: dialogContext.tr(LocaleKeys.selectors_name),
            helperText: dialogContext.tr(LocaleKeys.selectors_name_help),
            autofocus: true,
            inputFormatters: [LengthLimitingTextInputFormatter(40)],
            onChanged: (value) => draft = value,
            onSubmitted: (_) => submit(dialogContext),
            validator: (value) {
              final name = (value ?? '').trim();
              if (name.isEmpty) return dialogContext.tr(LocaleKeys.selectors_empty);
              if (existingNames.contains(name.toLowerCase())) {
                return dialogContext.tr(LocaleKeys.selectors_duplicate);
              }
              return null;
            },
          ),
        ),
        actions: (dialogContext) => [
          KokButton(
            label: dialogContext.tr(LocaleKeys.selectors_cancel),
            variant: KokButtonVariant.outlined,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
          KokButton(
            label: dialogContext.tr(LocaleKeys.identity_icon_add),
            onPressed: () => submit(dialogContext),
          ),
        ],
      );
      if (mounted && name != null) _addCategory(name);
    } finally {
      _creating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal;
    final selection = _categories.where((category) => category.id == _selectedId).firstOrNull;
    return KokSurfaceCard(
      padding: EdgeInsets.all(widget.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s16,
        children: [
          KokSectionHeader(
            title: context.tr(meal ? LocaleKeys.selectors_meal_title : LocaleKeys.selectors_activity_title),
            description: context.tr(meal ? LocaleKeys.selectors_meal_help : LocaleKeys.selectors_activity_help),
          ),
          if (meal)
            KokMealTypeSelector(
              categories: _categories,
              selectedId: _selectedId,
              onChanged: _setSelected,
              onCreateCustomRequested: _createCustom,
              enabled: _enabled,
            )
          else
            KokActivityPicker(
              categories: _categories,
              selectedId: _selectedId,
              onChanged: _setSelected,
              onCreateCustomRequested: _createCustom,
              enabled: _enabled,
            ),
          _SelectionSummary(category: selection),
          Wrap(
            spacing: KokSpace.s8,
            runSpacing: KokSpace.s8,
            children: [
              KokButton(
                label: context.tr(_enabled ? LocaleKeys.selectors_disable : LocaleKeys.selectors_enable),
                variant: KokButtonVariant.outlined,
                onPressed: () => setState(() => _enabled = !_enabled),
              ),
              KokButton(
                label: context.tr(LocaleKeys.selectors_external),
                variant: KokButtonVariant.outlined,
                onPressed: () => _setSelected(
                  _selectedId == _categories.first.id ? _categories[1].id : _categories.first.id,
                ),
              ),
              KokButton(
                label: context.tr(LocaleKeys.selectors_reset),
                variant: KokButtonVariant.outlined,
                onPressed: () => _setSelected(null),
              ),
              KokButton(
                label: context.tr(LocaleKeys.selectors_long_label),
                variant: KokButtonVariant.text,
                onPressed: _enabled ? _showLongLabel : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SelectionSummary extends StatelessWidget {
  const _SelectionSummary({required this.category});

  final KokSelectionCategory? category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(KokRadius.r16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(KokSpace.s12),
          child: Row(
            spacing: KokSpace.s8,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(KokRadius.r12),
                ),
                child: KokIcon(
                  category?.icon ?? KokIconRole.category,
                  color: scheme.onPrimary,
                  size: KokIconSize.compact,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(LocaleKeys.theme_preview_state_selected),
                      style: theme.textTheme.labelSmall?.copyWith(color: KokColors.of(context).mutedText),
                    ),
                    Text(
                      category?.labelOf(context) ?? context.tr(LocaleKeys.selectors_none),
                      style: theme.textTheme.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
