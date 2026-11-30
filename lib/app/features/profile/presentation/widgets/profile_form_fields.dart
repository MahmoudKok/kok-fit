import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart' show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoTheme, CupertinoThemeData;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_selection_tile.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/core/widgets/kok_weight_ruler.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/domain/record_time.dart';
import '../../domain/entities/personal_profile.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_form.dart';
import '../bloc/profile_state.dart';
import 'profile_format.dart';
import 'profile_height_control.dart';

class ProfileFormFields extends StatelessWidget {
  const ProfileFormFields({super.key, required this.section, required this.state, this.summary = false});

  final ProfileSection section;
  final ProfileState state;
  final bool summary;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ProfileBloc>();
    final form = state.form;
    void change(ProfileForm Function(ProfileForm) update) => bloc.add(ProfileChanged(update));
    void setSex(BiologicalSex? value) => change((current) => current.copyWith(
      personal: (name: current.personal.name, birth: current.personal.birth, sex: value),
    ));
    void setWeightUnit(ProfileWeightUnit unit) => change((current) => current.copyWith(
      units: (weight: unit, height: current.units.height),
    ));
    void setHeightUnit(ProfileHeightUnit unit) => change((current) => current.copyWith(
      units: (weight: current.units.weight, height: unit),
    ));
    void setWeight(int? grams) => change((current) => current.copyWith(
      baseline: (grams: grams, date: current.baseline.date),
    ));
    Widget heightUnits() => _UnitPicker(
      label: context.tr(LocaleKeys.profile_height_unit),
      values: ProfileHeightUnit.values,
      selected: form.units.height,
      labelFor: (value) => context.tr(value == ProfileHeightUnit.centimetres
          ? LocaleKeys.profile_height_cm : LocaleKeys.profile_height_ft_in),
      onSelected: setHeightUnit,
    );
    Widget weightUnits() => _UnitPicker(
      label: context.tr(LocaleKeys.profile_weight_unit),
      values: ProfileWeightUnit.values,
      selected: form.units.weight,
      labelFor: (value) => context.tr(value == ProfileWeightUnit.kilograms
          ? LocaleKeys.weight_ruler_kg : LocaleKeys.weight_ruler_lb),
      onSelected: setWeightUnit,
    );
    Widget currency() => _ProfileTextInput(
      initial: form.currency,
      label: context.tr(LocaleKeys.profile_currency),
      helper: context.tr(LocaleKeys.profile_currency_help),
      onChanged: (value) => change((current) => current.copyWith(currency: value)),
    );
    final heading = Theme.of(context).textTheme.titleMedium;
    final children = switch (section) {
      ProfileSection.personal => [
        _ProfileTextInput(initial: form.personal.name, label: context.tr(LocaleKeys.profile_name),
          error: state.problem == ProfileProblem.name ? context.tr(LocaleKeys.profile_name_required) : null,
          onChanged: (value) => change((current) => current.copyWith(
            personal: (name: value, birth: current.personal.birth, sex: current.personal.sex),
          ))),
        _DateField(label: context.tr(LocaleKeys.profile_birth), value: form.personal.birth,
          onChanged: (date) => change((current) => current.copyWith(
            personal: (name: current.personal.name, birth: date, sex: current.personal.sex),
          ))),
        Text(context.tr(LocaleKeys.profile_sex), style: heading),
        RadioGroup<String>(
          groupValue: form.personal.sex?.name,
          onChanged: (value) => setSex(value == null ? null : BiologicalSex.values.byName(value)),
          child: Row(spacing: KokSpace.s8, children: [
            for (final sex in BiologicalSex.values)
              Expanded(child: KokSelectionTile(value: sex.name,
                icon: sex == BiologicalSex.female ? KokIconRole.female : KokIconRole.male,
                label: context.tr(sex == BiologicalSex.female ? LocaleKeys.profile_female : LocaleKeys.profile_male))),
          ]),
        ),
        KokButton(label: context.tr(LocaleKeys.profile_skip_sex),
          onPressed: form.personal.sex == null ? null : () => setSex(null),
          variant: KokButtonVariant.text),
      ],
      ProfileSection.height => [
        heightUnits(),
        ProfileHeightControl(key: ValueKey(form.units.height), millimetres: form.height,
          unit: form.units.height, onChanged: (value) => change((current) => current.copyWith(height: () => value))),
      ],
      ProfileSection.baseline => [
        KokSurfaceCard(child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s8,
          children: [
            Text(context.tr(LocaleKeys.profile_start_weight), style: heading),
            Text(profileWeight(context, form.baseline.grams, form.units.weight),
              style: Theme.of(context).textTheme.headlineSmall),
            KokButton(label: context.tr(LocaleKeys.profile_set_weight), icon: KokIconRole.weight,
              onPressed: () async {
                final result = await _pickWeight(context, form, state.latestGrams);
                if (!context.mounted || result == null) return;
                change((current) => current.copyWith(
                  baseline: (grams: result.grams, date: current.baseline.date),
                  units: (weight: result.unit, height: current.units.height),
                ));
              }),
            if (state.latestGrams case final grams?)
              KokButton(label: context.tr(LocaleKeys.profile_use_latest, namedArgs: {
                'weight': profileWeight(context, grams, form.units.weight),
              }), onPressed: () => setWeight(grams), variant: KokButtonVariant.outlined),
            if (form.baseline.grams != null)
              KokButton(label: context.tr(LocaleKeys.profile_clear), onPressed: () => setWeight(null),
                variant: KokButtonVariant.text),
          ],
        )),
        if (state.weightFailed) ...[
          Text(context.tr(LocaleKeys.profile_weight_failed)),
          KokButton(label: context.tr(LocaleKeys.log_retry),
            onPressed: () => bloc.add(const ProfileOpened()), variant: KokButtonVariant.text),
        ],
        _DateField(label: context.tr(LocaleKeys.profile_start_date), value: form.baseline.date,
          onChanged: (date) => change((current) => current.copyWith(
            baseline: (grams: current.baseline.grams, date: date),
          ))),
      ],
      ProfileSection.activity => [
        for (final (index, option) in _activityOptions.indexed)
          _ActivityCard(option: option, level: index + 1, selected: form.activity == option.level,
            onTap: () => change((current) => current.copyWith(activity: () => option.level))),
        if (form.activity == ProfileActivityLevel.extraActive)
          Text(context.tr(LocaleKeys.profile_extra_active)),
        if (form.activity != null)
          KokButton(label: context.tr(LocaleKeys.profile_clear),
            onPressed: () => change((current) => current.copyWith(activity: () => null)),
            variant: KokButtonVariant.text),
      ],
      ProfileSection.preferences => [
        weightUnits(),
        heightUnits(),
        if (summary) ...[
          currency(),
          KokSurfaceCard(variant: KokSurfaceVariant.tonal, child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, spacing: KokSpace.s8,
            children: [
              Text(context.tr(LocaleKeys.profile_summary), style: heading),
              Text(form.personal.name),
              Text(profileHeight(context, form.height, form.units.height)),
              Text(profileWeight(context, form.baseline.grams, form.units.weight)),
              Text(profileDate(context, form.baseline.date)),
            ],
          )),
        ],
      ],
      ProfileSection.currency => [currency()],
    };
    return IgnorePointer(
      ignoring: state.busy,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s12, children: children),
    );
  }
}

