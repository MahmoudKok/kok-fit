import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../domain/record_time.dart';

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
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(wall.year, wall.month, wall.day),
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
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
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(wall),
    );
    if (time == null || !context.mounted ||
        (time.hour == wall.hour && time.minute == wall.minute)) return;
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
    return Wrap(
      spacing: KokSpace.s8,
      runSpacing: KokSpace.s8,
      children: [
        KokButton(
          label: DateFormat.yMMMd(locale).format(wall),
          icon: KokIconRole.calendar,
          variant: KokButtonVariant.outlined,
          onPressed: enabled ? () => _pickDate(context) : null,
        ),
        KokButton(
          label: TimeOfDay.fromDateTime(wall).format(context),
          icon: KokIconRole.loading,
          variant: KokButtonVariant.outlined,
          onPressed: enabled ? () => _pickTime(context) : null,
        ),
      ],
    );
  }
}
