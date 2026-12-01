import 'package:flutter/material.dart';

import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';

/// A low-emphasis text action used in compact card headers.
///
/// It keeps the design system's padded tap target while staying visually
/// lighter than [KokButton]'s text variant.
class SubtleAction extends StatelessWidget {
  const SubtleAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
  });

  final String label;
  final VoidCallback onPressed;
  final KokIconRole? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = color ?? KokColors.of(context).mutedText;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: foreground,
        minimumSize: const Size(0, KokSpace.s32),
        padding: const EdgeInsets.symmetric(horizontal: KokSpace.s4),
        textStyle: theme.textTheme.labelSmall,
        animationDuration: KokMotion.durationOf(context, KokMotion.fast),
        splashFactory: MediaQuery.disableAnimationsOf(context)
            ? NoSplash.splashFactory
            : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(KokRadius.r8),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: KokSpace.s4,
        children: [
          Text(label),
          if (icon != null) KokIcon(icon!, size: KokIconSize.compact),
        ],
      ),
    );
  }
}
