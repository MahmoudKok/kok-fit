abstract class WeightHistoryEvent {
  const WeightHistoryEvent();
}

class WeightHistoryRequested extends WeightHistoryEvent {
  const WeightHistoryRequested();
}

class PreviousWeightRequested extends WeightHistoryEvent {
  const PreviousWeightRequested(this.instant, {this.beforeId});

  final DateTime instant;
  final int? beforeId;
}
