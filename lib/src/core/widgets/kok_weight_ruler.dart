import 'dart:async';
import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';

import '../../../generated/locale_keys.g.dart';
import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/color_provider.dart';
import '../../resources/theme/font_manager.dart';
import '../../resources/theme/kok_tokens.dart';
import 'kok_button.dart';
import 'kok_weight_scale.dart';

export 'kok_weight_scale.dart' show KokWeightUnit;

part 'kok_weight_track.dart';

/// A weight control. The caller owns the selected value and any save work.
class KokWeightRuler extends StatefulWidget {
  const KokWeightRuler({
    super.key,
    required this.kilograms,
    required this.unit,
    required this.onChanged,
    required this.onUnitChanged,
    this.minimumKilograms = 20,
    this.maximumKilograms = 300,
    this.previousKilograms,
    this.onSave,
    this.saveLabel,
    this.feedback,
    this.header,
    this.enabled = true,
    this.requireSelection = false,
    this.title,
    this.footer,
    this.saving = false,
  }) : assert(minimumKilograms > 0),
       assert(maximumKilograms - minimumKilograms >= 0.1 - 1e-9),
       assert(kilograms >= minimumKilograms && kilograms <= maximumKilograms);

  final double kilograms;
  final double? previousKilograms;
  final double minimumKilograms;
  final double maximumKilograms;
  final KokWeightUnit unit;
  final ValueChanged<double> onChanged;
  final ValueChanged<KokWeightUnit> onUnitChanged;
  final ValueChanged<double>? onSave;
  final String? saveLabel;
  final String? feedback;
  final Widget? header;
  final bool enabled;
  final bool requireSelection;
  final String? title;
  final Widget? footer;
  final bool saving;

  @override
  State<KokWeightRuler> createState() => _KokWeightRulerState();
}

class _KokWeightRulerState extends State<KokWeightRuler> {
  final _entry = TextEditingController();
  final _entryFocus = FocusNode();
  final _hapticClock = Stopwatch()..start();
  int _lastHaptic = -50;
  bool _editing = false;
  bool _invalid = false;
  bool _selected = false;
  bool _needsEntrySync = true;
  late double _kilograms;
  late KokWeightScale _scale;
  late NumberFormat _decimal;
  String? _localeTag;

  int get _index => _scale.indexForKilograms(_kilograms);

  @override
  void initState() {
    super.initState();
    _kilograms = widget.kilograms;
    _configureScale();
    _entryFocus.addListener(_handleEntryFocus);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = context.locale.toLanguageTag();
    if (locale != _localeTag) {
      final firstLocale = _localeTag == null;
      _localeTag = locale;
      _decimal = NumberFormat('0.0', locale);
      if (firstLocale) {
        _writeEntry();
        _needsEntrySync = false;
      } else if (!_editing) {
        _needsEntrySync = true;
      }
    }
  }

  @override
  void didUpdateWidget(KokWeightRuler oldWidget) {
    super.didUpdateWidget(oldWidget);
    final scaleChanged = oldWidget.unit != widget.unit ||
        oldWidget.minimumKilograms != widget.minimumKilograms ||
        oldWidget.maximumKilograms != widget.maximumKilograms;
    if (scaleChanged) _configureScale();
    if (widget.kilograms != _kilograms || scaleChanged) {
      _kilograms = widget.kilograms;
      _invalid = false;
      _editing = false;
      _needsEntrySync = true;
    }
    if (!widget.enabled && oldWidget.enabled) {
      _editing = false;
      _needsEntrySync = true;
      _entryFocus.unfocus();
    }
  }

  void _configureScale() {
    assert(widget.minimumKilograms.isFinite && widget.maximumKilograms.isFinite);
    _scale = KokWeightScale(
      unit: widget.unit,
      minimumKilograms: widget.minimumKilograms,
      maximumKilograms: widget.maximumKilograms,
    );
  }

  @override
  void dispose() {
    _entryFocus.removeListener(_handleEntryFocus);
    _entryFocus.dispose();
    _entry.dispose();
    super.dispose();
  }

