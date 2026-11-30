import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../logging/domain/record_time.dart';
import '../../domain/entities/personal_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_form.dart';
import 'profile_state.dart';

enum ProfileMode { startup, onboarding, dashboard, editor }

final class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(
    this._repository,
    this._preferences, {
    required this.mode,
    this.section,
    PersonalProfile? original,
  }) : super(ProfileState(
    form: original == null ? const ProfileForm() : ProfileForm.fromProfile(original),
    initial: original == null ? const ProfileForm() : ProfileForm.fromProfile(original),
  )) {
    on<ProfileOpened>(_open);
    on<ProfileObserved>((event, emit) => emit(state.copyWith(
      profile: event.failed ? null : () => event.profile,
      ready: true,
      busy: false,
      problem: () => event.failed ? ProfileProblem.load : null,
    )));
    on<ProfileWeightObserved>((event, emit) => emit(state.copyWith(
      latestGrams: () => event.grams, weightFailed: event.failed,
    )));
    on<ProfileChanged>((event, emit) {
      if (state.busy || state.done) return;
      emit(state.copyWith(form: event.change(state.form), problem: () => null));
    });
    on<ProfileAction>(_act);
    add(const ProfileOpened());
  }

  static const _skipKey = 'kok_fit.onboarding_skipped';
  final ProfileRepository _repository;
  final SharedPreferencesAsync _preferences;
  final ProfileMode mode;
  final ProfileSection? section;
  StreamSubscription<PersonalProfile?>? _profiles;
  StreamSubscription<int?>? _weights;

  Future<void> _open(ProfileOpened event, Emitter<ProfileState> emit) async {
    if (state.busy) return;
    emit(state.copyWith(busy: true, problem: () => null));
    try {
      if (mode == ProfileMode.startup || mode == ProfileMode.onboarding) {
        final skipped = mode == ProfileMode.startup && (await _preferences.getBool(_skipKey) ?? false);
        if (skipped || await _repository.read() != null) {
          emit(state.copyWith(busy: false, done: true));
          return;
        }
      }
      if (mode == ProfileMode.dashboard) {
        await _profiles?.cancel();
        if (isClosed) return;
        _profiles = _repository.watch().listen(
          (profile) => add(ProfileObserved(profile)),
          onError: (Object error, StackTrace stack) => add(const ProfileObserved(null, failed: true)),
        );
      }
      if (mode != ProfileMode.editor || section == ProfileSection.baseline) {
        await _weights?.cancel();
        if (isClosed) return;
        _weights = _repository.watchCurrentWeightGrams().listen(
          (grams) => add(ProfileWeightObserved(grams)),
          onError: (Object error, StackTrace stack) => add(const ProfileWeightObserved(null, failed: true)),
        );
      }
      if (mode != ProfileMode.dashboard) emit(state.copyWith(ready: true, busy: false));
    } on Exception {
      emit(state.copyWith(busy: false, problem: () => ProfileProblem.load));
    }
  }

  Future<void> _act(ProfileAction action, Emitter<ProfileState> emit) async {
    if ((!state.ready && action != ProfileAction.skip) || state.busy || state.done) return;
    if (action == ProfileAction.back) {
      if (state.step > 0) emit(state.copyWith(step: state.step - 1, problem: () => null));
      return;
    }
    if (action == ProfileAction.next) {
      if (state.step == 1 && state.form.personal.name.trim().isEmpty) {
        emit(state.copyWith(problem: () => ProfileProblem.name));
      } else if (state.step < 5) {
        emit(state.copyWith(step: state.step + 1, problem: () => null));
      }
      return;
    }

    final form = state.form;
    emit(state.copyWith(busy: true, problem: () => null));
    try {
      if (action == ProfileAction.skip) {
        await _preferences.setBool(_skipKey, true);
      } else if (section case final section?) {
        final previous = await _repository.read();
        if (previous == null) throw const RecordFailure(RecordIssue.missing);
        await _repository.update(form.toProfile(section: section, previous: previous));
      } else {
        await _repository.create(form.toProfile());
      }
      emit(state.copyWith(busy: false, done: true));
    } on RecordFailure catch (error) {
      emit(state.copyWith(busy: false, problem: () =>
        error.issue != RecordIssue.invalid ? ProfileProblem.save
            : form.personal.name.trim().isEmpty ? ProfileProblem.name : ProfileProblem.invalid,
      ));
    } on Exception {
      emit(state.copyWith(busy: false, problem: () => ProfileProblem.save));
    }
  }

  @override
  Future<void> close() async {
    final closing = super.close();
    await _profiles?.cancel();
    await _weights?.cancel();
    await closing;
  }
}
