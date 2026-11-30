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
  profile('/profile', LocaleKeys.nav_profile, KokIconRole.profile);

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
                  variant: KokSurfaceVariant.elevated,
                  backgroundColor: KokBrand.deepForest,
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
                                foregroundColor: KokBrand.warmIvory,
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
  Widget build(BuildContext context) => KokSurfaceCard(
    variant: KokSurfaceVariant.elevated,
    backgroundColor: KokBrand.deepForest,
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
                    color: KokBrand.warmIvory,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: context.tr(LocaleKeys.kok_close),
              color: KokBrand.warmIvory,
              onPressed: onDismiss,
              icon: const KokIcon(KokIconRole.close, color: KokBrand.warmIvory),
            ),
          ],
        ),
        QuickLogActions(onSelected: onSelected, inDock: true),
      ],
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
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: selected ? KokBrand.warmIvory : KokBrand.softPistachio,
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
                    ? KokBrand.softPistachio.withValues(alpha: KokInteraction.selected)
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
