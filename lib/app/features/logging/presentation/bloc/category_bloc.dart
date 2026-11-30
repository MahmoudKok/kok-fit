import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/record_category.dart';
import '../../domain/record_time.dart';
import 'category_event.dart';
import 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc(CustomCategories repository, RecordCategory? initial)
    : super(CategoryState(selected: initial)) {
    var watching = false;
    on<CategoriesWatched>((event, emit) async {
      if (watching) return;
      watching = true;
      emit(state.copyWith(watchFailed: false, issue: state.issue));
      try {
        await emit.forEach(
          repository.watch(),
          onData: (rows) => state.copyWith(categories: rows, issue: state.issue),
        );
      } on Exception {
        emit(state.copyWith(watchFailed: true, issue: state.issue));
      } finally {
        watching = false;
      }
    });
    on<CategoryChosen>((event, emit) {
      if (!state.saving) emit(state.copyWith(selected: event.category));
    });
    on<CategoryNamed>((event, emit) async {
      if (state.saving) return;
      emit(state.copyWith(saving: true));
      try {
        final id = event.id;
        if (id == null) {
          final selected = await repository.create(event.label);
          emit(state.copyWith(selected: selected, saving: false));
        } else {
          await repository.rename(id, event.label);
          emit(state.copyWith(selected: RecordCategory(id, event.label), saving: false));
        }
      } on RecordFailure catch (error) {
        emit(state.copyWith(saving: false, issue: error.issue));
      }
    });
    add(const CategoriesWatched());
  }
}
