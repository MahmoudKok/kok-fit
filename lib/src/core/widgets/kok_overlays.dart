import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../generated/locale_keys.g.dart';
import '../../resources/icons/kok_icons.dart';
import '../../resources/theme/kok_tokens.dart';
import 'kok_button.dart';
import 'kok_surfaces.dart';

abstract final class KokDialog {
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
