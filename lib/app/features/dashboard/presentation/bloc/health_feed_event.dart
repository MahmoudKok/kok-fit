import '../../../logging/domain/record_time.dart';
import '../../domain/health_records.dart';

sealed class HealthFeedEvent {
  const HealthFeedEvent();
}

final class FeedDateSelected extends HealthFeedEvent {
  const FeedDateSelected(this.date);

  final DateTime date;
}

final class FeedFilterSelected extends HealthFeedEvent {
  const FeedFilterSelected(this.type);

  final HealthRecordType? type;
}

final class FeedSearchChanged extends HealthFeedEvent {
  const FeedSearchChanged(this.query);
  final String query;
}

final class FeedCategorySelected extends HealthFeedEvent {
  const FeedCategorySelected(this.categoryId);
  final String? categoryId;
}

final class FeedRangeSelected extends HealthFeedEvent {
  const FeedRangeSelected(this.range);
  final RecordDateRange? range;
}

final class FeedRefreshRequested extends HealthFeedEvent {
  const FeedRefreshRequested();
}

final class FeedRecordDeleted extends HealthFeedEvent {
  const FeedRecordDeleted(this.entry);

  final HealthEntry entry;
}

final class FeedSnapshotReceived extends HealthFeedEvent {
  const FeedSnapshotReceived(this.records, this.generation, {this.recent = false});

  final HealthRecords? records;
  final int generation;
  final bool recent;
}
