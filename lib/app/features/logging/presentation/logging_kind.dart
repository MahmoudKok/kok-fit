import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../src/resources/icons/kok_icons.dart';

enum LoggingKind {
  meal(
    '/log/meal',
    LocaleKeys.log_meal,
    LocaleKeys.log_meal_detail,
    LocaleKeys.log_meal_action,
    KokIconRole.nutrition,
    KokTone.nutrition,
  ),
  activity(
    '/log/activity',
    LocaleKeys.log_activity,
    LocaleKeys.log_activity_detail,
    LocaleKeys.log_activity_action,
    KokIconRole.activity,
    KokTone.activity,
  ),
  weight(
    '/log/weight',
    LocaleKeys.log_weight,
    LocaleKeys.log_weight_detail,
    LocaleKeys.log_weight_action,
    KokIconRole.weight,
    KokTone.weight,
  );

  const LoggingKind(
    this.path,
    this.labelKey,
    this.detailKey,
    this.actionKey,
    this.icon,
    this.tone,
  );

  final String path;
  final String labelKey;
  final String detailKey;
  final String actionKey;
  final KokIconRole icon;
  final KokTone tone;
}
