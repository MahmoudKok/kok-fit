import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_brand_logo.dart';
import '../../../../../src/core/widgets/kok_feedback.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/localization/app_languages.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../init_app/presentation/bloc/init_app_bloc.dart';
import '../../../init_app/presentation/bloc/init_app_event.dart';
import '../../../init_app/presentation/bloc/init_app_state.dart';
import '../../../settings/domain/entities/app_theme_mode.dart';
import '../widgets/component_gallery.dart';
import '../widgets/foundations_gallery.dart';
import '../widgets/radial_controls_gallery.dart';
import '../widgets/visual_selectors_gallery.dart';
import '../widgets/weight_ruler_gallery.dart';

enum _Category {
  actions(LocaleKeys.gallery_actions, ButtonGallery()),
  inputs(LocaleKeys.gallery_inputs, InputGallery()),
  selection(LocaleKeys.gallery_selection, SelectionGallery()),
  surfaces(LocaleKeys.gallery_surfaces, SurfaceGallery()),
  feedback(LocaleKeys.gallery_feedback, FeedbackGallery()),
  weightRuler(LocaleKeys.weight_ruler_title, WeightRulerGallery()),
  radial(LocaleKeys.radial_title, RadialControlsGallery()),
  visualSelectors(LocaleKeys.selectors_title, VisualSelectorsGallery()),
  foundations(LocaleKeys.gallery_foundations, FoundationsGallery());

  const _Category(this.label, this.gallery);

  final String label;
  final Widget gallery;
}

/// The development-only gallery, accessible from the Profile tab.
class ThemePreviewScreen extends StatefulWidget {
  const ThemePreviewScreen({super.key});

  @override
  State<ThemePreviewScreen> createState() => _ThemePreviewScreenState();
}

class _ThemePreviewScreenState extends State<ThemePreviewScreen> {
  _Category _category = _Category.actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: BlocListener<InitAppBloc, InitAppState>(
        listenWhen: (previous, current) =>
            previous.themeSaveFailureCount != current.themeSaveFailureCount,
        listener: (context, state) => KokFeedback.showSnackbar(
          context,
          message: context.tr(LocaleKeys.theme_preview_mode_save_failed),
          kind: KokFeedbackKind.error,
        ),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(KokLayout.screenPadding),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                spacing: KokSpace.s24,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _GalleryHeader(),
                  const _Preferences(),
                  Wrap(
                    spacing: KokSpace.s8,
                    runSpacing: KokSpace.s4,
                    children: [
                      for (final category in _Category.values)
                        KokSelectionChip(
                          label: context.tr(category.label),
                          selected: category == _category,
                          allowDeselect: false,
                          onSelected: (_) {
                            if (category != _category) {
                              setState(() => _category = category);
                            }
                          },
                        ),
                    ],
                  ),
                  KeyedSubtree(
                    key: ValueKey(_category),
                    child: _category.gallery,
                  ),
                  const SizedBox(height: KokSpace.s16),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _GalleryHeader extends StatelessWidget {
  const _GalleryHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(KokRadius.r32),
      ),
      child: Padding(
        padding: const EdgeInsets.all(KokSpace.s24),
        child: Column(
          spacing: KokSpace.s12,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KokBrandLogo(
              artwork: KokBrandArtwork.symbol,
              width: KokSpace.s48,
              semanticLabel: context.tr(LocaleKeys.app_name),
            ),
            Semantics(
              header: true,
              child: Text(
                context.tr(LocaleKeys.gallery_title),
                style: theme.textTheme.displayMedium?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ),
            Text(
              context.tr(LocaleKeys.gallery_subtitle),
              style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onPrimaryContainer),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preferences extends StatelessWidget {
  const _Preferences();

  @override
  Widget build(BuildContext context) {
    final mode = context.select<InitAppBloc, AppThemeMode>(
      (bloc) => bloc.state.themeMode,
    );
    final isArabic = context.locale.languageCode == 'ar';
    return KokSurfaceCard(
      child: Wrap(
        spacing: KokSpace.s40,
        runSpacing: KokSpace.s16,
        children: [
          _PreferenceGroup(
            label: context.tr(LocaleKeys.theme_preview_mode_label),
            children: [
              for (final choice in AppThemeMode.values)
                KokSelectionChip(
                  label: context.tr(switch (choice) {
                    AppThemeMode.system => LocaleKeys.theme_preview_mode_system,
                    AppThemeMode.light => LocaleKeys.theme_preview_mode_light,
                    AppThemeMode.dark => LocaleKeys.theme_preview_mode_dark,
                  }),
                  selected: mode == choice,
                  allowDeselect: false,
                  onSelected: (selected) {
                    if (selected) {
                      context.read<InitAppBloc>().add(InitAppThemeModeChanged(choice));
                    }
                  },
                ),
            ],
          ),
          _PreferenceGroup(
            label: context.tr(LocaleKeys.theme_preview_language_label),
            children: [
              KokSelectionChip(
                label: context.tr(LocaleKeys.theme_preview_language_english),
                selected: !isArabic,
                allowDeselect: false,
                onSelected: (selected) {
                  if (selected) _selectLanguage(context, AppLanguages.english);
                },
              ),
              KokSelectionChip(
                label: context.tr(LocaleKeys.theme_preview_language_arabic),
                selected: isArabic,
                allowDeselect: false,
                onSelected: (selected) {
                  if (selected) _selectLanguage(context, AppLanguages.arabic);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _selectLanguage(BuildContext context, AppLanguages choice) async {
    try {
      await choice.select(context);
    } catch (_) {
      if (!context.mounted) return;
      KokFeedback.showSnackbar(
        context,
        message: context.tr(LocaleKeys.theme_preview_language_save_failed),
        kind: KokFeedbackKind.error,
      );
    }
  }
}

class _PreferenceGroup extends StatelessWidget {
  const _PreferenceGroup({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    spacing: KokSpace.s4,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: Theme.of(context).textTheme.titleMedium),
      Wrap(spacing: KokSpace.s8, runSpacing: KokSpace.s4, children: children),
    ],
  );
}
