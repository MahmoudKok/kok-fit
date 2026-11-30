import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_feedback.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/core/widgets/kok_weight_ruler.dart';
import '../../../../../src/localization/app_languages.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../init_app/presentation/bloc/init_app_bloc.dart';
import '../../../init_app/presentation/bloc/init_app_event.dart';
import '../../../settings/domain/entities/app_theme_mode.dart';

class WeightRulerGallery extends StatefulWidget {
  const WeightRulerGallery({super.key});

  @override
  State<WeightRulerGallery> createState() => _WeightRulerGalleryState();
}

class _WeightRulerGalleryState extends State<WeightRulerGallery> {
  static const _initial = 112.0;
  static const _previous = 112.4;
  static const _minimum = 20.0;
  static const _maximum = 300.0;
  static const _externalValue = 108.7;

  double _kilograms = _initial;
  KokWeightUnit _unit = KokWeightUnit.kilograms;
  bool _enabled = true;
  bool _saved = false;
  int _reset = 0;

  void _setValue(double kilograms) {
    setState(() {
      _kilograms = kilograms;
      _saved = false;
    });
  }

  void _restoreSample() {
    setState(() {
      _kilograms = _initial;
      _unit = KokWeightUnit.kilograms;
      _enabled = true;
      _saved = false;
      _reset++;
    });
  }

  Future<void> _toggleLanguage() async {
    final arabic = context.locale.languageCode == 'ar';
    try {
      await (arabic ? AppLanguages.english : AppLanguages.arabic).select(context);
      if (mounted) setState(() => _saved = false);
    } catch (_) {
      if (!mounted) return;
      KokFeedback.showSnackbar(
        context,
        message: context.tr(LocaleKeys.theme_preview_language_save_failed),
        kind: KokFeedbackKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final arabic = context.locale.languageCode == 'ar';
    final decimal = NumberFormat('0.0', context.locale.toLanguageTag());
    final external = context.tr(
      LocaleKeys.weight_ruler_measurement,
      namedArgs: {
        'value': decimal.format(_externalValue),
        'unit': context.tr(LocaleKeys.weight_ruler_kg),
      },
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 730;
        final phoneWidth = math.min(400.0, constraints.maxWidth);
        return Flex(
          direction: wide ? Axis.horizontal : Axis.vertical,
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KokSpace.s24,
          children: [
            SizedBox(
              width: phoneWidth,
              child: KokWeightRuler(
                key: ValueKey(_reset),
                kilograms: _kilograms,
                previousKilograms: _previous,
                minimumKilograms: _minimum,
                maximumKilograms: _maximum,
                enabled: _enabled,
                unit: _unit,
                onChanged: _setValue,
                onUnitChanged: (unit) => setState(() {
                  _unit = unit;
                  _saved = false;
                }),
                onSave: (_) => setState(() => _saved = true),
                feedback: _saved ? context.tr(LocaleKeys.weight_ruler_saved) : null,
                header: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: KokSpace.s12,
                  children: [
                    Flexible(
                      child: Text(context.tr(LocaleKeys.app_name), style: theme.textTheme.labelLarge),
                    ),
                    KokIconButton(
                      icon: isDark ? KokIconRole.lightMode : KokIconRole.darkMode,
                      label: context.tr(
                        isDark ? LocaleKeys.weight_ruler_light : LocaleKeys.weight_ruler_dark,
                      ),
                      outlined: true,
                      onPressed: () => context.read<InitAppBloc>().add(
                        InitAppThemeModeChanged(isDark ? AppThemeMode.light : AppThemeMode.dark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: wide ? constraints.maxWidth - phoneWidth - KokSpace.s24 : phoneWidth,
              child: KokSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: KokSpace.s12,
                  children: [
                    KokSectionHeader(
                      title: context.tr(LocaleKeys.weight_ruler_preview),
                      description: context.tr(LocaleKeys.weight_ruler_preview_help),
                    ),
                    Wrap(
                      spacing: KokSpace.s8,
                      runSpacing: KokSpace.s8,
                      children: [
                        KokButton(
                          label: context.tr(
                            arabic
                                ? LocaleKeys.theme_preview_language_english
                                : LocaleKeys.theme_preview_language_arabic,
                          ),
                          variant: KokButtonVariant.outlined,
                          onPressed: _toggleLanguage,
                        ),
                        KokButton(
                          label: context.tr(
                            LocaleKeys.weight_ruler_external,
                            namedArgs: {'measurement': external},
                          ),
                          variant: KokButtonVariant.outlined,
                          onPressed: () => _setValue(_externalValue),
                        ),
                        KokButton(
                          label: context.tr(LocaleKeys.weight_ruler_minimum),
                          variant: KokButtonVariant.outlined,
                          onPressed: () => _setValue(_minimum),
                        ),
                        KokButton(
                          label: context.tr(LocaleKeys.weight_ruler_maximum),
                          variant: KokButtonVariant.outlined,
                          onPressed: () => _setValue(_maximum),
                        ),
                        KokButton(
                          label: context.tr(LocaleKeys.gallery_reset),
                          variant: KokButtonVariant.text,
                          onPressed: _restoreSample,
                        ),
                      ],
                    ),
                    KokSwitch(
                      label: context.tr(LocaleKeys.theme_preview_state_disabled),
                      value: !_enabled,
                      onChanged: (disabled) => setState(() {
                        _enabled = !disabled;
                        _saved = false;
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
