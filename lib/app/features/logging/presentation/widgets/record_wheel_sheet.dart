import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_overlays.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';

Future<T?> showRecordWheel<T extends Object>(
  BuildContext context, {
  required String title,
  required T initialValue,
  required Widget Function(BuildContext, double, ValueChanged<T>) picker,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  var selected = initialValue;
  return KokModalSheet.show<T>(
    context,
    title: title,
    body: (context) {
      final theme = Theme.of(context);
      final wheelText = theme.textTheme.bodyLarge!.copyWith(
        color: theme.colorScheme.onSurface,
        fontSize: 18,
      );
      final scaledSize = MediaQuery.textScalerOf(context).scale(18);
      final itemExtent = scaledSize * (wheelText.height ?? 1.5) + KokSpace.s8;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s16,
        children: [
          SizedBox(
            height: itemExtent * 5,
            child: CupertinoTheme(
              data: CupertinoThemeData(
                brightness: theme.brightness,
                primaryColor: theme.colorScheme.primary,
                textTheme: CupertinoTextThemeData(
                  dateTimePickerTextStyle: wheelText,
                  pickerTextStyle: wheelText,
                ),
              ),
              child: Builder(
                builder: (context) => picker(context, itemExtent, (value) => selected = value),
              ),
            ),
          ),
          KokButton(
            label: context.tr(LocaleKeys.log_picker_done),
            onPressed: () => Navigator.of(context).pop(selected),
          ),
        ],
      );
    },
  );
}
