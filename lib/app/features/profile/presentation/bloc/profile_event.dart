import '../../domain/entities/personal_profile.dart';
import 'profile_form.dart';

sealed class ProfileEvent {
  const ProfileEvent();
}

final class ProfileOpened extends ProfileEvent {
  const ProfileOpened();
}

final class ProfileObserved extends ProfileEvent {
  const ProfileObserved(this.profile, {this.failed = false});

  final PersonalProfile? profile;
  final bool failed;
}

final class ProfileWeightObserved extends ProfileEvent {
  const ProfileWeightObserved(this.grams, {this.failed = false});

  final int? grams;
  final bool failed;
}

final class ProfileChanged extends ProfileEvent {
  const ProfileChanged(this.change);

  final ProfileForm Function(ProfileForm) change;
}

enum ProfileAction implements ProfileEvent { back, next, save, skip }
