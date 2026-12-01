import 'package:equatable/equatable.dart';

/// An instant together with the wall time at the place it was recorded.
class RecordTime extends Equatable {
  RecordTime(DateTime instant, this.utcOffsetMinutes)
    : utc = DateTime.fromMillisecondsSinceEpoch(
        instant.millisecondsSinceEpoch,
        isUtc: true,
      ) {
    if (utcOffsetMinutes.abs() >= 24 * 60 ||
        wallTime.year < 1 || wallTime.year > 9999) {
      throw const RecordFailure(RecordIssue.invalid);
    }
  }

  factory RecordTime.local(DateTime value) =>
      RecordTime(value, value.timeZoneOffset.inMinutes);

  final DateTime utc;
  final int utcOffsetMinutes;

  // UTC is used here as a carrier for wall-clock fields without applying the
  // current device's timezone a second time.
  DateTime get wallTime => utc.add(Duration(minutes: utcOffsetMinutes));
  String get localDate => calendarDate(wallTime);

  @override
  List<Object?> get props => [utc, utcOffsetMinutes];
}

String calendarDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

final _calendarDatePattern = RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$');

/// Parses a stored local calendar date without accepting normalized values.
DateTime? parseCalendarDate(String value) {
  if (!_calendarDatePattern.hasMatch(value)) return null;
  final parsed = DateTime.tryParse('${value}T00:00:00Z');
  if (parsed == null || parsed.year < 1 || calendarDate(parsed) != value) {
    return null;
  }
  return parsed;
}

class RecordDateRange {
  RecordDateRange(DateTime first, DateTime last)
    : start = calendarDate(first), end = calendarDate(last) {
    if (first.year < 1 || first.year > 9999 ||
        last.year < 1 || last.year > 9999 || start.compareTo(end) > 0) {
      throw const RecordFailure(RecordIssue.invalid);
    }
  }

  RecordDateRange.day(DateTime day) : this(day, day);

  final String start;
  final String end;
}

enum RecordIssue { invalid, missing, storage }

class RecordFailure implements Exception {
  const RecordFailure(this.issue, [this.cause]);

  final RecordIssue issue;
  final Object? cause;
}