  String _formatIndex(int index) => _decimal.format(index / 10);

  void _writeEntry() {
    final text = _formatIndex(_index);
    if (_entry.text == text) return;
    _entry.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _handleEntryFocus() {
    if (!_entryFocus.hasFocus && widget.enabled) _commitEntry();
  }

  void _tickHaptic() {
    final platform = Theme.of(context).platform;
    if (platform != TargetPlatform.android && platform != TargetPlatform.iOS) return;
    final now = _hapticClock.elapsedMilliseconds;
    if (now - _lastHaptic < 50) return;
    _lastHaptic = now;
    unawaited(HapticFeedback.selectionClick());
  }

  void _select(int index, {bool haptic = false, bool commitExact = false}) {
    if (!widget.enabled) return;
    final bounded = _scale.clampIndex(index);
    final kilograms = commitExact || bounded != _index ? _scale.kilogramsAt(bounded) : _kilograms;
    final changed = kilograms != _kilograms;
    if (!changed && !_invalid && (!commitExact || _selected)) return;
    setState(() {
      _kilograms = kilograms;
      _invalid = false;
      _selected = true;
    });
    if (!_editing) _writeEntry();
    if (changed) {
      if (haptic) _tickHaptic();
      widget.onChanged(kilograms);
    }
  }

  bool _commitEntry() {
    if (!_editing) return !_invalid;
    _editing = false;
    final index = _scale.indexForEntry(_entry.text);
    if (index == null) {
      setState(() => _invalid = true);
      return false;
    }
    _select(index, commitExact: true);
    _writeEntry();
    return true;
  }

  void _step(int direction) {
    _commitEntry();
    _select(_index + direction, haptic: true);
  }

  void _switchUnit(KokWeightUnit unit) {
    if (unit == widget.unit) return;
    _commitEntry();
    _tickHaptic();
    widget.onUnitChanged(unit);
  }

  String _unitLabel(KokWeightUnit unit) => context.tr(
    unit == KokWeightUnit.kilograms ? LocaleKeys.weight_ruler_kg : LocaleKeys.weight_ruler_lb,
  );

  String _measurement(String value) => context.tr(
    LocaleKeys.weight_ruler_measurement,
    namedArgs: {'value': value, 'unit': _unitLabel(widget.unit)},
  );

  @override
  Widget build(BuildContext context) {
    if (_needsEntrySync) {
      _needsEntrySync = false;
      // Defer notifications to the field if an external update rebuilt it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_editing) _writeEntry();
      });
    }

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = KokColors.of(context);
    final arabic = context.locale.languageCode == 'ar';
    final heroStyle = FontManager.style(KokTypeRole.heroNumber, isArabic: arabic).copyWith(
      color: scheme.onSurface,
      fontSize: KokSpace.s64,
      height: 1.15,
      letterSpacing: arabic ? 0 : -3,
    );
    final mutedStyle = theme.textTheme.labelMedium?.copyWith(color: colors.mutedText);
    final previous = widget.previousKilograms;
    final feedback = _invalid
        ? context.tr(
            LocaleKeys.weight_ruler_invalid,
            namedArgs: {
              'min': _formatIndex(_scale.minimumIndex),
              'max': _formatIndex(_scale.maximumIndex),
              'unit': _unitLabel(widget.unit),
            },
          )
        : widget.feedback;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(KokRadius.r32),
        border: Border.all(color: colors.divider),
      ),
      child: Column(
        children: [
          if (widget.header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                KokLayout.screenPadding, KokSpace.s20, KokLayout.screenPadding, 0,
              ),
              child: widget.header!,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KokLayout.screenPadding, KokSpace.s24, KokLayout.screenPadding, KokSpace.s24,
            ),
            child: Column(
              children: [
                Container(
                  width: KokLayout.inputHeight,
                  height: KokLayout.inputHeight,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(KokRadius.r20),
                  ),
                  child: const KokIcon(KokIconRole.weight, size: KokIconSize.emphasis),
                ),
                const SizedBox(height: KokSpace.s12),
                Semantics(
                  header: true,
                  child: Text(
                    widget.title ?? context.tr(LocaleKeys.weight_ruler_today),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                ExcludeSemantics(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(_formatIndex(_index), textDirection: TextDirection.ltr, style: heroStyle),
                  ),
                ),
                ExcludeSemantics(
                  child: Text(_unitLabel(widget.unit), style: mutedStyle),
                ),
                const SizedBox(height: KokSpace.s16),
                _WeightUnits(
                  unit: widget.unit,
                  labelFor: _unitLabel,
                  onChanged: widget.enabled ? _switchUnit : null,
                ),
              ],
            ),
          ),
          _WeightTrack(
            scale: _scale,
            index: _index,
            enabled: widget.enabled,
            labelFor: (index) => _measurement(_formatIndex(index)),
            onChanged: (index) => _select(index, haptic: true),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              KokLayout.screenPadding, KokSpace.s8, KokLayout.screenPadding, KokSpace.s24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.tr(LocaleKeys.weight_ruler_hint),
                  textAlign: TextAlign.center,
                  style: mutedStyle,
                ),
                const SizedBox(height: KokSpace.s16),
                Center(child: _buildEntry(context, arabic)),
                if (previous != null) ...[
                  const SizedBox(height: KokSpace.s24),
                  _buildComparison(context, previous, arabic),
                ],
                if (widget.footer != null) ...[
                  const SizedBox(height: KokSpace.s20),
                  widget.footer!,
                ],
                if (widget.onSave != null) ...[
                  const SizedBox(height: KokSpace.s20),
                  KokButton(
                    label: widget.saveLabel ?? context.tr(LocaleKeys.weight_ruler_save),
                    loading: widget.saving,
                    onPressed: !widget.enabled || (widget.requireSelection && !_selected && !_editing)
                        ? null
                        : () {
                            if (_commitEntry() && (!widget.requireSelection || _selected)) {
                              widget.onSave?.call(_kilograms);
                            }
                          },
                  ),
                ],
                const SizedBox(height: KokSpace.s8),
                Semantics(
                  liveRegion: true,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: KokSpace.s16),
                    child: feedback == null
                        ? null
                        : Text(
                            feedback,
                            textAlign: TextAlign.center,
                            style: mutedStyle?.copyWith(color: _invalid ? colors.error : colors.success),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntry(BuildContext context, bool arabic) {
    final theme = Theme.of(context);
    final colors = KokColors.of(context);
    OutlineInputBorder border(Color color, {double width = 1}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(KokRadius.r16),
      borderSide: BorderSide(color: color, width: width),
    );

    return TextFieldTapRegion(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 232),
        child: Row(
          textDirection: TextDirection.ltr,
          spacing: KokSpace.s12,
          children: [
            KokIconButton(
              icon: KokIconRole.subtract,
              label: context.tr(LocaleKeys.weight_ruler_decrease),
              outlined: true,
              onPressed: widget.enabled && _index > _scale.minimumIndex ? () => _step(-1) : null,
            ),
            Expanded(
              child: Semantics(
                label: context.tr(LocaleKeys.weight_ruler_entry),
                child: TextField(
                  controller: _entry,
                  focusNode: _entryFocus,
                  enabled: widget.enabled,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_editing) return;
                    if (widget.requireSelection && !_selected) {
                      setState(() => _editing = true);
                    } else {
                      _editing = true;
                    }
                  },
                  onSubmitted: (_) => _commitEntry(),
                  style: FontManager.style(KokTypeRole.metric, isArabic: arabic).copyWith(
                    fontSize: 19,
                    color: widget.enabled ? theme.colorScheme.onSurface : colors.disabledText,
                  ),
                  decoration: InputDecoration(
                    constraints: const BoxConstraints(minHeight: KokLayout.minTarget),
                    contentPadding: const EdgeInsets.symmetric(vertical: KokSpace.s8, horizontal: KokSpace.s4),
                    enabledBorder: border(_invalid ? colors.error : colors.divider),
                    focusedBorder: border(
                      _invalid ? colors.error : colors.focused,
                      width: KokInteraction.focusBorderWidth,
                    ),
                  ),
                ),
              ),
            ),
            KokIconButton(
              icon: KokIconRole.add,
              label: context.tr(LocaleKeys.weight_ruler_increase),
              outlined: true,
              onPressed: widget.enabled && _index < _scale.maximumIndex ? () => _step(1) : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparison(BuildContext context, double previous, bool arabic) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.labelMedium?.copyWith(color: KokColors.of(context).mutedText);
    final amount = FontManager.style(KokTypeRole.metric, isArabic: arabic).copyWith(
      color: scheme.onSurface,
      fontSize: KokSpace.s24,
    );
    final change = _scale.displayValue(_kilograms - previous);
    final signed = change >= 0.05 ? '+${_decimal.format(change)}'
        : _decimal.format(change.abs() < 0.05 ? 0 : change);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(KokRadius.r20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(KokSpace.s16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stack = constraints.maxWidth < 220 ||
                MediaQuery.textScalerOf(context).scale(12) > 18;
            final delta = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr(LocaleKeys.weight_ruler_change), style: muted),
                Text(_measurement(signed), style: amount),
              ],
            );
            final baseline = Column(
              crossAxisAlignment: stack ? CrossAxisAlignment.start : CrossAxisAlignment.end,
              children: [
                Text(context.tr(LocaleKeys.weight_ruler_previous), style: muted),
                Text(
                  _measurement(_decimal.format(_scale.displayValue(previous))),
                  style: amount.copyWith(fontSize: KokSpace.s16),
                ),
              ],
            );
            return stack
                ? Column(
                    spacing: KokSpace.s12,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [delta, baseline],
                  )
                : Row(
                    spacing: KokSpace.s12,
                    children: [Expanded(child: delta), Flexible(child: baseline)],
                  );
          },
        ),
      ),
    );
  }
}

