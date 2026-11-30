import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/theme/font_manager.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/domain/record_amount.dart';
import '../../../logging/domain/record_time.dart';
import '../../domain/entities/personal_profile.dart';
import 'profile_format.dart';

class ProfileHeightControl extends StatefulWidget {
  const ProfileHeightControl({
    super.key,
    required this.millimetres,
    required this.unit,
    required this.onChanged,
  });

  final int? millimetres;
  final ProfileHeightUnit unit;
  final ValueChanged<int?> onChanged;

  @override
  State<ProfileHeightControl> createState() => _ProfileHeightControlState();
}

class _ProfileHeightControlState extends State<ProfileHeightControl> {
  static const _min = 400;
  static const _max = 2700;
  static const _extent = 24.0;
  final _haptic = Stopwatch()..start();
  late final FixedExtentScrollController _wheel;
  late int _index;

  bool get _imperial => widget.unit == ProfileHeightUnit.feetAndInches;
  double get _scale => _imperial ? 25.4 : 10;
  int get _bottom => (_min / _scale).ceil();
  int get _top => (_max / _scale).floor();
  int get _indexFromValue => _top - ((widget.millimetres ?? 1700) / _scale).round().clamp(_bottom, _top).toInt();

  @override
  void initState() {
    super.initState();
    _index = _indexFromValue;
    _wheel = FixedExtentScrollController(initialItem: _index);
  }

  @override
  void didUpdateWidget(covariant ProfileHeightControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.millimetres == oldWidget.millimetres || _index == _indexFromValue) return;
    _index = _indexFromValue;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _wheel.hasClients && _wheel.selectedItem != _index) {
        _wheel.jumpToItem(_index);
      }
    });
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  Future<void> _enterHeight() async {
    final value = await showDialog<int>(context: context,
      builder: (_) => _HeightEntry(unit: widget.unit, millimetres: widget.millimetres));
    if (mounted && value != null) widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = FontManager.style(KokTypeRole.heroNumber, isArabic: context.locale.languageCode == 'ar');
    final value = profileHeight(context, widget.millimetres, widget.unit);
    return KokSurfaceCard(
      variant: KokSurfaceVariant.tonal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s12,
        children: [
          Text(value, textAlign: TextAlign.center, style: widget.millimetres == null
              ? Theme.of(context).textTheme.titleLarge : style),
          SizedBox(
            height: 224,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(children: [
                  Expanded(child: Center(child: CustomPaint(
                    size: const Size(72, 152), painter: _Silhouette(scheme.primary.withValues(alpha: .44)),
                  ))),
                  Expanded(child: ListWheelScrollView.useDelegate(
                    controller: _wheel,
                    itemExtent: _extent,
                    diameterRatio: 5,
                    perspective: .001,
                    physics: const FixedExtentScrollPhysics(),
                    onSelectedItemChanged: (index) {
                      if (index == _index) return;
                      _index = index;
                      if (_haptic.elapsedMilliseconds > 55) {
                        _haptic.reset();
                        unawaited(HapticFeedback.selectionClick());
                      }
                      widget.onChanged(((_top - index) * _scale).round());
                    },
                    childDelegate: ListWheelChildBuilderDelegate(
                      childCount: _top - _bottom + 1,
                      builder: (context, index) {
                        final amount = _top - index;
                        final major = amount % (_imperial ? 6 : 5) == 0;
                        return Semantics(
                          label: profileHeight(context, (amount * _scale).round(), widget.unit),
                          excludeSemantics: true,
                          child: Row(spacing: KokSpace.s8, children: [
                            SizedBox(width: 26, child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Container(width: major ? 26 : 13, height: 1, color: scheme.outline),
                            )),
                            if (major) Flexible(child: Text(profileNumber(context, amount),
                              overflow: TextOverflow.ellipsis)),
                          ]),
                        );
                      },
                    ),
                  )),
                ]),
                IgnorePointer(child: Divider(color: scheme.primary, thickness: 2, height: 2)),
              ],
            ),
          ),
          KokButton(label: context.tr(LocaleKeys.profile_enter_height), onPressed: _enterHeight,
            variant: KokButtonVariant.outlined),
          if (widget.millimetres != null)
            KokButton(label: context.tr(LocaleKeys.profile_clear), onPressed: () => widget.onChanged(null),
              variant: KokButtonVariant.text),
        ],
      ),
    );
  }
}

