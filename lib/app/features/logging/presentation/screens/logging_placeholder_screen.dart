import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_button.dart';
import '../../../../../src/core/widgets/kok_selection.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../logging_kind.dart';

class LoggingPlaceholderScreen extends StatelessWidget {
  const LoggingPlaceholderScreen({super.key, required this.kind});

  final LoggingKind kind;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.tr(kind.actionKey)),
      leading: Center(
        child: KokIconButton(
          icon: KokIconRole.close,
          label: context.tr(LocaleKeys.kok_close),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
      ),
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(KokLayout.screenPadding),
            children: [
              KokSegmentedControl(
                labels: {
                  for (final option in LoggingKind.values)
                    option: context.tr(option.labelKey),
                },
                value: kind,
                onChanged: (option) => context.replace(option.path),
              ),
              const SizedBox(height: KokSpace.s16),
              KokSurfaceCard(
                child: KokSectionHeader(
                  title: context.tr(kind.labelKey),
                  description: context.tr(LocaleKeys.log_preview),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
