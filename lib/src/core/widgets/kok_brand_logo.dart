import 'package:flutter/material.dart';

enum KokBrandArtwork { symbol, wordmark }

class KokBrandLogo extends StatelessWidget {
  const KokBrandLogo({
    super.key,
    this.artwork = KokBrandArtwork.wordmark,
    this.locale,
    this.surfaceBrightness,
    this.width,
    this.height,
    this.semanticLabel,
  });

  final KokBrandArtwork artwork;
  final Locale? locale;
  final Brightness? surfaceBrightness;
  final double? width;
  final double? height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final brightness = surfaceBrightness ?? Theme.of(context).brightness;
    final target = brightness == Brightness.dark ? 'dark' : 'light';
    final isArabic = (locale ?? Localizations.localeOf(context)).languageCode == 'ar';
    final file = switch (artwork) {
      KokBrandArtwork.symbol => 'kokfit-symbol-on-$target-512.png',
      KokBrandArtwork.wordmark =>
        'kokfit-lockup-${isArabic ? 'arabic' : 'horizontal'}-on-$target.png',
    };

    return Image.asset(
      'assets/brand/$file',
      width: width,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
