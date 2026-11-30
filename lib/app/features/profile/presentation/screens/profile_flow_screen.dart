import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_brand_logo.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_progress.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_form.dart';
import '../bloc/profile_state.dart';
import '../widgets/profile_form_fields.dart';
import '../widgets/profile_format.dart';

class ProfileFlowScreen extends StatefulWidget {
  const ProfileFlowScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<ProfileFlowScreen> createState() => _ProfileFlowScreenState();
}

class _ProfileFlowScreenState extends State<ProfileFlowScreen> {
  static const _sections = [
    ProfileSection.personal, ProfileSection.height, ProfileSection.baseline,
    ProfileSection.activity, ProfileSection.preferences,
  ];
  bool _confirming = false;

  Future<bool> _confirmDiscard() async {
    if (_confirming) return false;
    _confirming = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr(LocaleKeys.profile_discard_title)),
        actions: [
          KokButton(label: context.tr(LocaleKeys.profile_keep_editing),
            onPressed: () => Navigator.pop(context, false), variant: KokButtonVariant.text),
          KokButton(label: context.tr(LocaleKeys.profile_discard),
            onPressed: () => Navigator.pop(context, true)),
        ],
      ),
    );
    _confirming = false;
    return discard == true;
  }

  Future<void> _leave(ProfileBloc bloc, {bool skip = false}) async {
    if (bloc.state.busy || (bloc.state.dirty && !await _confirmDiscard()) || !mounted) return;
    if (skip) {
      bloc.add(ProfileAction.skip);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _back(ProfileBloc bloc) {
    if (bloc.state.busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    if (bloc.mode != ProfileMode.editor && bloc.state.step > 0) {
      bloc.add(ProfileAction.back);
    } else if (Navigator.of(context).canPop()) {
      _leave(bloc);
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ProfileBloc, ProfileState>(
    listenWhen: (previous, next) => !previous.done && next.done,
    listener: (_, _) => widget.onFinished(),
    builder: (context, state) {
      final bloc = context.read<ProfileBloc>();
      final editing = bloc.mode == ProfileMode.editor;
      final step = state.step;
      final section = editing ? bloc.section : step > 0 ? _sections[step - 1] : null;
      final label = section == null ? null : context.tr(!editing && section == ProfileSection.height
          ? LocaleKeys.profile_height : !editing && section == ProfileSection.preferences
          ? LocaleKeys.profile_preferences : profileSectionKey(section));
      final title = label == null ? context.tr(LocaleKeys.app_name) : editing
          ? context.tr(LocaleKeys.profile_edit, namedArgs: {'section': label}) : label;
      final canGoBack = editing || step > 0 || Navigator.of(context).canPop();
      final loading = !state.ready && state.problem == null;
      final first = !editing && step == 0;
      final actions = Padding(
        padding: const EdgeInsets.symmetric(horizontal: KokLayout.screenPadding, vertical: KokSpace.s8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (state.problem case final problem? when problem != ProfileProblem.name)
            Semantics(liveRegion: true, child: Text(
              context.tr(profileProblemKey(problem)),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            )),
          if (state.problem != null && !state.ready)
            KokButton(label: context.tr(LocaleKeys.log_retry), onPressed: () => bloc.add(const ProfileOpened())),
          if (state.ready && !state.done)
            KokButton(
              label: context.tr(editing ? LocaleKeys.profile_save : first ? LocaleKeys.profile_begin
                  : step == 5 ? LocaleKeys.profile_complete : LocaleKeys.profile_continue),
              loading: state.busy,
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                bloc.add(editing || step == 5 ? ProfileAction.save : ProfileAction.next);
              },
            ),
          if (first && !state.done && (state.ready || state.problem != null))
            KokButton(label: context.tr(LocaleKeys.profile_skip), variant: KokButtonVariant.text,
              onPressed: state.busy ? null : () => _leave(bloc, skip: true)),
        ]),
      );
      return PopScope(
        canPop: !state.busy && !state.dirty && step == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !state.done) _back(bloc);
        },
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leading: canGoBack ? IconButton(
              tooltip: editing ? context.tr(LocaleKeys.selectors_cancel) : context.tr(LocaleKeys.profile_previous),
              icon: const KokIcon(KokIconRole.back),
              onPressed: state.busy ? null : () => _back(bloc),
            ) : null,
            title: Text(title),
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(children: [
                  if (!editing && state.ready)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: KokLayout.screenPadding),
                      child: _StepProgress(step: step),
                    ),
                  Expanded(child: loading
                      ? Center(child: KokProgress.circular(label: context.tr(LocaleKeys.kok_loading)))
                      : ListView(
                          key: ValueKey(section),
                          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.all(KokLayout.screenPadding),
                          children: [
                            if (state.ready && !state.done)
                              if (section == null) const _Welcome() else ProfileFormFields(
                                section: section, state: state, summary: !editing && step == 5,
                              ),
                          ],
                        )),
                  actions,
                ]),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step});

  final int step;

  @override
  Widget build(BuildContext context) {
    final label = context.tr(LocaleKeys.profile_steps, namedArgs: {'step': profileNumber(context, step + 1)});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KokSpace.s4,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        KokProgress.linear(label: label, value: (step + 1) / 6),
      ],
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: KokSpace.s16,
    children: [
      KokSurfaceCard(
        backgroundColor: KokBrand.deepForest, variant: KokSurfaceVariant.elevated,
        child: Column(spacing: KokSpace.s16, children: [
          KokBrandLogo(width: 184, surfaceBrightness: Brightness.dark,
            semanticLabel: context.tr(LocaleKeys.app_name)),
          Text(context.tr(LocaleKeys.profile_welcome), textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: KokBrand.warmIvory)),
          Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center,
            spacing: KokSpace.s8, runSpacing: KokSpace.s8, children: [
              _WelcomeBadge(icon: KokIconRole.nutrition, label: context.tr(LocaleKeys.identity_icon_nutrition)),
              _WelcomeBadge(icon: KokIconRole.weight, label: context.tr(LocaleKeys.identity_icon_weight), primary: true),
              _WelcomeBadge(icon: KokIconRole.activity, label: context.tr(LocaleKeys.identity_icon_activity)),
            ]),
        ]),
      ),
      KokSurfaceCard(variant: KokSurfaceVariant.tonal,
        child: Row(spacing: KokSpace.s12, children: [
          const KokIcon(KokIconRole.information),
          Expanded(child: Text(context.tr(LocaleKeys.profile_privacy))),
        ])),
    ],
  );
}

class _WelcomeBadge extends StatelessWidget {
  const _WelcomeBadge({required this.icon, required this.label, this.primary = false});

  final KokIconRole icon;
  final String label;
  final bool primary;

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, spacing: KokSpace.s4, children: [
    Container(
      padding: EdgeInsets.all(primary ? KokSpace.s16 : KokSpace.s12),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: primary ? KokBrand.softPistachio : KokBrand.warmIvory.withValues(alpha: .12),
      ),
      child: KokIcon(icon, color: primary ? KokBrand.deepForest : KokBrand.warmIvory),
    ),
    Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: KokBrand.warmIvory)),
  ]);
}
