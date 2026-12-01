import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/meal.dart';
import '../../domain/entities/meal_template.dart';
import '../../domain/repositories/meal_template_repository.dart';

enum TemplateNotice { saved, failed }

final class MealTemplatesState extends Equatable {
  const MealTemplatesState({
    this.templates, this.query = '', this.failed = false, this.saving = false,
    this.notice, this.noticeVersion = 0,
  });

  final List<MealTemplate>? templates;
  final String query;
  final bool failed;
  final bool saving;
  final TemplateNotice? notice;
  final int noticeVersion;

  MealTemplatesState copyWith({
    List<MealTemplate>? templates, String? query, bool? failed, bool? saving,
    TemplateNotice? notice, int? noticeVersion,
  }) => MealTemplatesState(
    templates: templates ?? this.templates, query: query ?? this.query,
    failed: failed ?? this.failed, saving: saving ?? this.saving,
    notice: notice ?? this.notice, noticeVersion: noticeVersion ?? this.noticeVersion,
  );

  @override
  List<Object?> get props => [templates, query, failed, saving, notice, noticeVersion];
}

sealed class MealTemplatesEvent {}
final class MealTemplatesOpened extends MealTemplatesEvent {}
final class MealTemplateSearchChanged extends MealTemplatesEvent {
  MealTemplateSearchChanged(this.query);
  final String query;
}
final class MealTemplateFavoriteChanged extends MealTemplatesEvent {
  MealTemplateFavoriteChanged(this.template, this.favorite);
  final MealTemplate template;
  final bool favorite;
}
final class MealTemplateSavedFromMeal extends MealTemplatesEvent {
  MealTemplateSavedFromMeal(this.meal);
  final Meal meal;
}
final class _MealTemplatesObserved extends MealTemplatesEvent {
  _MealTemplatesObserved(this.generation, this.templates);
  final int generation;
  final List<MealTemplate>? templates;
}

final class MealTemplatesBloc extends Bloc<MealTemplatesEvent, MealTemplatesState> {
  MealTemplatesBloc(this._repository, {bool observe = true, this._favoriteLimit})
      : super(const MealTemplatesState()) {
    on<MealTemplatesOpened>(_open);
    on<_MealTemplatesObserved>((event, emit) {
      if (event.generation != _generation) return;
      final templates = event.templates;
      emit(state.copyWith(templates: templates == null ? null : List.unmodifiable(templates),
        failed: templates == null));
    });
    on<MealTemplateSearchChanged>((event, emit) => emit(state.copyWith(query: event.query)));
    on<MealTemplateFavoriteChanged>((event, emit) => _write(
      emit, () => _repository.setFavorite(event.template.id, event.favorite),
    ));
    on<MealTemplateSavedFromMeal>((event, emit) => _write(
      emit, () async { await _repository.create(event.meal.draft, favorite: true); },
      reportSaved: true,
    ));
    if (observe) add(MealTemplatesOpened());
  }

  final MealTemplateRepository _repository;
  final int? _favoriteLimit;
  StreamSubscription<List<MealTemplate>>? _subscription;
  int _generation = 0;

  Future<void> _open(MealTemplatesOpened event, Emitter<MealTemplatesState> emit) async {
    final generation = ++_generation;
    final old = _subscription;
    _subscription = null;
    emit(state.copyWith(failed: false));
    await old?.cancel();
    if (isClosed || generation != _generation) return;
    _subscription = _repository.watch(favoritesOnly: _favoriteLimit != null, limit: _favoriteLimit).listen(
      (list) => add(_MealTemplatesObserved(generation, list)),
      onError: (Object _) => add(_MealTemplatesObserved(generation, null)),
    );
  }

  Future<void> _write(Emitter<MealTemplatesState> emit, Future<void> Function() action, {
    bool reportSaved = false,
  }) async {
    if (state.saving) return;
    emit(state.copyWith(saving: true));
    try {
      await action();
      emit(state.copyWith(saving: false,
        notice: reportSaved ? TemplateNotice.saved : null,
        noticeVersion: reportSaved ? state.noticeVersion + 1 : null));
    } on Exception {
      emit(state.copyWith(saving: false, notice: TemplateNotice.failed,
        noticeVersion: state.noticeVersion + 1));
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    await _subscription?.cancel();
    return super.close();
  }
}
