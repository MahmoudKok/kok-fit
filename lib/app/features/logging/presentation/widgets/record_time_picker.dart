import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../domain/record_time.dart';
import 'record_wheel_sheet.dart';

class RecordTimePicker extends StatelessWidget {
  const RecordTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.keepOffset = false,
    this.enabled = true,
  });

  final RecordTime value;
  final ValueChanged<RecordTime> onChanged;
  final bool keepOffset;
  final bool enabled;

  Future<void> _pickDate(BuildContext context) async {
    final wall = value.wallTime;
    final initial = DateTime(wall.year, wall.month, wall.day);
    final date = await showRecordWheel<DateTime>(
      context,
      title: context.tr(LocaleKeys.log_date),
      initialValue: initial,
      picker: (_, itemExtent, onChanged) => CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: initial,
        maximumYear: 9999,
        itemExtent: itemExtent,
        onDateTimeChanged: onChanged,
      ),
    );
    if (date == null || !context.mounted ||
        (date.year == wall.year && date.month == wall.month && date.day == wall.day)) {
      return;
    }
    onChanged(RecordTime.local(DateTime(
      date.year, date.month, date.day, wall.hour, wall.minute,
    )));
  }

  Future<void> _pickTime(BuildContext context) async {
    final wall = value.wallTime;
    // Use a fixed calendar day so the wheel can represent a stored wall time
    // even when that hour is skipped locally on the record's date.
    final initial = DateTime(2000, 1, 1, wall.hour, wall.minute);
    final time = await showRecordWheel<DateTime>(
      context,
      title: context.tr(LocaleKeys.log_time),
      initialValue: initial,
      picker: (context, itemExtent, onChanged) => CupertinoDatePicker(
        mode: CupertinoDatePickerMode.time,
        initialDateTime: initial,
        use24hFormat: MediaQuery.alwaysUse24HourFormatOf(context),
        showTimeSeparator: true,
        itemExtent: itemExtent,
        onDateTimeChanged: onChanged,
      ),
    );
    if (time == null || !context.mounted ||
        (time.hour == wall.hour && time.minute == wall.minute)) {
      return;
    }
    if (keepOffset) {
      final entered = DateTime.utc(wall.year, wall.month, wall.day, time.hour, time.minute);
      final offset = value.utcOffsetMinutes;
      onChanged(RecordTime(entered.subtract(Duration(minutes: offset)), offset));
    } else {
      onChanged(RecordTime.local(DateTime(
        wall.year, wall.month, wall.day, time.hour, time.minute,
      )));
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.toLanguageTag();
    final wall = value.wallTime;
    final fields = [
      _RecordStamp(
        label: context.tr(LocaleKeys.log_date),
        value: DateFormat.yMMMd(locale).format(wall),
        icon: KokIconRole.calendar,
        onPressed: enabled ? () => _pickDate(context) : null,
      ),
      _RecordStamp(
        label: context.tr(LocaleKeys.log_time),
        value: TimeOfDay.fromDateTime(wall).format(context),
        icon: KokIconRole.loading,
        onPressed: enabled ? () => _pickTime(context) : null,
      ),
    ];

    return KokSurfaceCard(
      variant: KokSurfaceVariant.tonal,
      padding: const EdgeInsets.all(KokSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s12,
        children: [
          KokSectionHeader(title: context.tr(LocaleKeys.log_date_time)),
          LayoutBuilder(
            builder: (context, constraints) {
              const gap = KokSpace.s8;
              final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
              final minimum = 148 * scale;
              if (constraints.maxWidth >= minimum * 2 + gap) {
                return Row(
                  spacing: gap,
                  children: [for (final field in fields) Expanded(child: field)],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: fields,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RecordStamp extends StatelessWidget {
  const _RecordStamp({
    required this.label,
    required this.value,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String value;
  final KokIconRole icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      label: '$label, $value',
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          alignment: AlignmentDirectional.centerStart,
          minimumSize: const Size(0, KokLayout.inputHeight),
          padding: const EdgeInsetsDirectional.fromSTEB(
            KokSpace.s12, KokSpace.s8, KokSpace.s12, KokSpace.s8,
          ),
          animationDuration: KokMotion.durationOf(context, KokMotion.fast),
        ),
        child: Row(
          spacing: KokSpace.s8,
          children: [
            KokIcon(icon, size: KokIconSize.compact, color: scheme.primary),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
