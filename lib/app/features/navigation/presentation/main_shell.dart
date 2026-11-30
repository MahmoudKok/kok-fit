import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../src/resources/icons/kok_icons.dart';
import '../../../../src/resources/theme/kok_tokens.dart';

enum AppTab {
  today('/today', LocaleKeys.nav_today, KokIconRole.today),
  journal('/journal', LocaleKeys.nav_journal, KokIconRole.journal),
  progress('/progress', LocaleKeys.nav_progress, KokIconRole.progress),
  profile('/profile', LocaleKeys.nav_profile, KokIconRole.profile);

  const AppTab(this.path, this.labelKey, this.icon);

  final String path;
  final String labelKey;
  final KokIconRole icon;
}

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell, this.onAdd});

  final StatefulNavigationShell navigationShell;
  final void Function(BuildContext)? onAdd;

  @override
  Widget build(BuildContext context) {
    final add = onAdd;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(
          KokSpace.s12, 0, KokSpace.s12, KokSpace.s8,
        ),
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: KokSurfaceCard(
              variant: KokSurfaceVariant.elevated,
              padding: const EdgeInsets.symmetric(vertical: KokSpace.s4),
              child: Row(
                children: [
                  _destination(AppTab.today),
                  _destination(AppTab.journal),
                  Expanded(
                    child: Center(
                      child: IconButton.filled(
                        tooltip: context.tr(LocaleKeys.nav_add),
                        onPressed: add == null ? null : () => add(context),
                        style: IconButton.styleFrom(
                          minimumSize: const Size.square(KokLayout.minTarget),
                          padding: EdgeInsets.zero,
                          animationDuration: KokMotion.durationOf(context, KokMotion.fast),
                          splashFactory: MediaQuery.disableAnimationsOf(context)
                              ? NoSplash.splashFactory
                              : null,
                        ),
                        icon: const KokIcon(KokIconRole.add),
                      ),
                    ),
                  ),
                  _destination(AppTab.progress),
                  _destination(AppTab.profile),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _destination(AppTab tab) => Expanded(
    child: _TabButton(
      tab: tab,
      selected: navigationShell.currentIndex == tab.index,
      onPressed: () => navigationShell.goBranch(tab.index),
    ),
  );
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.tab,
    required this.selected,
    required this.onPressed,
  });

  final AppTab tab;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected ? colors.onSecondaryContainer : colors.onSurfaceVariant,
          backgroundColor: selected ? colors.secondaryContainer : null,
          minimumSize: const Size(0, KokLayout.minTarget),
          padding: const EdgeInsets.symmetric(vertical: KokSpace.s8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(KokRadius.r20),
          ),
          textStyle: theme.textTheme.labelSmall,
          animationDuration: KokMotion.durationOf(context, KokMotion.fast),
          splashFactory: MediaQuery.disableAnimationsOf(context) ? NoSplash.splashFactory : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: KokSpace.s4,
          children: [
            KokIcon(tab.icon),
            Text(context.tr(tab.labelKey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
