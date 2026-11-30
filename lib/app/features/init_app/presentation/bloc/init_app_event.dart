import 'package:equatable/equatable.dart';

import '../../../settings/domain/entities/app_theme_mode.dart';

sealed class InitAppEvent extends Equatable {
  const InitAppEvent();
}

final class InitAppThemeModeChanged extends InitAppEvent {
  const InitAppThemeModeChanged(this.mode);

  final AppThemeMode mode;

  @override
  List<Object> get props => [mode];
}
