part of 'component_gallery.dart';

class ButtonGallery extends StatefulWidget {
  const ButtonGallery({super.key});

  @override
  State<ButtonGallery> createState() => _ButtonGalleryState();
}

class _ButtonGalleryState extends State<ButtonGallery> {
  final _primaryFocus = FocusNode();
  bool _saving = false;
  bool _selected = false;

  @override
  void dispose() {
    _primaryFocus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 750));
    if (!mounted) return;
    setState(() => _saving = false);
    KokFeedback.showToast(
      context,
      message: context.tr(LocaleKeys.gallery_saved),
      kind: KokFeedbackKind.success,
    );
  }

  @override
  Widget build(BuildContext context) => _SampleStack(
    panel: false,
    children: [
      _Sample(
        title: LocaleKeys.gallery_actions,
        description: LocaleKeys.gallery_actions_description,
        child: KokSurfaceCard(
          child: Wrap(
            spacing: KokSpace.s12,
            runSpacing: KokSpace.s12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              KokButton(
                label: context.tr(LocaleKeys.gallery_primary),
                icon: KokIconRole.confirm,
                focusNode: _primaryFocus,
                onPressed: _save,
                loading: _saving,
                haptic: true,
              ),
              KokButton(
                label: context.tr(LocaleKeys.gallery_secondary),
                variant: KokButtonVariant.secondary,
                onPressed: () => KokFeedback.showSnackbar(
                  context,
                  message: context.tr(LocaleKeys.gallery_action_received),
                ),
              ),
              KokButton(
                label: context.tr(LocaleKeys.gallery_outlined),
                variant: KokButtonVariant.outlined,
                onPressed: _saving ? null : _primaryFocus.requestFocus,
              ),
              KokButton(
                label: context.tr(LocaleKeys.gallery_text_button),
                variant: KokButtonVariant.text,
                onPressed: () => KokFeedback.showToast(
                  context,
                  message: context.tr(LocaleKeys.gallery_action_received),
                ),
              ),
              KokIconButton(
                icon: _selected ? KokIconRole.confirm : KokIconRole.add,
                label: context.tr(LocaleKeys.gallery_toggle_selection),
                selected: _selected,
                onPressed: () => setState(() => _selected = !_selected),
              ),
            ],
          ),
        ),
      ),
      _Sample(
        title: LocaleKeys.gallery_unavailable,
        child: KokSurfaceCard(
          variant: KokSurfaceVariant.tonal,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: KokSpace.s12,
            runSpacing: KokSpace.s8,
            children: [
              KokButton(
                label: context.tr(LocaleKeys.theme_preview_state_disabled),
                onPressed: null,
              ),
              KokButton(
                label: context.tr(LocaleKeys.gallery_primary),
                loading: true,
                onPressed: null,
              ),
              KokIconButton(
                icon: KokIconRole.add,
                label: context.tr(LocaleKeys.theme_preview_state_disabled),
                onPressed: null,
              ),
              KokIconButton(
                icon: KokIconRole.confirm,
                label: context.tr(LocaleKeys.gallery_confirm),
                loading: true,
                onPressed: null,
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class InputGallery extends StatefulWidget {
  const InputGallery({super.key});

  @override
  State<InputGallery> createState() => _InputGalleryState();
}

class _InputGalleryState extends State<InputGallery> {
  final _search = TextEditingController();
  String _name = '';
  bool _checked = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _validate() => setState(() => _checked = true);

  @override
  Widget build(BuildContext context) {
    final valid = _name.trim().isNotEmpty;
    return _SampleStack(
      panel: false,
      children: [
        _Sample(
          title: LocaleKeys.gallery_entry,
          child: _SampleStack(
            children: [
              KokInput(
                label: context.tr(LocaleKeys.gallery_sample_name),
                onChanged: (value) => setState(() => _name = value),
                onSubmitted: (_) => _validate(),
                errorText: _checked && !valid
                    ? context.tr(LocaleKeys.gallery_name_required)
                    : null,
                successText: _checked && valid
                    ? context.tr(LocaleKeys.gallery_name_valid)
                    : null,
              ),
              KokInput(
                label: context.tr(LocaleKeys.gallery_amount),
                kind: KokInputKind.number,
                hint: NumberFormat.decimalPattern(context.locale.toLanguageTag()).format(12.5),
              ),
              KokOptionalFields(
                title: context.tr(LocaleKeys.gallery_optional),
                children: [
                  KokInput(
                    label: context.tr(LocaleKeys.gallery_notes),
                    kind: KokInputKind.multiline,
                  ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: KokButton(
                  label: context.tr(LocaleKeys.gallery_validate),
                  variant: KokButtonVariant.outlined,
                  onPressed: _validate,
                ),
              ),
            ],
          ),
        ),
        _Sample(
          title: LocaleKeys.gallery_search_disabled,
          child: _SampleStack(
            children: [
              KokInput(
                label: context.tr(LocaleKeys.gallery_search),
                kind: KokInputKind.search,
                controller: _search,
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: _search,
                builder: (context, value, child) {
                  final query = value.text.trim().toLowerCase();
                  if (query.isEmpty) return const SizedBox.shrink();
                  final matches = [
                    for (final key in [LocaleKeys.gallery_meal, LocaleKeys.gallery_walk])
                      if (context.tr(key).toLowerCase().contains(query)) context.tr(key),
                  ];
                  return Semantics(
                    liveRegion: true,
                    child: Text(
                      matches.isEmpty
                          ? context.tr(LocaleKeys.gallery_no_matches)
                          : matches.join(' · '),
                    ),
                  );
                },
              ),
              KokInput(
                label: context.tr(LocaleKeys.theme_preview_state_disabled),
                enabled: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

enum _Period { today, week, month }
enum _Detail { compact, detailed, unavailable }

class SelectionGallery extends StatefulWidget {
  const SelectionGallery({super.key});

  @override
  State<SelectionGallery> createState() => _SelectionGalleryState();
}

class _SelectionGalleryState extends State<SelectionGallery> {
  final _filters = {KokIconRole.nutrition};
  _Period _period = _Period.week;
  bool _reminders = true;
  bool _confirmed = true;
  _Detail _detail = _Detail.compact;

  @override
  Widget build(BuildContext context) => _SampleStack(
    panel: false,
    children: [
      _Sample(
        title: LocaleKeys.gallery_chips,
        child: KokSurfaceCard(
          child: Wrap(
            spacing: KokSpace.s8,
            runSpacing: KokSpace.s4,
            children: [
              for (final (icon, key) in const [
                (KokIconRole.nutrition, LocaleKeys.identity_icon_nutrition),
                (KokIconRole.activity, LocaleKeys.identity_icon_activity),
                (KokIconRole.weight, LocaleKeys.identity_icon_weight),
              ])
                KokSelectionChip(
                  label: context.tr(key),
                  icon: icon,
                  selected: _filters.contains(icon),
                  onSelected: (value) => setState(() {
                    if (value) {
                      _filters.add(icon);
                    } else {
                      _filters.remove(icon);
                    }
                  }),
                ),
              KokSelectionChip(
                label: context.tr(LocaleKeys.theme_preview_state_disabled),
                selected: false,
                onSelected: null,
              ),
            ],
          ),
        ),
      ),
      _Sample(
        title: LocaleKeys.gallery_segments,
        child: KokSegmentedControl<_Period>(
          labels: {
            _Period.today: context.tr(LocaleKeys.identity_icon_today),
            _Period.week: context.tr(LocaleKeys.gallery_week),
            _Period.month: context.tr(LocaleKeys.gallery_month),
          },
          value: _period,
          disabledValues: const {_Period.month},
          onChanged: (value) => setState(() => _period = value),
        ),
      ),
      _Sample(
        title: LocaleKeys.gallery_toggles,
        child: _SampleStack(
          children: [
            KokSwitch(
              label: context.tr(LocaleKeys.identity_icon_reminders),
              value: _reminders,
              onChanged: (value) => setState(() => _reminders = value),
            ),
            const Divider(),
            KokCheckbox(
              label: context.tr(LocaleKeys.gallery_acknowledge),
              value: _confirmed,
              errorText: _confirmed
                  ? null
                  : context.tr(LocaleKeys.gallery_acknowledgement_required),
              onChanged: (value) => setState(() => _confirmed = value),
            ),
            const Divider(),
            RadioGroup<_Detail>(
              groupValue: _detail,
              onChanged: (value) {
                if (value != null) setState(() => _detail = value);
              },
              child: Column(
                children: [
                  KokRadio(
                    label: context.tr(LocaleKeys.gallery_compact),
                    value: _Detail.compact,
                  ),
                  KokRadio(
                    label: context.tr(LocaleKeys.gallery_detailed),
                    value: _Detail.detailed,
                  ),
                  KokRadio(
                    label: context.tr(LocaleKeys.theme_preview_state_disabled),
                    value: _Detail.unavailable,
                    enabled: false,
                  ),
                ],
              ),
            ),
            KokSwitch(
              label: context.tr(LocaleKeys.theme_preview_state_disabled),
              value: false,
              onChanged: null,
            ),
          ],
        ),
      ),
    ],
  );
}
