import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../generated/locale_keys.g.dart';
import '../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../src/resources/icons/kok_icons.dart';
import '../../../../src/resources/theme/kok_tokens.dart';
import '../../dashboard/presentation/bloc/health_feed_bloc.dart';
import '../../logging/presentation/logging_kind.dart';
import '../../logging/presentation/logging_request.dart';
import '../../logging/presentation/widgets/quick_log_actions.dart';
import 'bloc/quick_add_bloc.dart';
import 'bloc/quick_add_event.dart';
import 'bloc/quick_add_state.dart';

enum AppTab {
  today('/today', LocaleKeys.nav_today, KokIconRole.today),
  journal('/journal', LocaleKeys.nav_journal, KokIconRole.journal),
  progress('/progress', LocaleKeys.nav_progress, KokIconRole.progress),
  profile('/profile', LocaleKeys.nav_account, KokIconRole.profile);

  const AppTab(this.path, this.labelKey, this.icon);

  final String path;
  final String labelKey;
  final KokIconRole icon;
}

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => QuickAddBloc(),
    child: BlocBuilder<QuickAddBloc, QuickAddState>(
      builder: (context, state) {
        final bloc = context.read<QuickAddBloc>();
        final scheme = Theme.of(context).colorScheme;
        final closeLabel = context.tr(LocaleKeys.kok_close);
        final addLabel = context.tr(LocaleKeys.nav_add);
        void dismiss() => bloc.add(QuickAddEvent.dismiss);
        void open(LoggingKind kind) {
          dismiss();
          final journalDate = navigationShell.currentIndex == AppTab.journal.index
              ? context.read<HealthFeedBloc>().state.date : null;
          context.push(kind.path, extra: LoggingRequest(date: journalDate));
        }

        Widget destination(AppTab tab) => Expanded(
          child: _TabButton(
            tab: tab,
            selected: navigationShell.currentIndex == tab.index,
            onPressed: () {
              dismiss();
              navigationShell.goBranch(tab.index);
            },
          ),
        );

        return PopScope(
          canPop: !state.isOpen,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && state.isOpen) dismiss();
          },
          child: CallbackShortcuts(
            bindings: {
              if (state.isOpen) const SingleActivator(LogicalKeyboardKey.escape): dismiss,
            },
            child: Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [
                  ExcludeFocus(
                    excluding: state.isOpen,
                    child: ExcludeSemantics(
                      excluding: state.isOpen,
                      child: navigationShell,
                    ),
                  ),
                  if (state.isOpen) ...[
                    ModalBarrier(
                      color: KokBrand.midnightForest.withValues(alpha: KokInteraction.focused),
                      semanticsLabel: closeLabel,
                      onDismiss: dismiss,
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: _DockInset(
                        child: FocusScope(
                          autofocus: true,
                          child: SingleChildScrollView(
                            child: _QuickAddPanel(onDismiss: dismiss, onSelected: open),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              bottomNavigationBar: _DockInset(
                child: KokSurfaceCard(
                  variant: _dockVariant(context),
                  backgroundColor: _dockSurface(context),
                  padding: const EdgeInsets.all(KokSpace.s4),
                  child: Row(
                    children: [
                      destination(AppTab.today),
                      destination(AppTab.journal),
                      Expanded(
                        child: Semantics(
                          expanded: state.isOpen,
                          child: Tooltip(
                            message: state.isOpen ? closeLabel : addLabel,
                            excludeFromSemantics: true,
                            child: TextButton(
                              onPressed: () => bloc.add(QuickAddEvent.toggle),
                              style: TextButton.styleFrom(
                                foregroundColor: scheme.onSurface,
                                minimumSize: const Size(0, KokLayout.minTarget),
                                padding: const EdgeInsets.symmetric(vertical: KokSpace.s4),
                                textStyle: Theme.of(context).textTheme.labelSmall,
                                animationDuration: KokMotion.durationOf(context, KokMotion.fast),
                                splashFactory: MediaQuery.disableAnimationsOf(context)
                                    ? NoSplash.splashFactory
                                    : null,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                spacing: KokSpace.s4,
                                children: [
                                  Container(
                                    width: KokLayout.minTarget,
                                    height: KokLayout.minTarget,
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      color: KokBrand.softPistachio,
                                      shape: BoxShape.circle,
                                    ),
                                    child: KokIcon(
                                      state.isOpen ? KokIconRole.close : KokIconRole.add,
                                      color: KokBrand.deepForest,
                                    ),
                                  ),
                                  Text(
                                    state.isOpen ? closeLabel : addLabel,
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      destination(AppTab.progress),
                      destination(AppTab.profile),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// The floating dock follows the active appearance: a forest surface on dark
/// and a bordered warm surface on light, so it never reads as a dark panel
/// left behind by the dark theme.
Color _dockSurface(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return scheme.brightness == Brightness.dark
      ? KokBrand.deepForest
      : scheme.surface;
}

KokSurfaceVariant _dockVariant(BuildContext context) =>
    Theme.of(context).colorScheme.brightness == Brightness.dark
    ? KokSurfaceVariant.elevated
    : KokSurfaceVariant.standard;

class _DockInset extends StatelessWidget {
  const _DockInset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.fromLTRB(KokSpace.s12, 0, KokSpace.s12, KokSpace.s8),
    child: Align(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: child,
      ),
    ),
  );
}

class _QuickAddPanel extends StatelessWidget {
  const _QuickAddPanel({required this.onDismiss, required this.onSelected});

  final VoidCallback onDismiss;
  final ValueChanged<LoggingKind> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return KokSurfaceCard(
      variant: _dockVariant(context),
      backgroundColor: _dockSurface(context),
      padding: const EdgeInsets.all(KokSpace.s12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KokSpace.s8,
        children: [
          Row(
            spacing: KokSpace.s8,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    context.tr(LocaleKeys.log_quick_add),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: context.tr(LocaleKeys.kok_close),
                color: scheme.onSurface,
                onPressed: onDismiss,
                icon: KokIcon(KokIconRole.close, color: scheme.onSurface),
              ),
            ],
          ),
          QuickLogActions(onSelected: onSelected, inDock: true),
        ],
      ),
    );
  }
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
    final scheme = theme.colorScheme;
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected ? scheme.onSurface : scheme.onSurfaceVariant,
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
            DecoratedBox(
              decoration: BoxDecoration(
                color: selected
                    ? Color.alphaBlend(
                        KokBrand.softPistachio.withValues(alpha: KokInteraction.selected),
                        _dockSurface(context),
                      )
                    : null,
                borderRadius: BorderRadius.circular(KokRadius.r12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(KokSpace.s4),
                child: KokIcon(tab.icon),
              ),
            ),
            Text(context.tr(tab.labelKey), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
