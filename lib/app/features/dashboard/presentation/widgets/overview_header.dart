import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_brand_logo.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';

class OverviewHeader extends StatelessWidget {
  const OverviewHeader({super.key, required this.date, required this.headingKey});

  final DateTime date;
  final String headingKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale.toLanguageTag();
    return Row(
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
                    'date': DateFormat.MMMd(locale).format(date),
                  },
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: KokColors.of(context).mutedText,
                ),
              ),
              Semantics(
                header: true,
                child: Text(context.tr(headingKey), style: theme.textTheme.headlineSmall),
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
    );
  }
}
