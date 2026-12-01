import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/font_manager.dart';
import '../../resources/theme/kok_tokens.dart';

enum KokSurfaceVariant { standard, elevated, tonal }

enum KokTone {
  neutral,
  information,
  success,
  warning,
  error,
  nutrition,
  activity,
  weight;

  Color foreground(BuildContext context) {
    final colors = KokColors.of(context);
    return switch (this) {
      neutral => Theme.of(context).colorScheme.onSurfaceVariant,
      information => colors.information,
      success => colors.success,
      warning => colors.warning,
      error => colors.error,
      nutrition => colors.nutrition,
      activity => colors.activity,
      weight => colors.weight,
    };
  }

  Color surface(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return this == neutral
        ? scheme.surfaceContainerHigh
        : Color.alphaBlend(
            foreground(context).withValues(alpha: KokInteraction.hovered),
            scheme.surface,
          );
  }
}

class KokSurfaceCard extends StatelessWidget {
  const KokSurfaceCard({
    super.key,
    required this.child,
    this.variant = KokSurfaceVariant.standard,
    this.padding = const EdgeInsets.all(KokSpace.s20),
    this.backgroundColor,
    this.radius = KokRadius.r24,
    this.onTap,
    this.enabled = true,
    this.selected = false,
  });

  final Widget child;
  final KokSurfaceVariant variant;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final double radius;
  final VoidCallback? onTap;
  final bool enabled;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = KokColors.of(context);
    final background = !enabled
        ? colors.disabledSurface
        : selected
        ? colors.selected
        : backgroundColor ?? switch (variant) {
            KokSurfaceVariant.standard => scheme.surface,
            KokSurfaceVariant.elevated => colors.elevatedSurface,
            KokSurfaceVariant.tonal => scheme.surfaceContainerHigh,
          };
    final elevated = variant == KokSurfaceVariant.elevated && enabled && !selected;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: elevated
          ? BorderSide.none
          : BorderSide(color: selected && enabled ? scheme.outline : colors.divider),
    );
    final content = Padding(padding: padding, child: child);
    return Card(
      color: background,
      shape: shape,
      elevation: elevated ? KokElevation.low : KokElevation.flat,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : Semantics(
              button: true,
              enabled: enabled,
              selected: selected ? true : null,
              child: InkWell(
                customBorder: shape,
                onTap: enabled ? onTap : null,
                splashFactory: MediaQuery.disableAnimationsOf(context) ? NoSplash.splashFactory : null,
                focusColor: colors.focused.withValues(alpha: KokInteraction.focused),
                hoverColor: scheme.onSurface.withValues(alpha: KokInteraction.hovered),
                highlightColor: scheme.onSurface.withValues(alpha: KokInteraction.pressed),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: KokLayout.minTarget,
                    minHeight: KokLayout.minTarget,
                  ),
                  child: content,
                ),
              ),
            ),
    );
  }
}

class KokSemanticIcon extends StatelessWidget {
  const KokSemanticIcon({
    super.key,
    required this.icon,
    this.tone = KokTone.neutral,
    this.semanticLabel,
  });

  final KokIconRole icon;
  final KokTone tone;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Container(
    width: KokSpace.s48,
    height: KokSpace.s48,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: tone.surface(context),
      borderRadius: BorderRadius.circular(KokRadius.r16),
    ),
    child: KokIcon(icon, color: tone.foreground(context), semanticLabel: semanticLabel),
  );
}

class KokSectionHeader extends StatelessWidget {
  const KokSectionHeader({
    super.key,
    required this.title,
    this.description,
    this.action,
  });

  final String title;
  final String? description;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: KokSpace.s16,
      runSpacing: KokSpace.s4,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(header: true, child: Text(title, style: theme.textTheme.titleLarge)),
            if (description != null) ...[
              const SizedBox(height: KokSpace.s4),
              Text(
                description!,
                style: theme.textTheme.bodyMedium?.copyWith(color: KokColors.of(context).mutedText),
              ),
            ],
          ],
        ),
        ?action,
      ],
    );
  }
}

