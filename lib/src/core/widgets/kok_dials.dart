part of 'kok_radial_control.dart';

/// Commits a focused numerical entry before the surrounding form is saved.
class KokDialEntryController {
  _DialCardState? _state;

  bool commit() {
    final state = _state;
    if (state == null) return false;
    state._commit();
    return !state._error;
  }
}

class KokCalorieDial extends StatelessWidget {
  const KokCalorieDial({
    super.key, required this.value, required this.onChanged,
    this.minimum = 0, this.maximum = 1500, this.increment = 10,
    this.enabled = true, this.haptics = true,
    this.onChangeStart, this.onChangeEnd,
    this.entryController,
    this.dialWidth = 280,
  });

  final int? value;
  final int minimum;
  final int maximum;
  final int increment;
  final bool enabled;
  final bool haptics;
  final ValueChanged<int?> onChanged;
  final ValueChanged<int?>? onChangeStart;
  final ValueChanged<int?>? onChangeEnd;
  final KokDialEntryController? entryController;
  final double dialWidth;

  @override
  Widget build(BuildContext context) => _DialCard(
    value: value, minimum: minimum, maximum: maximum, increment: increment,
    enabled: enabled, haptics: haptics, energy: true,
    onChanged: onChanged, onChangeStart: onChangeStart, onChangeEnd: onChangeEnd,
    entryController: entryController, dialWidth: dialWidth,
  );
}

class KokDurationDial extends StatelessWidget {
  const KokDurationDial({
    super.key, required this.value, required this.onChanged,
    this.minimum = 1, this.maximum = 180, this.increment = 1,
    this.enabled = true, this.haptics = true,
    this.onChangeStart, this.onChangeEnd,
    this.entryController,
  });

  final int value;
  final int minimum;
  final int maximum;
  final int increment;
  final bool enabled;
  final bool haptics;
  final ValueChanged<int> onChanged;
  final ValueChanged<int>? onChangeStart;
  final ValueChanged<int>? onChangeEnd;
  final KokDialEntryController? entryController;

  @override
  Widget build(BuildContext context) => _DialCard(
    value: value, minimum: minimum, maximum: maximum, increment: increment,
    enabled: enabled, haptics: haptics, energy: false,
    onChanged: (value) => onChanged(value!),
    onChangeStart: (value) => onChangeStart?.call(value!),
    onChangeEnd: (value) => onChangeEnd?.call(value!),
    entryController: entryController,
  );
}

class _DialCard extends StatefulWidget {
  const _DialCard({
    required this.value, required this.minimum, required this.maximum,
    required this.increment, required this.enabled, required this.haptics,
    required this.energy, required this.onChanged,
    required this.onChangeStart, required this.onChangeEnd,
    this.entryController,
    this.dialWidth = 280,
  });

  final int? value;
  final int minimum;
  final int maximum;
  final int increment;
  final bool enabled;
  final bool haptics;
  final bool energy;
  final ValueChanged<int?> onChanged;
  final ValueChanged<int?>? onChangeStart;
  final ValueChanged<int?>? onChangeEnd;
  final KokDialEntryController? entryController;
  final double dialWidth;

  @override
  State<_DialCard> createState() => _DialCardState();
}

