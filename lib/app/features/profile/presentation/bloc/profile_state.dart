import 'package:equatable/equatable.dart';

import '../../domain/entities/personal_profile.dart';
import 'profile_form.dart';

enum ProfileProblem { load, save, name, invalid }

final class ProfileState extends Equatable {
  const ProfileState({
    this.form = const ProfileForm(),
    this.initial = const ProfileForm(),
    this.profile,
    this.latestGrams,
    this.weightFailed = false,
    this.ready = false,
    this.busy = false,
    this.done = false,
    this.step = 0,
    this.problem,
  });

  final ProfileForm form;
  final ProfileForm initial;
  final PersonalProfile? profile;
  final int? latestGrams;
  final bool weightFailed;
  final bool ready;
  final bool busy;
  final bool done;
  final int step;
  final ProfileProblem? problem;
  bool get dirty => form.values != initial.values;

  ProfileState copyWith({
    ProfileForm? form,
    PersonalProfile? Function()? profile,
    int? Function()? latestGrams,
    bool? weightFailed,
    bool? ready,
    bool? busy,
    bool? done,
    int? step,
    ProfileProblem? Function()? problem,
  }) => ProfileState(
    form: form ?? this.form,
    initial: initial,
    profile: profile == null ? this.profile : profile(),
    latestGrams: latestGrams == null ? this.latestGrams : latestGrams(),
    weightFailed: weightFailed ?? this.weightFailed,
    ready: ready ?? this.ready,
    busy: busy ?? this.busy,
    done: done ?? this.done,
    step: step ?? this.step,
    problem: problem == null ? this.problem : problem(),
  );

  @override
  List<Object?> get props => [
    form.values, initial.values, profile, latestGrams, weightFailed, ready, busy, done, step, problem,
  ];
}