class _HeightEntry extends StatefulWidget {
  const _HeightEntry({required this.unit, required this.millimetres});

  final ProfileHeightUnit unit;
  final int? millimetres;

  @override
  State<_HeightEntry> createState() => _HeightEntryState();
}

class _HeightEntryState extends State<_HeightEntry> {
  late final TextEditingController _first;
  late final TextEditingController _second;
  bool _invalid = false;
  bool get _imperial => widget.unit == ProfileHeightUnit.feetAndInches;

  @override
  void initState() {
    super.initState();
    final mm = widget.millimetres;
    final inches = mm == null ? 0 : (mm / 25.4).round();
    _first = TextEditingController(text: mm == null ? '' : (_imperial ? inches ~/ 12 : mm / 10).toString());
    _second = TextEditingController(text: mm == null ? '' : (inches % 12).toString());
  }

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  void _apply() {
    try {
      final first = parseRecordAmount(_first.text, decimalPlaces: _imperial ? 0 : 1);
      final inches = _imperial ? parseRecordAmount(_second.text) ?? 0 : 0;
      if (first != null && inches < 12 && first <= _ProfileHeightControlState._max) {
        final mm = _imperial ? ((first * 12 + inches) * 25.4).round() : first;
        if (mm >= _ProfileHeightControlState._min && mm <= _ProfileHeightControlState._max) {
          Navigator.pop(context, mm);
          return;
        }
      }
    } on RecordFailure {
      // The form remains open so the entry can be corrected.
    }
    setState(() => _invalid = true);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.tr(LocaleKeys.profile_enter_height)),
    scrollable: true,
    content: Column(spacing: KokSpace.s12, children: [
      KokInput(label: context.tr(_imperial ? LocaleKeys.profile_feet : LocaleKeys.profile_height_cm),
        controller: _first, kind: KokInputKind.number, allowDecimals: !_imperial,
        errorText: _invalid ? context.tr(LocaleKeys.profile_invalid) : null),
      if (_imperial)
        KokInput(label: context.tr(LocaleKeys.profile_inches), controller: _second,
          kind: KokInputKind.number, allowDecimals: false),
    ]),
    actions: [
      KokButton(label: context.tr(LocaleKeys.selectors_cancel), onPressed: () => Navigator.pop(context),
        variant: KokButtonVariant.text),
      KokButton(label: context.tr(LocaleKeys.profile_apply), onPressed: _apply),
    ],
  );
}

class _Silhouette extends CustomPainter {
  const _Silhouette(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint()..color = color;
    final x = size.width / 2;
    canvas.drawCircle(Offset(x, 15), 12, brush);
    final path = Path()
      ..moveTo(x - 9, 32)
      ..quadraticBezierTo(x - 24, 34, x - 28, 55)
      ..lineTo(x - 32, 87)
      ..lineTo(x - 22, 88)
      ..lineTo(x - 15, 58)
      ..lineTo(x - 13, 146)
      ..lineTo(x - 3, 146)
      ..lineTo(x, 97)
      ..lineTo(x + 3, 146)
      ..lineTo(x + 13, 146)
      ..lineTo(x + 15, 58)
      ..lineTo(x + 22, 88)
      ..lineTo(x + 32, 87)
      ..lineTo(x + 28, 55)
      ..quadraticBezierTo(x + 24, 34, x + 9, 32)
      ..close();
    canvas.drawPath(path, brush);
  }

  @override
  bool shouldRepaint(_Silhouette oldDelegate) => oldDelegate.color != color;
}
