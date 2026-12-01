import 'package:equatable/equatable.dart';

import '../../../logging/domain/record_time.dart';
import '../../domain/health_records.dart';
import '../../domain/journal_search.dart';

class HealthFeedState extends Equatable {
  const HealthFeedState({
    required this.date,
    this.day,
    this.recent,
    this.filter, this.query = '', this.categoryId, this.range,
    this.dayFailed = false,
    this.recentFailed = false,
    this.deleting = false,
    this.deleteIssue,
  });

  final DateTime date;
  final HealthRecords? day;
  final HealthRecords? recent;
  final HealthRecordType? filter;
  final String query;
  final String? categoryId;
  final RecordDateRange? range;
  final bool dayFailed;
  final bool recentFailed;
  final bool deleting;
  final RecordIssue? deleteIssue;

  HealthFeedState copyWith({
    DateTime? date,
    HealthRecords? day,
    HealthRecords? recent,
    HealthRecordType? filter,
    String? query,
    String? Function()? categoryId,
    RecordDateRange? Function()? range,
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
    query: query ?? this.query,
    categoryId: categoryId == null ? this.categoryId : categoryId(),
    range: range == null ? this.range : range(),
    dayFailed: dayFailed ?? this.dayFailed,
    recentFailed: recentFailed ?? this.recentFailed,
    deleting: deleting ?? this.deleting,
    deleteIssue: clearDeleteIssue ? null : deleteIssue ?? this.deleteIssue,
  );

  Iterable<HealthEntry> visibleEntries({Iterable<String> Function(HealthEntry)? categoryLabels}) =>
      filterJournalEntries(day?.timeline ?? const [], query: query, type: filter,
        categoryId: categoryId, range: range, localizedCategoryLabels: categoryLabels);

  @override
  List<Object?> get props => [
    date, day, recent, filter, query, categoryId, range?.start, range?.end,
    dayFailed, recentFailed, deleting, deleteIssue,
  ];
}
