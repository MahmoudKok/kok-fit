import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../generated/locale_keys.g.dart';
import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/kok_tokens.dart';
import 'kok_button.dart';
import 'kok_surfaces.dart';

abstract final class KokDialog {
  static Future<DateTimeRange?> showDateRange(
    BuildContext context, {
    required DateTimeRange initialRange,
  }) {
    final compact = MediaQuery.widthOf(context) < 400 ||
        MediaQuery.textScalerOf(context).scale(24) > 32;
    return showDateRangePicker(
      context: context,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
      initialDateRange: initialRange,
      calendarDelegate: compact
          ? _CompactRangeCalendar(context.locale.toLanguageTag())
          : const GregorianCalendarDelegate(),
      builder: (context, child) {
        if (!compact) return child!;
        // The Material picker gives its start date no horizontal constraint.
        // Compact date labels leave room for both dates at the ambient scale.
        return DatePickerTheme(
          data: DatePickerTheme.of(context).copyWith(
            rangePickerHeaderHeadlineStyle: Theme.of(context).textTheme.titleMedium,
          ),
          child: child!,
        );
      },
    );
  }

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required WidgetBuilder body,
    List<Widget> Function(BuildContext context)? actions,
    bool barrierDismissible = true,
  }) => showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    animationStyle: KokMotion.styleOf(context),
    builder: (context) => AlertDialog(
      title: Text(title),
      content: body(context),
      actions: actions?.call(context) ?? [
        KokButton(
          label: context.tr(LocaleKeys.kok_close),
          variant: KokButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      scrollable: true,
      constraints: const BoxConstraints(maxWidth: 560),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: KokLayout.screenPadding,
        vertical: KokSpace.s24,
      ),
    ),
  );
}

class _CompactRangeCalendar extends GregorianCalendarDelegate {
  const _CompactRangeCalendar(this.locale);

  final String locale;

  @override
  String formatShortMonthDay(DateTime date, MaterialLocalizations localizations) =>
      DateFormat.Md(locale).format(date);

  @override
  String formatShortDate(DateTime date, MaterialLocalizations localizations) =>
      localizations.formatCompactDate(date);
}

abstract final class KokModalSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required WidgetBuilder body,
    bool dismissible = true,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    showDragHandle: dismissible,
    sheetAnimationStyle: KokMotion.styleOf(
      context,
      duration: KokMotion.emphasized,
      curve: KokMotion.emphasizedCurve,
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            KokLayout.screenPadding, KokSpace.s8,
            KokLayout.screenPadding, KokSpace.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KokSpace.s16,
            children: [
              KokSectionHeader(
                title: title,
                action: dismissible
                    ? KokIconButton(
                        icon: KokIconRole.close,
                        label: context.tr(LocaleKeys.kok_close),
                        onPressed: () => Navigator.of(context).pop(),
                      )
                    : null,
              ),
              body(context),
            ],
          ),
        ),
      ),
    ),
  );
}
