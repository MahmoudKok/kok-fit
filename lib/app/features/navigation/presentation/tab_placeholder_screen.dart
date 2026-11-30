import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_button.dart';
import '../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../src/resources/theme/kok_tokens.dart';
import 'main_shell.dart';

const designGalleryRoute = 'design-gallery';

class TabPlaceholderScreen extends StatelessWidget {
  const TabPlaceholderScreen({super.key, required this.tab});

  final AppTab tab;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: ListView(
      padding: const EdgeInsets.all(KokLayout.screenPadding),
      children: [
        KokSectionHeader(title: context.tr(tab.labelKey)),
        if (kDebugMode && tab == AppTab.profile) ...[
          const SizedBox(height: KokSpace.s16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: KokButton(
              label: context.tr(LocaleKeys.gallery_title),
              variant: KokButtonVariant.outlined,
              onPressed: () => context.pushNamed(designGalleryRoute),
            ),
          ),
        ],
      ],
    ),
  );
}
