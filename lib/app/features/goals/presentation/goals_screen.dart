import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart' show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_button.dart';
import '../../../../src/core/widgets/kok_input.dart';
import '../../../../src/core/widgets/kok_progress.dart';
import '../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../src/core/widgets/kok_weight_ruler.dart';
import '../../../../src/resources/icons/kok_icons.dart';
import '../../../../src/resources/theme/color_provider.dart';
import '../../../../src/resources/theme/kok_tokens.dart';
import '../../logging/domain/record_time.dart';
import '../../logging/presentation/widgets/log_input.dart';
import '../../logging/presentation/widgets/record_wheel_sheet.dart';
import '../../profile/domain/entities/personal_profile.dart';
import '../../profile/presentation/widgets/profile_format.dart';
import '../domain/energy_estimator.dart';
import '../domain/entities/goal_revision.dart';
import 'bloc/goals_bloc.dart';

const goalsPath = '/goals';

String goalTypeKey(GoalType type) => switch (type) {
  GoalType.lose => LocaleKeys.goal_lose,
  GoalType.maintain => LocaleKeys.goal_maintain,
  GoalType.gain => LocaleKeys.goal_gain,
};

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key, required this.estimator});
  final EnergyEstimator estimator;

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  KokWeightUnit? _unit;
  bool _eligible = false;
  bool _confirming = false;

  Future<void> _leave(GoalsState state) async {
    if (state.saving || _confirming) return;
    if (state.dirty) {
      _confirming = true;
      final discard = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(context.tr(LocaleKeys.profile_discard_title)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text(context.tr(LocaleKeys.profile_keep_editing))),
            FilledButton(onPressed: () => Navigator.pop(context, true),
              child: Text(context.tr(LocaleKeys.profile_discard))),
          ],
        ),
      );
      _confirming = false;
      if (discard != true) return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickDate(GoalsBloc bloc, GoalForm form) async {
    final date = form.date == null ? DateTime.now() : parseCalendarDate(form.date!)!;
    final initial = DateTime(date.year, date.month, date.day);
    final selected = await showRecordWheel<DateTime>(
      context,
      title: context.tr(LocaleKeys.goal_target_date),
      initialValue: initial,
      picker: (_, extent, change) => CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: initial, minimumYear: 1, maximumYear: 9999,
        itemExtent: extent, onDateTimeChanged: change,
      ),
    );
    if (mounted && selected != null) {
      bloc.add(GoalsEdited((f) => (type: f.type, grams: f.grams,
        date: calendarDate(selected), calories: f.calories)));
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<GoalsBloc, GoalsState>(
    listenWhen: (previous, next) => !previous.saved && next.saved,
    listener: (context, _) => Navigator.of(context).pop(),
    builder: (context, state) {
      final bloc = context.read<GoalsBloc>();
      return PopScope(
        canPop: !state.dirty && !state.saving,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _leave(state);
        },
        child: Scaffold(
          appBar: AppBar(
            title: Text(context.tr(LocaleKeys.goal_journey)),
            leading: IconButton(
              icon: const BackButtonIcon(),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: state.saving ? null : () => _leave(state),
            ),
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 620),
                child: state.loadFailed
                    ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(context.tr(LocaleKeys.goal_load_failed)),
                        KokButton(label: context.tr(LocaleKeys.log_retry),
                          onPressed: () => bloc.add(GoalsOpened())),
                      ]))
                    : !state.ready
                        ? Center(child: KokProgress.circular(label: context.tr(LocaleKeys.kok_loading)))
                        : _content(context, bloc, state),
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _content(BuildContext context, GoalsBloc bloc, GoalsState state) {
    final form = state.draft;
    final preferred = state.profile?.preferredWeightUnit ?? ProfileWeightUnit.kilograms;
    final unit = _unit ?? (preferred == ProfileWeightUnit.pounds
        ? KokWeightUnit.pounds : KokWeightUnit.kilograms);
    final saved = state.revision;
    final unchangedWeightGoal = saved?.type == form.type &&
        saved?.targetWeightGrams == form.grams && saved?.targetDate == form.date;
    final base = unchangedWeightGoal ? saved?.baselineWeightGrams
        : form.grams == null ? null : state.latest;
    final current = state.latest;
    final target = form.grams;
    final rulerValue = (target ?? current ?? 70000) / 1000;
    final active = !state.saving && !state.saved;
    final colors = KokColors.of(context);
    final profile = state.profile;
    final estimate = widget.estimator.estimate(EnergyEstimateInput(
      referenceDate: calendarDate(DateTime.now()),
      applicability: _eligible ? EnergyApplicability.confirmed : EnergyApplicability.notConfirmed,
      weightGrams: current, heightMillimetres: profile?.heightMillimetres,
      dateOfBirth: profile?.dateOfBirth, biologicalSex: profile?.biologicalSex,
      activityLevel: profile?.activityLevel,
    ));
    void select(GoalType? type) => bloc.add(GoalsEdited((f) => (
      type: type,
      grams: switch (type) {
        null => null,
        GoalType.maintain => current ?? f.grams,
        _ => f.grams,
      },
      date: type == null ? null : f.date, calories: f.calories,
    )));
    return ListView(
      padding: const EdgeInsets.all(KokLayout.screenPadding),
      children: [
        KokSurfaceCard(
          backgroundColor: KokBrand.deepForest,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, spacing: KokSpace.s12,
            children: [
              Text(context.tr(LocaleKeys.goal_weight_journey),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: KokBrand.warmIvory)),
              Wrap(spacing: KokSpace.s16, runSpacing: KokSpace.s8, children: [
                for (final (key, grams) in [
                  (LocaleKeys.goal_baseline, base),
                  (LocaleKeys.today_latest_weight, current),
                  (LocaleKeys.goal_target_weight, target),
                  (LocaleKeys.goal_distance, target == null || current == null ? null : (target - current).abs()),
                ])
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(context.tr(key), style: const TextStyle(color: KokBrand.softPistachio)),
                    Text(profileWeight(context, grams, preferred),
                      style: const TextStyle(color: KokBrand.warmIvory, fontWeight: FontWeight.w700)),
                  ]),
              ]),
              if (target != null && (base ?? current) != null)
                Semantics(
                  label: context.tr(LocaleKeys.goal_illustration),
                  child: SizedBox(height: 76, width: double.infinity,
                    child: CustomPaint(painter: _JourneyPath(
                      base ?? current!, target, Directionality.of(context),
                    ))),
                ),
              if (target != null && (base ?? current) != null)
                Text(context.tr(LocaleKeys.goal_illustration),
                  style: const TextStyle(color: KokBrand.softPistachio)),
            ],
          ),
        ),
        const SizedBox(height: KokSpace.s16),
        KokSectionHeader(title: context.tr(LocaleKeys.profile_weight_goal)),
        Wrap(spacing: KokSpace.s8, children: [
          for (final type in GoalType.values)
            ChoiceChip(
              avatar: KokIcon(switch (type) {
                GoalType.lose => KokIconRole.subtract,
                GoalType.maintain => KokIconRole.goals,
                GoalType.gain => KokIconRole.add,
              }, size: KokIconSize.compact),
              label: Text(context.tr(goalTypeKey(type))),
              selected: form.type == type,
              onSelected: active ? (selected) => select(selected ? type : null) : null,
            ),
        ]),
        if (form.type == null)
          Text(context.tr(LocaleKeys.today_weight_goal_unconfigured))
        else ...[
          KokWeightRuler(
            kilograms: rulerValue,
            minimumKilograms: math.min(20.0, rulerValue),
            maximumKilograms: math.max(300.0, rulerValue),
            title: context.tr(LocaleKeys.goal_target_weight),
            unit: unit, enabled: active, requireSelection: target == null,
            onUnitChanged: (value) => setState(() => _unit = value),
            onChanged: (value) => bloc.add(GoalsEdited((f) => (
              type: f.type, grams: (value * 1000).round(), date: f.date, calories: f.calories,
            ))),
          ),
          Wrap(spacing: KokSpace.s8, children: [
            KokButton(label: form.date == null ? context.tr(LocaleKeys.goal_target_date)
                : profileDate(context, form.date),
              icon: KokIconRole.calendar, variant: KokButtonVariant.text,
              onPressed: active ? () => _pickDate(bloc, form) : null),
            if (form.date != null)
              IconButton(tooltip: context.tr(LocaleKeys.goal_clear_date),
                icon: const KokIcon(KokIconRole.close),
                onPressed: active ? () => bloc.add(GoalsEdited((f) => (
                  type: f.type, grams: f.grams, date: null, calories: f.calories,
                ))) : null),
          ]),
        ],
        const SizedBox(height: KokSpace.s16),
        KokSectionHeader(title: context.tr(LocaleKeys.profile_calorie_goal)),
        LogInput(
          labelKey: LocaleKeys.goal_manual_target, initial: form.calories,
          kind: KokInputKind.number, allowDecimals: false, enabled: active,
          onChanged: (value) => bloc.add(GoalsEdited((f) => (
            type: f.type, grams: f.grams, date: f.date, calories: value,
          ))),
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          leading: const KokIcon(KokIconRole.analytics),
          title: Text(context.tr(LocaleKeys.goal_estimates)),
          children: [
            if (estimate.reason == EnergyUnavailableReason.applicabilityNotConfirmed || _eligible)
              CheckboxListTile(
                value: _eligible, contentPadding: EdgeInsets.zero,
                title: Text(context.tr(LocaleKeys.goal_eligibility)),
                onChanged: (value) => setState(() => _eligible = value ?? false),
              ),
            if (estimate.reason case final reason?)
              ListTile(contentPadding: EdgeInsets.zero, title: Text(context.tr(_reasonKey(reason))))
            else
              for (final (key, value) in [
                (LocaleKeys.goal_ree, estimate.restingEnergyKcal!),
                (LocaleKeys.goal_tdee, estimate.maintenanceEnergyKcal!),
              ])
                ListTile(contentPadding: EdgeInsets.zero, title: Text(context.tr(key)),
                  subtitle: Text(_kcal(context, value.round()))),
            Align(alignment: AlignmentDirectional.centerStart,
              child: Text(context.tr(LocaleKeys.goal_estimate_context))),
          ],
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          leading: const KokIcon(KokIconRole.journal),
          title: Text(context.tr(LocaleKeys.goal_history)),
          children: [
            if (state.history case final history?)
              if (history.isEmpty)
                ListTile(title: Text(context.tr(LocaleKeys.goal_no_history)))
              else
                for (final revision in history)
                  ListTile(
                    title: Text(profileDate(context, revision.effectiveDate)),
                    subtitle: Text([
                      if (revision.isCleared) context.tr(LocaleKeys.goal_goals_cleared),
                      if (revision.type case final type?) context.tr(goalTypeKey(type)),
                      if (revision.hasWeightGoal)
                        profileWeight(context, revision.targetWeightGrams, preferred),
                      if (revision.targetDate case final date?) profileDate(context, date),
                      if (revision.dailyCalorieTarget case final kcal?) _kcal(context, kcal),
                    ].join(' · ')),
                  )
            else if (!state.detailsFailed)
              KokProgress.circular(label: context.tr(LocaleKeys.kok_loading)),
          ],
        ),
        if (state.detailsFailed)
          KokButton(label: context.tr(LocaleKeys.goal_retry_details),
            variant: KokButtonVariant.text, onPressed: active ? () => bloc.add(GoalsOpened()) : null),
        if (state.problem case final problem?)
          Text(context.tr(problem == GoalProblem.invalid
              ? LocaleKeys.goal_invalid : LocaleKeys.goal_save_failed),
            style: TextStyle(color: colors.error)),
        const SizedBox(height: KokSpace.s16),
        KokButton(
          label: context.tr(state.saving ? LocaleKeys.kok_loading : LocaleKeys.goal_save),
          onPressed: active && state.dirty ? () => bloc.add(GoalsSaved()) : null,
        ),
      ],
    );
  }
}

