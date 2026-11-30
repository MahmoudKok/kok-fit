part of 'kok_weight_ruler.dart';

// Geometry comes from the approved S1.4.1 reference.
const _rulerHeight = 104.0;
const _rulerTickSpacing = 10.0;
const _tickBaseline = 66.0;
const _tickLabelTop = 72.0;
const _needleHeight = 52.0;
const _needleWidth = 3.0;

class _WeightTrack extends StatefulWidget {
  const _WeightTrack({
    required this.scale,
    required this.index,
    required this.enabled,
    required this.labelFor,
    required this.onChanged,
  });

  final KokWeightScale scale;
  final int index;
  final bool enabled;
  final String Function(int index) labelFor;
  final ValueChanged<int> onChanged;

  @override
  State<_WeightTrack> createState() => _WeightTrackState();
}

class _WeightTrackState extends State<_WeightTrack> {
  late final ScrollController _scroll;
  final _focus = FocusNode();
  Timer? _snap;
  late int _lastIndex;
  bool _syncing = false;
  bool _usingWheel = false;
  bool _draggingWithMouse = false;
  bool _reducedMotion = false;
  PointerDeviceKind? _pointerKind;

  double _offsetFor(int index) => (index - widget.scale.minimumIndex) * _rulerTickSpacing;

  @override
  void initState() {
    super.initState();
    _lastIndex = widget.index;
    _scroll = ScrollController(
      initialScrollOffset: _offsetFor(widget.index),
      keepScrollOffset: false,
    )..addListener(_handleScroll);
  }

  @override
  void didUpdateWidget(_WeightTrack oldWidget) {
    super.didUpdateWidget(oldWidget);
    final boundsChanged = oldWidget.scale.minimumIndex != widget.scale.minimumIndex ||
        oldWidget.scale.maximumIndex != widget.scale.maximumIndex ||
        oldWidget.scale.unit != widget.scale.unit;
    if (boundsChanged || widget.index != _lastIndex || oldWidget.enabled != widget.enabled) {
      _lastIndex = widget.index;
      _scheduleSync();
    }
    if (!widget.enabled && oldWidget.enabled) {
      _draggingWithMouse = false;
      _focus.unfocus();
    }
  }

  @override
  void dispose() {
    _snap?.cancel();
    _scroll
      ..removeListener(_handleScroll)
      ..dispose();
    _focus.dispose();
    super.dispose();
  }

  void _setIndex(int index) {
    if (!widget.enabled || index == _lastIndex) return;
    _lastIndex = index;
    _scheduleSync();
    widget.onChanged(index);
  }

