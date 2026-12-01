import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

enum KokIconRole {
  today(HugeIcons.strokeRoundedHome01),
  journal(HugeIcons.strokeRoundedBookOpen01),
  add(HugeIcons.strokeRoundedAdd01),
  subtract(HugeIcons.strokeRoundedMinusSign),
  progress(HugeIcons.strokeRoundedChartLineData01),
  profile(HugeIcons.strokeRoundedUserCircle),
  female(HugeIcons.strokeRoundedFemaleSymbol),
  male(HugeIcons.strokeRoundedMaleSymbol),
  ruler(HugeIcons.strokeRoundedRuler),
  nutrition(HugeIcons.strokeRoundedRestaurant01),
  activity(HugeIcons.strokeRoundedActivity01),
  snack(HugeIcons.strokeRoundedCookie),
  drink(HugeIcons.strokeRoundedTea),
  walking(HugeIcons.strokeRoundedWalking),
  running(HugeIcons.strokeRoundedWorkoutRun),
  cycling(HugeIcons.strokeRoundedBicycle),
  strength(HugeIcons.strokeRoundedDumbbell01),
  swimming(HugeIcons.strokeRoundedSwimming),
  cardio(HugeIcons.strokeRoundedHeartPulse),
  sports(HugeIcons.strokeRoundedFootball),
  category(HugeIcons.strokeRoundedTag01),
  weight(HugeIcons.strokeRoundedWeightScale),
  energy(HugeIcons.strokeRoundedFire),
  goals(HugeIcons.strokeRoundedTarget01),
  analytics(HugeIcons.strokeRoundedAnalytics01),
  calendar(HugeIcons.strokeRoundedCalendar03),
  reminders(HugeIcons.strokeRoundedNotification01),
  settings(HugeIcons.strokeRoundedSettings01),
  lightMode(HugeIcons.strokeRoundedSun01),
  darkMode(HugeIcons.strokeRoundedMoon02),
  search(HugeIcons.strokeRoundedSearch01),
  favorite(HugeIcons.strokeRoundedBookmark01),
  confirm(HugeIcons.strokeRoundedTick01),
  close(HugeIcons.strokeRoundedCancel01),
  back(HugeIcons.strokeRoundedArrowLeft01),
  forward(HugeIcons.strokeRoundedArrowRight01),
  expand(HugeIcons.strokeRoundedArrowDown01),
  choice(HugeIcons.strokeRoundedCircle),
  empty(HugeIcons.strokeRoundedInbox),
  loading(HugeIcons.strokeRoundedClock01),
  information(HugeIcons.strokeRoundedInformationCircle),
  warning(HugeIcons.strokeRoundedAlert02),
  error(HugeIcons.strokeRoundedAlertCircle);

  const KokIconRole(this.data);
  final List<List<dynamic>> data;
}

enum KokIconSize {
  badge(13), compact(16), standard(24), selection(29), emphasis(32);

  const KokIconSize(this.dimension);
  final double dimension;
}

class KokIcon extends StatelessWidget {
  const KokIcon(
    this.role, {
    super.key,
    this.size = KokIconSize.standard,
    this.color,
    this.semanticLabel,
  });

  final KokIconRole role;
  final KokIconSize size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final icon = Directionality.of(context) == TextDirection.rtl
        ? switch (role) {
            KokIconRole.back => KokIconRole.forward.data,
            KokIconRole.forward => KokIconRole.back.data,
            _ => role.data,
          }
        : role.data;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: HugeIcon(
        icon: icon,
        color: color ?? IconTheme.of(context).color,
        size: size.dimension,
        strokeWidth: 1.5,
      ),
    );
  }
}
