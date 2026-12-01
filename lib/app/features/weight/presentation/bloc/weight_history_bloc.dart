import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/weight_measurement.dart';
import '../../domain/repositories/weight_repository.dart';
import 'weight_history_event.dart';
import 'weight_history_state.dart';

class WeightHistoryBloc extends Bloc<WeightHistoryEvent, WeightHistoryState> {
  WeightHistoryBloc(this._repository, {WeightHistoryEvent initial = const WeightHistoryRequested()})
    : super(const WeightHistoryState()) {
    on<WeightHistoryRequested>((event, emit) => _watch(_repository.watchHistory, emit));
    on<PreviousWeightRequested>((event, emit) => _watch(
      () => _repository.watchPreviousAt(event.instant, beforeId: event.beforeId)
          .map((previous) => [?previous]),
      emit,
    ));
    on<_Observed>((event, emit) {
      if (event.generation != _generation) return;
      emit(state.copyWith(
        records: event.records ?? [], loading: false, failed: event.records == null,
      ));
    });
    add(initial);
  }

  final WeightRepository _repository;
  StreamSubscription<List<WeightMeasurement>>? _subscription;
  int _generation = 0;

  Future<void> _watch(
    Stream<List<WeightMeasurement>> Function() watch,
    Emitter<WeightHistoryState> emit,
  ) async {
    final generation = ++_generation;
    final previous = _subscription;
    _subscription = null;
    emit(state.copyWith(records: [], loading: true, failed: false));
    await previous?.cancel();
    if (isClosed || generation != _generation) return;
    _subscription = watch().listen(
      (records) => add(_Observed(generation, records)),
      onError: (Object _) => add(_Observed(generation, null)),
    );
  }

  @override
  Future<void> close() async {
    _generation++;
    await _subscription?.cancel();
    return super.close();
  }
}

class _Observed extends WeightHistoryEvent {
  const _Observed(this.generation, this.records);

  final int generation;
  final List<WeightMeasurement>? records;
}