class _WeightUnits extends StatelessWidget {
  const _WeightUnits({required this.unit, required this.labelFor, required this.onChanged});

  final KokWeightUnit unit;
  final String Function(KokWeightUnit unit) labelFor;
  final ValueChanged<KokWeightUnit>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = KokColors.of(context);
    final callback = onChanged;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.tr(LocaleKeys.weight_ruler_unit),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(KokRadius.r16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(KokSpace.s4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.ltr,
            children: [
              for (final choice in KokWeightUnit.values)
                Semantics(
                  selected: choice == unit,
                  inMutuallyExclusiveGroup: true,
                  child: TextButton(
                    onPressed: callback == null ? null : () => callback(choice),
                    style: ButtonStyle(
                      animationDuration: KokMotion.durationOf(context, KokMotion.fast),
                      splashFactory: MediaQuery.disableAnimationsOf(context) ? NoSplash.splashFactory : null,
                      minimumSize: const WidgetStatePropertyAll(Size(62, KokLayout.minTarget)),
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: KokSpace.s12, vertical: KokSpace.s8),
                      ),
                      shape: WidgetStatePropertyAll(
                        RoundedRectangleBorder(borderRadius: BorderRadius.circular(KokRadius.r12)),
                      ),
                      foregroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.disabled)) return colors.disabledText;
                        return choice == unit ? scheme.onPrimary : colors.mutedText;
                      }),
                      backgroundColor: WidgetStatePropertyAll(
                        choice != unit
                            ? Colors.transparent
                            : callback == null
                            ? colors.disabledSurface
                            : scheme.primary,
                      ),
                      overlayColor: WidgetStateProperty.resolveWith((states) {
                        final ink = choice == unit ? scheme.onPrimary : scheme.onSurface;
                        if (states.contains(WidgetState.pressed)) {
                          return ink.withValues(alpha: KokInteraction.pressed);
                        }
                        if (states.contains(WidgetState.hovered)) {
                          return ink.withValues(alpha: KokInteraction.hovered);
                        }
                        return null;
                      }),
                      side: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.focused)
                          ? BorderSide(
                              color: choice == unit ? scheme.onPrimary : colors.focused,
                              width: KokInteraction.focusBorderWidth,
                            )
                          : BorderSide.none),
                    ),
                    child: Text(labelFor(choice)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
