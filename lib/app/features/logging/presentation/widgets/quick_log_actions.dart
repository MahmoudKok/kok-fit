import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../logging_kind.dart';

/// The same action row is used on Today, Journal, and in the floating dock.
class QuickLogActions extends StatelessWidget {
  const QuickLogActions({
    super.key,
    required this.onSelected,
    this.inDock = false,
    this.showAddBadge = true,
  });

  final ValueChanged<LoggingKind> onSelected;
  final bool inDock;

  /// Shows the small add affordance on each card outside the dock.
  final bool showAddBadge;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      spacing: KokSpace.s8,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final kind in LoggingKind.values)
          Expanded(
            child: _ActionCard(
              kind: kind,
              inDock: inDock,
              showAddBadge: showAddBadge,
              onTap: () => onSelected(kind),
            ),
          ),
      ],
    ),
  );
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.kind,
    required this.inDock,
    required this.showAddBadge,
    required this.onTap,
  });

  final LoggingKind kind;
  final bool inDock;
  final bool showAddBadge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iconColor = inDock && scheme.brightness == Brightness.dark
        ? KokBrand.softPistachio
        : kind.tone.foreground(context);
    final icon = KokIcon(kind.icon, color: iconColor);
    final background = inDock
        ? Color.alphaBlend(
            iconColor.withValues(alpha: KokInteraction.hovered),
            scheme.surfaceContainerHigh,
          )
        : Color.alphaBlend(
            iconColor.withValues(alpha: KokInteraction.selected),
            scheme.surface,
          );

    return KokSurfaceCard(
      variant: KokSurfaceVariant.elevated,
      backgroundColor: background,
      padding: const EdgeInsets.symmetric(
        horizontal: KokSpace.s8,
        vertical: KokSpace.s12,
      ),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: inDock ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        mainAxisAlignment: inDock ? MainAxisAlignment.center : MainAxisAlignment.start,
        spacing: KokSpace.s4,
        children: [
          if (inDock)
            icon
          else
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: KokSpace.s4,
                spacing: KokSpace.s4,
                children: [
                  icon,
                  if (showAddBadge)
                    DecoratedBox(
                      decoration: BoxDecoration(color: scheme.surface, shape: BoxShape.circle),
                      child: Padding(
                        padding: const EdgeInsets.all(KokSpace.s4),
                        child: KokIcon(
                          KokIconRole.add,
                          size: KokIconSize.badge,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          Text(
            context.tr(kind.labelKey),
            textAlign: inDock ? TextAlign.center : TextAlign.start,
            style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurface),
          ),
          if (!inDock)
            Text(
              context.tr(kind.detailKey),
              style: theme.textTheme.labelSmall?.copyWith(
                color: KokColors.of(context).mutedText,
              ),
            ),
        ],
      ),
    );
  }
}
