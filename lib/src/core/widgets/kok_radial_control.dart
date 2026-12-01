import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../generated/locale_keys.g.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/font_manager.dart';
import '../../resources/theme/kok_tokens.dart';

part 'kok_dials.dart';

/// Shared implementation for energy and duration. Values are exact integers,
/// while only deliberate ring interactions quantize to the visual tick grid.
class KokRadialControl extends StatefulWidget {
  const KokRadialControl({
    super.key,
    required this.value,
    required this.minimum,
    required this.maximum,
    required this.increment,
    required this.label,
    required this.unit,
    required this.onChanged,
    this.onChangeStart,
    this.onChangeEnd,
    this.enabled = true,
    this.haptics = true,
    this.energy = false,
  }) : assert(maximum > minimum), assert(increment > 0),
       assert(value == null || value >= minimum);

  final int? value;
  final int minimum;
  final int maximum;
  final int increment;
  final String label;
  final String unit;
  final ValueChanged<int?> onChanged;
  final ValueChanged<int?>? onChangeStart;
  final ValueChanged<int?>? onChangeEnd;
  final bool enabled;
  final bool haptics;
  final bool energy;

  @override
  State<KokRadialControl> createState() => _KokRadialControlState();
}

class _KokRadialControlState extends State<KokRadialControl> {
  final _focus = FocusNode();
  final _clock = Stopwatch()..start();
  int _lastHaptic = -50;
  late int? _value;
  int? _original;
  double? _lastAngle;
  double _progress = 0;
  bool _dragging = false;
  bool _focused = false;
  int? _pointer;
  Size _size = const Size.square(280);

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  void didUpdateWidget(KokRadialControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    final configurationChanged = widget.minimum != oldWidget.minimum ||
        widget.maximum != oldWidget.maximum || widget.increment != oldWidget.increment;
    if (configurationChanged || widget.value != _value || !widget.enabled) {
      // An authoritative external update supersedes an unfinished gesture.
      _dragging = false;
      _pointer = null;
      _lastAngle = null;
      _value = widget.value;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  int _fromProgress(double angle) {
    final steps = ((widget.maximum - widget.minimum) / widget.increment).ceil();
    final index = (angle / _sweep * (widget.maximum - widget.minimum) / widget.increment)
        .round().clamp(0, steps).toInt();
    return math.min(widget.maximum, widget.minimum + index * widget.increment);
  }

  void _emit(int? value) {
    if (_value == value) return;
    setState(() => _value = value);
    if (widget.haptics && _clock.elapsedMilliseconds - _lastHaptic >= 50) {
      final platform = Theme.of(context).platform;
      if (platform == TargetPlatform.android || platform == TargetPlatform.iOS) {
        _lastHaptic = _clock.elapsedMilliseconds;
        HapticFeedback.selectionClick();
      }
    }
    widget.onChanged(value);
  }

  Offset _point(Offset local) => Offset(
    local.dx * 280 / _size.width - 140,
    local.dy * 280 / _size.height - 140,
  );

  double _angle(Offset point) =>
      (math.atan2(point.dy, point.dx) - _start + math.pi * 2) % (math.pi * 2);

  void _down(PointerDownEvent event) {
    if (!widget.enabled || _dragging || event.buttons != 1) return;
    final point = _point(event.localPosition);
    final angle = _angle(point);
    if (angle > _sweep || (point.distance - 104).abs() > 24) return;
    _focus.requestFocus();
    _pointer = event.pointer;
    _original = _value;
    _lastAngle = angle;
    _progress = angle;
    _dragging = true;
    widget.onChangeStart?.call(_value);
    _emit(_fromProgress(angle));
  }

  void _move(PointerMoveEvent event) {
    if (!_dragging || event.pointer != _pointer) return;
    final point = _point(event.localPosition);
    if (point.distance < 40) {
      _lastAngle = null;
      return;
    }
    final angle = _angle(point);
    final previous = _lastAngle;
    _lastAngle = angle;
    if (previous == null) return;
    final delta = (angle - previous + math.pi * 3) % (math.pi * 2) - math.pi;
    _progress = (_progress + delta).clamp(0.0, _sweep).toDouble();
    _emit(_fromProgress(_progress));
  }

  void _finish(int pointer, {bool cancel = false}) {
    if (!_dragging || pointer != _pointer) return;
    _dragging = false;
    _pointer = null;
    if (cancel) {
      final changed = _value != _original;
      setState(() => _value = _original);
      if (changed) widget.onChanged(_original);
    }
    widget.onChangeEnd?.call(_value);
  }

  void _adjust(int direction) {
    if (!widget.enabled) return;
    final current = (_value ?? widget.minimum).clamp(widget.minimum, widget.maximum);
    _discrete((current + direction * widget.increment).clamp(widget.minimum, widget.maximum).toInt());
  }

  void _discrete(int value) {
    widget.onChangeStart?.call(_value);
    _emit(value);
    widget.onChangeEnd?.call(_value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _DialPalette.of(context, widget.energy);
    final format = NumberFormat('0', context.locale.toLanguageTag());
    final valueText = _value == null ? context.tr(LocaleKeys.radial_unknown) : format.format(_value);
    final hint = context.tr(_value == null
        ? LocaleKeys.radial_not_estimated
        : _value! > widget.maximum ? LocaleKeys.radial_overflow : LocaleKeys.radial_drag);
    final canIncrease = widget.enabled && (_value ?? widget.minimum) < widget.maximum;
    final canDecrease = widget.enabled && (_value ?? widget.minimum) > widget.minimum;
    final numeric = FontManager.style(
      KokTypeRole.heroNumber,
      isArabic: context.locale.languageCode == 'ar',
    ).copyWith(fontSize: 54, height: 1.05, color: palette.ink);
    return Focus(
      focusNode: _focus,
      canRequestFocus: widget.enabled,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: (_, event) {
        if (!widget.enabled || event is KeyUpEvent) return KeyEventResult.ignored;
        switch (event.logicalKey) {
          case LogicalKeyboardKey.arrowRight:
          case LogicalKeyboardKey.arrowUp:
            _adjust(1);
          case LogicalKeyboardKey.arrowLeft:
          case LogicalKeyboardKey.arrowDown:
            _adjust(-1);
          case LogicalKeyboardKey.home:
            _discrete(widget.minimum);
          case LogicalKeyboardKey.end:
            _discrete(widget.maximum);
          default:
            return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: Semantics(
        slider: true,
        enabled: widget.enabled,
        label: widget.label,
        value: '$valueText ${widget.unit}',
        increasedValue: canIncrease
            ? '${format.format(((_value ?? widget.minimum) + widget.increment).clamp(widget.minimum, widget.maximum))} ${widget.unit}' : null,
        decreasedValue: canDecrease
            ? '${format.format(((_value ?? widget.minimum) - widget.increment).clamp(widget.minimum, widget.maximum))} ${widget.unit}' : null,
        onIncrease: canIncrease ? () => _adjust(1) : null,
        onDecrease: canDecrease ? () => _adjust(-1) : null,
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: AspectRatio(
              aspectRatio: 1,
              child: LayoutBuilder(builder: (context, constraints) {
                _size = constraints.biggest;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Listener(
                      onPointerDown: _down,
                      onPointerMove: _move,
                      onPointerUp: (event) => _finish(event.pointer),
                      onPointerCancel: (event) => _finish(event.pointer, cancel: true),
                      child: RawGestureDetector(
                        gestures: widget.enabled ? {
                          EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                            () => EagerGestureRecognizer(),
                            (recognizer) {},
                          ),
                        } : const {},
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: _RadialPainter(
                              value: _value,
                              minimum: widget.minimum,
                              maximum: widget.maximum,
                              palette: palette,
                              enabled: widget.enabled,
                              focused: _focused,
                            ),
                          ),
                        ),
                      ),
                    ),
                    IgnorePointer(
                      child: Center(
                        child: SizedBox(
                          width: constraints.maxWidth * 0.55,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(_value == null ? '—' : valueText, style: numeric),
                              ),
                              Text(widget.unit, style: TextStyle(fontSize: 13, color: palette.muted)),
                              const SizedBox(height: KokSpace.s12),
                              Text(hint, textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: palette.muted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

const _start = math.pi * 0.75;
const _sweep = math.pi * 1.5;

class _DialPalette {
  const _DialPalette(this.surface, this.ink, this.muted, this.track, this.active);
  final Color surface;
  final Color ink;
  final Color muted;
  final Color track;
  final Color active;

  static _DialPalette of(BuildContext context, bool energy) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    final scheme = theme.colorScheme;
    if (energy) {
      if (theme.brightness == Brightness.dark) {
        return _DialPalette(
          colors.elevatedSurface, KokBrand.warmIvory, KokBrand.softPistachio,
          Color.alphaBlend(KokBrand.softPistachio.withValues(alpha: 0.18), KokBrand.deepForest),
          KokBrand.softPistachio,
        );
      }
      return _DialPalette(
        colors.elevatedSurface, scheme.onSurface, colors.mutedText,
        Color.alphaBlend(
          KokBrand.softPistachio.withValues(alpha: 0.45), colors.elevatedSurface),
        colors.focused,
      );
    }
    return _DialPalette(scheme.surface, scheme.onSurface,
      colors.mutedText, scheme.surfaceContainerHigh, colors.focused);
  }
}

class _RadialPainter extends CustomPainter {
  _RadialPainter({
    required this.value, required this.minimum, required this.maximum,
    required this.palette, required this.enabled, required this.focused,
  });
  final int? value;
  final int minimum;
  final int maximum;
  final _DialPalette palette;
  final bool enabled;
  final bool focused;

  @override
  bool hitTest(Offset position) {
    // Paint and hit test share the canvas dimensions recorded by paint.
    final point = position / _scale - const Offset(140, 140);
    final angle = (math.atan2(point.dy, point.dx) - _start + math.pi * 2) % (math.pi * 2);
    return enabled && (point.distance - 104).abs() <= 24 && angle <= _sweep;
  }

  double _scale = 1;

  @override
  void paint(Canvas canvas, Size size) {
    _scale = size.width / 280;
    canvas.save();
    canvas.scale(_scale);
    final arc = Rect.fromCircle(center: const Offset(140, 140), radius: 104);
    final paint = Paint()..style = PaintingStyle.stroke..strokeWidth = 14..strokeCap = StrokeCap.round;
    canvas.drawArc(arc, _start, _sweep, false, paint..color = palette.track);
    final progress = value == null ? 0.0 : ((value! - minimum) / (maximum - minimum)).clamp(0.0, 1.0);
    if (progress > 0) {
      canvas.drawArc(arc, _start, _sweep * progress, false,
        paint..color = palette.active.withValues(alpha: enabled ? 1 : 0.45));
    }
    for (var index = 0; index <= 18; index++) {
      final angle = _start + index * math.pi / 12;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        const Offset(140, 140) + direction * (index % 3 == 0 ? 83 : 87),
        const Offset(140, 140) + direction * 91,
        Paint()..color = palette.muted.withValues(alpha: index % 3 == 0 ? 0.85 : 0.45)
          ..strokeWidth = index % 3 == 0 ? 1.5 : 1,
      );
    }
    if (value != null) {
      final angle = _start + _sweep * progress;
      final handle = const Offset(140, 140) + Offset(math.cos(angle), math.sin(angle)) * 104;
      canvas.drawCircle(handle, 11, Paint()..color = palette.active.withValues(alpha: enabled ? 1 : 0.45));
      canvas.drawCircle(handle, 11, Paint()..color = palette.surface
        ..style = PaintingStyle.stroke..strokeWidth = 3);
    }
    if (focused && enabled) {
      canvas.drawArc(Rect.fromCircle(center: const Offset(140, 140), radius: 128),
        _start, _sweep, false, Paint()..color = palette.active
          ..style = PaintingStyle.stroke..strokeWidth = 2);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RadialPainter oldDelegate) => true;
}