class _ProfileTextInput extends StatefulWidget {
  const _ProfileTextInput({
    required this.initial, required this.label, required this.onChanged, this.error, this.helper,
  });

  final String initial;
  final String label;
  final String? error;
  final String? helper;
  final ValueChanged<String> onChanged;

  @override
  State<_ProfileTextInput> createState() => _ProfileTextInputState();
}

class _ProfileTextInputState extends State<_ProfileTextInput> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KokInput(label: widget.label, controller: _controller,
    onChanged: widget.onChanged, errorText: widget.error, helperText: widget.helper);
}

class _UnitPicker<T> extends StatelessWidget {
  const _UnitPicker({required this.label, required this.values, required this.selected,
    required this.labelFor, required this.onSelected});

  final String label;
  final List<T> values;
  final T selected;
  final String Function(T) labelFor;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: KokSpace.s4,
    children: [
      Text(label, style: Theme.of(context).textTheme.titleMedium),
      Wrap(spacing: KokSpace.s8, runSpacing: KokSpace.s4, children: [
        for (final value in values)
          ChoiceChip(label: Text(labelFor(value)), selected: value == selected,
            onSelected: (_) => onSelected(value)),
      ]),
    ],
  );
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onChanged});

  final String label;
  final String? value;
  final ValueChanged<String?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final now = DateUtils.dateOnly(DateTime.now());
    final stored = value == null ? null : DateTime.parse(value!);
    final initial = stored == null || stored.isAfter(now) ? now : stored;
    var pending = initial;
    final selected = await showModalBottomSheet<DateTime>(
      context: context,
      useSafeArea: true,
      sheetAnimationStyle: KokMotion.styleOf(context),
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(KokLayout.screenPadding),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KokSpace.s12, children: [
              Text(label, style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 200, child: CupertinoTheme(
                data: CupertinoThemeData(brightness: Theme.of(context).brightness),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: initial,
                  maximumDate: now,
                  minimumYear: stored == null ? now.year - 120 : math.min(stored.year, now.year - 120),
                  maximumYear: now.year,
                  onDateTimeChanged: (date) => pending = date,
                ),
              )),
              KokButton(label: context.tr(LocaleKeys.profile_apply),
                onPressed: () => Navigator.pop(context, pending)),
            ]),
        ),
      ),
    );
    if (context.mounted && selected != null) onChanged(calendarDate(selected));
  }

  @override
  Widget build(BuildContext context) => KokSurfaceCard(
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s8, children: [
      Text(label, style: Theme.of(context).textTheme.titleMedium),
      KokButton(label: value == null ? context.tr(LocaleKeys.profile_select_date) : profileDate(context, value),
        icon: KokIconRole.calendar, onPressed: () => _pick(context), variant: KokButtonVariant.outlined),
      if (value != null)
        KokButton(label: context.tr(LocaleKeys.profile_clear), onPressed: () => onChanged(null),
          variant: KokButtonVariant.text),
    ]),
  );
}

