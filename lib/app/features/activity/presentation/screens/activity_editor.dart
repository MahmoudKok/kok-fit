import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_optional_fields.dart';
import '../../../../../src/core/widgets/kok_radial_control.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/domain/record_amount.dart';
import '../../../logging/domain/record_time.dart';
import '../../../logging/presentation/bloc/category_bloc.dart';
import '../../../logging/presentation/bloc/record_editor_bloc.dart';
import '../../../logging/presentation/bloc/record_editor_event.dart';
import '../../../logging/presentation/bloc/record_editor_state.dart';
import '../../../logging/presentation/logging_request.dart';
import '../../../logging/presentation/widgets/log_input.dart';
import '../../../logging/presentation/widgets/record_category_field.dart';
import '../../../logging/presentation/widgets/record_editor.dart';
import '../../../logging/presentation/widgets/record_time_picker.dart';
import '../../domain/entities/activity.dart';
import '../../domain/repositories/activity_repository.dart';

class ActivityEditor extends StatelessWidget {
  const ActivityEditor({
    super.key,
    required this.repository,
    required this.request,
    required this.onComplete,
    required this.onSaving,
  });

  final ActivityRepository repository;
  final LoggingRequest request;
  final VoidCallback onComplete;
  final ValueChanged<bool> onSaving;

  @override
  Widget build(BuildContext context) => RecordEditor<ActivityDraft, Activity>(
    create: () => RecordEditorBloc(
      id: request.id,
      read: repository.read,
      create: (draft) => repository.create(draft, copiedCategory: request.activitySeed?.category),
      update: repository.update,
      delete: repository.delete,
    ),
    onComplete: onComplete,
    onSaving: onSaving,
    builder: (context, state) => BlocProvider(
      create: (_) => CategoryBloc(repository.categories,
        state.record?.draft.category ?? request.activitySeed?.category),
      child: _ActivityFields(
        state: state,
        initial: state.record?.draft ?? request.activitySeed,
        initialTime: state.record?.draft.time ?? request.initialTime(),
      ),
    ),
  );
}

class _ActivityFields extends StatefulWidget {
  const _ActivityFields({required this.state, required this.initial, required this.initialTime});

  final RecordEditorState<Activity> state;
  final ActivityDraft? initial;
  final RecordTime initialTime;

  @override
  State<_ActivityFields> createState() => _ActivityFieldsState();
}

class _ActivityFieldsState extends State<_ActivityFields> {
  final _dial = KokDialEntryController();
  late RecordTime _time = widget.initialTime;
  late int _duration = widget.initial?.durationMinutes ?? 15;
  late ActivityIntensity? _intensity = widget.initial?.intensity;
  late final Map<String, String?> _fields = {
    LocaleKeys.log_activity_name: widget.initial?.name,
    LocaleKeys.log_burned: formatLogAmount(widget.initial?.caloriesBurned, divisor: 1),
    LocaleKeys.log_distance: formatLogAmount(widget.initial?.distanceMetres),
    LocaleKeys.log_note: widget.initial?.note,
  };

  bool get _hasExtras =>
      (_fields[LocaleKeys.log_distance] ?? '').trim().isNotEmpty || _intensity != null;

  void _save() {
    if (!_dial.commit()) return;
    final category = context.read<CategoryBloc>().state.selected;
    final fields = Map.of(_fields);
    final duration = _duration;
    final time = _time;
    final intensity = _intensity;
    context.read<RecordEditorBloc<ActivityDraft, Activity>>().add(EditorSaved(() => ActivityDraft(
      name: fields[LocaleKeys.log_activity_name] ?? '',
      category: category ?? (throw const RecordFailure(RecordIssue.invalid)),
      durationMinutes: duration,
      time: time,
      caloriesBurned: parseRecordAmount(fields[LocaleKeys.log_burned] ?? ''),
      distanceMetres: parseRecordAmount(fields[LocaleKeys.log_distance] ?? '', decimalPlaces: 3),
      intensity: intensity,
      note: fields[LocaleKeys.log_note],
    )));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final categorySaving = context.select((CategoryBloc bloc) => bloc.state.saving);
    final enabled = !state.saving && !categorySaving;
    LogInput input(String key, [KokInputKind kind = KokInputKind.text]) => LogInput(
      key: ValueKey(key), labelKey: key, initial: _fields[key], kind: kind,
      enabled: enabled, allowDecimals: key != LocaleKeys.log_burned,
      onChanged: (value) => _fields[key] = value,
    );

    return SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.all(KokLayout.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s20,
        children: [
          RecordCategoryField(meal: false, enabled: enabled),
          Theme(
            data: theme.copyWith(
              inputDecorationTheme: theme.inputDecorationTheme.copyWith(
                floatingLabelBehavior: FloatingLabelBehavior.always,
                floatingLabelStyle: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(KokRadius.r16),
                  borderSide: BorderSide(color: theme.colorScheme.primary),
                ),
              ),
            ),
            child: input(LocaleKeys.log_activity_name),
          ),
          KokDurationDial(
            value: _duration,
            enabled: enabled,
            entryController: _dial,
            onChanged: (value) => setState(() => _duration = value),
          ),
          KokSurfaceCard(
            padding: const EdgeInsets.all(KokSpace.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KokSpace.s12,
              children: [
                KokSectionHeader(title: context.tr(LocaleKeys.log_optional)),
                input(LocaleKeys.log_burned, KokInputKind.number),
                input(LocaleKeys.log_note, KokInputKind.multiline),
              ],
            ),
          ),
          KokOptionalFields(
            title: context.tr(LocaleKeys.log_more_details),
            description: context.tr(LocaleKeys.log_more_details_hint),
            enabled: enabled,
            initiallyExpanded: _hasExtras,
            children: [
              input(LocaleKeys.log_distance, KokInputKind.number),
              Semantics(
                label: context.tr(LocaleKeys.log_intensity),
                child: Wrap(
                  spacing: KokSpace.s8,
                  runSpacing: KokSpace.s8,
                  children: [
                    for (final intensity in ActivityIntensity.values)
                      KokSelectionChip(
                        label: context.tr(intensityKey(intensity)),
                        selected: _intensity == intensity,
                        onSelected: enabled ? (selected) =>
                          setState(() => _intensity = selected ? intensity : null) : null,
                      ),
                  ],
                ),
              ),
            ],
          ),
          RecordTimePicker(
            value: _time,
            keepOffset: state.record?.draft.time.localDate == _time.localDate,
            enabled: enabled,
            onChanged: (value) => setState(() => _time = value),
          ),
          RecordEditorActions<ActivityDraft, Activity>(state: state, onSave: enabled ? _save : null),
        ],
      ),
    );
  }
}

String intensityKey(ActivityIntensity intensity) => switch (intensity) {
  ActivityIntensity.light => LocaleKeys.log_intensity_light,
  ActivityIntensity.moderate => LocaleKeys.log_intensity_moderate,
  ActivityIntensity.vigorous => LocaleKeys.log_intensity_vigorous,
};