  void _scheduleSync() {
    _snap?.cancel();
    if (_syncing) return;
    _syncing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_scroll.hasClients) _scroll.jumpTo(_offsetFor(_lastIndex));
      _syncing = false;
    });
  }

  void _handleScroll() {
    if (_syncing || !_scroll.hasClients || !widget.enabled) return;
    final index = widget.scale.clampIndex(
      widget.scale.minimumIndex + (_scroll.offset / _rulerTickSpacing).round(),
    );
    if (index == _lastIndex) return;
    _lastIndex = index;
    widget.onChanged(index);
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0 || _syncing || !widget.enabled) return false;
    if (notification is ScrollStartNotification) _snap?.cancel();
    if (notification is ScrollEndNotification) {
      _snap?.cancel();
      _snap = Timer(
        _usingWheel ? const Duration(milliseconds: 110) : Duration.zero,
        _settle,
      );
      _usingWheel = false;
    }
    return false;
  }

  void _settle() {
    if (!_scroll.hasClients || !_scroll.position.hasContentDimensions ||
        _scroll.position.isScrollingNotifier.value || _syncing || !widget.enabled) {
      return;
    }
    final target = _offsetFor(_lastIndex);
    if ((_scroll.offset - target).abs() < 0.01) return;
    final duration = KokMotion.durationOf(context, KokMotion.fast);
    if (duration == Duration.zero) {
      _scroll.jumpTo(target);
    } else {
      unawaited(_scroll.animateTo(target, duration: duration, curve: KokMotion.responsiveCurve));
    }
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (!widget.enabled || !_scroll.hasClients || event is! PointerScrollEvent) return;
    _usingWheel = true;
    if (event.scrollDelta.dy == 0 || event.scrollDelta.dx.abs() > event.scrollDelta.dy.abs()) {
      return;
    }
    // Horizontal signals use Scrollable's native path. Resolve ordinary
    // vertical mouse-wheel signals here when the ruler is under the pointer.
    GestureBinding.instance.pointerSignalResolver.register(event, (_) {
      if (mounted && widget.enabled && _scroll.hasClients) {
        _scroll.position.pointerScroll(event.scrollDelta.dy);
        event.respond(allowPlatformDefault: false);
      }
    });
  }

  bool _stopOnRelease() => _reducedMotion || _pointerKind == PointerDeviceKind.mouse;

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (!widget.enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final next = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowDown => _lastIndex - 1,
      LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowUp => _lastIndex + 1,
      LogicalKeyboardKey.pageDown => _lastIndex - 10,
      LogicalKeyboardKey.pageUp => _lastIndex + 10,
      LogicalKeyboardKey.home => widget.scale.minimumIndex,
      LogicalKeyboardKey.end => widget.scale.maximumIndex,
      _ => null,
    };
    if (next == null) return KeyEventResult.ignored;
    _setIndex(widget.scale.clampIndex(next));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    final canDecrease = widget.enabled && widget.index > widget.scale.minimumIndex;
    final canIncrease = widget.enabled && widget.index < widget.scale.maximumIndex;
    final locale = context.locale;
    final textScaler = MediaQuery.textScalerOf(context);
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    final labelStyle = FontManager.style(
      KokTypeRole.metric,
      isArabic: locale.languageCode == 'ar',
    ).copyWith(fontSize: 12, color: widget.enabled ? colors.mutedText : colors.disabledText);
    final height = math.max(_rulerHeight, _tickLabelTop + textScaler.scale(12) * 1.5 + KokSpace.s4);
    final focused = widget.enabled && _focus.hasFocus;

    return Focus(
      focusNode: _focus,
      includeSemantics: false,
      canRequestFocus: widget.enabled,
      skipTraversal: !widget.enabled,
      onFocusChange: (_) => setState(() {}),
      onKeyEvent: _handleKey,
      child: Semantics(
        slider: true,
        label: context.tr(LocaleKeys.weight_ruler_title),
        value: widget.labelFor(widget.index),
        increasedValue: canIncrease ? widget.labelFor(widget.index + 1) : null,
        decreasedValue: canDecrease ? widget.labelFor(widget.index - 1) : null,
        onIncrease: canIncrease ? () => _setIndex(widget.index + 1) : null,
        onDecrease: canDecrease ? () => _setIndex(widget.index - 1) : null,
        enabled: widget.enabled,
        focusable: widget.enabled,
        focused: focused,
        child: ExcludeSemantics(
          child: SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                fit: StackFit.expand,
                children: [
                  NotificationListener<ScrollNotification>(
                    onNotification: _handleScrollNotification,
                    child: MouseRegion(
                      cursor: !widget.enabled
                          ? SystemMouseCursors.basic
                          : _draggingWithMouse
                          ? SystemMouseCursors.grabbing
                          : SystemMouseCursors.grab,
                      child: Listener(
                        onPointerDown: (event) {
                          if (!widget.enabled) return;
                          _pointerKind = event.kind;
                          _usingWheel = false;
                          _snap?.cancel();
                          _focus.requestFocus();
                          if (event.kind == PointerDeviceKind.mouse &&
                              (event.buttons & kPrimaryMouseButton) != 0) {
                            setState(() => _draggingWithMouse = true);
                          }
                        },
                        onPointerUp: (_) {
                          if (_draggingWithMouse) setState(() => _draggingWithMouse = false);
                        },
                        onPointerCancel: (_) {
                          if (_draggingWithMouse) setState(() => _draggingWithMouse = false);
                        },
                        onPointerSignal: _handlePointerSignal,
                        onPointerPanZoomStart: (event) {
                          _pointerKind = event.kind;
                          _usingWheel = false;
                        },
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context).copyWith(
                            scrollbars: false,
                            overscroll: false,
                            dragDevices: {
                              ...ScrollConfiguration.of(context).dragDevices,
                              PointerDeviceKind.mouse,
                            },
                          ),
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: SingleChildScrollView(
                              controller: _scroll,
                              scrollDirection: Axis.horizontal,
                              physics: !widget.enabled
                                  ? const NeverScrollableScrollPhysics()
                                  : _RulerScrollPhysics(stopOnRelease: _stopOnRelease),
                              child: SizedBox(
                                width: constraints.maxWidth + _offsetFor(widget.scale.maximumIndex),
                                height: height,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: CustomPaint(
                      painter: _RulerPainter(
                        scroll: _scroll,
                        scale: widget.scale,
                        initialOffset: _offsetFor(widget.index),
                        locale: locale,
                        labelStyle: labelStyle,
                        textScaler: textScaler,
                        tick: theme.colorScheme.outline.withValues(
                          alpha: widget.enabled ? 1 : 0.5,
                        ),
                        marker: theme.colorScheme.primary,
                        background: colors.background,
                      ),
                    ),
                  ),
                  if (focused)
                    Positioned.fill(
                      left: KokSpace.s4,
                      right: KokSpace.s4,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: colors.focused, width: KokInteraction.focusBorderWidth),
                            borderRadius: BorderRadius.circular(KokRadius.r12),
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
    );
  }
}

class _RulerScrollPhysics extends ClampingScrollPhysics {
  const _RulerScrollPhysics({required this.stopOnRelease, super.parent});

  @override
  _RulerScrollPhysics applyTo(ScrollPhysics? ancestor) => _RulerScrollPhysics(
    stopOnRelease: stopOnRelease,
    parent: buildParent(ancestor),
  );

  final bool Function() stopOnRelease;

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) =>
      super.createBallisticSimulation(position, stopOnRelease() ? 0 : velocity);
}

class _RulerPainter extends CustomPainter {
  _RulerPainter({
    required this.scroll,
    required this.scale,
    required this.initialOffset,
    required this.locale,
    required this.labelStyle,
    required this.textScaler,
    required this.tick,
    required this.marker,
    required this.background,
  }) : _numbers = NumberFormat('0', locale.toLanguageTag()),
       super(repaint: scroll);

  final ScrollController scroll;
  final KokWeightScale scale;
  final double initialOffset;
  final Locale locale;
  final TextStyle labelStyle;
  final TextScaler textScaler;
  final Color tick;
  final Color marker;
  final Color background;
  final NumberFormat _numbers;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final offset = scroll.hasClients && scroll.position.hasPixels ? scroll.offset : initialOffset;
    final origin = center - offset;
    final first = scale.clampIndex(
      scale.minimumIndex + ((-origin - KokSpace.s24) / _rulerTickSpacing).floor(),
    );
    final last = scale.clampIndex(
      scale.minimumIndex + ((size.width - origin + KokSpace.s24) / _rulerTickSpacing).ceil(),
    );

    final ticks = Paint()..color = tick;
    final labels = TextPainter(
      textDirection: TextDirection.ltr,
      locale: locale,
      textScaler: textScaler,
      maxLines: 1,
    );
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var index = first; index <= last; index++) {
      final major = index % 10 == 0;
      final length = major ? 36.0 : index % 5 == 0 ? KokSpace.s24 : 14.0;
      final width = major ? 2.0 : 1.0;
      final x = origin + (index - scale.minimumIndex) * _rulerTickSpacing;
      canvas.drawRect(
        Rect.fromLTWH(x - width / 2, _tickBaseline - length, width, length),
        ticks,
      );
      if (major) {
        labels.text = TextSpan(text: _numbers.format(index ~/ 10), style: labelStyle);
        labels.layout();
        labels.paint(canvas, Offset(x - labels.width / 2, _tickLabelTop));
      }
    }
    labels.dispose();

    final fadeWidth = math.min(KokSpace.s24, center);
    final transparent = background.withValues(alpha: 0);
    final left = Rect.fromLTWH(0, 0, fadeWidth, size.height);
    final right = Rect.fromLTWH(size.width - fadeWidth, 0, fadeWidth, size.height);
    canvas.drawRect(left, Paint()..shader = LinearGradient(colors: [background, transparent]).createShader(left));
    canvas.drawRect(right, Paint()..shader = LinearGradient(colors: [transparent, background]).createShader(right));

    final needle = Paint()..color = marker;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center - _needleWidth / 2, KokSpace.s8, _needleWidth, _needleHeight),
        const Radius.circular(2),
      ),
      needle,
    );
    canvas.drawPath(
      Path()
        ..moveTo(center - 6, 1)
        ..lineTo(center + 6, 1)
        ..lineTo(center, KokSpace.s8)
        ..close(),
      needle,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_RulerPainter oldDelegate) =>
      oldDelegate.scale != scale || oldDelegate.initialOffset != initialOffset ||
      oldDelegate.locale != locale || oldDelegate.labelStyle != labelStyle ||
      oldDelegate.textScaler != textScaler || oldDelegate.tick != tick ||
      oldDelegate.marker != marker || oldDelegate.background != background;
}
