import 'dart:ui' show FontVariation;

import 'package:flutter/material.dart';

import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/kok_tokens.dart';

/// A category tile in a [RadioGroup] of string IDs, or a separate grid action.
class KokSelectionTile extends StatefulWidget {
  const KokSelectionTile({
    super.key,
    required String value,
    required this.label,
    required this.icon,
    this.enabled = true,
  }) : _value = value,
       _onPressed = null,
       _semanticLabel = null;

  const KokSelectionTile.action({
    super.key,
    required this.label,
    required this.icon,
    required VoidCallback? onPressed,
    String? semanticLabel,
  }) : _value = null,
       _onPressed = onPressed,
       _semanticLabel = semanticLabel,
       enabled = onPressed != null;

  static const double labelSize = 13;
  static const double _minHeight = 104;
  static const _radius = BorderRadius.all(Radius.circular(18));

  final String? _value;
  final VoidCallback? _onPressed;
  final String? _semanticLabel;
  final String label;
  final KokIconRole icon;
  final bool enabled;

  @override
  State<KokSelectionTile> createState() => _KokSelectionTileState();
}

class _KokSelectionTileState extends State<KokSelectionTile> with RadioClient<String> {
  @override
  final focusNode = FocusNode();

  @override
  bool get tristate => false;

  @override
  String get radioValue => widget._value!;

  @override
  bool get enabled => widget.enabled;

  bool get _isAction => widget._value == null;

  bool _focused = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    registry = _isAction ? null : RadioGroup.maybeOf<String>(context);
    assert(_isAction || registry != null, 'Category tiles require a RadioGroup<String>.');
  }

  @override
  void didUpdateWidget(covariant KokSelectionTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._value != oldWidget._value) {
      registry = _isAction ? null : RadioGroup.maybeOf<String>(context);
    }
  }

  @override
  void dispose() {
    registry = null;
    focusNode.dispose();
    super.dispose();
  }

  void _select() {
    if (registry?.groupValue != radioValue) registry?.onChanged(radioValue);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = KokColors.of(context);
    final selected = !_isAction && registry?.groupValue == radioValue;
    final VoidCallback? activate = switch ((enabled, _isAction)) {
      (false, _) => null,
      (true, true) => widget._onPressed,
      (true, false) => _select,
    };
    final focused = enabled && _focused;
    final highlight = selected && enabled;
    final surface = switch ((_isAction, enabled, selected)) {
      (true, _, _) => Colors.transparent,
      (false, true, true) => scheme.primary,
      (false, true, false) => scheme.surfaceContainerHigh,
      (false, false, true) => colors.selected,
      (false, false, false) => colors.disabledSurface,
    };
    final foreground = !enabled
        ? colors.disabledText
        : highlight
        ? scheme.onPrimary
        : scheme.onSurface;
    final glyph = !enabled
        ? colors.disabledText
        : highlight
        ? scheme.inversePrimary
        : colors.mutedText;
    final borderColor = highlight ? scheme.onPrimary : colors.focused;
    final apple = theme.platform == TargetPlatform.iOS ||
        theme.platform == TargetPlatform.macOS;

    return Semantics(
      container: true,
      label: widget._semanticLabel ?? widget.label,
      enabled: activate != null,
      focused: activate != null ? focused : null,
      button: _isAction ? true : null,
      checked: _isAction ? null : selected,
      selected: !_isAction && apple ? selected : null,
      hint: !_isAction && apple && !selected
          ? WidgetsLocalizations.of(context).radioButtonUnselectedLabel
          : null,
      inMutuallyExclusiveGroup: !_isAction,
      onTap: activate,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: KokMotion.durationOf(context, const Duration(milliseconds: 140)),
          curve: KokMotion.responsiveCurve,
          constraints: const BoxConstraints(
            minWidth: KokLayout.minTarget,
            minHeight: KokSelectionTile._minHeight,
          ),
          decoration: BoxDecoration(color: surface, borderRadius: KokSelectionTile._radius),
          foregroundDecoration: focused
              ? BoxDecoration(
                  borderRadius: KokSelectionTile._radius,
                  border: Border.all(color: borderColor, width: KokInteraction.focusBorderWidth),
                )
              : null,
          child: CustomPaint(
            foregroundPainter: _isAction && !focused
                ? _DashedTileOutline(enabled ? scheme.outline : colors.divider)
                : null,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                focusNode: focusNode,
                canRequestFocus: activate != null,
                onFocusChange: (value) => setState(() => _focused = value),
                onTap: activate,
                borderRadius: KokSelectionTile._radius,
                splashFactory: NoSplash.splashFactory,
                overlayColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.pressed)) {
                    return foreground.withValues(alpha: KokInteraction.pressed);
                  }
                  if (states.contains(WidgetState.hovered)) {
                    return foreground.withValues(alpha: KokInteraction.hovered);
                  }
                  return Colors.transparent;
                }),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 9,
                        children: [
                          KokIcon(widget.icon, size: KokIconSize.selection, color: glyph),
                          Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: foreground,
                              fontSize: KokSelectionTile.labelSize,
                              fontVariations: const [FontVariation.weight(650)],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (selected)
                      PositionedDirectional(
                        top: 7,
                        end: KokSpace.s8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: highlight ? scheme.inversePrimary : scheme.surface,
                            shape: BoxShape.circle,
                          ),
                          child: SizedBox.square(
                            dimension: 19,
                            child: Center(
                              child: KokIcon(
                                KokIconRole.confirm,
                                size: KokIconSize.badge,
                                color: highlight ? scheme.primary : colors.disabledText,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedTileOutline extends CustomPainter {
  const _DashedTileOutline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(KokSelectionTile._radius.toRRect((Offset.zero & size).deflate(0.5)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke;
    for (final segment in outline.computeMetrics()) {
      for (var start = 0.0; start + 4 <= segment.length; start += 7) {
        canvas.drawPath(segment.extractPath(start, start + 4), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedTileOutline oldDelegate) => color != oldDelegate.color;
}
