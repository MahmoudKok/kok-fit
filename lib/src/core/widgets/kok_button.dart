import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../generated/locale_keys.g.dart';
import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/kok_tokens.dart';
import 'kok_progress.dart';

enum KokButtonVariant { primary, secondary, outlined, text }

class KokButton extends StatelessWidget {
  const KokButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = KokButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.haptic = false,
    this.focusNode,
  });

  final String label;
  final VoidCallback? onPressed;
  final KokButtonVariant variant;
  final KokIconRole? icon;
  final bool loading;
  final bool haptic;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final callback = onPressed;
    final VoidCallback? activate = loading || callback == null
        ? null
        : () {
            if (haptic) HapticFeedback.selectionClick();
            callback();
          };
    final style = ButtonStyle(
      animationDuration: KokMotion.durationOf(context, KokMotion.fast),
      splashFactory: MediaQuery.disableAnimationsOf(context) ? NoSplash.splashFactory : null,
      enableFeedback: false,
    );
    final leading = loading
        ? ExcludeSemantics(
            child: KokProgress.circular(
              compact: true,
              label: context.tr(LocaleKeys.kok_loading),
              color: KokColors.of(context).disabledText,
            ),
          )
        : icon == null
        ? null
        : KokIcon(icon!, size: KokIconSize.compact);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[leading, const SizedBox(width: KokSpace.s8)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    final button = switch (variant) {
      KokButtonVariant.primary => FilledButton(
        onPressed: activate, focusNode: focusNode, style: style, child: content,
      ),
      KokButtonVariant.secondary => ElevatedButton(
        onPressed: activate, focusNode: focusNode, style: style, child: content,
      ),
      KokButtonVariant.outlined => OutlinedButton(
        onPressed: activate, focusNode: focusNode, style: style, child: content,
      ),
      KokButtonVariant.text => TextButton(
        onPressed: activate, focusNode: focusNode, style: style, child: content,
      ),
    };
    return Semantics(
      liveRegion: loading,
      value: loading ? context.tr(LocaleKeys.kok_loading) : null,
      child: button,
    );
  }
}

class KokIconButton extends StatelessWidget {
  const KokIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.selected,
    this.loading = false,
    this.outlined = false,
    this.showTooltip = true,
  });

  final KokIconRole icon;
  final String label;
  final VoidCallback? onPressed;
  final bool? selected;
  final bool loading;
  final bool outlined;
  final bool showTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = KokColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final loadingLabel = context.tr(LocaleKeys.kok_loading);
    return Semantics(
      label: showTooltip ? null : label,
      liveRegion: loading,
      value: loading ? loadingLabel : null,
      child: IconButton(
        tooltip: showTooltip ? label : null,
        isSelected: selected,
        onPressed: loading ? null : onPressed,
        style: ButtonStyle(
          animationDuration: KokMotion.durationOf(context, KokMotion.fast),
          splashFactory: MediaQuery.disableAnimationsOf(context) ? NoSplash.splashFactory : null,
          minimumSize: const WidgetStatePropertyAll(Size.square(KokLayout.minTarget)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(KokRadius.r16)),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) return colors.disabledSurface;
            if (states.contains(WidgetState.selected)) return colors.selected;
            return outlined ? scheme.surface : scheme.surfaceContainerHigh;
          }),
          side: WidgetStateProperty.resolveWith((states) =>
              states.contains(WidgetState.focused)
                  ? BorderSide(color: colors.focused, width: KokInteraction.focusBorderWidth)
                  : outlined ? BorderSide(color: colors.divider) : BorderSide.none),
        ),
        icon: loading
            ? ExcludeSemantics(
                child: KokProgress.circular(compact: true, label: loadingLabel, color: colors.disabledText),
              )
            : KokIcon(icon),
      ),
    );
  }
}
