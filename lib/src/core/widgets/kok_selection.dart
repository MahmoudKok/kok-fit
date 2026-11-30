import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/kok_tokens.dart';

class KokSelectionChip extends StatelessWidget {
  const KokSelectionChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.allowDeselect = true,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final KokIconRole? icon;
  final bool allowDeselect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    final callback = onSelected;
    final motion = KokMotion.styleOf(context, duration: KokMotion.fast);
    final glyph = selected ? KokIconRole.confirm : icon ?? KokIconRole.choice;

    return FilterChip(
      label: Text(label),
      avatar: KokIcon(
        glyph,
        size: KokIconSize.compact,
        color: callback == null ? colors.disabledText : theme.colorScheme.primary,
      ),
      selected: selected,
      onSelected: callback == null
          ? null
          : (value) {
              if (!value && !allowDeselect) return;
              HapticFeedback.selectionClick();
              callback(value);
            },
      showCheckmark: false,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      side: WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return BorderSide(color: colors.divider);
        if (states.contains(WidgetState.focused)) {
          return BorderSide(color: colors.focused, width: KokInteraction.focusBorderWidth);
        }
        return BorderSide(
          color: selected ? theme.colorScheme.outline : theme.colorScheme.outlineVariant,
        );
      }),
      labelStyle: WidgetStateTextStyle.resolveWith((states) {
        final color = states.contains(WidgetState.disabled)
            ? colors.disabledText
            : theme.colorScheme.onSurface;
        return (theme.textTheme.labelLarge ?? const TextStyle()).copyWith(color: color);
      }),
      chipAnimationStyle: ChipAnimationStyle(
        enableAnimation: motion,
        selectAnimation: motion,
        avatarDrawerAnimation: motion,
      ),
    );
  }
}

/// Single selection with a vertical layout when localized labels need more room.
class KokSegmentedControl<T extends Object> extends StatelessWidget {
  const KokSegmentedControl({
    super.key,
    required this.labels,
    required this.value,
    required this.onChanged,
    this.disabledValues = const {},
  });

  final Map<T, String> labels;
  final T value;
  final ValueChanged<T>? onChanged;
  final Set<T> disabledValues;

  @override
  Widget build(BuildContext context) {
    assert(labels.isNotEmpty && labels.containsKey(value));
    final callback = onChanged;
    final textStyle = Theme.of(context).textTheme.labelLarge;
    final direction = Directionality.of(context);
    final painter = TextPainter(
      textDirection: direction,
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    );
    var widest = 0.0;
    for (final label in labels.values) {
      painter.text = TextSpan(text: label, style: textStyle);
      painter.layout();
      widest = math.max(widest, painter.width);
    }
    painter.dispose();

    final segmentWidth = math.max(
      KokLayout.minTarget,
      widest + KokSpace.s40 + KokIconSize.compact.dimension,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final vertical = constraints.maxWidth < segmentWidth * labels.length;
        final button = SegmentedButton<T>(
          segments: [
            for (final entry in labels.entries)
              ButtonSegment<T>(
                value: entry.key,
                label: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: vertical
                        ? math.max(0.0, constraints.maxWidth - KokSpace.s24)
                        : double.infinity,
                  ),
                  child: Row(
                    textDirection: direction,
                    mainAxisSize: MainAxisSize.min,
                    spacing: KokSpace.s8,
                    children: [
                      if (entry.key == value)
                        const KokIcon(KokIconRole.confirm, size: KokIconSize.compact),
                      Flexible(
                        child: Text(
                          entry.value,
                          textDirection: direction,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                enabled: !disabledValues.contains(entry.key),
              ),
          ],
          selected: {value},
          onSelectionChanged: callback == null
              ? null
              : (selection) {
                  HapticFeedback.selectionClick();
                  callback(selection.single);
                },
          direction: vertical ? Axis.vertical : Axis.horizontal,
          expandedInsets: !vertical && constraints.hasBoundedWidth ? EdgeInsets.zero : null,
          showSelectedIcon: false,
          style: ButtonStyle(
            textStyle: WidgetStatePropertyAll(textStyle),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: KokSpace.s12, vertical: KokSpace.s12),
            ),
            animationDuration: KokMotion.durationOf(context, KokMotion.fast),
            splashFactory: MediaQuery.disableAnimationsOf(context) ? NoSplash.splashFactory : null,
            enableFeedback: false,
          ),
        );
        // Flutter reverses vertical segments in RTL. Keep their top-to-bottom
        // order while using the ambient direction inside each label.
        return vertical
            ? Directionality(
                textDirection: TextDirection.ltr,
                child: SizedBox(width: constraints.maxWidth, child: button),
              )
            : button;
      },
    );
  }
}

class KokSwitch extends StatelessWidget {
  const KokSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.description,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? description;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(label),
    subtitle: description == null ? null : Text(description!),
    value: value,
    onChanged: onChanged,
    minTileHeight: KokLayout.minTarget,
    contentPadding: const EdgeInsets.symmetric(horizontal: KokSpace.s8),
  );
}

class KokCheckbox extends StatelessWidget {
  const KokCheckbox({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final callback = onChanged;
    final message = callback == null ? null : errorText;
    return CheckboxListTile(
      title: Text(label),
      subtitle: message == null
          ? null
          : Semantics(
              liveRegion: true,
              child: Text(message, style: TextStyle(color: KokColors.of(context).error)),
            ),
      value: value,
      onChanged: callback == null ? null : (value) => callback(value!),
      isError: message != null,
      minTileHeight: KokLayout.minTarget,
      contentPadding: const EdgeInsets.symmetric(horizontal: KokSpace.s8),
    );
  }
}

/// Place related options in a Flutter RadioGroup to share selection and focus.
class KokRadio<T extends Object> extends StatelessWidget {
  const KokRadio({
    super.key,
    required this.label,
    required this.value,
    this.enabled = true,
  });

  final String label;
  final T value;
  final bool enabled;

  @override
  Widget build(BuildContext context) => RadioListTile<T>(
    title: Text(label),
    value: value,
    enabled: enabled ? null : false,
    minTileHeight: KokLayout.minTarget,
    contentPadding: const EdgeInsets.symmetric(horizontal: KokSpace.s8),
  );
}
