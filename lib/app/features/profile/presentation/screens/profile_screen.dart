import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_progress.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/localization/app_languages.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/font_manager.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../init_app/presentation/bloc/init_app_bloc.dart';
import '../../../init_app/presentation/bloc/init_app_event.dart';
import '../../../init_app/presentation/bloc/init_app_state.dart';
import '../../../settings/domain/entities/app_theme_mode.dart';
import '../../domain/entities/personal_profile.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_form.dart';
import '../bloc/profile_state.dart';
import '../widgets/profile_format.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onSetup,
    required this.onGoals,
    required this.onReminders,
    required this.onEdit,
    required this.readLanguage,
    required this.onGallery,
  });

  final VoidCallback onSetup;
  final VoidCallback onGoals;
  final VoidCallback onReminders;
  final void Function(ProfileSection section, PersonalProfile profile) onEdit;
  final Future<AppLanguages> Function() readLanguage;
  final VoidCallback onGallery;

  Future<void> _chooseLanguage(BuildContext context) async {
    try {
      final selected = await readLanguage();
      if (!context.mounted) return;
      final choice = await _chooseSetting(context,
        title: context.tr(LocaleKeys.profile_language), selected: selected, values: AppLanguages.values,
        labelFor: (value) => context.tr(switch (value) {
          AppLanguages.system => LocaleKeys.theme_preview_mode_system,
          AppLanguages.english => LocaleKeys.theme_preview_language_english,
          AppLanguages.arabic => LocaleKeys.theme_preview_language_arabic,
        }),
      );
      if (choice != null && context.mounted) await choice.select(context);
    } on Exception {
      if (context.mounted) _showError(context, LocaleKeys.profile_language_failed);
    }
  }

  Future<void> _chooseAppearance(BuildContext context) async {
    final bloc = context.read<InitAppBloc>();
    final choice = await _chooseSetting(context,
      title: context.tr(LocaleKeys.profile_appearance), selected: bloc.state.themeMode,
      values: AppThemeMode.values,
      labelFor: (value) => context.tr(switch (value) {
        AppThemeMode.system => LocaleKeys.theme_preview_mode_system,
        AppThemeMode.light => LocaleKeys.theme_preview_mode_light,
        AppThemeMode.dark => LocaleKeys.theme_preview_mode_dark,
      }),
    );
    if (choice != null && context.mounted) bloc.add(InitAppThemeModeChanged(choice));
  }

  @override
  Widget build(BuildContext context) => BlocListener<InitAppBloc, InitAppState>(
    listenWhen: (previous, next) => previous.themeSaveFailureCount != next.themeSaveFailureCount,
    listener: (context, _) => _showError(context, LocaleKeys.theme_preview_mode_save_failed),
    child: BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        final goals = context.watch<GoalsBloc>().state;
        final unit = profile?.preferredWeightUnit ?? ProfileWeightUnit.kilograms;
        final target = goals.revision?.targetWeightGrams;
        final calories = goals.revision?.dailyCalorieTarget;
        final unconfigured = context.tr(goals.loadFailed ? LocaleKeys.today_unavailable
            : !goals.ready ? LocaleKeys.kok_loading : LocaleKeys.profile_unconfigured);
        final title = Theme.of(context).textTheme.headlineSmall;
        void retry() => context.read<ProfileBloc>().add(const ProfileOpened());
        return SafeArea(
          bottom: false,
          child: Center(child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(KokLayout.screenPadding),
              children: [
                KokSectionHeader(title: context.tr(LocaleKeys.nav_profile)),
                const SizedBox(height: KokSpace.s16),
                if (state.problem == ProfileProblem.load)
                  KokSurfaceCard(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s8,
                    children: [
                      Text(context.tr(LocaleKeys.profile_load_failed)),
                      KokButton(label: context.tr(LocaleKeys.log_retry), onPressed: retry),
                    ],
                  ))
                else if (!state.ready)
                  Center(child: KokProgress.circular(label: context.tr(LocaleKeys.kok_loading)))
                else if (profile == null)
                  KokSurfaceCard(variant: KokSurfaceVariant.tonal,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s12,
                      children: [
                        Text(context.tr(LocaleKeys.profile_setup), style: title),
                        Text(context.tr(LocaleKeys.profile_setup_body)),
                        KokButton(label: context.tr(LocaleKeys.profile_begin), onPressed: onSetup),
                      ]))
                else
                  _ProfileHero(profile: profile, latest: state.latestGrams, weightFailed: state.weightFailed),
                if (state.weightFailed && state.problem == null && state.ready)
                  KokButton(label: context.tr(LocaleKeys.log_retry), onPressed: state.busy ? null : retry,
                    variant: KokButtonVariant.text),
                const SizedBox(height: KokSpace.s24),
                KokSectionHeader(title: context.tr(LocaleKeys.profile_goals)),
                _SettingRow(icon: KokIconRole.goals, label: context.tr(LocaleKeys.profile_weight_goal),
                  detail: target == null ? unconfigured : profileWeight(context, target, unit), onTap: onGoals),
                _SettingRow(icon: KokIconRole.nutrition, label: context.tr(LocaleKeys.profile_calorie_goal),
                  detail: calories == null ? unconfigured
                      : '${profileNumber(context, calories)} ${context.tr(LocaleKeys.radial_kcal)}',
                  onTap: onGoals),
                const SizedBox(height: KokSpace.s24),
                KokSectionHeader(title: context.tr(LocaleKeys.profile_settings)),
                if (profile != null)
                  for (final (section, icon) in _editableSections)
                    _SettingRow(icon: icon, label: context.tr(profileSectionKey(section)),
                      detail: section == ProfileSection.currency ? profile.preferredCurrency : null,
                      onTap: () => onEdit(section, profile)),
                _SettingRow(icon: KokIconRole.reminders, label: context.tr(LocaleKeys.reminders_title),
                  onTap: onReminders),
                _SettingRow(icon: KokIconRole.journal, label: context.tr(LocaleKeys.profile_language),
                  onTap: () => _chooseLanguage(context)),
                _SettingRow(icon: KokIconRole.lightMode, label: context.tr(LocaleKeys.profile_appearance),
                  onTap: () => _chooseAppearance(context)),
                if (kDebugMode)
                  _SettingRow(icon: KokIconRole.settings, label: context.tr(LocaleKeys.gallery_title),
                    onTap: onGallery),
              ],
            ),
          )),
        );
      },
    ),
  );
}

