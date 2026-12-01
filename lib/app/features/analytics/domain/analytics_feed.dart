import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../dashboard/domain/health_feed.dart';
import '../../dashboard/domain/health_records.dart';
import '../../goals/domain/entities/goal_revision.dart';
import '../../goals/domain/repositories/goal_repository.dart';
import '../../weight/domain/weight_trends.dart';
import 'analytics_period.dart';
import 'health_analytics.dart';

final class AnalyticsSnapshot extends Equatable {
  AnalyticsSnapshot(this.period, this.health, this.weight, List<GoalRevision> goals)
    : goals = List.unmodifiable(goals);
  final AnalyticsPeriod period;
  final HealthAnalytics health;
  final WeightTrends weight;
  final List<GoalRevision> goals;

  @override
  List<Object> get props => [period, health, weight, goals];
}

final class AnalyticsFeed {
  const AnalyticsFeed(this._records, this._goals, this._calculator, this._weightTrends);

  final HealthFeed _records;
  final GoalRepository _goals;
  final AnalyticsCalculator _calculator;
  final WeightTrendCalculator _weightTrends;

  Stream<AnalyticsSnapshot> watch(AnalyticsPeriod period) {
    HealthRecords? records;
    List<GoalRevision>? goals;
    final subscriptions = <StreamSubscription<dynamic>>[];
    late final StreamController<AnalyticsSnapshot> controller;

    void publish() {
      if (records case final current?) {
        if (goals case final revisions?) {
          controller.add(AnalyticsSnapshot(
            period,
            _calculator.calculate(period, current, revisions),
            _weightTrends.calculate(period, current.weights, effectiveGoal(revisions, period.range.end)),
            revisions,
          ));
        }
      }
    }

    controller = StreamController(
      onListen: () {
        subscriptions.add(_records.watchRange(period.range, weightRange: _weightTrends.inputRange(period)).listen((value) {
          records = value;
          publish();
        }, onError: (Object error, StackTrace stack) {
          records = null;
          controller.addError(error, stack);
        }));
        subscriptions.add(_goals.watchRange(period.range).listen((value) {
          goals = value;
          publish();
        }, onError: (Object error, StackTrace stack) {
          goals = null;
          controller.addError(error, stack);
        }));
      },
      onCancel: () async {
        await Future.wait(subscriptions.map((subscription) => subscription.cancel()));
      },
    );
    return controller.stream;
  }
}
