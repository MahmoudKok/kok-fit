import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_weight_ruler.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../logging/domain/record_time.dart';
import '../../../logging/presentation/bloc/record_editor_bloc.dart';
import '../../../logging/presentation/bloc/record_editor_event.dart';
import '../../../logging/presentation/bloc/record_editor_state.dart';
import '../../../logging/presentation/logging_request.dart';
import '../../../logging/presentation/widgets/record_editor.dart';
import '../../../logging/presentation/widgets/record_time_picker.dart';
import '../../../profile/domain/entities/personal_profile.dart';
import '../../domain/entities/weight_measurement.dart';
import '../../domain/repositories/weight_repository.dart';
import '../bloc/weight_history_bloc.dart';
import '../bloc/weight_history_event.dart';
import 'weight_history_screen.dart';

class WeightEditor extends StatelessWidget {
  const WeightEditor({
    super.key,
    required this.repository,
    required this.request,
    required this.onComplete,
    required this.onSaving,
  });

  final WeightRepository repository;
  final LoggingRequest request;
  final VoidCallback onComplete;
  final ValueChanged<bool> onSaving;

  @override
  Widget build(BuildContext context) => RecordEditor<WeightDraft, WeightMeasurement>(
      create: () => RecordEditorBloc(
        id: request.id,
        read: repository.read,
        create: repository.create,
        update: repository.update,
        delete: repository.delete,
      ),
      onComplete: onComplete,
      onSaving: onSaving,
      builder: (context, state) {
        final time = state.record?.draft.time ?? request.initialTime();
        return BlocProvider(
          create: (_) => WeightHistoryBloc(repository, initial: PreviousWeightRequested(
            time.utc, beforeId: state.record?.id,
          )),
          child: _WeightFields(state: state, initialTime: time),
        );
      },
  );
}

class _WeightFields extends StatefulWidget {
  const _WeightFields({required this.state, required this.initialTime});

  final RecordEditorState<WeightMeasurement> state;
  final RecordTime initialTime;

  @override
  State<_WeightFields> createState() => _WeightFieldsState();
}

class _WeightFieldsState extends State<_WeightFields> {
  late final _note = TextEditingController(text: widget.state.record?.draft.note);
  late RecordTime _time = widget.initialTime;
  late double _kilograms = (widget.state.record?.draft.grams ?? 70000) / 1000;
  KokWeightUnit? _unit;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final record = state.record;
    final bloc = context.read<RecordEditorBloc<WeightDraft, WeightMeasurement>>();
    final previous = context.select(
      (WeightHistoryBloc bloc) => bloc.state.records.firstOrNull,
    );
    final prefersPounds = context.select(
      (GoalsBloc bloc) => bloc.state.profile?.preferredWeightUnit == ProfileWeightUnit.pounds,
    );
    final existing = (record?.draft.grams ?? 70000) / 1000;
    return ListView(
      primary: false,
      padding: const EdgeInsets.all(KokLayout.screenPadding),
      children: [
        KokWeightRuler(
          kilograms: _kilograms,
          previousKilograms: previous == null ? null : previous.draft.grams / 1000,
          minimumKilograms: math.min(20.0, existing),
          maximumKilograms: math.max(300.0, existing),
          unit: _unit ?? (prefersPounds ? KokWeightUnit.pounds : KokWeightUnit.kilograms),
          enabled: !state.saving,
          saving: state.saving,
          requireSelection: record == null,
          title: context.tr(LocaleKeys.log_weight),
          onChanged: (value) => setState(() => _kilograms = value),
          onUnitChanged: (value) => setState(() => _unit = value),
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KokSpace.s12,
            children: [
              RecordTimePicker(
                value: _time,
                keepOffset: record?.draft.time.localDate == _time.localDate,
                enabled: !state.saving,
                onChanged: (value) {
                  setState(() => _time = value);
                  context.read<WeightHistoryBloc>().add(PreviousWeightRequested(
                    value.utc, beforeId: record?.id,
                  ));
                },
              ),
              KokInput(
                label: context.tr(LocaleKeys.log_note),
                kind: KokInputKind.multiline,
                controller: _note,
                enabled: !state.saving,
              ),
              RecordEditorActions<WeightDraft, WeightMeasurement>(state: state, showSave: false),
            ],
          ),
          onSave: (value) {
            final note = _note.text;
            final time = _time;
            bloc.add(EditorSaved(() => WeightDraft(
              grams: record != null && value == existing
                  ? record.draft.grams : (value * 1000).round(),
              time: time, note: note,
            )));
          },
        ),
        if (record == null) ...[
          const SizedBox(height: KokSpace.s12),
          KokButton(
            label: context.tr(LocaleKeys.log_weight_history),
            variant: KokButtonVariant.outlined,
            onPressed: state.saving ? null : () => context.push(weightHistoryPath),
          ),
        ],
      ],
    );
  }
}
