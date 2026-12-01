import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_button.dart';
import '../../../../src/core/widgets/kok_input.dart';
import '../../../../src/core/widgets/kok_selection.dart';
import '../../../../src/resources/icons/kok_icons.dart';
import '../../../../src/resources/theme/kok_tokens.dart';
import '../../logging/presentation/widgets/record_wheel_sheet.dart';
import '../domain/reminder.dart';
import 'reminder_labels.dart';

class ReminderEditor extends StatefulWidget {
  const ReminderEditor({super.key, this.original});

  final Reminder? original;

  @override
  State<ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends State<ReminderEditor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.original?.title);
  late var _category = widget.original?.category ?? ReminderCategory.weight;
  late var _minuteOfDay = widget.original?.minuteOfDay ?? 8 * 60;
  late var _weekdayMask = widget.original?.weekdayMask ?? Reminder.everyDay;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool direct}) async {
    final initial = DateTime.utc(2000, 1, 1, _minuteOfDay ~/ 60, _minuteOfDay % 60);
    final TimeOfDay? selected;
    if (direct) {
      selected = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(initial),
        initialEntryMode: TimePickerEntryMode.inputOnly,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      );
    } else {
      final time = await showRecordWheel<DateTime>(
        context,
        title: context.tr(LocaleKeys.reminders_time),
        initialValue: initial,
        picker: (_, itemExtent, onChanged) => CupertinoDatePicker(
          mode: CupertinoDatePickerMode.time,
          initialDateTime: initial,
          use24hFormat: true,
          showTimeSeparator: true,
          itemExtent: itemExtent,
          onDateTimeChanged: onChanged,
        ),
      );
      selected = time == null ? null : TimeOfDay.fromDateTime(time);
    }
    if (mounted && selected != null) {
      final minuteOfDay = selected.hour * 60 + selected.minute;
      setState(() => _minuteOfDay = minuteOfDay);
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop(Reminder(
      id: widget.original?.id,
      category: _category,
      title: _category == ReminderCategory.custom ? _title.text.trim() : null,
      minuteOfDay: _minuteOfDay,
      weekdayMask: _weekdayMask,
      enabled: widget.original?.enabled ?? false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weekdays = DateFormat.EEEE(context.locale.toLanguageTag());
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s16,
        children: [
          DropdownButtonFormField<ReminderCategory>(
            initialValue: _category,
            isExpanded: true,
            decoration: InputDecoration(labelText: context.tr(LocaleKeys.reminders_category)),
            items: [
              for (final category in ReminderCategory.values)
                DropdownMenuItem(
                  value: category,
                  child: Text(context.tr(category.label), overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) => setState(() {
              if (value == ReminderCategory.weeklyReview && widget.original == null &&
                  _weekdayMask == Reminder.everyDay) {
                _weekdayMask = 1 << (DateTime.sunday - 1);
              }
              _category = value!;
            }),
          ),
          if (_category == ReminderCategory.custom)
            KokInput(
              label: context.tr(LocaleKeys.reminders_name),
              controller: _title,
              validator: (value) {
                final length = value?.trim().length ?? 0;
                return length > 0 && length <= 80
                    ? null
                    : context.tr(LocaleKeys.reminders_name_error);
              },
            ),
          Text(context.tr(LocaleKeys.reminders_time), style: theme.textTheme.titleMedium),
          Wrap(
            spacing: KokSpace.s8,
            runSpacing: KokSpace.s8,
            children: [
              KokButton(
                label: reminderTimeLabel(_minuteOfDay, context.locale.toLanguageTag()),
                icon: KokIconRole.loading,
                variant: KokButtonVariant.secondary,
                onPressed: () => _pickTime(direct: false),
              ),
              KokButton(
                label: context.tr(LocaleKeys.reminders_type_time),
                variant: KokButtonVariant.text,
                onPressed: () => _pickTime(direct: true),
              ),
            ],
          ),
          Text(context.tr(LocaleKeys.reminders_weekdays), style: theme.textTheme.titleMedium),
          Wrap(
            spacing: KokSpace.s8,
            runSpacing: KokSpace.s4,
            children: [
              for (var day = 1; day <= 7; day++)
                KokSelectionChip(
                  label: weekdays.format(reminderWeekday(day)),
                  selected: (_weekdayMask & (1 << (day - 1))) != 0,
                  allowDeselect: _weekdayMask != (1 << (day - 1)),
                  onSelected: (_) => setState(() => _weekdayMask ^= 1 << (day - 1)),
                ),
            ],
          ),
          Text(context.tr(LocaleKeys.reminders_choose_day), style: theme.textTheme.bodySmall),
          KokButton(label: context.tr(LocaleKeys.reminders_save), onPressed: _save),
        ],
      ),
    );
  }
}
