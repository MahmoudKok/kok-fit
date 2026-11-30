import 'package:flutter/material.dart';

abstract final class KokBrand {
  static const deepForest = Color(0xFF172B25);
  static const botanicalSage = Color(0xFF729583);
  static const softPistachio = Color(0xFFC4D4AD);
  static const warmIvory = Color(0xFFF4F1E8);
  static const champagneSand = Color(0xFFD4B58C);
  static const midnightForest = Color(0xFF101C18);
}

abstract final class KokSpace {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
  static const double s64 = 64;
  static const values = [s4, s8, s12, s16, s20, s24, s32, s40, s48, s64];
}

abstract final class KokRadius {
  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r20 = 20;
  static const double r24 = 24;
  static const double r32 = 32;
  static const double full = 999;
  static const values = [r8, r12, r16, r20, r24, r32, full];
}

abstract final class KokLayout {
  static const screenPadding = KokSpace.s20;
  static const minTarget = KokSpace.s48;
  static const double buttonHeight = 52;
  static const double inputHeight = 56;
}

abstract final class KokElevation {
  static const double flat = 0;
  static const double low = 1;
  static const double raised = 3;
  static const double overlay = 6;
}

abstract final class KokInteraction {
  static const double hovered = 0.08;
  static const double pressed = 0.12;
  static const double focused = 0.14;
  static const double selected = 0.18;
  static const double disabled = 0.12;
  static const double focusBorderWidth = 2;
}

abstract final class KokMotion {
  static const fast = Duration(milliseconds: 120);
  static const standard = Duration(milliseconds: 220);
  static const emphasized = Duration(milliseconds: 320);

  static const responsiveCurve = Curves.easeOutCubic;
  static const standardCurve = Curves.easeInOutCubic;
  static const emphasizedCurve = Cubic(0.2, 0.7, 0.2, 1);

  static Duration durationOf(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

  static AnimationStyle styleOf(
    BuildContext context, {
    Duration duration = standard,
    Duration reverseDuration = fast,
    Curve curve = standardCurve,
  }) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return AnimationStyle.noAnimation;
    }
    return AnimationStyle(
      duration: duration,
      reverseDuration: reverseDuration,
      curve: curve,
      reverseCurve: responsiveCurve,
    );
  }
}
