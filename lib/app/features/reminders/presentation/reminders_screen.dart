import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_button.dart';
import '../../../../src/core/widgets/kok_feedback.dart';
import '../../../../src/core/widgets/kok_overlays.dart';
import '../../../../src/core/widgets/kok_selection.dart';
import '../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../src/resources/icons/kok_icons.dart';
import '../../../../src/resources/theme/font_manager.dart';
import '../../../../src/resources/theme/kok_tokens.dart';
import '../domain/reminder.dart';
import '../domain/reminder_notifications.dart';
import 'reminder_editor.dart';
import 'reminder_labels.dart';
import 'reminders_bloc.dart';

const remindersPath = '/reminders';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  Future<void> _edit(BuildContext context, [Reminder? reminder]) async {
    final saved = await KokModalSheet.show<Reminder>(
      context,
      title: context.tr(reminder == null ? LocaleKeys.reminders_add : LocaleKeys.reminders_edit),
      body: (_) => ReminderEditor(original: reminder),
    );
    if (saved != null && context.mounted) {
      context.read<RemindersBloc>().add(ReminderSaved(saved));
    }
  }

  Future<void> _delete(BuildContext context, Reminder reminder) async {
    final confirmed = await KokDialog.show<bool>(
      context,
      title: context.tr(LocaleKeys.reminders_delete),
      body: (context) => Text(context.tr(LocaleKeys.reminders_delete_body)),
      actions: (context) => [
        KokButton(
          label: context.tr(LocaleKeys.kok_close),
          variant: KokButtonVariant.text,
          onPressed: () => Navigator.pop(context),
        ),
        KokButton(
          label: context.tr(LocaleKeys.log_delete),
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
    if (confirmed == true && context.mounted) {
      context.read<RemindersBloc>().add(ReminderDeleted(reminder.id!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RemindersBloc>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr(LocaleKeys.reminders_title))),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: BlocBuilder<RemindersBloc, RemindersState>(
              builder: (context, state) {
                final canEdit = state.ready && !state.busy;
                final enabled = state.reminders.where((reminder) => reminder.enabled).length;
                final retry = state.busy ? null : () => bloc.add(const RemindersRefresh());
                return ListView(
                  padding: const EdgeInsets.all(KokLayout.screenPadding),
                  children: [
                    _Summary(enabled: enabled),
                    const SizedBox(height: KokSpace.s16),
                    if (state.storageFailed)
                      KokStateView(
                        kind: KokStateKind.error,
                        title: context.tr(LocaleKeys.reminders_storage_failed),
                        action: KokButton(label: context.tr(LocaleKeys.log_retry), onPressed: retry),
                      ),
                    _DeliveryNotice(delivery: state.delivery, enabled: enabled, busy: state.busy),
                    if (state.ready)
                      KokButton(
                        label: context.tr(LocaleKeys.reminders_add),
                        icon: KokIconRole.add,
                        onPressed: canEdit ? () => _edit(context) : null,
                      ),
                    if (!state.ready && !state.storageFailed)
                      KokStateView(
                        kind: KokStateKind.loading,
                        title: context.tr(LocaleKeys.kok_loading),
                      ),
                    if (state.ready && state.reminders.isEmpty)
                      KokStateView(
                        kind: KokStateKind.empty,
                        title: context.tr(LocaleKeys.reminders_empty),
                        description: context.tr(LocaleKeys.reminders_empty_body),
                      ),
                    for (final reminder in state.reminders)
                      Padding(
                        key: ValueKey(reminder.id),
                        padding: const EdgeInsets.only(top: KokSpace.s12),
                        child: _ReminderCard(
                          reminder: reminder,
                          onEdit: canEdit ? () => _edit(context, reminder) : null,
                          onDelete: canEdit ? () => _delete(context, reminder) : null,
                          onToggle: canEdit ? (enabled) => bloc.add(ReminderSaved(
                            reminder.withEnabled(enabled), requestPermission: enabled,
                          )) : null,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.enabled});

  final int enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return KokSurfaceCard(
      backgroundColor: colors.primaryContainer,
      padding: const EdgeInsets.all(KokSpace.s24),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: colors.onPrimaryContainer),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KokSpace.s8,
          children: [
            KokIcon(KokIconRole.reminders, size: KokIconSize.emphasis, color: colors.onPrimaryContainer),
            Text(
              context.tr(LocaleKeys.reminders_headline),
              style: theme.textTheme.headlineSmall?.copyWith(color: colors.onPrimaryContainer),
            ),
            Text(context.tr(LocaleKeys.reminders_summary)),
            Text(context.tr(LocaleKeys.reminders_enabled_count, namedArgs: {
              'count': NumberFormat.decimalPattern(context.locale.toLanguageTag()).format(enabled),
            })),
          ],
        ),
      ),
    );
  }
}

class _DeliveryNotice extends StatelessWidget {
  const _DeliveryNotice({required this.delivery, required this.enabled, required this.busy});

  final ReminderDelivery? delivery;
  final int enabled;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<RemindersBloc>();
    final String message;
    final List<Widget> actions;
    switch (delivery) {
      case null || ReminderDelivery.available:
        return const SizedBox.shrink();
      case ReminderDelivery.permissionNeeded:
        if (enabled == 0) return const SizedBox.shrink();
        message = LocaleKeys.reminders_permission;
        actions = [
          KokButton(
            label: context.tr(LocaleKeys.reminders_allow),
            variant: KokButtonVariant.secondary,
            onPressed: busy ? null : () => bloc.add(const RemindersRefresh(requestPermission: true)),
          ),
          KokButton(
            label: context.tr(LocaleKeys.reminders_settings),
            variant: KokButtonVariant.text,
            onPressed: busy ? null : () => bloc.add(const ReminderSettingsOpened()),
          ),
        ];
      case ReminderDelivery.failed:
        message = LocaleKeys.reminders_schedule_failed;
        actions = [
          KokButton(
            label: context.tr(LocaleKeys.log_retry),
            variant: KokButtonVariant.secondary,
            onPressed: busy ? null : () => bloc.add(const RemindersRefresh()),
          ),
        ];
      case ReminderDelivery.unsupported:
        message = LocaleKeys.reminders_unsupported;
        actions = const [];
      case ReminderDelivery.limitReached:
        message = LocaleKeys.reminders_limit;
        actions = const [];
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: KokSpace.s12),
      child: KokSurfaceCard(
        variant: KokSurfaceVariant.tonal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: KokSpace.s8,
          children: [
            const KokSemanticIcon(icon: KokIconRole.information, tone: KokTone.information),
            Semantics(liveRegion: true, child: Text(context.tr(message))),
            if (actions.isNotEmpty) Wrap(spacing: KokSpace.s8, runSpacing: KokSpace.s8, children: actions),
          ],
        ),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.reminder, this.onEdit, this.onDelete, this.onToggle});

  final Reminder reminder;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<bool>? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = context.locale;
    final name = reminder.title ?? context.tr(reminder.category.label);
    final recurrence = reminder.weekdayMask == Reminder.everyDay
        ? context.tr(LocaleKeys.reminders_every_day)
        : [
            for (var day = 1; day <= 7; day++)
              if (reminder.includes(day)) DateFormat.E(locale.toLanguageTag()).format(reminderWeekday(day)),
          ].join(locale.languageCode == 'ar' ? '، ' : ', ');
    return KokSurfaceCard(
      variant: KokSurfaceVariant.elevated,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s8,
        children: [
          Row(
            children: [
              KokSemanticIcon(icon: reminder.category.icon, tone: reminder.category.tone),
              const SizedBox(width: KokSpace.s12),
              Expanded(child: Text(name, style: theme.textTheme.titleLarge)),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              reminderTimeLabel(reminder.minuteOfDay, locale.toLanguageTag()),
              textDirection: TextDirection.ltr,
              style: FontManager.style(KokTypeRole.heroNumber, isArabic: locale.languageCode == 'ar')
                  .copyWith(color: theme.colorScheme.onSurface),
            ),
          ),
          Row(
            children: [
              const KokIcon(KokIconRole.calendar, size: KokIconSize.compact),
              const SizedBox(width: KokSpace.s8),
              Expanded(child: Text(recurrence)),
            ],
          ),
          KokSwitch(
            label: context.tr(LocaleKeys.reminders_toggle),
            value: reminder.enabled,
            onChanged: onToggle,
          ),
          Wrap(
            spacing: KokSpace.s8,
            children: [
              KokButton(
                label: context.tr(LocaleKeys.reminders_edit),
                variant: KokButtonVariant.text,
                onPressed: onEdit,
              ),
              KokButton(
                label: context.tr(LocaleKeys.log_delete),
                variant: KokButtonVariant.text,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
