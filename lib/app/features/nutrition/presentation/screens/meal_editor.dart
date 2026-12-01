import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_optional_fields.dart';
import '../../../../../src/core/widgets/kok_radial_control.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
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
import '../../domain/entities/meal_template.dart';
import '../../domain/repositories/meal_repository.dart';
import '../../domain/repositories/meal_template_repository.dart';
import '../widgets/meal_quantity_unit_field.dart';
import 'saved_meals_screen.dart';

class MealEditor extends StatefulWidget {
  const MealEditor({
    super.key,
    required this.repository,
    required this.templates,
    required this.request,
    required this.onComplete,
    required this.onSaving,
  });

  final MealRepository repository;
  final MealTemplateRepository templates;
  final LoggingRequest request;
  final VoidCallback onComplete;
  final ValueChanged<bool> onSaving;

  @override
  State<MealEditor> createState() => _MealEditorState();
}

class _MealEditorState extends State<MealEditor> {
  late MealDetails? _seed = widget.request.mealSeed;
  int _revision = 0;

  @override
  Widget build(BuildContext context) => RecordEditor<MealDraft, Meal>(
    key: ValueKey(_revision),
    create: () => RecordEditorBloc(
      id: widget.request.id,
      read: widget.repository.read,
      create: (meal) => widget.repository.create(meal, copiedCategory: _seed?.category),
      update: widget.repository.update,
      delete: widget.repository.delete,
    ),
    onComplete: widget.onComplete,
    onSaving: widget.onSaving,
    builder: (context, state) => BlocProvider(
      create: (_) => CategoryBloc(widget.repository.categories,
        state.record?.draft.category ?? _seed?.category),
      child: _MealFields<MealDraft, Meal>(
        state: state,
        initial: state.record?.draft ?? _seed,
        initialTime: state.record?.draft.time ?? widget.request.initialTime(),
        keepTimeOffset: state.record != null,
        buildDraft: (details, time) => MealDraft.fromDetails(details, time!),
        templates: widget.request.id == null ? widget.templates : null,
        onTemplateSelected: (template) => setState(() {
          _seed = template.details;
          _revision++;
        }),
      ),
    ),
  );
}

class MealTemplateEditor extends StatefulWidget {
  const MealTemplateEditor({super.key, required this.meals, required this.templates, this.id});
  final MealRepository meals;
  final MealTemplateRepository templates;
  final int? id;

  @override
  State<MealTemplateEditor> createState() => _MealTemplateEditorState();
}

class _MealTemplateEditorState extends State<MealTemplateEditor> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: Scaffold(
      appBar: AppBar(title: Text(context.tr(widget.id == null
        ? LocaleKeys.template_create : LocaleKeys.template_edit))),
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: RecordEditor<MealDetails, MealTemplate>(
          create: () => RecordEditorBloc(
            id: widget.id, read: widget.templates.read, create: widget.templates.create,
            update: widget.templates.update, delete: widget.templates.delete,
          ),
          onComplete: () => context.pop(),
          onSaving: (value) {
            if (_saving != value) setState(() => _saving = value);
          },
          builder: (_, state) => BlocProvider(
            create: (_) => CategoryBloc(widget.meals.categories, state.record?.details.category),
            child: _MealFields<MealDetails, MealTemplate>(
              state: state, initial: state.record?.details, buildDraft: (details, _) => details,
            ),
          ),
        ),
      ))),
    ),
  );
}

class _MealFields<D, R> extends StatefulWidget {
  const _MealFields({
    required this.state, required this.initial, required this.buildDraft,
    this.initialTime, this.keepTimeOffset = false, this.templates, this.onTemplateSelected,
  });

  final RecordEditorState<R> state;
  final MealDetails? initial;
  final RecordTime? initialTime;
  final bool keepTimeOffset;
  final D Function(MealDetails, RecordTime?) buildDraft;
  final MealTemplateRepository? templates;
  final ValueChanged<MealTemplate>? onTemplateSelected;

  @override
  State<_MealFields<D, R>> createState() => _MealFieldsState<D, R>();
}

class _MealFieldsState<D, R> extends State<_MealFields<D, R>> {
  static const _defaultCurrency = 'SYP';

  final _dial = KokDialEntryController();
  late RecordTime? _time = widget.initialTime;
  bool _edited = false;
  bool _choosingTemplate = false;
  late int? _calories = widget.initial?.calories;
  late final Map<String, String?> _fields = {
    LocaleKeys.log_meal_name: widget.initial?.name,
    LocaleKeys.log_protein: formatLogAmount(widget.initial?.proteinMilligrams),
    LocaleKeys.log_carbohydrate: formatLogAmount(widget.initial?.carbohydrateMilligrams),
    LocaleKeys.log_fat: formatLogAmount(widget.initial?.fatMilligrams),
    LocaleKeys.log_quantity: formatLogAmount(widget.initial?.quantityMillis),
    LocaleKeys.log_quantity_unit: widget.initial?.quantityUnit,
    LocaleKeys.log_price: formatLogAmount(widget.initial?.priceMillis),
    LocaleKeys.log_currency: widget.initial?.currency,
    LocaleKeys.log_note: widget.initial?.note,
  };

