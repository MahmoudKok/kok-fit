import 'record_time.dart';

/// Parse localized decimal text without introducing floating-point rounding.
int? parseRecordAmount(String input, {int decimalPlaces = 0}) {
  final text = input.trim().replaceAllMapped(RegExp('[٠-٩۰-۹٫,]'), (match) {
    final character = match[0]!;
    if (character == '٫' || character == ',') return '.';
    final digit = character.codeUnitAt(0);
    return (digit >= 0x06f0 ? digit - 0x06f0 : digit - 0x0660).toString();
  });
  if (text.isEmpty) return null;

  final parts = text.split('.');
  final hasFraction = parts.length == 2 && decimalPlaces > 0;
  if ((parts.length != 1 && !hasFraction) ||
      !RegExp(r'^[0-9]+$').hasMatch(parts.first) ||
      (hasFraction && (!RegExp(r'^[0-9]+$').hasMatch(parts.last) ||
          parts.last.length > decimalPlaces))) {
    throw const RecordFailure(RecordIssue.invalid);
  }
  final digits = parts.first + (hasFraction ? parts.last : '').padRight(decimalPlaces, '0');
  return int.tryParse(digits) ?? (throw const RecordFailure(RecordIssue.invalid));
}
