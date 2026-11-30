import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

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
      ],
    ),
  );
}
