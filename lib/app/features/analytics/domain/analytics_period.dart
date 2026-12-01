import 'package:equatable/equatable.dart';

import '../../logging/domain/record_time.dart';

enum AnalyticsPeriodKind { today, day, week, month, custom }

/// Local calendar dates carried as UTC midnight values for calendar arithmetic.
final class AnalyticsPeriod extends Equatable {
  AnalyticsPeriod._(this.kind, this.start, this.end, this.firstWeekday)
    : range = RecordDateRange(start, end);

  factory AnalyticsPeriod.containing(
    AnalyticsPeriodKind kind,
    DateTime date, {
    required int firstWeekday,
  }) {
    if (date.year < 1 || date.year > 9999) throw const RecordFailure(RecordIssue.invalid);
    final day = DateTime.utc(date.year, date.month, date.day);
    final offset = (day.weekday % 7 - firstWeekday) % 7;
    final weekStart = day.subtract(Duration(days: offset));
    final weekEnd = weekStart.add(const Duration(days: 6));
    return switch (kind) {
      AnalyticsPeriodKind.today || AnalyticsPeriodKind.day =>
        AnalyticsPeriod._(kind, day, day, firstWeekday),
      AnalyticsPeriodKind.week => AnalyticsPeriod._(kind,
        weekStart.year < 1 ? DateTime.utc(1) : weekStart,
        weekEnd.year > 9999 ? DateTime.utc(9999, 12, 31) : weekEnd, firstWeekday),
      AnalyticsPeriodKind.month => AnalyticsPeriod._(kind,
        DateTime.utc(day.year, day.month), DateTime.utc(day.year, day.month + 1, 0), firstWeekday),
      AnalyticsPeriodKind.custom => throw ArgumentError.value(kind, 'kind'),
    };
  }

  factory AnalyticsPeriod.custom(DateTime first, DateTime last, {required int firstWeekday}) =>
      AnalyticsPeriod._(AnalyticsPeriodKind.custom,
        DateTime.utc(first.year, first.month, first.day),
        DateTime.utc(last.year, last.month, last.day), firstWeekday);

  final AnalyticsPeriodKind kind;
  final DateTime start;
  final DateTime end;
  /// Material's weekday convention, where Sunday is zero.
  final int firstWeekday;
  final RecordDateRange range;

  int get days => end.difference(start).inDays + 1;

  bool contains(String date) => date.compareTo(range.start) >= 0 && date.compareTo(range.end) <= 0;

  AnalyticsPeriod move(int periods) {
    final shift = Duration(days: days * periods);
    if (kind == AnalyticsPeriodKind.custom) {
      return AnalyticsPeriod.custom(start.add(shift), end.add(shift), firstWeekday: firstWeekday);
    }
    final anchor = switch (kind) {
      AnalyticsPeriodKind.month => DateTime.utc(start.year, start.month + periods),
      AnalyticsPeriodKind.week when periods > 0 => end.add(Duration(days: 1 + 7 * (periods - 1))),
      AnalyticsPeriodKind.week when periods < 0 => start.add(Duration(days: -1 + 7 * (periods + 1))),
      _ => start.add(shift),
    };
    return AnalyticsPeriod.containing(
      kind == AnalyticsPeriodKind.today ? AnalyticsPeriodKind.day : kind,
      anchor, firstWeekday: firstWeekday,
    );
  }

  @override
  List<Object> get props => [kind, start, end, firstWeekday];
}
