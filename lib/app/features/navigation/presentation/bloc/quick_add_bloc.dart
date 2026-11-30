import 'package:flutter_bloc/flutter_bloc.dart';

import 'quick_add_event.dart';
import 'quick_add_state.dart';

class QuickAddBloc extends Bloc<QuickAddEvent, QuickAddState> {
  QuickAddBloc() : super(const QuickAddState()) {
    on<QuickAddEvent>((event, emit) {
      emit(state.copyWith(isOpen: event == QuickAddEvent.toggle && !state.isOpen));
    });
  }
}
