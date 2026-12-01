import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/record_time.dart';
import 'record_editor_event.dart';
import 'record_editor_state.dart';

class RecordEditorBloc<D, R> extends Bloc<RecordEditorEvent<D>, RecordEditorState<R>> {
  RecordEditorBloc({
    required this.id,
    required Future<R> Function(int) read,
    required Future<int> Function(D) create,
    required Future<void> Function(int, D) update,
    required Future<void> Function(int) delete,
  }) : super(RecordEditorState<R>(loading: id != null)) {
    var opening = false;
    on<RecordEditorEvent<D>>((event, emit) async {
      if (opening || state.saving || state.complete) return;
      if (event is EditorOpened<D>) {
        if (id == null || state.record != null) return;
        opening = true;
        emit(state.copyWith(loading: true));
        try {
          emit(state.copyWith(record: await read(id!), loading: false));
        } on RecordFailure catch (error) {
          emit(state.copyWith(loading: false, issue: error.issue));
        } finally {
          opening = false;
        }
        return;
      }
      if ((id != null && state.record == null) ||
          (id == null && event is EditorDeleted<D>)) {
        return;
      }
      emit(state.copyWith(saving: true));
      try {
        switch (event) {
          case EditorSaved<D>(:final buildDraft):
            final draft = buildDraft();
            if (id == null) {
              await create(draft);
            } else {
              await update(id!, draft);
            }
          case EditorDeleted<D>():
            await delete(id!);
          case EditorOpened<D>():
            return;
        }
        emit(state.copyWith(saving: false, complete: true));
      } on RecordFailure catch (error) {
        emit(state.copyWith(saving: false, issue: error.issue));
      }
    });
    if (id != null) add(EditorOpened<D>());
  }

  final int? id;
}
