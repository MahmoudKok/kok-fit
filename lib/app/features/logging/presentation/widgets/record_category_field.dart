import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/core/widgets/kok_visual_selectors.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../domain/record_category.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import '../bloc/category_state.dart';
import 'record_editor.dart';

class RecordCategoryField extends StatelessWidget {
  const RecordCategoryField({super.key, required this.meal, required this.enabled});

  final bool meal;
  final bool enabled;

  Future<void> _name(BuildContext context, {RecordCategory? existing}) async {
    final bloc = context.read<CategoryBloc>();
    final name = await KokDialog.show<String>(
      context,
      title: context.tr(existing == null ? LocaleKeys.log_new_category : LocaleKeys.log_rename_category),
      body: (_) => _CategoryNameInput(initial: existing?.label),
    );
    if (name != null && context.mounted) bloc.add(CategoryNamed(name, id: existing?.id));
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<CategoryBloc, CategoryState>(
    builder: (context, state) {
      final builtin = meal ? KokMealTypeSelector.defaults : KokActivityPicker.defaults;
      final all = [
        ...builtin,
        for (final entry in state.categories)
          KokSelectionCategory(id: entry.id, label: entry.label),
      ];
      final selected = state.selected;
      if (selected != null && !all.any((item) => item.id == selected.id)) {
        all.add(KokSelectionCategory(id: selected.id, label: selected.label));
      }
      final active = enabled && !state.saving;
      void choose(String id) {
        final entry = all.firstWhere((item) => item.id == id);
        context.read<CategoryBloc>().add(CategoryChosen(RecordCategory(id, entry.labelOf(context))));
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s8,
        children: [
          if (meal)
            KokMealTypeSelector(
              categories: all, selectedId: selected?.id, onChanged: choose,
              enabled: active, horizontal: true,
              onCreateCustomRequested: () => _name(context),
            )
          else
            KokActivityPicker(
              categories: all, selectedId: selected?.id, onChanged: choose,
              enabled: active, horizontal: true,
              onCreateCustomRequested: () => _name(context),
            ),
          if (selected?.customKey != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KokButton(
                label: context.tr(LocaleKeys.log_rename_category),
                variant: KokButtonVariant.text,
                onPressed: active ? () => _name(
                  context,
                  existing: state.categories.where((entry) => entry.id == selected!.id).firstOrNull
                      ?? selected,
                ) : null,
              ),
            ),
          if (state.issue case final issue?)
            Semantics(
              liveRegion: true,
              child: Text(
                context.tr(recordIssueKey(issue)),
                style: TextStyle(color: KokColors.of(context).error),
              ),
            ),
          if (state.watchFailed)
            KokButton(
              label: context.tr(LocaleKeys.log_retry_categories),
              variant: KokButtonVariant.outlined,
              onPressed: () => context.read<CategoryBloc>().add(const CategoriesWatched()),
            ),
        ],
      );
    },
  );
}

class _CategoryNameInput extends StatefulWidget {
  const _CategoryNameInput({this.initial});

  final String? initial;

  @override
  State<_CategoryNameInput> createState() => _CategoryNameInputState();
}

class _CategoryNameInputState extends State<_CategoryNameInput> {
  late final _entry = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: KokSpace.s12,
    children: [
      KokInput(label: context.tr(LocaleKeys.log_category_name), controller: _entry, autofocus: true),
      KokButton(
        label: context.tr(LocaleKeys.log_save),
        onPressed: () => Navigator.of(context).pop(_entry.text),
      ),
    ],
  );
}
