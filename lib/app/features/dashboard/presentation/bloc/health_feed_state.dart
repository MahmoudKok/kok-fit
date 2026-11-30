import 'package:equatable/equatable.dart';

import '../../../logging/domain/record_time.dart';
import '../../domain/health_records.dart';

class HealthFeedState extends Equatable {
  const HealthFeedState({
    required this.date,
    this.day,
    this.recent,
    this.filter,
    this.dayFailed = false,
    this.recentFailed = false,
    this.deleting = false,
    this.deleteIssue,
  });

  final DateTime date;
  final HealthRecords? day;
  final HealthRecords? recent;
  final HealthRecordType? filter;
  final bool dayFailed;
  final bool recentFailed;
  final bool deleting;
  final RecordIssue? deleteIssue;

  HealthFeedState copyWith({
    DateTime? date,
    HealthRecords? day,
    HealthRecords? recent,
    HealthRecordType? filter,
    bool clearDay = false,
    bool clearRecent = false,
    bool clearFilter = false,
    bool? dayFailed,
    bool? recentFailed,
    bool? deleting,
    RecordIssue? deleteIssue,
    bool clearDeleteIssue = false,
  }) => HealthFeedState(
    date: date ?? this.date,
    day: clearDay ? null : day ?? this.day,
    recent: clearRecent ? null : recent ?? this.recent,
    filter: clearFilter ? null : filter ?? this.filter,
    dayFailed: dayFailed ?? this.dayFailed,
    recentFailed: recentFailed ?? this.recentFailed,
    deleting: deleting ?? this.deleting,
    deleteIssue: clearDeleteIssue ? null : deleteIssue ?? this.deleteIssue,
  );

  Iterable<HealthEntry> get visibleEntries =>
      day?.timeline.where((entry) => filter == null || filter == entry.type) ?? const [];

  @override
  List<Object?> get props => [date, day, recent, filter, dayFailed, recentFailed, deleting, deleteIssue];
}
