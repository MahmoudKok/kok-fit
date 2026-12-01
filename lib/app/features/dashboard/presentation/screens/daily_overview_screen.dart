import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../generated/locale_keys.g.dart';
import '../../../../../src/core/widgets/kok_surfaces.dart';
import '../../../../../src/resources/icons/kok_icons.dart';
import '../../../../../src/resources/theme/color_provider.dart';
import '../../../../../src/resources/theme/kok_tokens.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../goals/presentation/goals_screen.dart';
import '../../../logging/presentation/logging_kind.dart';
import '../../../logging/presentation/widgets/quick_log_actions.dart';
import '../bloc/health_feed_bloc.dart';
import '../bloc/health_feed_event.dart';
import '../bloc/health_feed_state.dart';
import '../widgets/daily_activity_summary.dart';
import '../widgets/daily_energy_card.dart';
import '../widgets/feed_status.dart';
import '../widgets/health_record_tile.dart';
import '../widgets/overview_header.dart';
import '../widgets/subtle_action.dart';
import '../widgets/weight_journey_hero.dart';

class DailyOverviewScreen extends StatefulWidget {
  const DailyOverviewScreen({
    super.key,
    required this.onViewJournal,
    required this.onViewProgress,
  });

  final VoidCallback onViewJournal;
  final VoidCallback onViewProgress;

  @override
  State<DailyOverviewScreen> createState() => _DailyOverviewScreenState();
}

class _DailyOverviewScreenState extends State<DailyOverviewScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        context.read<HealthFeedBloc>().add(const FeedRefreshRequested());
        context.read<GoalsBloc>().add(GoalsOpened());
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FeedDeleteFeedback(
    child: BlocBuilder<HealthFeedBloc, HealthFeedState>(
      builder: (context, state) {
        final goals = context.watch<GoalsBloc>().state;
        final day = state.day;
        final recent = state.recent;
        final records = recent?.timeline.take(2).toList();
        void open(LoggingKind kind) => context.push(kind.path);

        return SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  KokLayout.screenPadding,
                  KokSpace.s20,
                  KokLayout.screenPadding,
                  KokSpace.s24,
                ),
                children: [
                  OverviewHeader(
                    date: state.date,
                    headingKey: LocaleKeys.today_heading,
                  ),
                  const SizedBox(height: KokSpace.s16),
                  WeightJourneyHero(
                    goals: goals,
                    onLogWeight: () => open(LoggingKind.weight),
                    onViewProgress: widget.onViewProgress,
                    onConfigureGoal: () => context.push(goalsPath),
                  ),
                  const SizedBox(height: KokSpace.s12),
                  DailyEnergyCard(
                    day: day,
                    failed: state.dayFailed,
                    goals: goals,
                    onAdd: () => open(LoggingKind.meal),
                  ),
                  const SizedBox(height: KokSpace.s20),
                  KokSectionHeader(
                    title: context.tr(LocaleKeys.log_quick_heading),
                  ),
                  const SizedBox(height: KokSpace.s8),
                  QuickLogActions(onSelected: open, compact: true),
                  const SizedBox(height: KokSpace.s12),
                  DailyActivitySummary(day: day, failed: state.dayFailed),
                  if (state.dayFailed) ...[
                    const SizedBox(height: KokSpace.s8),
                    const FeedStatus(failed: true),
                  ],
                  const SizedBox(height: KokSpace.s16),
                  KokSectionHeader(
                    title: context.tr(LocaleKeys.today_recent_records),
                    action: SubtleAction(
                      label: context.tr(LocaleKeys.today_view_all),
                      icon: KokIconRole.forward,
                      onPressed: widget.onViewJournal,
                    ),
                  ),
                  const SizedBox(height: KokSpace.s8),
                  if (records == null)
                    FeedStatus(
                      failed: state.recentFailed,
                      loading: !state.recentFailed,
                    )
                  else if (records.isEmpty)
                    const _EmptyRecords()
                  else
                    for (final entry in records) ...[
                      HealthRecordTile(entry: entry, showDate: true),
                      const SizedBox(height: KokSpace.s8),
                    ],
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _EmptyRecords extends StatelessWidget {
  const _EmptyRecords();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = KokColors.of(context).mutedText;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: KokSpace.s12,
        vertical: KokSpace.s12,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: KokColors.of(context).divider),
        borderRadius: BorderRadius.circular(KokRadius.r16),
      ),
      child: Row(
        spacing: KokSpace.s8,
        children: [
          KokIcon(KokIconRole.loading, size: KokIconSize.compact, color: muted),
          Expanded(
            child: Text(
              context.tr(LocaleKeys.today_records_empty),
              style: theme.textTheme.labelSmall?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
