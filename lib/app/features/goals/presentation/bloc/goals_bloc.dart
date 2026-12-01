import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../logging/domain/record_amount.dart';
import '../../../logging/domain/record_time.dart';
import '../../../profile/domain/entities/personal_profile.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../domain/entities/goal_revision.dart';
import '../../domain/repositories/goal_repository.dart';

typedef GoalForm = ({GoalType? type, int? grams, String? date, String calories});

GoalForm _form(GoalRevision? goal) => (
  type: goal?.type, grams: goal?.targetWeightGrams, date: goal?.targetDate,
  calories: goal?.dailyCalorieTarget?.toString() ?? '',
);

enum GoalProblem { invalid, save }

final class GoalsState extends Equatable {
  const GoalsState({
    this.draft = (type: null, grams: null, date: null, calories: ''),
    this.revision, this.profile, this.latest, this.history,
    this.ready = false, this.loadFailed = false, this.detailsFailed = false,
    this.saving = false, this.saved = false, this.problem,
  });

  final GoalForm draft;
  final GoalRevision? revision;
  final PersonalProfile? profile;
  final int? latest;
  final List<GoalRevision>? history;
  final bool ready;
  final bool loadFailed;
  final bool detailsFailed;
  final bool saving;
  final bool saved;
  final GoalProblem? problem;
  bool get dirty => draft != _form(revision);

  GoalsState copyWith({
    GoalForm? draft,
    GoalRevision? Function()? revision,
    PersonalProfile? Function()? profile,
    int? Function()? latest,
    List<GoalRevision>? history,
    bool? ready, bool? loadFailed, bool? detailsFailed,
    bool? saving, bool? saved, GoalProblem? Function()? problem,
  }) => GoalsState(
    draft: draft ?? this.draft,
    revision: revision == null ? this.revision : revision(),
    profile: profile == null ? this.profile : profile(),
    latest: latest == null ? this.latest : latest(),
    history: history ?? this.history,
    ready: ready ?? this.ready,
    loadFailed: loadFailed ?? this.loadFailed,
    detailsFailed: detailsFailed ?? this.detailsFailed,
    saving: saving ?? this.saving,
    saved: saved ?? this.saved,
    problem: problem == null ? this.problem : problem(),
  );

  @override
  List<Object?> get props => [
    draft, revision, profile, latest, history, ready, loadFailed,
    detailsFailed, saving, saved, problem,
  ];
}

sealed class GoalsEvent {}
final class GoalsOpened extends GoalsEvent {}
final class GoalsSaved extends GoalsEvent {}
final class GoalsEdited extends GoalsEvent {
  GoalsEdited(this.change);
  final GoalForm Function(GoalForm) change;
}
final class _Observed extends GoalsEvent {
  _Observed(this.change);
  final GoalsState Function(GoalsState) change;
}

final class GoalsBloc extends Bloc<GoalsEvent, GoalsState> {
  GoalsBloc(this._goals, this._profiles, {this.includeHistory = false})
    : super(const GoalsState()) {
    on<GoalsOpened>(_open);
    on<_Observed>((event, emit) => emit(event.change(state)));
    on<GoalsEdited>((event, emit) {
      if (state.ready && !state.loadFailed && !state.saving && !state.saved) {
        emit(state.copyWith(draft: event.change(state.draft), problem: () => null));
      }
    });
    on<GoalsSaved>(_save);
    add(GoalsOpened());
  }

  final GoalRepository _goals;
  final ProfileRepository _profiles;
  final bool includeHistory;
  final List<StreamSubscription<dynamic>> _subscriptions = [];
  int _generation = 0;

  Future<void> _open(GoalsOpened event, Emitter<GoalsState> emit) async {
    if (state.saving || state.saved) return;
    final generation = ++_generation;
    final old = List.of(_subscriptions);
    _subscriptions.clear();
    emit(state.copyWith(loadFailed: false, detailsFailed: false));
    await Future.wait(old.map((subscription) => subscription.cancel()));
    if (isClosed || generation != _generation) return;

    void observe(GoalsState Function(GoalsState) change) {
      if (!isClosed && generation == _generation) {
        add(_Observed((current) => generation == _generation ? change(current) : current));
      }
    }

    _subscriptions.add(_goals.watchCurrent().listen(
      (goal) => observe((current) => current.copyWith(
        revision: () => goal, ready: true, loadFailed: false,
        draft: current.dirty ? current.draft : _form(goal),
      )),
      onError: (Object _) => observe((current) => current.copyWith(loadFailed: true)),
    ));
    void detailError(Object _) => observe((current) => current.copyWith(detailsFailed: true));
    _subscriptions.add(_profiles.watch().listen(
      (profile) => observe((current) => current.copyWith(profile: () => profile)),
      onError: detailError,
    ));
    _subscriptions.add(_profiles.watchCurrentWeightGrams().listen(
      (grams) => observe((current) => current.copyWith(latest: () => grams)),
      onError: detailError,
    ));
    if (includeHistory) {
      _subscriptions.add(_goals.watchHistory().listen(
        (history) => observe((current) => current.copyWith(history: List.unmodifiable(history))),
        onError: detailError,
      ));
    }
  }

  Future<void> _save(GoalsSaved event, Emitter<GoalsState> emit) async {
    if (!state.ready || state.loadFailed || state.saving || state.saved || !state.dirty) return;
    final draft = state.draft;
    GoalDraft goal;
    try {
      if (draft.grams != null && draft.type == null) {
        throw const RecordFailure(RecordIssue.invalid);
      }
      goal = GoalDraft(
        type: draft.type, targetWeightGrams: draft.grams, targetDate: draft.date,
        dailyCalorieTarget: parseRecordAmount(draft.calories),
      );
    } on RecordFailure {
      emit(state.copyWith(problem: () => GoalProblem.invalid));
      return;
    }
    final current = _form(state.revision);
    if (draft.type == current.type && draft.grams == current.grams && draft.date == current.date &&
        (goal.dailyCalorieTarget?.toString() ?? '') == current.calories) {
      emit(state.copyWith(draft: current, saved: true, problem: () => null));
      return;
    }
    emit(state.copyWith(saving: true, problem: () => null));
    try {
      final revision = await _goals.save(goal);
      emit(state.copyWith(
        revision: () => revision, draft: _form(revision), saving: false, saved: true,
      ));
    } on RecordFailure catch (error) {
      emit(state.copyWith(saving: false, problem: () =>
        error.issue == RecordIssue.invalid ? GoalProblem.invalid : GoalProblem.save,
      ));
    } on Exception {
      emit(state.copyWith(saving: false, problem: () => GoalProblem.save));
    }
  }

  @override
  Future<void> close() async {
    _generation++;
    await Future.wait(_subscriptions.map((subscription) => subscription.cancel()));
    return super.close();
  }
}
