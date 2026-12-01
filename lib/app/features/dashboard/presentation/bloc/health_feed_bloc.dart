import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../logging/domain/record_time.dart';
import '../../domain/health_feed.dart';
import '../../domain/health_records.dart';
import 'health_feed_event.dart';
import 'health_feed_state.dart';

class HealthFeedBloc extends Bloc<HealthFeedEvent, HealthFeedState> {
  HealthFeedBloc(this._feed, {required this.isToday, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(HealthFeedState(date: _day((clock ?? DateTime.now)()))) {
    on<FeedDateSelected>((event, emit) {
      if (isToday || _closing) return;
      final date = _day(event.date);
      if (date != state.date || state.range != null) _watchDay(date, null, emit);
    });
    on<FeedFilterSelected>((event, emit) {
      if (state.filter != event.type) {
        emit(state.copyWith(filter: event.type, clearFilter: event.type == null, categoryId: () => null));
      }
    });
    on<FeedSearchChanged>((event, emit) => emit(state.copyWith(query: event.query)));
    on<FeedCategorySelected>((event, emit) => emit(state.copyWith(categoryId: () => event.categoryId)));
    on<FeedRangeSelected>((event, emit) {
      if (!isToday && !_closing) _watchDay(state.date, event.range, emit);
    });
    on<FeedRefreshRequested>((event, emit) {
      if (_closing) return;
      final date = isToday ? _day(_clock()) : state.date;
      if (date != state.date || _daySubscription == null || state.dayFailed) {
        _watchDay(date, state.range, emit);
      }
      if (isToday && (_recentSubscription == null || state.recentFailed)) _watchRecent(emit);
      if (isToday) _scheduleMidnight();
    });
    on<FeedSnapshotReceived>((event, emit) {
      if (event.recent) {
        if (event.generation != _recentGeneration) return;
        emit(state.copyWith(
          recent: event.records, clearRecent: event.records == null,
          recentFailed: event.records == null,
        ));
      } else {
        if (event.generation != _dayGeneration) return;
        emit(state.copyWith(
          day: event.records, clearDay: event.records == null, dayFailed: event.records == null,
        ));
      }
    });
    on<FeedRecordDeleted>((event, emit) async {
      if (state.deleting) return;
      emit(state.copyWith(deleting: true, clearDeleteIssue: true));
      try {
        await _feed.delete(event.entry);
        emit(state.copyWith(deleting: false));
      } on RecordFailure catch (error) {
        emit(state.copyWith(deleting: false, deleteIssue: error.issue));
      }
    });
    add(const FeedRefreshRequested());
  }

  final HealthFeed _feed;
  final bool isToday;
  final DateTime Function() _clock;
  StreamSubscription<HealthRecords>? _daySubscription;
  StreamSubscription<HealthRecords>? _recentSubscription;
  int _dayGeneration = 0;
  int _recentGeneration = 0;
  Timer? _midnight;
  bool _closing = false;

  static DateTime _day(DateTime date) => DateTime.utc(date.year, date.month, date.day);

  void _watchDay(DateTime date, RecordDateRange? range, Emitter<HealthFeedState> emit) {
    unawaited(_daySubscription?.cancel());
    final generation = ++_dayGeneration;
    emit(state.copyWith(date: date, range: () => range, clearDay: true, dayFailed: false));
    final stream = range == null ? _feed.watchDay(date) : _feed.watchRange(range);
    _daySubscription = stream.listen(
      (records) => add(FeedSnapshotReceived(records, generation)),
      onError: (Object _, StackTrace _) => add(FeedSnapshotReceived(null, generation)),
    );
  }

  void _watchRecent(Emitter<HealthFeedState> emit) {
    unawaited(_recentSubscription?.cancel());
    final generation = ++_recentGeneration;
    emit(state.copyWith(clearRecent: true, recentFailed: false));
    _recentSubscription = _feed.watchRecent().listen(
      (records) => add(FeedSnapshotReceived(records, generation, recent: true)),
      onError: (Object _, StackTrace _) => add(FeedSnapshotReceived(null, generation, recent: true)),
    );
  }

  void _scheduleMidnight() {
    _midnight?.cancel();
    final now = _clock();
    final next = DateTime(now.year, now.month, now.day + 1);
    _midnight = Timer(next.difference(now), () => add(const FeedRefreshRequested()));
  }

  @override
  Future<void> close() async {
    _closing = true;
    _midnight?.cancel();
    await Future.wait([
      if (_daySubscription case final subscription?) subscription.cancel(),
      if (_recentSubscription case final subscription?) subscription.cancel(),
    ]);
    return super.close();
  }
}