class KokMetricCard extends StatelessWidget {
  const KokMetricCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.icon,
    this.tone = KokTone.neutral,
    this.hero = false,
    this.onTap,
  });

  final String label;
  final String value;
  final String? unit;
  final KokIconRole? icon;
  final KokTone tone;
  final bool hero;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final display = FontManager.style(
      hero ? KokTypeRole.heroNumber : KokTypeRole.metric,
      isArabic: context.locale.languageCode == 'ar',
    ).copyWith(color: theme.colorScheme.onSurface);
    return KokSurfaceCard(
      variant: hero ? KokSurfaceVariant.tonal : KokSurfaceVariant.elevated,
      onTap: onTap,
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: KokSpace.s8,
              runSpacing: KokSpace.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (icon != null) KokIcon(icon!, color: tone.foreground(context)),
                Text(label, style: theme.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: KokSpace.s8),
            Wrap(
              spacing: KokSpace.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(value, style: display),
                if (unit != null)
                  Text(
                    unit!,
                    style: theme.textTheme.bodyMedium?.copyWith(color: KokColors.of(context).mutedText),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class KokRecordListItem extends StatelessWidget {
  const KokRecordListItem({
    super.key,
    required this.title,
    required this.icon,
    this.detail,
    this.value,
    this.tone = KokTone.neutral,
    this.onTap,
    this.enabled = true,
    this.selected = false,
  });

  final String title;
  final KokIconRole icon;
  final String? detail;
  final String? value;
  final KokTone tone;
  final VoidCallback? onTap;
  final bool enabled;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = enabled ? KokColors.of(context).mutedText : KokColors.of(context).disabledText;
    return KokSurfaceCard(
      selected: selected,
      onTap: onTap,
      enabled: enabled,
      padding: const EdgeInsets.all(KokSpace.s12),
      child: MergeSemantics(
        child: Row(
          children: [
            KokSemanticIcon(icon: icon, tone: enabled ? tone : KokTone.neutral),
            const SizedBox(width: KokSpace.s12),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final stacked = constraints.maxWidth < KokSpace.s64 * 3 ||
                      MediaQuery.textScalerOf(context).scale(16) > KokSpace.s20;
                  final valueText = value == null
                      ? null
                      : Text(value!, style: text.labelLarge?.copyWith(color: muted));
                  final labels = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.titleMedium?.copyWith(color: enabled ? null : muted)),
                      if (detail != null)
                        Text(detail!, style: text.bodySmall?.copyWith(color: muted)),
                      if (stacked && valueText != null) valueText,
                    ],
                  );
                  if (stacked || valueText == null) return labels;
                  return Row(
                    children: [
                      Expanded(flex: 2, child: labels),
                      const SizedBox(width: KokSpace.s12),
                      Flexible(child: valueText),
                    ],
                  );
                },
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: KokSpace.s8),
              KokIcon(KokIconRole.forward, size: KokIconSize.compact, color: muted),
            ],
          ],
        ),
      ),
    );
  }
}

class KokQuickActionCard extends StatelessWidget {
  const KokQuickActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.description,
    this.tone = KokTone.neutral,
  });

  final String title;
  final KokIconRole icon;
  final VoidCallback? onTap;
  final String? description;
  final KokTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final enabled = onTap != null;
    final colors = KokColors.of(context);
    final muted = enabled ? colors.mutedText : colors.disabledText;
    return KokSurfaceCard(
      onTap: onTap,
      enabled: enabled,
      padding: const EdgeInsets.all(KokSpace.s16),
      child: Semantics(
        button: enabled ? null : true,
        enabled: enabled ? null : false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                KokSemanticIcon(icon: icon, tone: enabled ? tone : KokTone.neutral),
                KokIcon(KokIconRole.forward, size: KokIconSize.compact, color: muted),
              ],
            ),
            const SizedBox(height: KokSpace.s16),
            Text(title, style: theme.textTheme.titleMedium?.copyWith(color: enabled ? null : muted)),
            if (description != null) ...[
              const SizedBox(height: KokSpace.s4),
              Text(description!, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
            ],
          ],
        ),
      ),
    );
  }
}
