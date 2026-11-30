import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import 'identity_gallery.dart';

class FoundationsGallery extends StatelessWidget {
  const FoundationsGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = KokColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Section(
          title: LocaleKeys.identity_title,
          child: IdentityGallery(),
        ),
        _Section(
          title: LocaleKeys.theme_preview_sections_palette,
          child: _Swatches([
            (LocaleKeys.theme_preview_brand_forest, KokBrand.deepForest),
            (LocaleKeys.theme_preview_brand_sage, KokBrand.botanicalSage),
            (LocaleKeys.theme_preview_brand_pistachio, KokBrand.softPistachio),
            (LocaleKeys.theme_preview_brand_ivory, KokBrand.warmIvory),
            (LocaleKeys.theme_preview_brand_champagne, KokBrand.champagneSand),
            (LocaleKeys.theme_preview_brand_midnight, KokBrand.midnightForest),
          ]),
        ),
        _Section(
          title: LocaleKeys.theme_preview_sections_surfaces,
          child: _Swatches([
            (LocaleKeys.theme_preview_surface_background, colors.background),
            (LocaleKeys.theme_preview_surface_surface, scheme.surface),
            (LocaleKeys.theme_preview_surface_elevated, colors.elevatedSurface),
          ]),
        ),
        _Section(
          title: LocaleKeys.theme_preview_sections_semantic,
          child: _Swatches([
            (LocaleKeys.theme_preview_semantic_primary, scheme.primary),
            (LocaleKeys.theme_preview_semantic_secondary, scheme.secondary),
            (LocaleKeys.theme_preview_semantic_primary_text, scheme.onSurface),
            (LocaleKeys.theme_preview_semantic_secondary_text, scheme.onSurfaceVariant),
            (LocaleKeys.theme_preview_semantic_muted_text, colors.mutedText),
            (LocaleKeys.theme_preview_semantic_outline, scheme.outline),
            (LocaleKeys.theme_preview_semantic_divider, colors.divider),
            (LocaleKeys.theme_preview_semantic_success, colors.success),
            (LocaleKeys.theme_preview_semantic_warning, colors.warning),
            (LocaleKeys.theme_preview_semantic_error, colors.error),
            (LocaleKeys.theme_preview_semantic_information, colors.information),
            (LocaleKeys.theme_preview_semantic_nutrition, colors.nutrition),
            (LocaleKeys.theme_preview_semantic_activity, colors.activity),
            (LocaleKeys.theme_preview_semantic_weight, colors.weight),
            (LocaleKeys.theme_preview_semantic_actual, colors.weightActual),
            (LocaleKeys.theme_preview_semantic_trend, colors.weightTrend),
            (LocaleKeys.theme_preview_semantic_goal, colors.weightGoal),
            (LocaleKeys.theme_preview_semantic_goal_outline, colors.goalOutline),
            (LocaleKeys.theme_preview_semantic_grid, colors.chartGrid),
            (LocaleKeys.theme_preview_semantic_inactive, colors.inactiveIndicator),
          ]),
        ),
        _Section(
          title: LocaleKeys.theme_preview_sections_interaction,
          child: _Swatches([
                (LocaleKeys.theme_preview_state_selected, colors.selected),
                (LocaleKeys.theme_preview_state_pressed, colors.pressed),
                (LocaleKeys.theme_preview_state_focused, colors.focused),
                (LocaleKeys.theme_preview_state_hovered, colors.hovered),
                (LocaleKeys.theme_preview_state_disabled, colors.disabledSurface),
                (LocaleKeys.theme_preview_state_disabled_text, colors.disabledText),
              ]),
        ),
        _Section(
          title: LocaleKeys.theme_preview_sections_space,
          child: _ScaleSamples(values: KokSpace.values),
        ),
        _Section(
          title: LocaleKeys.theme_preview_sections_radius,
          child: _ScaleSamples(values: KokRadius.values, showRadius: true),
        ),
        _Section(
          title: LocaleKeys.theme_preview_sections_elevation,
          child: Wrap(
            spacing: KokSpace.s12,
            runSpacing: KokSpace.s12,
            children: [
              for (final (key, elevation, color) in [
                (LocaleKeys.theme_preview_elevation_flat, KokElevation.flat, colors.background),
                (LocaleKeys.theme_preview_elevation_low, KokElevation.low, scheme.surface),
                (LocaleKeys.theme_preview_elevation_raised, KokElevation.raised, colors.elevatedSurface),
                (LocaleKeys.theme_preview_elevation_overlay, KokElevation.overlay, colors.elevatedSurface),
              ])
                Card(
                  color: color,
                  elevation: elevation,
                  child: Padding(
                    padding: const EdgeInsets.all(KokSpace.s20),
                    child: Text(context.tr(key)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: KokSpace.s32),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KokSectionHeader(title: context.tr(title)),
        const SizedBox(height: KokSpace.s12),
        child,
      ],
    ),
  );
}

class _Swatches extends StatelessWidget {
  const _Swatches(this.samples);

  final List<(String, Color)> samples;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = KokSpace.s8;
        final columns = ((constraints.maxWidth + gap) ~/ (148 + gap))
            .clamp(1, 4)
            .toInt();
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (token, color) in samples)
              SizedBox(
                width: width,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    border: Border.all(color: colors.divider),
                    borderRadius: BorderRadius.circular(KokRadius.r16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(KokSpace.s12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: Container(
                            height: KokSpace.s32,
                            decoration: BoxDecoration(
                              color: color,
                              border: Border.all(color: colors.divider),
                              borderRadius: BorderRadius.circular(KokRadius.r8),
                            ),
                          ),
                        ),
                        const SizedBox(height: KokSpace.s8),
                        Text(
                          context.tr(token),
                          style: theme.textTheme.labelLarge,
                        ),
                        Text(
                          '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                          textDirection: TextDirection.ltr,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ScaleSamples extends StatelessWidget {
  const _ScaleSamples({required this.values, this.showRadius = false});

  final List<double> values;
  final bool showRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    final format = NumberFormat.decimalPattern(context.locale.toLanguageTag());
    return Wrap(
      spacing: KokSpace.s8,
      runSpacing: KokSpace.s8,
      children: [
        for (final value in values)
          SizedBox(
            width: KokSpace.s64 + KokSpace.s16,
            child: Card(
              elevation: KokElevation.flat,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: KokSpace.s12),
                child: Column(
                  children: [
                    Container(
                      width: showRadius ? KokSpace.s40 : value,
                      height: showRadius ? KokSpace.s40 : KokSpace.s8,
                      decoration: BoxDecoration(
                        color: colors.selected,
                        border: Border.all(color: colors.focused),
                        borderRadius: BorderRadius.circular(
                          showRadius ? value : KokRadius.full,
                        ),
                      ),
                    ),
                    const SizedBox(height: KokSpace.s8),
                    Text(
                      value == KokRadius.full
                          ? context.tr(LocaleKeys.theme_preview_scale_full)
                          : format.format(value),
                      style: theme.textTheme.labelMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
