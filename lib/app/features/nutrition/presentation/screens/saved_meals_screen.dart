import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_input.dart';
import '../../../../../src/core/widgets/kok_progress.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/core/widgets/kok_visual_selectors.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../logging/domain/record_search.dart';
import '../../../profile/presentation/widgets/profile_format.dart';
import '../../domain/entities/meal_template.dart';
import '../../domain/repositories/meal_template_repository.dart';
import '../bloc/meal_templates_bloc.dart';
import '../widgets/meal_quantity_unit_field.dart';

const savedMealsPath = '/saved-meals';
const editTemplatePath = '/meal-template';

class MealTemplateFeedback extends StatelessWidget {
  const MealTemplateFeedback({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<MealTemplatesBloc, MealTemplatesState>(
    listenWhen: (previous, next) => previous.noticeVersion != next.noticeVersion,
    listener: (context, state) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(
        state.notice == TemplateNotice.saved ? LocaleKeys.template_saved_favorite
            : LocaleKeys.template_write_failed,
      ))));
    },
    child: child,
  );
}

class SavedMealsScreen extends StatelessWidget {
  const SavedMealsScreen({super.key, required this.repository, required this.selecting});

  final MealTemplateRepository repository;
  final bool selecting;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => MealTemplatesBloc(repository),
    child: MealTemplateFeedback(child: Scaffold(
      appBar: AppBar(title: Text(context.tr(LocaleKeys.template_saved_meals))),
      body: SafeArea(
        child: Center(child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: BlocBuilder<MealTemplatesBloc, MealTemplatesState>(
            builder: (context, state) {
              final bloc = context.read<MealTemplatesBloc>();
              final all = state.templates;
              final terms = recordSearchTerms(state.query);
              final visible = all?.where((template) => matchesRecordSearch(terms, [
                template.details.name, template.details.note, template.details.category.label,
                _category(context, template),
              ])).toList();
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Padding(
                  padding: const EdgeInsets.all(KokLayout.screenPadding),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: KokSpace.s8, children: [
                      KokInput(label: context.tr(LocaleKeys.template_search), kind: KokInputKind.search,
                        onChanged: (value) => bloc.add(MealTemplateSearchChanged(value))),
                      KokButton(label: context.tr(LocaleKeys.template_create), icon: KokIconRole.add,
                        variant: KokButtonVariant.outlined,
                        onPressed: () => context.push(editTemplatePath)),
                    ]),
                ),
                if (state.failed)
                  Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(context.tr(LocaleKeys.template_load_failed)),
                    KokButton(label: context.tr(LocaleKeys.log_retry),
                      onPressed: () => bloc.add(MealTemplatesOpened())),
                  ]))
                else if (visible == null)
                  Center(child: KokProgress.circular(label: context.tr(LocaleKeys.kok_loading)))
                else if (visible.isEmpty)
                  Padding(padding: const EdgeInsets.all(KokLayout.screenPadding),
                    child: Text(context.tr(all!.isEmpty ? LocaleKeys.template_empty
                      : LocaleKeys.template_no_results)))
                else
                  Expanded(child: ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, index) {
                      final template = visible[index];
                      return _TemplateTile(template: template,
                        onTap: () => selecting
                            ? context.pop(template)
                            : context.push(editTemplatePath, extra: template.id),
                        trailing: Wrap(children: [
                          IconButton(
                            tooltip: context.tr(template.favorite ? LocaleKeys.template_unfavorite
                              : LocaleKeys.template_favorite),
                            isSelected: template.favorite,
                            icon: KokIcon(KokIconRole.favorite,
                              color: template.favorite ? KokColors.of(context).weightGoal : null),
                            onPressed: state.saving ? null : () =>
                              bloc.add(MealTemplateFavoriteChanged(template, !template.favorite)),
                          ),
                          if (selecting)
                            IconButton(tooltip: context.tr(LocaleKeys.log_edit),
                              icon: const KokIcon(KokIconRole.settings),
                              onPressed: () => context.push(editTemplatePath, extra: template.id)),
                        ]),
                      );
                    },
                  )),
              ]);
            },
          ),
        )),
      ),
    )),
  );
}

class MealFavorites extends StatelessWidget {
  const MealFavorites({
    super.key, required this.repository, required this.enabled, required this.onSelected,
  });

  final MealTemplateRepository repository;
  final bool enabled;
  final ValueChanged<MealTemplate> onSelected;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => MealTemplatesBloc(repository),
    child: BlocBuilder<MealTemplatesBloc, MealTemplatesState>(
      builder: (context, state) {
        final favorites = state.templates?.where((template) => template.favorite).take(3).toList();
        return KokSurfaceCard(
          padding: const EdgeInsets.all(KokSpace.s12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            KokSectionHeader(title: context.tr(LocaleKeys.template_favorites)),
            if (state.failed)
              Text(context.tr(LocaleKeys.template_load_failed))
            else if (favorites == null)
              KokProgress.circular(label: context.tr(LocaleKeys.kok_loading))
            else if (favorites.isEmpty)
              Text(context.tr(LocaleKeys.template_favorites_empty))
            else
              for (final template in favorites)
                _TemplateTile(template: template, onTap: enabled ? () => onSelected(template) : null),
            KokButton(label: context.tr(LocaleKeys.template_saved_meals),
              variant: KokButtonVariant.text, onPressed: enabled ? () async {
                final selected = await context.push<MealTemplate>(savedMealsPath, extra: true);
                if (selected != null && context.mounted) onSelected(selected);
              } : null),
          ]),
        );
      },
    ),
  );
}

String _category(BuildContext context, MealTemplate template) =>
    KokMealTypeSelector.categoryFor(template.details.category.id)?.labelOf(context)
      ?? template.details.category.label;

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({required this.template, this.onTap, this.trailing});
  final MealTemplate template;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final details = template.details;
    final category = KokMealTypeSelector.categoryFor(details.category.id);
    return ListTile(
      leading: KokIcon(category?.icon ?? KokSelectionCategory.fallbackIcon),
      title: Text(details.name),
      subtitle: Text([
        _category(context, template),
        if (details.calories case final calories?)
          '${profileNumber(context, calories)} ${context.tr(LocaleKeys.radial_kcal)}',
        if (details.quantityMillis case final quantity?)
          '${profileNumber(context, quantity / 1000, decimals: 3)} '
              '${mealQuantityUnitLabel(context, details.quantityUnit!)}',
      ].join(' · ')),
      onTap: onTap,
      trailing: trailing,
    );
  }
}
