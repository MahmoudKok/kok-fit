import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../settings/domain/entities/app_theme_mode.dart';
import '../../../settings/domain/usecases/update_theme_mode_usecase.dart';
import 'init_app_event.dart';
import 'init_app_state.dart';

class InitAppBloc extends Bloc<InitAppEvent, InitAppState> {
  InitAppBloc(this._updateThemeMode, AppThemeMode initialThemeMode)
    : super(InitAppState(themeMode: initialThemeMode)) {
    on<InitAppThemeModeChanged>(
      _onThemeModeChanged,
      transformer: (events, mapper) => events.asyncExpand(mapper),
    );
  }

  final UpdateThemeModeUseCase _updateThemeMode;

  Future<void> _onThemeModeChanged(
    InitAppThemeModeChanged event,
    Emitter<InitAppState> emit,
  ) async {
    if (event.mode == state.themeMode) return;

    try {
      await _updateThemeMode(event.mode);
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(state.copyWith(themeSaveFailureCount: state.themeSaveFailureCount + 1));
      return;
    }

    emit(state.copyWith(themeMode: event.mode));
  }
}
