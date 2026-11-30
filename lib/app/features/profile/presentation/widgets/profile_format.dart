import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../domain/entities/personal_profile.dart';
import '../bloc/profile_form.dart';
import '../bloc/profile_state.dart';

String profileNumber(BuildContext context, num number, {int decimals = 0}) {
  final format = NumberFormat.decimalPattern(context.locale.toLanguageTag())
    ..maximumFractionDigits = decimals;
  return format.format(number);
}

String profileHeight(BuildContext context, int? mm, ProfileHeightUnit unit) {
  if (mm == null) return context.tr(LocaleKeys.profile_missing);
  if (unit == ProfileHeightUnit.centimetres) {
    return context.tr(LocaleKeys.profile_centimetre_value,
      namedArgs: {'value': profileNumber(context, mm / 10, decimals: 1)});
  }
  final inches = (mm / 25.4).round();
  return context.tr(LocaleKeys.profile_imperial_value, namedArgs: {
    'feet': profileNumber(context, inches ~/ 12), 'inches': profileNumber(context, inches % 12),
  });
}

String profileWeight(BuildContext context, int? grams, ProfileWeightUnit unit) {
  if (grams == null) return context.tr(LocaleKeys.profile_missing);
  final pounds = unit == ProfileWeightUnit.pounds;
  return context.tr(pounds ? LocaleKeys.profile_lb : LocaleKeys.profile_kg, namedArgs: {
    'value': profileNumber(context, grams / (pounds ? 453.59237 : 1000), decimals: 2),
  });
}

String profileDate(BuildContext context, String? date) => date == null
    ? context.tr(LocaleKeys.profile_missing)
    : DateFormat.yMMMd(context.locale.toLanguageTag()).format(DateTime.parse('${date}T00:00:00Z'));

String profileSectionKey(ProfileSection section) => switch (section) {
  ProfileSection.personal => LocaleKeys.profile_personal,
  ProfileSection.height => LocaleKeys.profile_height_and_units,
  ProfileSection.baseline => LocaleKeys.profile_baseline,
  ProfileSection.activity => LocaleKeys.profile_activity,
  ProfileSection.preferences => LocaleKeys.profile_units,
  ProfileSection.currency => LocaleKeys.profile_currency,
};

String profileProblemKey(ProfileProblem problem) => switch (problem) {
  ProfileProblem.load => LocaleKeys.profile_load_failed,
  ProfileProblem.save => LocaleKeys.profile_save_failed,
  ProfileProblem.name => LocaleKeys.profile_name_required,
  ProfileProblem.invalid => LocaleKeys.profile_invalid,
};
