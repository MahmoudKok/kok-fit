import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/weight_repository.dart';
import 'weight_history_event.dart';
import 'weight_history_state.dart';

class WeightHistoryBloc extends Bloc<WeightHistoryEvent, WeightHistoryState> {
  WeightHistoryBloc(WeightRepository repository, {int? limit})
    : super(const WeightHistoryState()) {
    var watching = false;
    on<WeightHistoryEvent>((event, emit) async {
      if (watching) return;
      watching = true;
      emit(state.copyWith(loading: true, failed: false));
      try {
        await emit.forEach(
          repository.watchHistory(limit: limit),
          onData: (records) => state.copyWith(records: records, loading: false, failed: false),
        );
      } on Exception {
        emit(state.copyWith(loading: false, failed: true));
      } finally {
        watching = false;
      }
    });
    add(WeightHistoryEvent.watch);
  }
}
