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
