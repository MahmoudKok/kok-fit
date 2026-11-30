part of 'component_gallery.dart';

class SurfaceGallery extends StatefulWidget {
  const SurfaceGallery({super.key});

  @override
  State<SurfaceGallery> createState() => _SurfaceGalleryState();
}

class _SurfaceGalleryState extends State<SurfaceGallery> {
  KokIconRole? _selectedRecord = KokIconRole.nutrition;

  void _openRecord(KokIconRole role, String title, String detail) {
    setState(() => _selectedRecord = role);
    KokDialog.show<void>(context, title: title, body: (_) => Text(detail));
  }

  void _openQuickAction(String title) {
    KokModalSheet.show<void>(
      context,
      title: title,
      body: (sheetContext) => KokInput(
        label: sheetContext.tr(LocaleKeys.gallery_sample_name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final number = NumberFormat.decimalPattern(context.locale.toLanguageTag());
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      const TimeOfDay(hour: 12, minute: 30),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final meal = context.tr(LocaleKeys.gallery_meal);
    final energy = context.tr(LocaleKeys.gallery_energy_unknown);
    final walk = context.tr(LocaleKeys.gallery_walk);
    final duration = context.tr(
      LocaleKeys.gallery_duration,
      namedArgs: {'value': number.format(30)},
    );
    return _SampleStack(
      panel: false,
      children: [
        _Sample(
          title: LocaleKeys.gallery_surface_variants,
          child: _SampleColumns(
            children: [
              KokSurfaceCard(
                child: Text(context.tr(LocaleKeys.theme_preview_surface_surface)),
              ),
              KokSurfaceCard(
                variant: KokSurfaceVariant.elevated,
                child: Text(context.tr(LocaleKeys.theme_preview_surface_elevated)),
              ),
            ],
          ),
        ),
        _Sample(
          title: LocaleKeys.gallery_metrics,
          description: LocaleKeys.gallery_illustrative,
          child: _SampleColumns(
            children: [
              KokMetricCard(
                label: context.tr(LocaleKeys.identity_weight),
                value: number.format(78.4),
                unit: context.tr(LocaleKeys.gallery_kg),
                icon: KokIconRole.weight,
                tone: KokTone.weight,
                hero: true,
              ),
              KokMetricCard(
                label: context.tr(LocaleKeys.identity_minutes),
                value: number.format(45),
                unit: context.tr(LocaleKeys.gallery_min),
                icon: KokIconRole.activity,
                tone: KokTone.activity,
              ),
            ],
          ),
        ),
        Column(
          spacing: KokSpace.s8,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KokSectionHeader(
              title: context.tr(LocaleKeys.gallery_records),
              action: KokButton(
                label: context.tr(LocaleKeys.gallery_clear_selection),
                variant: KokButtonVariant.text,
                onPressed: _selectedRecord == null
                    ? null
                    : () => setState(() => _selectedRecord = null),
              ),
            ),
            KokRecordListItem(
              title: meal,
              detail: time,
              value: energy,
              icon: KokIconRole.nutrition,
              tone: KokTone.nutrition,
              selected: _selectedRecord == KokIconRole.nutrition,
              onTap: () => _openRecord(KokIconRole.nutrition, meal, energy),
            ),
            KokRecordListItem(
              title: walk,
              detail: context.tr(LocaleKeys.identity_icon_activity),
              value: duration,
              icon: KokIconRole.activity,
              tone: KokTone.activity,
              selected: _selectedRecord == KokIconRole.activity,
              onTap: () => _openRecord(KokIconRole.activity, walk, duration),
            ),
          ],
        ),
        _Sample(
          title: LocaleKeys.gallery_quick_actions,
          child: _SampleColumns(
            children: [
              for (final (key, icon, tone) in const [
                (LocaleKeys.gallery_add_meal, KokIconRole.nutrition, KokTone.nutrition),
                (LocaleKeys.gallery_add_activity, KokIconRole.activity, KokTone.activity),
              ])
                KokQuickActionCard(
                  title: context.tr(key),
                  icon: icon,
                  description: context.tr(LocaleKeys.gallery_open_sample),
                  tone: tone,
                  onTap: () => _openQuickAction(context.tr(key)),
                ),
            ],
          ),
        ),
        _Sample(
          title: LocaleKeys.gallery_semantic_icons,
          child: Wrap(
            spacing: KokSpace.s12,
            runSpacing: KokSpace.s12,
            children: [
              for (final (icon, tone, key) in const [
                (KokIconRole.nutrition, KokTone.nutrition, LocaleKeys.identity_icon_nutrition),
                (KokIconRole.activity, KokTone.activity, LocaleKeys.identity_icon_activity),
                (KokIconRole.weight, KokTone.weight, LocaleKeys.identity_icon_weight),
                (KokIconRole.information, KokTone.information, LocaleKeys.theme_preview_semantic_information),
                (KokIconRole.confirm, KokTone.success, LocaleKeys.theme_preview_semantic_success),
                (KokIconRole.warning, KokTone.warning, LocaleKeys.theme_preview_semantic_warning),
                (KokIconRole.error, KokTone.error, LocaleKeys.theme_preview_semantic_error),
              ])
                Tooltip(
                  message: context.tr(key),
                  child: KokSemanticIcon(icon: icon, tone: tone),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class FeedbackGallery extends StatefulWidget {
  const FeedbackGallery({super.key});

  @override
  State<FeedbackGallery> createState() => _FeedbackGalleryState();
}

class _FeedbackGalleryState extends State<FeedbackGallery> {
  KokStateKind _state = KokStateKind.empty;
  int _progress = 60;
  bool _indeterminate = false;
  Timer? _sampleLoad;

  @override
  void dispose() {
    _sampleLoad?.cancel();
    super.dispose();
  }

  Future<void> _showDialog() async {
    final confirmed = await KokDialog.show<bool>(
      context,
      title: context.tr(LocaleKeys.gallery_confirm_title),
      body: (context) => Text(context.tr(LocaleKeys.gallery_confirm_body)),
      actions: (context) => [
        KokButton(
          label: context.tr(LocaleKeys.kok_close),
          variant: KokButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KokButton(
          label: context.tr(LocaleKeys.gallery_confirm),
          variant: KokButtonVariant.primary,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (!mounted || confirmed != true) return;
    _showSaved();
  }

  Future<void> _showSheet() async {
    final confirmed = await KokModalSheet.show<bool>(
      context,
      title: context.tr(LocaleKeys.theme_preview_controls_sheet),
      body: (context) => Column(
        spacing: KokSpace.s16,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KokInput(
            label: context.tr(LocaleKeys.gallery_notes),
            kind: KokInputKind.multiline,
          ),
          KokButton(
            label: context.tr(LocaleKeys.gallery_apply),
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    _showSaved();
  }

  void _showSaved() => KokFeedback.showToast(
    context,
    message: context.tr(LocaleKeys.gallery_saved),
    kind: KokFeedbackKind.success,
  );

  void _showSnackbar() => KokFeedback.showSnackbar(
    context,
    message: context.tr(LocaleKeys.gallery_snackbar_message),
    kind: KokFeedbackKind.information,
    action: (
      label: context.tr(LocaleKeys.gallery_acknowledge_message),
      onPressed: () {
        if (!mounted) return;
        KokFeedback.showToast(
          context,
          message: context.tr(LocaleKeys.gallery_action_received),
        );
      },
    ),
  );

  void _loadSample() {
    _sampleLoad?.cancel();
    setState(() => _state = KokStateKind.loading);
    _sampleLoad = Timer(const Duration(milliseconds: 850), () {
      setState(() => _state = KokStateKind.success);
    });
  }

  @override
  Widget build(BuildContext context) {
    final stateLabels = {
      KokStateKind.empty: context.tr(LocaleKeys.gallery_empty),
      KokStateKind.loading: context.tr(LocaleKeys.kok_loading),
      KokStateKind.error: context.tr(LocaleKeys.theme_preview_semantic_error),
      KokStateKind.success: context.tr(LocaleKeys.theme_preview_semantic_success),
    };
    final (title, description, action) = switch (_state) {
      KokStateKind.empty => (
        LocaleKeys.gallery_empty_title, LocaleKeys.gallery_empty_body, LocaleKeys.gallery_load_sample,
      ),
      KokStateKind.loading => (
        LocaleKeys.kok_loading, LocaleKeys.gallery_loading_body, null,
      ),
      KokStateKind.error => (
        LocaleKeys.gallery_error_title, LocaleKeys.gallery_error_body, LocaleKeys.gallery_retry,
      ),
      KokStateKind.success => (
        LocaleKeys.gallery_success_title, LocaleKeys.gallery_success_body, null,
      ),
    };
    final fraction = _indeterminate ? null : _progress / 100;
    final progressLabel = context.tr(
      _indeterminate ? LocaleKeys.kok_loading : LocaleKeys.gallery_progress,
    );
    return _SampleStack(
      panel: false,
      children: [
        _Sample(
          title: LocaleKeys.gallery_overlays,
          child: KokSurfaceCard(
            child: Wrap(
              spacing: KokSpace.s12,
              runSpacing: KokSpace.s8,
              children: [
                KokButton(
                  label: context.tr(LocaleKeys.theme_preview_controls_dialog),
                  onPressed: _showDialog,
                ),
                KokButton(
                  label: context.tr(LocaleKeys.theme_preview_controls_sheet),
                  variant: KokButtonVariant.secondary,
                  onPressed: _showSheet,
                ),
                KokButton(
                  label: context.tr(LocaleKeys.theme_preview_controls_snackbar),
                  variant: KokButtonVariant.outlined,
                  onPressed: _showSnackbar,
                ),
                KokButton(
                  label: context.tr(LocaleKeys.gallery_toast),
                  variant: KokButtonVariant.text,
                  onPressed: _showSaved,
                ),
                KokButton(
                  label: context.tr(LocaleKeys.theme_preview_semantic_warning),
                  variant: KokButtonVariant.text,
                  onPressed: () => KokFeedback.showSnackbar(
                    context,
                    message: context.tr(LocaleKeys.gallery_warning_message),
                    kind: KokFeedbackKind.warning,
                  ),
                ),
                KokButton(
                  label: context.tr(LocaleKeys.theme_preview_semantic_error),
                  variant: KokButtonVariant.text,
                  onPressed: () => KokFeedback.showSnackbar(
                    context,
                    message: context.tr(LocaleKeys.gallery_error_title),
                    kind: KokFeedbackKind.error,
                  ),
                ),
              ],
            ),
          ),
        ),
        _Sample(
          title: LocaleKeys.gallery_progress,
          child: _SampleStack(
            children: [
              KokSwitch(
                label: context.tr(LocaleKeys.gallery_indeterminate),
                value: _indeterminate,
                onChanged: (value) => setState(() => _indeterminate = value),
              ),
              Row(
                children: [
                  Expanded(
                    child: KokProgress.linear(
                      label: progressLabel,
                      value: fraction,
                    ),
                  ),
                  const SizedBox(width: KokSpace.s12),
                  ExcludeSemantics(
                    child: Text(
                      fraction == null
                          ? progressLabel
                          : NumberFormat.percentPattern(context.locale.toLanguageTag()).format(fraction),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: KokSpace.s12,
                runSpacing: KokSpace.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  KokProgress.circular(
                    label: progressLabel,
                    value: fraction,
                  ),
                  KokButton(
                    label: context.tr(LocaleKeys.gallery_advance),
                    variant: KokButtonVariant.outlined,
                    onPressed: _indeterminate || _progress >= 100
                        ? null
                        : () => setState(() => _progress += 10),
                  ),
                  KokButton(
                    label: context.tr(LocaleKeys.gallery_reset),
                    variant: KokButtonVariant.text,
                    onPressed: _indeterminate || _progress == 0
                        ? null
                        : () => setState(() => _progress = 0),
                  ),
                ],
              ),
            ],
          ),
        ),
        _Sample(
          title: LocaleKeys.gallery_states,
          child: Column(
            spacing: KokSpace.s12,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KokSegmentedControl<KokStateKind>(
                labels: stateLabels,
                value: _state,
                onChanged: (value) {
                  _sampleLoad?.cancel();
                  setState(() => _state = value);
                },
              ),
              KokSurfaceCard(
                child: KokStateView(
                  kind: _state,
                  title: context.tr(title),
                  description: context.tr(description),
                  action: action == null
                      ? null
                      : KokButton(
                          label: context.tr(action),
                          variant: KokButtonVariant.outlined,
                          onPressed: _loadSample,
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
