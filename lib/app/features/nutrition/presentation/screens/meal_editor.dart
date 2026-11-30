import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_radial_control.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/domain/record_amount.dart';
import '../../../logging/domain/record_category.dart' show optionalRecordText;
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
import '../../domain/entities/meal.dart';
import '../../domain/repositories/meal_repository.dart';
import '../widgets/meal_quantity_unit_field.dart';

class MealEditor extends StatelessWidget {
  const MealEditor({
    super.key,
    required this.repository,
    required this.request,
    required this.onComplete,
    required this.onSaving,
  });

  final MealRepository repository;
  final LoggingRequest request;
  final VoidCallback onComplete;
  final ValueChanged<bool> onSaving;

  @override
  Widget build(BuildContext context) => RecordEditor<MealDraft, Meal>(
    create: () => RecordEditorBloc(
      id: request.id,
      read: repository.read,
      create: repository.create,
      update: repository.update,
      delete: repository.delete,
    ),
    onComplete: onComplete,
    onSaving: onSaving,
    builder: (context, state) => BlocProvider(
      create: (_) => CategoryBloc(repository.categories, state.record?.draft.category),
      child: _MealFields(
        state: state,
        initialTime: state.record?.draft.time ?? request.initialTime(),
      ),
    ),
  );
}

class _MealFields extends StatefulWidget {
  const _MealFields({required this.state, required this.initialTime});

  final RecordEditorState<Meal> state;
  final RecordTime initialTime;

  @override
  State<_MealFields> createState() => _MealFieldsState();
}

class _MealFieldsState extends State<_MealFields> {
  static const _defaultCurrency = 'SYP';

  final _dial = KokDialEntryController();
  late RecordTime _time = widget.initialTime;
  late int? _calories = widget.state.record?.draft.calories;
  late final Map<String, String?> _fields = {
    LocaleKeys.log_meal_name: widget.state.record?.draft.name,
    LocaleKeys.log_protein: formatLogAmount(widget.state.record?.draft.proteinMilligrams),
    LocaleKeys.log_carbohydrate: formatLogAmount(widget.state.record?.draft.carbohydrateMilligrams),
    LocaleKeys.log_fat: formatLogAmount(widget.state.record?.draft.fatMilligrams),
    LocaleKeys.log_quantity: formatLogAmount(widget.state.record?.draft.quantityMillis),
    LocaleKeys.log_quantity_unit: widget.state.record?.draft.quantityUnit,
    LocaleKeys.log_price: formatLogAmount(widget.state.record?.draft.priceMillis),
    LocaleKeys.log_currency: widget.state.record?.draft.currency ?? _defaultCurrency,
    LocaleKeys.log_note: widget.state.record?.draft.note,
  };

  void _save() {
    if (!_dial.commit()) return;
    final category = context.read<CategoryBloc>().state.selected;
    final fields = Map.of(_fields);
    final calories = _calories;
    final time = _time;

    int? amount(String key) => parseRecordAmount(fields[key] ?? '', decimalPlaces: 3);
    context.read<RecordEditorBloc<MealDraft, Meal>>().add(EditorSaved(() {
      final quantity = amount(LocaleKeys.log_quantity);
      final price = amount(LocaleKeys.log_price);
      return MealDraft(
        name: fields[LocaleKeys.log_meal_name] ?? '',
        category: category ?? (throw const RecordFailure(RecordIssue.invalid)),
        time: time,
        calories: calories,
        proteinMilligrams: amount(LocaleKeys.log_protein),
        carbohydrateMilligrams: amount(LocaleKeys.log_carbohydrate),
        fatMilligrams: amount(LocaleKeys.log_fat),
        quantityMillis: quantity,
        quantityUnit: quantity == null ? null : fields[LocaleKeys.log_quantity_unit],
        priceMillis: price,
        currency: price == null ? null
            : optionalRecordText(fields[LocaleKeys.log_currency]) ?? _defaultCurrency,
        note: fields[LocaleKeys.log_note],
      );
    }));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final categorySaving = context.select((CategoryBloc bloc) => bloc.state.saving);
    final enabled = !state.saving && !categorySaving;
    LogInput input(String key, [KokInputKind kind = KokInputKind.text]) => LogInput(
      key: ValueKey(key), labelKey: key, initial: _fields[key], kind: kind,
      enabled: enabled, onChanged: (value) => _fields[key] = value,
    );

    return SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.all(KokLayout.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s20,
        children: [
          RecordCategoryField(meal: true, enabled: enabled),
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
            child: input(LocaleKeys.log_meal_name),
          ),
          KokCalorieDial(
            value: _calories,
            enabled: enabled,
            dialWidth: 240,
            entryController: _dial,
            onChanged: (value) => setState(() => _calories = value),
          ),
          KokSurfaceCard(
            padding: const EdgeInsets.all(KokSpace.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KokSpace.s8,
              children: [
                KokSectionHeader(title: context.tr(LocaleKeys.log_optional)),
                _MealDetailRow(
                  minFieldWidth: 104,
                  fields: [
                    input(LocaleKeys.log_protein, KokInputKind.number),
                    input(LocaleKeys.log_carbohydrate, KokInputKind.number),
                    input(LocaleKeys.log_fat, KokInputKind.number),
                  ],
                ),
                _MealDetailRow(
                  fields: [
                    input(LocaleKeys.log_quantity, KokInputKind.number),
                    MealQuantityUnitField(
                      value: _fields[LocaleKeys.log_quantity_unit],
                      enabled: enabled,
                      onChanged: (value) =>
                          setState(() => _fields[LocaleKeys.log_quantity_unit] = value),
                    ),
                  ],
                ),
                _MealDetailRow(
                  fields: [
                    input(LocaleKeys.log_price, KokInputKind.number),
                    input(LocaleKeys.log_currency),
                  ],
                ),
              ],
            ),
          ),
          input(LocaleKeys.log_note, KokInputKind.multiline),
          RecordTimePicker(
            value: _time,
            keepOffset: state.record?.draft.time.localDate == _time.localDate,
            enabled: enabled,
            onChanged: (value) => setState(() => _time = value),
          ),
          RecordEditorActions<MealDraft, Meal>(state: state, onSave: enabled ? _save : null),
        ],
      ),
    );
  }
}

class _MealDetailRow extends StatelessWidget {
  const _MealDetailRow({required this.fields, this.minFieldWidth = 132});

  final List<Widget> fields;
  final double minFieldWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final rowWidth = fields.length * minFieldWidth * scale +
          (fields.length - 1) * KokSpace.s8;
      if (constraints.maxWidth >= rowWidth) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KokSpace.s8,
          children: [for (final field in fields) Expanded(child: field)],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s8,
        children: fields,
      );
    },
  );
}