typedef _WeightChoice = ({int grams, ProfileWeightUnit unit});

Future<_WeightChoice?> _pickWeight(BuildContext context, ProfileForm form, int? latest) {
  final reference = form.baseline.grams ?? latest;
  final kilograms = (reference ?? 70000) / 1000;
  var unit = form.units.weight;
  return showModalBottomSheet<_WeightChoice>(
    context: context, isScrollControlled: true, useSafeArea: true,
    isDismissible: false, enableDrag: false,
    sheetAnimationStyle: KokMotion.styleOf(context),
    builder: (context) => StatefulBuilder(builder: (context, setState) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(KokSpace.s12, KokSpace.s12, KokSpace.s12,
          MediaQuery.viewInsetsOf(context).bottom + KokSpace.s12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Align(alignment: AlignmentDirectional.centerEnd, child: KokButton(
            label: context.tr(LocaleKeys.selectors_cancel),
            onPressed: () => Navigator.pop(context), variant: KokButtonVariant.text,
          )),
          KokWeightRuler(
            kilograms: kilograms,
            minimumKilograms: math.min(20.0, kilograms),
            maximumKilograms: math.max(300.0, kilograms),
            unit: unit == ProfileWeightUnit.kilograms ? KokWeightUnit.kilograms : KokWeightUnit.pounds,
            requireSelection: reference == null,
            title: context.tr(LocaleKeys.profile_start_weight),
            saveLabel: context.tr(LocaleKeys.profile_apply),
            onChanged: (_) {},
            onUnitChanged: (value) => setState(() => unit = value == KokWeightUnit.kilograms
                ? ProfileWeightUnit.kilograms : ProfileWeightUnit.pounds),
            onSave: (value) => Navigator.pop(context, (grams: (value * 1000).round(), unit: unit)),
          ),
        ]),
      ),
    )),
  );
}

typedef _ActivityOption = ({ProfileActivityLevel level, String title, String detail, KokIconRole icon});

const _activityOptions = <_ActivityOption>[
  (level: ProfileActivityLevel.sedentary, title: LocaleKeys.profile_sedentary,
    detail: LocaleKeys.profile_sedentary_desc, icon: KokIconRole.today),
  (level: ProfileActivityLevel.lightlyActive, title: LocaleKeys.profile_lightly_active,
    detail: LocaleKeys.profile_lightly_active_desc, icon: KokIconRole.walking),
  (level: ProfileActivityLevel.moderatelyActive, title: LocaleKeys.profile_moderately_active,
    detail: LocaleKeys.profile_moderately_active_desc, icon: KokIconRole.cycling),
  (level: ProfileActivityLevel.veryActive, title: LocaleKeys.profile_very_active,
    detail: LocaleKeys.profile_very_active_desc, icon: KokIconRole.running),
];

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.option, required this.level, required this.selected, required this.onTap});

  final _ActivityOption option;
  final int level;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KokSurfaceCard(
      onTap: onTap, selected: selected, padding: const EdgeInsets.all(KokSpace.s12),
      child: Row(spacing: KokSpace.s12, children: [
        KokIcon(option.icon, size: KokIconSize.selection),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: KokSpace.s4, children: [
          Text(context.tr(option.title), style: theme.textTheme.titleMedium),
          Text(context.tr(option.detail)),
          ExcludeSemantics(child: Row(spacing: KokSpace.s4, children: [
            for (var index = 0; index < 4; index++)
              Container(width: 14, height: 4, decoration: BoxDecoration(
                color: index < level ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              )),
          ])),
        ])),
        if (selected) const KokIcon(KokIconRole.confirm),
      ]),
    );
  }
}