const _editableSections = [
  (ProfileSection.personal, KokIconRole.profile),
  (ProfileSection.height, KokIconRole.ruler),
  (ProfileSection.baseline, KokIconRole.weight),
  (ProfileSection.activity, KokIconRole.activity),
  (ProfileSection.preferences, KokIconRole.settings),
  (ProfileSection.currency, KokIconRole.category),
];

void _showError(BuildContext context, String key) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr(key))));
}

Future<T?> _chooseSetting<T>(BuildContext context, {
  required String title, required T selected, required List<T> values, required String Function(T) labelFor,
}) => showDialog<T>(context: context, builder: (context) => AlertDialog(
  title: Text(title),
  scrollable: true,
  content: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final value in values)
        KokSurfaceCard(
          selected: selected == value,
          onTap: () => Navigator.pop(context, value),
          padding: const EdgeInsets.all(KokSpace.s12),
          child: Text(labelFor(value)),
        ),
    ],
  ),
  actions: [
    KokButton(label: context.tr(LocaleKeys.selectors_cancel), onPressed: () => Navigator.pop(context),
      variant: KokButtonVariant.text),
  ],
));

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.icon, required this.label, this.onTap, this.detail});

  final KokIconRole icon;
  final String label;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => KokSurfaceCard(
    onTap: onTap, padding: const EdgeInsets.all(KokSpace.s12),
    child: Row(spacing: KokSpace.s12, children: [
      KokIcon(icon),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: KokSpace.s4, children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        if (detail case final value?) Text(value),
      ])),
      if (onTap != null) const KokIcon(KokIconRole.forward, size: KokIconSize.compact),
    ]),
  );
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.profile, required this.latest, required this.weightFailed});

  final PersonalProfile profile;
  final int? latest;
  final bool weightFailed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metrics = [
      (context.tr(LocaleKeys.profile_height), profileHeight(context, profile.heightMillimetres, profile.preferredHeightUnit)),
      (context.tr(LocaleKeys.profile_start_weight), profileWeight(context, profile.initialWeightGrams, profile.preferredWeightUnit)),
      (context.tr(LocaleKeys.today_latest_weight), weightFailed
          ? context.tr(LocaleKeys.profile_weight_failed) : profileWeight(context, latest, profile.preferredWeightUnit)),
      (context.tr(LocaleKeys.profile_start_date), profileDate(context, profile.journeyStartDate)),
    ];
    return KokSurfaceCard(
      backgroundColor: KokBrand.deepForest, variant: KokSurfaceVariant.elevated,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: KokSpace.s16, children: [
        Row(spacing: KokSpace.s12, children: [
          _ProfileAvatar(profile: profile),
          Expanded(child: Text(profile.name, style: theme.textTheme.headlineLarge?.copyWith(color: KokBrand.warmIvory))),
        ]),
        const Divider(color: KokBrand.botanicalSage),
        LayoutBuilder(builder: (context, constraints) {
          final twoColumns = constraints.maxWidth >= 260 && MediaQuery.textScalerOf(context).scale(16) < 24;
          final width = twoColumns ? (constraints.maxWidth - KokSpace.s12) / 2 : constraints.maxWidth;
          return Wrap(spacing: KokSpace.s12, runSpacing: KokSpace.s12, children: [
            for (final (label, value) in metrics)
              SizedBox(width: width, child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: KokSpace.s4,
                children: [
                  Text(label, style: theme.textTheme.labelMedium?.copyWith(color: KokBrand.softPistachio)),
                  Text(value, style: FontManager.style(KokTypeRole.metric,
                    isArabic: context.locale.languageCode == 'ar').copyWith(color: KokBrand.warmIvory, fontSize: 20)),
                ],
              )),
          ]);
        }),
      ]),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.profile});

  final PersonalProfile profile;

  @override
  Widget build(BuildContext context) {
    final initials = profile.name.split(RegExp(r'\s+')).take(2).map((part) => part.characters.first).join();
    final fallback = Center(child: Text(initials.toUpperCase(), style: Theme.of(context).textTheme.titleLarge
        ?.copyWith(color: KokBrand.deepForest)));
    final reference = profile.localPictureReference;
    final uri = reference == null ? null : Uri.tryParse(reference);
    File? file;
    if (reference != null && reference.startsWith('/') && !reference.startsWith('//')) {
      file = File(reference);
    } else if (uri != null && uri.scheme == 'file' && uri.host.isEmpty &&
        uri.path.startsWith('/') && !uri.hasQuery && !uri.hasFragment) {
      file = File(uri.path);
    }
    return ExcludeSemantics(child: Container(
      width: 58, height: 58, clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: KokBrand.softPistachio),
      child: file == null ? fallback : Image.file(file, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
    ));
  }
}