class _DialCardState extends State<_DialCard> {
  final _entry = TextEditingController();
  final _focus = FocusNode();
  final _clock = Stopwatch()..start();
  int _lastHaptic = -50;
  int? _known;
  int? _knownBeforeGesture;
  late int? _value;
  bool _error = false;
  bool _dirty = false;
  String? _locale;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
    _known = widget.value;
    _focus.addListener(_blur);
    widget.entryController?._state = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = context.locale.toLanguageTag();
    if (locale != _locale) {
      _locale = locale;
      if (!_dirty) _syncEntry();
    }
  }

  @override
  void didUpdateWidget(_DialCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.entryController != oldWidget.entryController) {
      oldWidget.entryController?._state = null;
      widget.entryController?._state = this;
    }
    if (widget.value != _value || widget.minimum != oldWidget.minimum ||
        widget.maximum != oldWidget.maximum || widget.increment != oldWidget.increment ||
        widget.enabled != oldWidget.enabled) {
      _value = widget.value;
      _known = widget.value ?? _known;
      _dirty = false;
      _error = false;
      _syncEntry();
    }
  }

  void _syncEntry() => _entry.text = _value == null ? '' : NumberFormat('0', _locale).format(_value);

  void _blur() {
    if (!_focus.hasFocus && widget.enabled) _commit();
  }

  @override
  void dispose() {
    widget.entryController?._state = null;
    _focus.removeListener(_blur);
    _focus.dispose();
    _entry.dispose();
    super.dispose();
  }

  void _change(int? value) {
    setState(() {
      _value = value;
      _known = value ?? _known;
      _error = false;
      _dirty = false;
    });
    _syncEntry();
    widget.onChanged(value);
  }

  void _discrete(int? value) {
    if (!widget.enabled) return;
    widget.onChangeStart?.call(_value);
    if (value != _value) {
      if (widget.haptics && _clock.elapsedMilliseconds - _lastHaptic >= 50 &&
          [TargetPlatform.android, TargetPlatform.iOS].contains(Theme.of(context).platform)) {
        _lastHaptic = _clock.elapsedMilliseconds;
        HapticFeedback.selectionClick();
      }
      _change(value);
    }
    widget.onChangeEnd?.call(value);
  }

  void _commit() {
    if (!_dirty) return;
    final text = _entry.text.trim().replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
      final digit = match[0]!.codeUnitAt(0);
      return (digit >= 0x06f0 ? digit - 0x06f0 : digit - 0x0660).toString();
    });
    if (text.isEmpty && _value == null) {
      _dirty = false;
      return;
    }
    final valid = RegExp(r'^(?:[0-9]+|[0-9]{1,3}(?:[,٬][0-9]{3})+)$').hasMatch(text);
    final value = valid ? int.tryParse(text.replaceAll(RegExp('[,٬]'), '')) : null;
    if (value == null || value < widget.minimum || value > 9007199254740991) {
      setState(() => _error = true);
      return;
    }
    _dirty = false;
    _discrete(value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _DialPalette.of(context, widget.energy);
    final theme = Theme.of(context);
    final format = NumberFormat('0', context.locale.toLanguageTag());
    final title = context.tr(widget.energy ? LocaleKeys.radial_calories : LocaleKeys.radial_duration);
    final unit = context.tr(widget.energy ? LocaleKeys.radial_kcal : LocaleKeys.radial_minutes);
    final buttonStyle = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(56, 48)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 11, vertical: 8)),
      animationDuration: KokMotion.durationOf(context, KokMotion.fast),
      foregroundColor: WidgetStateProperty.resolveWith((states) =>
          palette.ink.withValues(alpha: states.contains(WidgetState.disabled) ? 0.45 : 1)),
      side: WidgetStatePropertyAll(BorderSide(color: palette.muted)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(KokRadius.r12))),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(26),
        border: theme.brightness == Brightness.dark
            ? null
            : Border.all(color: KokColors.of(context).divider),
      ),
      child: Padding(
        padding: const EdgeInsets.all(KokSpace.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(color: palette.muted)),
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: widget.dialWidth),
                child: KokRadialControl(
                  value: _value, minimum: widget.minimum, maximum: widget.maximum,
                  increment: widget.increment, label: title, unit: unit,
                  enabled: widget.enabled, haptics: widget.haptics, energy: widget.energy,
                  onChanged: _change,
                  onChangeStart: (value) {
                    _knownBeforeGesture = _known;
                    widget.onChangeStart?.call(value);
                  },
                  onChangeEnd: (value) {
                    if (value == null) _known = _knownBeforeGesture;
                    widget.onChangeEnd?.call(value);
                  },
                ),
              ),
            ),
            TextFieldTapRegion(
              child: Column(
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 6, runSpacing: KokSpace.s8,
                      children: [
                        for (final amount in widget.energy ? [-100, -50, 50, 100] : [15, 30, 45, 60])
                          Semantics(
                            selected: widget.energy ? null : _value == amount,
                            child: OutlinedButton(
                              style: buttonStyle.copyWith(
                                backgroundColor: WidgetStatePropertyAll(
                                  !widget.energy && _value == amount ? palette.active : Colors.transparent),
                                foregroundColor: WidgetStateProperty.resolveWith((states) =>
                                  (!widget.energy && _value == amount ? palette.surface : palette.ink)
                                    .withValues(alpha: states.contains(WidgetState.disabled) ? 0.45 : 1)),
                              ),
                              onPressed: !widget.enabled || (!widget.energy && amount < widget.minimum)
                                  ? null : () => _discrete(widget.energy
                                      ? math.max(widget.minimum, (_value ?? _known ?? widget.minimum) + amount)
                                      : amount),
                              child: Text(widget.energy
                                  ? '${amount > 0 ? '+' : '−'}${format.format(amount.abs())}'
                                  : '${format.format(amount)} $unit'),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: KokSpace.s20),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: KokSpace.s12, runSpacing: KokSpace.s8,
                    children: [
                      Text(context.tr(LocaleKeys.radial_exact),
                        style: theme.textTheme.bodySmall?.copyWith(color: palette.muted)),
                      SizedBox(
                        width: 110,
                        child: Focus(
                          onKeyEvent: (_, event) {
                            if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.escape) {
                              _dirty = false;
                              setState(() => _error = false);
                              _syncEntry();
                              _focus.unfocus();
                              return KeyEventResult.handled;
                            }
                            return KeyEventResult.ignored;
                          },
                          child: Semantics(
                            label: '$title ${context.tr(LocaleKeys.radial_exact)}',
                            child: TextField(
                              controller: _entry, focusNode: _focus,
                              enabled: widget.enabled, textDirection: TextDirection.ltr,
                              textAlign: TextAlign.center,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              style: theme.textTheme.bodyLarge?.copyWith(color: palette.ink),
                              onChanged: (_) => setState(() { _dirty = true; _error = false; }),
                              onSubmitted: (_) => _commit(),
                              decoration: InputDecoration(
                                filled: false,
                                hintText: _value == null ? context.tr(LocaleKeys.radial_unknown) : null,
                                hintStyle: TextStyle(color: palette.muted),
                                contentPadding: const EdgeInsets.all(KokSpace.s8),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(KokRadius.r12),
                                  borderSide: BorderSide(color: _error ? KokColors.of(context).error : palette.muted)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(KokRadius.r12),
                                  borderSide: BorderSide(color: palette.active, width: 2)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (widget.energy) ...[
                    const SizedBox(height: KokSpace.s12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: buttonStyle,
                        onPressed: widget.enabled ? () => _discrete(
                          _value == null ? _known ?? widget.minimum : null) : null,
                        child: Text(context.tr(_value == null
                            ? LocaleKeys.radial_restore : LocaleKeys.radial_unknown)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: KokSpace.s12),
            Semantics(
              liveRegion: true,
              child: Text(
                context.tr(_error ? LocaleKeys.radial_invalid
                    : _value == null ? LocaleKeys.radial_unknown_help
                    : _value! > widget.maximum ? LocaleKeys.radial_overflow_help : LocaleKeys.radial_help,
                  namedArgs: {'minimum': format.format(widget.minimum)}),
                style: theme.textTheme.bodySmall?.copyWith(color: palette.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