  bool get _hasMacros => [
    LocaleKeys.log_protein,
    LocaleKeys.log_carbohydrate,
    LocaleKeys.log_fat,
  ].any((key) => (_fields[key] ?? '').trim().isNotEmpty);

  Future<void> _selectTemplate(MealTemplate template) async {
    if (_choosingTemplate || widget.state.saving) return;
    final selected = context.read<CategoryBloc>().state.selected;
    if (_edited || selected != widget.initial?.category) {
      _choosingTemplate = true;
      final replace = await KokDialog.show<bool>(
        context,
        title: context.tr(LocaleKeys.template_replace_draft),
        body: (_) => const SizedBox.shrink(),
        actions: (dialog) => [
          KokButton(label: dialog.tr(LocaleKeys.profile_keep_editing),
            variant: KokButtonVariant.text, onPressed: () => Navigator.pop(dialog, false)),
          KokButton(label: dialog.tr(LocaleKeys.template_apply),
            onPressed: () => Navigator.pop(dialog, true)),
        ],
      );
      _choosingTemplate = false;
      if (replace != true || !mounted || widget.state.saving) return;
    }
    widget.onTemplateSelected?.call(template);
  }

  void _save(String defaultCurrency) {
    if (!_dial.commit()) return;
    final category = context.read<CategoryBloc>().state.selected;
    final fields = Map.of(_fields);
    final calories = _calories;
    final time = _time;

    int? amount(String key) => parseRecordAmount(fields[key] ?? '', decimalPlaces: 3);
    context.read<RecordEditorBloc<D, R>>().add(EditorSaved<D>(() {
      final quantity = amount(LocaleKeys.log_quantity);
      final price = amount(LocaleKeys.log_price);
      final details = MealDetails(
        name: fields[LocaleKeys.log_meal_name] ?? '',
        category: category ?? (throw const RecordFailure(RecordIssue.invalid)),
        calories: calories,
        proteinMilligrams: amount(LocaleKeys.log_protein),
        carbohydrateMilligrams: amount(LocaleKeys.log_carbohydrate),
        fatMilligrams: amount(LocaleKeys.log_fat),
        quantityMillis: quantity,
        quantityUnit: quantity == null ? null : fields[LocaleKeys.log_quantity_unit],
        priceMillis: price,
        currency: price == null ? null
            : optionalRecordText(fields[LocaleKeys.log_currency]) ?? defaultCurrency,
        note: fields[LocaleKeys.log_note],
      );
      return widget.buildDraft(details, time);
    }));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = widget.state;
    final defaultCurrency = context.select(
      (GoalsBloc bloc) => bloc.state.profile?.preferredCurrency,
    ) ?? _defaultCurrency;
    final categorySaving = context.select((CategoryBloc bloc) => bloc.state.saving);
    final enabled = !state.saving && !categorySaving;
    LogInput input(String key, [KokInputKind kind = KokInputKind.text, String? suffix]) => LogInput(
      key: ValueKey(key), labelKey: key, initial: _fields[key], kind: kind,
      suffix: suffix,
      enabled: enabled, onChanged: (value) {
        _edited = true;
        _fields[key] = value;
      },
    );
    final currency = optionalRecordText(_fields[LocaleKeys.log_currency]) ?? defaultCurrency;

    return SingleChildScrollView(
      primary: false,
      padding: const EdgeInsets.all(KokLayout.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s20,
        children: [
          if (widget.templates case final repository?)
            MealFavorites(repository: repository, enabled: enabled, onSelected: _selectTemplate),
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
            onChanged: (value) => setState(() {
              _edited = true;
              _calories = value;
            }),
          ),
          KokSurfaceCard(
            padding: const EdgeInsets.all(KokSpace.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KokSpace.s12,
              children: [
                KokSectionHeader(title: context.tr(LocaleKeys.log_optional)),
                input(LocaleKeys.log_price, KokInputKind.number, currency),
                _MealDetailRow(
                  fields: [
                    input(LocaleKeys.log_quantity, KokInputKind.number),
                    MealQuantityUnitField(
                      value: _fields[LocaleKeys.log_quantity_unit],
                      enabled: enabled,
                      onChanged: (value) => setState(() {
                        _edited = true;
                        _fields[LocaleKeys.log_quantity_unit] = value;
                      }),
                    ),
                  ],
                ),
                input(LocaleKeys.log_note, KokInputKind.multiline),
              ],
            ),
          ),
          KokOptionalFields(
            title: context.tr(LocaleKeys.log_nutrition_details),
            description: context.tr(LocaleKeys.log_nutrition_details_hint),
            enabled: enabled,
            initiallyExpanded: _hasMacros,
            children: [
              _MealDetailRow(
                minFieldWidth: 104,
                fields: [
                  input(LocaleKeys.log_protein, KokInputKind.number),
                  input(LocaleKeys.log_carbohydrate, KokInputKind.number),
                  input(LocaleKeys.log_fat, KokInputKind.number),
                ],
              ),
            ],
          ),
          if (_time case final time?)
            RecordTimePicker(
              value: time,
              keepOffset: widget.keepTimeOffset && widget.initialTime?.localDate == time.localDate,
              enabled: enabled,
              onChanged: (value) => setState(() {
                _edited = true;
                _time = value;
              }),
            ),
          RecordEditorActions<D, R>(state: state, onSave: enabled ? () => _save(defaultCurrency) : null),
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
