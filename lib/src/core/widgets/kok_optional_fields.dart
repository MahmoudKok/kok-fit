import 'package:flutter/material.dart';

import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/kok_tokens.dart';

class KokOptionalFields extends StatefulWidget {
  const KokOptionalFields({
    super.key,
    required this.title,
    required this.children,
    this.description,
    this.initiallyExpanded = false,
    this.enabled = true,
  });

  final String title;
  final List<Widget> children;
  final String? description;
  final bool initiallyExpanded;
  final bool enabled;

  @override
  State<KokOptionalFields> createState() => _KokOptionalFieldsState();
}

class _KokOptionalFieldsState extends State<KokOptionalFields> {
  final _controller = ExpansibleController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(KokRadius.r16),
      side: BorderSide(color: colors.divider),
    );

    return Material(
      color: widget.enabled ? theme.colorScheme.surface : colors.disabledSurface,
      shape: shape.copyWith(side: BorderSide.none),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        controller: _controller,
        title: Text(widget.title, style: theme.textTheme.titleMedium),
        subtitle: widget.description == null ? null : Text(widget.description!),
        trailing: ListenableBuilder(
          listenable: _controller,
          child: KokIcon(
            KokIconRole.expand,
            size: KokIconSize.compact,
            color: widget.enabled ? theme.colorScheme.primary : colors.disabledText,
          ),
          builder: (context, child) => AnimatedRotation(
            turns: _controller.isExpanded ? 0.5 : 0,
            duration: KokMotion.durationOf(context, KokMotion.fast),
            curve: KokMotion.responsiveCurve,
            child: child,
          ),
        ),
        shape: shape,
        collapsedShape: shape,
        initiallyExpanded: widget.initiallyExpanded,
        enabled: widget.enabled,
        maintainState: true,
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        minTileHeight: KokLayout.minTarget,
        tilePadding: const EdgeInsets.symmetric(horizontal: KokSpace.s16),
        childrenPadding: const EdgeInsets.fromLTRB(
          KokSpace.s16, KokSpace.s4, KokSpace.s16, KokSpace.s16,
        ),
        expansionAnimationStyle: KokMotion.styleOf(
          context,
          duration: KokMotion.fast,
          curve: KokMotion.responsiveCurve,
        ),
        children: [
          FocusScope(
            descendantsAreFocusable: widget.enabled,
            child: IgnorePointer(
              ignoring: !widget.enabled,
              child: Column(
                spacing: KokSpace.s12,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.children,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
