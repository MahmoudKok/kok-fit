import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_brand_logo.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/font_manager.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';

class IdentityGallery extends StatelessWidget {
  const IdentityGallery({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final color = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = KokSpace.s12;
            final width = constraints.maxWidth >= 560
                ? (constraints.maxWidth - gap) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                SizedBox(
                  width: width,
                  child: _IdentityPanel(
                    brightness: Brightness.light,
                    locale: const Locale('en'),
                    surfaceLabel: context.tr(LocaleKeys.identity_light),
                    scriptLabel: context.tr(LocaleKeys.identity_english),
                    headline: context.tr(LocaleKeys.identity_en_sample),
                    caption: context.tr(LocaleKeys.identity_en_body),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _IdentityPanel(
                    brightness: Brightness.dark,
                    locale: const Locale('ar'),
                    surfaceLabel: context.tr(LocaleKeys.identity_dark),
                    scriptLabel: context.tr(LocaleKeys.identity_arabic),
                    headline: context.tr(LocaleKeys.identity_ar_sample),
                    caption: context.tr(LocaleKeys.identity_ar_body),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: KokSpace.s16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(KokSpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _GalleryTitle(LocaleKeys.identity_metrics),
                const SizedBox(height: KokSpace.s12),
                Wrap(
                  spacing: KokSpace.s32,
                  runSpacing: KokSpace.s16,
                  children: [
                    for (final (value, key, role) in const [
                      (78.4, LocaleKeys.identity_weight, KokTypeRole.heroNumber),
                      (1640, LocaleKeys.identity_calories, KokTypeRole.metric),
                      (45, LocaleKeys.identity_minutes, KokTypeRole.metric),
                    ])
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            NumberFormat.decimalPattern(
                              context.locale.toLanguageTag(),
                            ).format(value),
                            style: FontManager.style(role, isArabic: isArabic)
                                .copyWith(color: color.onSurface),
                          ),
                          Text(
                            context.tr(key),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KokSpace.s16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(KokSpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _GalleryTitle(LocaleKeys.identity_type),
                for (final (role, key) in const [
                  (KokTypeRole.display, LocaleKeys.identity_display),
                  (KokTypeRole.pageTitle, LocaleKeys.identity_page),
                  (KokTypeRole.sectionHeading, LocaleKeys.identity_section),
                  (KokTypeRole.body, LocaleKeys.identity_body),
                  (KokTypeRole.label, LocaleKeys.identity_label),
                  (KokTypeRole.button, LocaleKeys.identity_button),
                  (KokTypeRole.caption, LocaleKeys.identity_caption),
                ])
                  Padding(
                    padding: const EdgeInsets.only(top: KokSpace.s12),
                    child: Text(
                      context.tr(key),
                      style: FontManager.style(role, isArabic: isArabic)
                          .copyWith(color: color.onSurface),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: KokSpace.s16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(KokSpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _GalleryTitle(LocaleKeys.identity_icons),
                const SizedBox(height: KokSpace.s12),
                Wrap(
                  spacing: KokSpace.s8,
                  runSpacing: KokSpace.s8,
                  children: [
                    for (final (icon, key) in const [
                      (KokIconRole.today, LocaleKeys.identity_icon_today),
                      (KokIconRole.journal, LocaleKeys.identity_icon_journal),
                      (KokIconRole.add, LocaleKeys.identity_icon_add),
                      (KokIconRole.progress, LocaleKeys.identity_icon_progress),
                      (KokIconRole.profile, LocaleKeys.identity_icon_profile),
                      (KokIconRole.nutrition, LocaleKeys.identity_icon_nutrition),
                      (KokIconRole.activity, LocaleKeys.identity_icon_activity),
                      (KokIconRole.weight, LocaleKeys.identity_icon_weight),
                      (KokIconRole.goals, LocaleKeys.identity_icon_goals),
                      (KokIconRole.analytics, LocaleKeys.identity_icon_analytics),
                      (KokIconRole.calendar, LocaleKeys.identity_icon_calendar),
                      (KokIconRole.reminders, LocaleKeys.identity_icon_reminders),
                      (KokIconRole.settings, LocaleKeys.identity_icon_settings),
                      (KokIconRole.search, LocaleKeys.identity_icon_search),
                      (KokIconRole.confirm, LocaleKeys.identity_icon_confirm),
                      (KokIconRole.close, LocaleKeys.identity_icon_close),
                      (KokIconRole.back, LocaleKeys.identity_icon_back),
                    ])
                      Container(
                        width: KokSpace.s64 + KokSpace.s40,
                        padding: const EdgeInsets.all(KokSpace.s8),
                        decoration: BoxDecoration(
                          color: color.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(KokRadius.r12),
                        ),
                        child: Column(
                          children: [
                            KokIcon(icon),
                            const SizedBox(height: KokSpace.s4),
                            Text(
                              context.tr(key),
                              style: Theme.of(context).textTheme.labelMedium,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GalleryTitle extends StatelessWidget {
  const _GalleryTitle(this.translationKey);

  final String translationKey;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      context.tr(translationKey),
      style: Theme.of(context).textTheme.titleLarge,
    ),
  );
}

class _IdentityPanel extends StatelessWidget {
  const _IdentityPanel({
    required this.brightness,
    required this.locale,
    required this.surfaceLabel,
    required this.scriptLabel,
    required this.headline,
    required this.caption,
  });

  final Brightness brightness;
  final Locale locale;
  final String surfaceLabel;
  final String scriptLabel;
  final String headline;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final dark = brightness == Brightness.dark;
    final arabic = locale.languageCode == 'ar';
    final foreground = dark ? KokBrand.warmIvory : KokBrand.deepForest;
    final background = dark ? KokBrand.deepForest : KokBrand.warmIvory;
    final title = FontManager.style(KokTypeRole.pageTitle, isArabic: arabic);
    final body = FontManager.style(KokTypeRole.body, isArabic: arabic);
    final label = FontManager.style(
      KokTypeRole.caption,
      isArabic: context.locale.languageCode == 'ar',
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(KokRadius.r24),
      ),
      child: Padding(
        padding: const EdgeInsets.all(KokSpace.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(surfaceLabel, style: label.copyWith(color: foreground)),
            const SizedBox(height: KokSpace.s12),
            Directionality(
              textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KokBrandLogo(locale: locale, surfaceBrightness: brightness, width: 148),
                  const SizedBox(height: KokSpace.s12),
                  Text(headline, style: title.copyWith(color: foreground)),
                  Text(caption, style: body.copyWith(color: foreground)),
                  const SizedBox(height: KokSpace.s12),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: KokSpace.s8,
                    children: [
                      KokIcon(KokIconRole.back, size: KokIconSize.compact, color: foreground),
                      Text(scriptLabel, style: label.copyWith(color: foreground)),
                    ],
                  ),
                  const SizedBox(height: KokSpace.s12),
                  KokBrandLogo(
                    artwork: KokBrandArtwork.symbol,
                    width: KokSpace.s40,
                    surfaceBrightness: brightness,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
