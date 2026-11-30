import 'package:equatable/equatable.dart';

import '../../../settings/domain/entities/app_theme_mode.dart';

final class InitAppState extends Equatable {
  const InitAppState({
    this.themeMode = AppThemeMode.system,
    this.themeSaveFailureCount = 0,
  });

  final AppThemeMode themeMode;
  final int themeSaveFailureCount;

  InitAppState copyWith({
    AppThemeMode? themeMode,
    int? themeSaveFailureCount,
  }) => InitAppState(
    themeMode: themeMode ?? this.themeMode,
    themeSaveFailureCount: themeSaveFailureCount ?? this.themeSaveFailureCount,
  );

  @override
  List<Object> get props => [themeMode, themeSaveFailureCount];
}
