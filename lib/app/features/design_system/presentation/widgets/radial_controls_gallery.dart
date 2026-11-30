import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_radial_control.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';

class RadialControlsGallery extends StatelessWidget {
  const RadialControlsGallery({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final width = constraints.maxWidth >= 690
        ? (constraints.maxWidth - KokSpace.s20) / 2 : constraints.maxWidth;
    return Wrap(
      spacing: KokSpace.s20, runSpacing: KokSpace.s20,
      children: [
        SizedBox(width: width, child: const _Example(energy: true)),
        SizedBox(width: width, child: const _Example(energy: false)),
      ],
    );
  });
}

class _Example extends StatefulWidget {
  const _Example({required this.energy});
  final bool energy;
  @override
  State<_Example> createState() => _ExampleState();
}

class _ExampleState extends State<_Example> {
  late int? _value = widget.energy ? 650 : 30;
  bool _enabled = true;
  bool _reduced = false;
  int _reset = 0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KokSpace.s12,
      children: [
        MediaQuery(
          data: media.copyWith(disableAnimations: media.disableAnimations || _reduced),
          child: widget.energy
              ? KokCalorieDial(
                  key: ValueKey(_reset), value: _value, enabled: _enabled,
                  onChanged: (value) => setState(() => _value = value))
              : KokDurationDial(
                  key: ValueKey(_reset), value: _value!, enabled: _enabled,
                  onChanged: (value) => setState(() => _value = value)),
        ),
        Wrap(
          spacing: KokSpace.s8, runSpacing: KokSpace.s8,
          children: [
            for (final (key, value) in [
              (LocaleKeys.radial_minimum, widget.energy ? 0 : 1),
              (LocaleKeys.radial_maximum, widget.energy ? 1500 : 180),
              (LocaleKeys.radial_external, widget.energy ? 1850 : 240),
            ])
              KokButton(
                label: context.tr(key), variant: KokButtonVariant.outlined,
                onPressed: () => setState(() => _value = value)),
            KokButton(
              label: context.tr(LocaleKeys.gallery_reset),
              variant: KokButtonVariant.text,
              onPressed: () => setState(() {
                _value = widget.energy ? 650 : 30;
                _enabled = true;
                _reset++;
              })),
          ],
        ),
        KokSwitch(label: context.tr(LocaleKeys.theme_preview_state_disabled),
          value: !_enabled, onChanged: (value) => setState(() => _enabled = !value)),
        KokSwitch(label: context.tr(LocaleKeys.radial_reduced),
          value: _reduced, onChanged: (value) => setState(() => _reduced = value)),
      ],
    );
  }
}

