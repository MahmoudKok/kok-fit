import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/kok_tokens.dart';

class KokProgress extends StatelessWidget {
  const KokProgress.linear({
    super.key,
    required this.label,
    this.value,
    this.color,
  }) : _circular = false, compact = false;

  const KokProgress.circular({
    super.key,
    required this.label,
    this.value,
    this.color,
    this.compact = false,
  }) : _circular = true;

  /// A fraction from 0 to 1, or null when progress cannot be measured.
  final double? value;
  final String label;
  final Color? color;
  final bool compact;
  final bool _circular;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = color ?? scheme.primary;
    final track = scheme.surfaceContainerHigh;
    final size = compact ? KokIconSize.compact : KokIconSize.standard;

    if (value == null && MediaQuery.disableAnimationsOf(context)) {
      return Semantics(
        label: label,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: _circular ? 1 : null,
          child: KokIcon(KokIconRole.loading, size: size, color: foreground),
        ),
      );
    }

    final fraction = value?.clamp(0.0, 1.0).toDouble();
    final localizedValue = fraction == null
        ? null
        : NumberFormat.percentPattern(context.locale.toLanguageTag()).format(fraction);
    if (_circular) {
      return SizedBox.square(
        dimension: size.dimension,
        child: CircularProgressIndicator(
          value: fraction,
          color: foreground,
          backgroundColor: KokColors.of(context).divider,
          strokeWidth: KokInteraction.focusBorderWidth,
          strokeCap: StrokeCap.round,
          padding: EdgeInsets.zero,
          semanticsLabel: label,
          semanticsValue: localizedValue,
        ),
      );
    }
    return LinearProgressIndicator(
      value: fraction,
      color: foreground,
      backgroundColor: track,
      minHeight: KokSpace.s8,
      borderRadius: BorderRadius.circular(KokRadius.full),
      semanticsLabel: label,
      semanticsValue: localizedValue,
    );
  }
}
