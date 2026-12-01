import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/analytics_feed.dart';
import '../../domain/analytics_period.dart';

enum ProgressSection { weight, nutrition, activity, expenses }

final class ProgressState extends Equatable {
  const ProgressState(this.period, {
    this.section = ProgressSection.weight, this.data, this.failed = false,
  });
  final AnalyticsPeriod period;
  final ProgressSection section;
  final AnalyticsSnapshot? data;
  final bool failed;

  ProgressState copyWith({
    AnalyticsPeriod? period, ProgressSection? section,
    AnalyticsSnapshot? Function()? data, bool? failed,
  }) => ProgressState(period ?? this.period,
    section: section ?? this.section, data: data == null ? this.data : data(),
    failed: failed ?? this.failed);

  @override
  List<Object?> get props => [period, section, data, failed];
}

sealed class ProgressEvent {}
final class ProgressPeriodChanged extends ProgressEvent {
  ProgressPeriodChanged(this.period);
  final AnalyticsPeriod period;
}
final class ProgressSectionChanged extends ProgressEvent {
  ProgressSectionChanged(this.section);
  final ProgressSection section;
}
final class _ProgressObserved extends ProgressEvent {
  _ProgressObserved(this.generation, this.data);
  final int generation;
  final AnalyticsSnapshot? data;
}

final class ProgressBloc extends Bloc<ProgressEvent, ProgressState> {
  ProgressBloc(this._feed, AnalyticsPeriod initial) : super(ProgressState(initial)) {
    on<ProgressPeriodChanged>(_watch);
    on<ProgressSectionChanged>((event, emit) => emit(state.copyWith(section: event.section)));
    on<_ProgressObserved>((event, emit) {
      if (event.generation == _generation) {
        emit(state.copyWith(data: () => event.data, failed: event.data == null));
      }
    });
    add(ProgressPeriodChanged(initial));
  }

  final AnalyticsFeed _feed;
  StreamSubscription<AnalyticsSnapshot>? _subscription;
  int _generation = 0;

  Future<void> _watch(ProgressPeriodChanged event, Emitter<ProgressState> emit) async {
    final generation = ++_generation;
    emit(state.copyWith(period: event.period, data: () => null, failed: false));
    final old = _subscription;
    _subscription = null;
    await old?.cancel();
    if (isClosed || generation != _generation) return;
    _subscription = _feed.watch(event.period).listen(
      (data) => add(_ProgressObserved(generation, data)),
      onError: (Object _) => add(_ProgressObserved(generation, null)),
    );
  }

  @override
  Future<void> close() async {
    _generation++;
    await _subscription?.cancel();
    return super.close();
  }
}