String _kcal(BuildContext context, int value) =>
    '${profileNumber(context, value)} ${context.tr(LocaleKeys.radial_kcal)}';

String _reasonKey(EnergyUnavailableReason reason) => switch (reason) {
  EnergyUnavailableReason.applicabilityNotConfirmed => LocaleKeys.goal_confirmation_needed,
  EnergyUnavailableReason.dateOfBirthMissing || EnergyUnavailableReason.dateOfBirthInvalid ||
  EnergyUnavailableReason.dateOfBirthAfterReferenceDate => LocaleKeys.goal_birth_missing,
  EnergyUnavailableReason.minor => LocaleKeys.goal_adults_only,
  EnergyUnavailableReason.weightMissing || EnergyUnavailableReason.weightInvalid =>
    LocaleKeys.goal_weight_missing,
  EnergyUnavailableReason.heightMissing || EnergyUnavailableReason.heightInvalid =>
    LocaleKeys.goal_height_missing,
  EnergyUnavailableReason.biologicalSexMissing => LocaleKeys.goal_sex_missing,
  EnergyUnavailableReason.activityLevelMissing || EnergyUnavailableReason.activityLevelUnsupported =>
    LocaleKeys.goal_activity_missing,
  _ => LocaleKeys.today_unavailable,
};

class _JourneyPath extends CustomPainter {
  const _JourneyPath(this.start, this.target, this.direction);
  final int start;
  final int target;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final rtl = direction == TextDirection.rtl;
    final firstX = rtl ? size.width - 8 : 8.0;
    final lastX = rtl ? 8.0 : size.width - 8;
    final firstY = start == target ? size.height / 2 : start > target ? 14.0 : size.height - 14;
    final lastY = size.height - firstY;
    final mid = size.width / 2;
    final path = Path()..moveTo(firstX, firstY)
      ..cubicTo(mid, firstY, mid, lastY, lastX, lastY);
    canvas.drawPath(path, Paint()
      ..color = KokBrand.botanicalSage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    canvas.drawCircle(Offset(firstX, firstY), 4, Paint()..color = KokBrand.softPistachio);
    canvas.drawCircle(Offset(lastX, lastY), 5, Paint()..color = KokBrand.champagneSand);
  }

  @override
  bool shouldRepaint(_JourneyPath oldDelegate) =>
      start != oldDelegate.start || target != oldDelegate.target || direction != oldDelegate.direction;
}
